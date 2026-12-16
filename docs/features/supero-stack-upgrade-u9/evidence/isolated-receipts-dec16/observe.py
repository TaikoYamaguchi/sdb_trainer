"""From the registered tree use python3 -B <scratch>/observe.py comments|dev|prod|mobile."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import time

if not __debug__:
    sys.exit('Assertions required')
S = Path(__file__).resolve().parent
ROOT = Path.cwd()
E = ROOT/'docs/features/supero-stack-upgrade-u9/evidence'
REV = 'e84c61d39f7e69b85f0c7b32e972fe80163bb952'
mode = sys.argv[1]
assert mode in ('comments', 'dev', 'prod', 'mobile')
assert S.parent == ROOT.parent/'scratch' and not S.is_symlink()
lab = S/mode
lab.mkdir(mode=0o700)
os.environ['TMPDIR'] = str(S)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(*args, cwd=ROOT):
    return subprocess.check_output(args, cwd=cwd).decode().strip()


def save(name, data):
    (S/(name+'.json')).write_text(json.dumps(data, indent=2, sort_keys=True)+'\n')


def preflight():
    assert read('git', 'rev-parse', 'HEAD') == REV
    guards = {}
    for n in ('u6', 'u8'):
        data = subprocess.check_output([sys.executable, '-B', 'scripts/'+n+'_rehearsal.py', 'negative'])
        assert data == (E/'matrix-dec16'/(n+'.txt')).read_bytes()
        guards[n] = sha(data)
    sock = Path.home()/'.colima/default/docker.sock'
    assert sock.is_socket() and read('docker', 'context', 'inspect', 'colima', '--format',
                                     '{{.Endpoints.docker.Host}}') == 'unix://'+str(sock)
    engine = read('docker', '--context', 'colima', 'info', '--format',
                  '{{.Name}} {{.OSType}} {{.Architecture}} {{.NCPU}} {{.MemTotal}}').split()
    assert engine[:3] == ['colima', 'linux', 'aarch64'] and int(engine[3]) >= 4
    disk = int(read('colima', 'ssh', '--', 'df', '-Pk', '/var/lib/docker').splitlines()[-1].split()[3])
    mem = int(read('colima', 'ssh', '--', 'grep', '^MemAvailable:', '/proc/meminfo').split()[1])
    host = shutil.disk_usage(S).free//1024
    assert host > 10*1024**2 and disk > 5*1024**2 and mem > 2*1024**2
    return dict(revision=REV, guards=guards, engine=engine, host_free_KiB=host,
                vm_free_KiB=disk, vm_available_KiB=mem)


report = preflight()
if mode == 'mobile':
    subprocess.run([sys.executable, '-B', S/'mobile.py'], check=True)
    save('mobile-preflight', report)
    sys.exit()

work = S/'server'
assert read('git', 'rev-parse', 'HEAD', cwd=work) == REV
for n in ('u6', 'u8'):
    data = subprocess.check_output([sys.executable, '-B', 'scripts/'+n+'_rehearsal.py', 'negative'], cwd=work)
    assert sha(data) == report['guards'][n]
os.environ['SUPERO_COMPOSE_PLUGIN'] = str(ROOT.parent/'.u8-6f098a4f12/cli/cli-plugins/docker-compose')
sys.path.insert(0, str(work/'scripts'))
import u7_stack as u
u.base.endpoint()
with tarfile.open(E/'uvicorn-dec16/joined.tar.gz') as archive:
    data = archive.extractfile('joined-image.json').read()
    assert sha(data) == '98011d33fca4965b231d63353c6318917fc95b41a2efdd7a3bcbe855b0adf6bf'
    image = json.loads(data)
pin = image['index']
info = json.loads(u.docker('image', 'inspect', pin).stdout)[0]
assert info['Id'] == pin and info['RootFS']['Layers'] == image['layers']
assert (info['Os'], info['Architecture']) == ('linux', 'arm64')
report['image'] = pin
context = lab/'context'
u.base.stage(context)
shutil.copyfile(work/'backend/alembic.ini', context/'alembic.ini')
files = {str(p.relative_to(context)): sha(p.read_bytes()) for p in context.rglob('*') if p.is_file()}
report['context'] = sha(json.dumps(files, sort_keys=True).encode())
assert report['context'] == 'db33c9c0d6da3d75acbe44bd715dc8b7ed725065ace6aa79a189ab2e6be7cd4a'
if mode == 'comments':
    save('context', files)
refs = [u.u6.PG19] if mode == 'comments' else [u.u6.PG19, u.REDIS, u.PGADMIN, u.NGINX]
report['images'] = {}
for ref in refs:
    obj = json.loads(u.docker('image', 'inspect', ref).stdout)[0]
    assert (obj['Os'], obj['Architecture']) == ('linux', 'arm64')
    assert ref.split(':')[0]+'@'+ref.split('@')[1] in obj['RepoDigests']
    report['images'][ref] = obj['Id']
# Block even fallback pulls if an inspected image disappears.
original_command = u.base.command
def offline_command(args, **kwargs):
    if 'pull' in args:
        raise RuntimeError('No pull permitted')
    return original_command(args, **kwargs)
u.base.command = offline_command
original_docker = u.u6.docker
def offline_docker(*args, **kwargs):
    if args[0] == 'run' and '--pull' not in args:
        assert args[1] == '-d' and args[-1] == u.u6.PG19
        args = ('run', '--pull', 'never', *args[1:])
    if args[0] == 'run':
        assert args[args.index('--pull')+1] == 'never'
    return original_docker(*args, **kwargs)
u.u6.docker = u.docker = offline_docker
started = time.monotonic()
if mode == 'comments':
    c = u.u6.Cluster(u.u6.PG19, pin)
    report['project'] = c.prefix
    save('comments-allocation', report)
    c.start()
    try:
        for name, args in [('positive', ['python', 'u0_probe.py']),
                           ('control', ['python', '-m', 'pytest', '-vv', '--tb=short',
                                        'app/api/api_v1/routers/tests/test_comments.py']),
                           ('capture', ['python', '-'])]:
            p = c.app(*args, data=(S/'comments.py').read_bytes() if name == 'capture' else None)
            report[name] = dict(exit=p.returncode, stdout=sha(p.stdout), stderr=sha(p.stderr), args=args)
            if name == 'control':
                lines = [x for x in p.stdout.decode().splitlines() if '::test_' in x]
                assert len(lines) == 1 and ' PASSED' in lines[0] and b'1 passed' in p.stdout
                assert b'skipped' not in p.stdout
                report[name]['case'] = lines[0].strip()
            else:
                result = json.loads(p.stdout.splitlines()[-1])
                if name == 'positive':
                    assert result['passed'] and not any(result['counts'].values())
                report[name]['result'] = result
    finally:
        c.clear()
else:
    f = u.Fixture(mode, lab, pin)
    report['project'] = f.project
    save(mode+'-allocation', report)
    try:
        f.start()
        f.verify()
        report['ready_seconds'] = round(time.monotonic()-started, 3)
        net = u.base.inspect('network', f.network)
        services = {}
        for name in sorted(u.SERVICES):
            obj = u.base.inspect('container', f.cid(name))
            host = obj['HostConfig']
            networks = {k: v['NetworkID'] for k, v in obj['NetworkSettings']['Networks'].items()}
            assert networks == {f.network: net['Id']} and not host['Privileged'] and not host['PortBindings']
            assert obj['State']['Health']['Status'] == 'healthy'
            services[name] = dict(id=obj['Id'], image=obj['Image'], health=obj['State']['Health']['Status'],
                                  ports=host['PortBindings'], networks=networks, privileged=host['Privileged'])
        assert sorted(net['Containers']) == sorted(x['id'] for x in services.values())
        assert net['Internal'] and len(services) == 6
        report.update(services=services, runtime_services=sorted(services), internal_network=net['Internal'],
                      members=sorted(net['Containers']), published_ports=sum(len(x['ports']) for x in services.values()))
    finally:
        f.cleanup()
    assert not u.docker('ps', '-aq', '--filter', 'label=com.docker.compose.project='+f.project).stdout.strip()
report.update(owned_cleanup=True, elapsed_seconds=round(time.monotonic()-started, 3))
save(mode, report)
