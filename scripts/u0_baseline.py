#!/usr/bin/env python3
"""Guarded, standalone Colima baseline. prepare -> run TOKEN -> cleanup TOKEN.

Never use production Compose overlays. Uncertain resources are preserved.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
LOCAL = ROOT / '.u0-runtime'
DOCKER = ['docker', '--context', 'colima']
ENV = {k:v for k,v in os.environ.items() if k not in (
    'DOCKER_HOST', 'DOCKER_CONTEXT', 'COMPOSE_FILE', 'COMPOSE_PROJECT_NAME',
    'DATABASE_URL', 'SUPERO_TEST_RUN_ID', 'SUPERO_TEST_MODE')}


def command(args, *, env=None, logfile=None, check=True):
    proc = subprocess.run(args, cwd=ROOT, env=env or ENV, text=True,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if logfile:
        logfile.write_text(proc.stdout)
    if check and proc.returncode:
        raise RuntimeError(f'command failed (exit {proc.returncode}); see local log')
    return proc


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def endpoint():
    host = command(['docker', 'context', 'inspect', 'colima', '--format',
                    '{{.Endpoints.docker.Host}}']).stdout.strip()
    # This task permits only the reviewed local Colima endpoint, never a NAS/TCP endpoint.
    expected = 'unix://' + str(Path.home() / '.colima/default/docker.sock')
    if host != expected:
        raise RuntimeError('colima endpoint is not the reviewed host-local socket')
    return json.loads(command(DOCKER + ['version', '--format', '{{json .Server}}']).stdout)


def identities(token):
    if not re.fullmatch('[a-f0-9]{12}', token):
        raise RuntimeError('invalid run identity')
    project = 'supero_u0_' + token
    return project, [project+'_db', project+'_redis', project+'_runner'], [project+'_db', project+'_redis'], project+'_isolated'


def inspect(kind, name):
    result = command(DOCKER + [kind, 'inspect', name], check=False)
    if result.returncode:
        # Distinguish a missing object from an unavailable/erroring engine.
        endpoint()
        listed = command(DOCKER + [kind, 'ls', '--format', '{{.Name}}' if kind != 'container' else '{{.Names}}',
                                    *(['--all'] if kind == 'container' else [])]).stdout.splitlines()
        if name in listed:
            raise RuntimeError('object exists but cannot be inspected; preserve')
        return None
    data = json.loads(result.stdout)
    if len(data) != 1:
        raise RuntimeError('ambiguous object identity')
    return data[0]


def absent(token):
    project, containers, volumes, network = identities(token)
    for kind, names in [('container', containers), ('volume', volumes), ('network', [network])]:
        if any(inspect(kind, name) is not None for name in names):
            raise RuntimeError('run identity already exists; preserve and choose a fresh run')


def compose(env, *args, **kwargs):
    return command(DOCKER + ['compose', '--env-file', '/dev/null', '-p', env['SUPERO_TEST_PROJECT'],
                             '-f', str(ROOT/'compose.u0-test.yml'), *args], env=env, **kwargs)


def validate_config(env):
    config = json.loads(compose(env, 'config', '--format', 'json').stdout)
    if set(config['services']) != {'db', 'redis', 'runner'}:
        raise RuntimeError('unexpected services')
    for name, service in config['services'].items():
        if service.get('ports') or set(service.get('networks', {})) != {'isolated'}:
            raise RuntimeError('runtime ports/network mismatch')
        for mount in service.get('volumes', []):
            if mount['type'] != 'volume' or mount['source'] != name or name not in ('db','redis'):
                raise RuntimeError('unexpected data/host mount')
    if config['networks']['isolated'].get('internal') is not True:
        raise RuntimeError('runtime network is not internal')
    if any(v.get('external') for v in config['volumes'].values()):
        raise RuntimeError('external volume')
    return config


# All isolated backend builders, including U6 and U9, enter through stage().
BUILDER_IMAGE = 'python:3.15.3-slim-trixie@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d'
PYTHON_IMAGE = 'python:3.15.3-slim-trixie@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d'
BUILD_INPUTS = {
    'Dockerfile': '9113861c4fd8c3ddd415471a47de4b0809ea83aeed817f7640198ef97f856f5a',
    '.dockerignore': '3c20d7bc4365acc99895eb9050b76e062c3c8a95e613f89826d0a679956ecf52',
    'build.lock': '5301a1816c6053a5b3c45a01adfa8ed7f35a5520492509ea2f71605cec501c1f',
    'runtime.lock': 'f9eb4b76ef1deacb5c02b09ecd5d5d81d1b7bd72d2fdf83925babc068962f8d3',
    'requirements.txt': '86152a89d532fcc5224ae1ec421cb0cb4b015485d66d3a9788c879ee35c62793',
}


def verify_build_inputs(context):
    for name, expected in BUILD_INPUTS.items():
        path = context / name
        if path.is_symlink() or digest(path) != expected:
            raise RuntimeError(f'unqualified backend build input: {name}')
    stages = [line for line in (context / 'Dockerfile').read_text().splitlines()
              if line.upper().startswith('FROM ')]
    if stages != [f'FROM {BUILDER_IMAGE} AS builder', f'FROM {PYTHON_IMAGE}']:
        raise RuntimeError('unexpected backend build stages')


def stage(target):
    target.mkdir(parents=True, exist_ok=False)
    paths = command(['git', 'ls-files', 'backend/app']).stdout.splitlines()
    included = []
    for name in paths:
        path = Path(name)
        lower = name.lower()
        if (path.suffix != '.py' or name == 'backend/app/core/sms.py'
                or any(x in lower for x in ('serviceaccount', 'credential', 'certificate',
                                            '.env', '.venv', 'private_key', 'signing'))):
            continue
        source = ROOT/path
        if source.is_symlink() or any(p.is_symlink() for p in source.parents if p != ROOT.parent):
            raise RuntimeError('source symlink prohibited')
        dest = target/path.relative_to('backend')
        dest.parent.mkdir(parents=True, exist_ok=True)
        if name == 'backend/app/core/security.py':
            # Replace the assignment without exposing or using the original value.
            sanitized, count = re.subn(r'^SECRET_KEY\s*=.*$',
                'SECRET_KEY = "u0_synthetic_jwt_key_not_for_real_accounts"',
                source.read_text(), flags=re.MULTILINE)
            if count != 1:
                raise RuntimeError('JWT key assignment changed; refuse unsafe staging')
            dest.write_text(sanitized)
        else:
            shutil.copyfile(source, dest)
        included.append(name)
    for name in (*BUILD_INPUTS, 'conftest.py', 'test_safety.py', 'u0_probe.py', 'pyproject.toml'):
        source = ROOT/'backend'/name
        if source.is_symlink():
            raise RuntimeError('source symlink prohibited')
        shutil.copyfile(source, target/name)
        included.append('backend/'+name)
    (target/'app/core/sms.py').write_text('''def send_sms_find_user(*args, **kwargs):
    raise RuntimeError("G0: SMS disabled in disposable baseline")
def verification_user(*args, **kwargs):
    raise RuntimeError("G0: SMS disabled in disposable baseline")
''')
    verify_build_inputs(target)
    return included


# U1 runs on the exact U0 baseline PostgreSQL and Redis images.
POSTGRES_IMAGE = 'postgres:12@sha256:2f2a8c2a7d10862e7fba2602e304523554f9df8244c632dafe2628ccb398fb5c'
REDIS_IMAGE = 'redis:7@sha256:6b645a37f49b0546582468706b32e71a8b7fbb5ba4583d0f9e27a8004716b738'


def local_service_image(reference, log):
    inspect_image = DOCKER + ['image', 'inspect', reference, '--format',
                              '{{.Os}}/{{.Architecture}} {{json .RepoDigests}}']
    inspected = command(inspect_image, check=False)
    if inspected.returncode:
        command(DOCKER + ['pull', '--platform', 'linux/arm64', reference])
        inspected = command(inspect_image)
    platform, digests = inspected.stdout.strip().split(' ', 1)
    repository, digest = reference.split('@')
    if platform != 'linux/arm64' or repository.split(':')[0] + '@' + digest not in json.loads(digests):
        raise RuntimeError('local service image differs from the qualified platform/digest')
    log.write_text(inspected.stdout)
    return reference


def resource_check(token, require_runner=False):
    project, containers, volumes, network = identities(token)
    net = inspect('network', network)
    if net is None or not net.get('Internal') or net.get('Labels',{}).get('com.docker.compose.project') != project:
        raise RuntimeError('network identity missing/mismatch; preserve')
    for name in volumes:
        vol = inspect('volume', name)
        if vol is None or vol.get('Labels',{}).get('com.docker.compose.project') != project:
            raise RuntimeError('volume identity missing/mismatch; preserve')
    expected_live = set()
    for name in containers:
        container = inspect('container', name)
        if container is None:
            if name != containers[-1] or require_runner:
                raise RuntimeError('service identity missing; preserve')
            continue
        expected_live.add(container['Id'])
        if container['Config'].get('Labels',{}).get('com.docker.compose.project') != project:
            raise RuntimeError('container project mismatch; preserve')
        if set(container['NetworkSettings']['Networks']) != {network} or container['HostConfig'].get('PortBindings'):
            raise RuntimeError('container network/ports mismatch; preserve')
        mounts = container.get('Mounts',[])
        expected_volumes = [] if name == containers[-1] else [name]
        if sorted(m.get('Name') for m in mounts) != expected_volumes or any(m['Type'] != 'volume' for m in mounts):
            raise RuntimeError('container mount identity mismatch; preserve')
    if set(net.get('Containers',{})) != expected_live:
        raise RuntimeError('unexpected network participant; preserve')
    # Refuse cleanup if an unknown container in this project exists.
    found = set(command(DOCKER+['ps','-a','--filter',f'label=com.docker.compose.project={project}',
                                '--format','{{.Names}}']).stdout.splitlines())
    if found - set(containers):
        raise RuntimeError('unexpected project container; preserve')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['prepare','run','cleanup'])
    parser.add_argument('token', nargs='?')
    args = parser.parse_args()
    server = endpoint()
    token = args.token or secrets.token_hex(6)
    project, containers, volumes, network = identities(token)
    run = LOCAL/token
    if args.action == 'prepare':
        if args.token:
            raise RuntimeError('prepare generates a new identity')
        absent(token)
        run.mkdir(parents=True, exist_ok=False)
        command([sys.executable, str(ROOT/'scripts/u0_negative.py')], logfile=run/'negative.json')
        included = stage(run/'context')
        env = dict(ENV, SUPERO_TEST_RUN_ID=token, SUPERO_TEST_PROJECT=project,
                   U0_BUILD_CONTEXT=str(run/'context'),
                   U0_POSTGRES_IMAGE=local_service_image(POSTGRES_IMAGE,run/'postgres-image.log'),
                   U0_REDIS_IMAGE=local_service_image(REDIS_IMAGE,run/'redis-image.log'))
        config = validate_config(env)
        (run/'compose-config.json').write_text(json.dumps(config,indent=2))
        files = included + ['scripts/u0_baseline.py','scripts/u0_negative.py','compose.u0-test.yml']
        manifest = dict(token=token, project=project, containers=containers, volumes=volumes, network=network,
                        source_revision=command(['git','rev-parse','HEAD']).stdout.strip(),
                        source_hashes={name:digest(ROOT/name) for name in files},
                        context_hashes={str(p.relative_to(run/'context')):digest(p) for p in (run/'context').rglob('*') if p.is_file()},
                        server=server, env={k:env[k] for k in ('SUPERO_TEST_RUN_ID','SUPERO_TEST_PROJECT','U0_BUILD_CONTEXT','U0_POSTGRES_IMAGE','U0_REDIS_IMAGE')})
        (run/'manifest.json').write_text(json.dumps(manifest,indent=2))
        compose(env,'build','--no-cache', logfile=run/'build.log')
        print(json.dumps(dict(status='prepared',token=token,manifest=str(run/'manifest.json'))))
        return 0
    if not args.token:
        raise RuntimeError('run/cleanup requires exact prepared token')
    manifest = json.loads((run/'manifest.json').read_text())
    if manifest['token'] != token or manifest['project'] != project:
        raise RuntimeError('manifest identity mismatch')
    for name, expected in manifest['source_hashes'].items():
        path = ROOT/name
        if not path.is_relative_to(ROOT) or digest(path) != expected:
            raise RuntimeError('reviewed source changed; preserve and prepare a fresh run')
    for name, expected in manifest['context_hashes'].items():
        if digest(run/'context'/name) != expected:
            raise RuntimeError('staged context changed; preserve')
    env = dict(ENV, **manifest['env'])
    validate_config(env)
    if args.action == 'cleanup':
        resource_check(token)
        for name in containers:
            if inspect('container', name) is not None:
                command(DOCKER+['container','rm','-f',name])
        command(DOCKER+['network','rm',network])
        for name in volumes:
            command(DOCKER+['volume','rm',name])
        print(json.dumps(dict(status='cleaned',token=token)))
        return 0
    absent(token)
    command([sys.executable,str(ROOT/'scripts/u0_negative.py')],logfile=run/'negative-before-start.json')
    compose(env,'up','-d','--wait','db','redis',logfile=run/'startup.log')
    resource_check(token)
    compose(env,'run','-d','--no-deps','--name',containers[-1],'runner','sleep','infinity',logfile=run/'runner-start.log')
    resource_check(token, require_runner=True)
    results = {}
    for label, command_args in (
        ('runtime', ['python','--version']),
        ('pip-freeze',['python','-m','pip','freeze']),
        ('pip-check',['python','-m','pip','check']),
        ('g0-import-probe',['python','u0_probe.py']),
        ('g0-positive',['python','-m','pytest','-v','--tb=line','app/tests/test_u0_safety.py']),
        ('baseline',['python','-m','pytest'])):
        resource_check(token, require_runner=True)
        result = command(DOCKER+['exec',containers[-1],*command_args],
                         logfile=run/(label+'.log'),check=False)
        results[label] = result.returncode
        if label in ('g0-import-probe','g0-positive') and result.returncode:
            break
    resource_check(token)
    (run/'results.json').write_text(json.dumps(results,indent=2))
    print(json.dumps(dict(status='executed',token=token,results=results,
                          cleanup=f'python3 scripts/u0_baseline.py cleanup {token}')))
    return 0 if all(v == 0 for v in results.values()) else 1


if __name__ == '__main__':
    try:
        sys.exit(main())
    except Exception as exc:
        print('BLOCKED: '+str(exc)+'. Unknown resources preserved; see .u0-runtime run logs.', file=sys.stderr)
        sys.exit(2)
