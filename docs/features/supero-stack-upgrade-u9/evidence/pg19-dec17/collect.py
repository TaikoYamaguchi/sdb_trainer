"""Anonymous, digest-checked OCI collection without a container engine pull."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

BASE = '22f513b8dd58b722e63bf57dae4a085bda5131f5'
INDEX = ('4ea94de574c17f0372722806c949757050fbb1cd7648410fe45d6bba275cc00e',
         'ffa9a6909478743bc0d0ad74a0540bba05b2986730665aa4ad8b092ec0422553')
ARCH = ('arm64', 'amd64')
REGISTRY = 'https://registry-1.docker.io/v2/library/postgres/'
HERE = Path(__file__).resolve().parent
MiB = 1024**2


def check(condition, reason):
    if not condition:
        raise ValueError(reason)


def run(*args):
    return subprocess.check_output(args, text=True, timeout=45).strip()


def preflight(root):
    check(root.parent == Path('../scratch').resolve() and root.is_dir()
          and root.stat().st_uid == os.getuid() and root.stat().st_mode & 0o077 == 0, 'private scratch')
    check(run('git', 'rev-parse', 'HEAD') == BASE, 'parent')
    for name in ('u6.txt', 'u8.txt', 'u0.json', 'refusals.json'):
        check((root/name).read_bytes() == (HERE.parent/'matrix-dec16'/name).read_bytes(), 'G0')
    sock = Path.home()/'.colima/default/docker.sock'
    check(sock.is_socket() and sock.resolve() == sock and
          run('docker', 'context', 'inspect', 'colima', '--format', '{{.Endpoints.docker.Host}}')
          == 'unix://' + str(sock), 'local endpoint')
    engine = run('docker', '--context', 'colima', 'info', '--format',
                 '{{.Name}} {{.OSType}} {{.Architecture}} {{.NCPU}} {{.MemTotal}}').split()
    check(engine[:3] == ['colima', 'linux', 'aarch64'] and int(engine[3]) >= 4, 'engine')
    disk = int(run('colima', 'ssh', '--', 'df', '-Pk', '/var/lib/docker').splitlines()[-1].split()[3])
    mem = int(run('colima', 'ssh', '--', 'grep', '^MemAvailable:', '/proc/meminfo').split()[1])
    host = shutil.disk_usage(root).free//1024
    check(host > 10*MiB and disk > 6*MiB and mem > 2*MiB, 'capacity KiB')
    return dict(engine=engine, host_free_KiB=host, docker_free_KiB=disk, vm_available_KiB=mem,
                utc=datetime.datetime.now(datetime.UTC).isoformat())


def digest(desc):
    check(re.fullmatch(r'sha256:[0-9a-f]{64}', desc['digest']), 'digest')
    return desc['digest'][7:]


def select(index, arch):
    item, = [m for m in index['manifests'] if m['platform']['os'] == 'linux'
             and m['platform']['architecture'] == arch]
    return item


def fetch(url, limit, header='', dest=None):
    args = ['curl', '-q', '-fsL', '--proto', '=https', '--proto-redir', '=https',
            '--max-redirs', '3', '--max-time', '150', '--max-filesize', str(limit),
            '-H', 'Accept: application/vnd.oci.image.index.v1+json, application/vnd.oci.image.manifest.v1+json, */*',
            '-K', '-', url]
    if dest:
        args.extend(['-o', str(dest)])
    p = subprocess.run(args, input=header.encode(), capture_output=True)
    check(p.returncode == 0, f'HTTPS exit {p.returncode}')
    return p.stdout


def collect(root):
    record = preflight(root)
    meta, layers = root/'metadata', root/'layers'
    meta.mkdir(exist_ok=True)
    layers.mkdir(exist_ok=True)
    auth = json.loads(fetch('https://auth.docker.io/token?service=registry.docker.io&scope=repository:library/postgres:pull',
                            MiB))['token']
    check(re.fullmatch(r'[A-Za-z0-9._-]+', auth), 'anonymous bearer')
    header = f'header = "Authorization: Bearer {auth}"\n'
    tag = fetch(REGISTRY+'manifests/19.0', MiB, header)
    record['tag_sha256'] = hashlib.sha256(tag).hexdigest()
    (meta/'tag.json').write_bytes(tag)
    (meta/'preflight.json').write_text(json.dumps(record, indent=2)+'\n')
    print(record, flush=True)
    seen = set()
    budget = 1500*MiB

    def get(kind, key, size=None, layer=False):
        nonlocal budget
        path = (layers if layer else meta)/key
        cap = 256*MiB if layer else MiB
        check(size is None or 0 < size <= cap, 'descriptor size')
        if key not in seen:
            budget -= size or cap
            check(budget >= 0, 'total budget')
            seen.add(key)
        if not path.exists():
            temp = path.with_suffix('.partial')
            fetch(REGISTRY+kind+'/sha256:'+key, size or cap, header, temp)
        else:
            temp = path
        check(temp.is_file() and not temp.is_symlink() and temp.stat().st_size <= cap
              and (size is None or temp.stat().st_size == size), 'size')
        with temp.open('rb') as f:
            check(hashlib.file_digest(f, 'sha256').hexdigest() == key, 'hash')
        if path != temp:
            temp.rename(path)
        if not layer:
            return json.loads(path.read_bytes())

    needed = {}
    for key in INDEX:
        index = get('manifests', key)
        for arch in ARCH:
            desc = select(index, arch)
            child = get('manifests', digest(desc), desc['size'])
            conf = child['config']
            config = get('blobs', digest(conf), conf['size'])
            check((config['os'], config['architecture']) == ('linux', arch), 'config platform')
            print(key[:8], arch, digest(desc), digest(conf), flush=True)
            for layer in child['layers']:
                needed[digest(layer)] = layer['size']
    for key, size in needed.items():
        get('blobs', key, size, True)
        print(key, size, flush=True)


if __name__ == '__main__':
    collect(Path(sys.argv[1]).resolve())
