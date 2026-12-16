"""Reconstruct two AMD64 OCI archives from immutable local input and scan offline."""
from collections import Counter
import gzip
import hashlib
import io
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile

HERE = Path(__file__).resolve().parent
PREV = HERE.parent/'pg19-dec17'
sys.path.insert(0, str(PREV))
from archives import checksum
from collect import INDEX, MiB, check, digest, run, select
from compare import encode, image, verified

BASE = 'e1883d8651bff1dca9051993011a7aef31042b7d'
CHILD = ('3fb624f672a1cb628d0bdc0f533cffad31345421eedf16ab1f85ed1ea0d07d2e',
         'daf0de86e8e4383cbd4ed02785a77d0e86968feb0610c6e928720394a5d1f372')
ARCH = 'amd64'


def guard(root):
    import datetime
    import os
    check(__debug__ and root.parent == Path('../scratch').resolve() and root.is_dir()
          and root.stat().st_uid == os.getuid() and root.stat().st_mode & 0o077 == 0, 'private scratch')
    check(run('git', 'rev-parse', 'HEAD') == BASE, 'parent')
    for name in ('u6.txt', 'u8.txt', 'u0.json', 'refusals.json'):
        ref = (HERE.parent/'matrix-dec16'/name).read_bytes()
        check((root/name).read_bytes() == ref, 'G0')
        if name.endswith('.txt'):
            check(subprocess.check_output([sys.executable, '-B', 'scripts/'+name[:2]+'_rehearsal.py',
                                           'negative']) == ref, 'fresh G0')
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
    fmt = run('colima', 'ssh', '--', 'cat', '/proc/sys/fs/binfmt_misc/status',
              '/proc/sys/fs/binfmt_misc/qemu-x86_64').splitlines()
    check(fmt[:3] == ['enabled', 'enabled', 'interpreter /usr/bin/qemu-x86_64']
          and 'magic 7f454c4602010100000000000000000002003e00' in fmt, 'x86_64 emulation')
    return dict(engine=engine, host_free_KiB=host, docker_free_KiB=disk, vm_available_KiB=mem,
                binfmt=fmt, utc=datetime.datetime.now(datetime.UTC).isoformat())


def inventory(prior, i):
    idx = INDEX[i]
    verified(prior/'metadata'/idx, idx)
    index = json.loads((prior/'metadata'/idx).read_bytes())
    desc = select(index, ARCH)
    check(digest(desc) == CHILD[i], 'AMD64 child')
    side = ('before', 'after')[i]
    report = json.loads((PREV/'out/report.json').read_bytes())['amd64'][side]
    result, files, _ = image(prior, index, ARCH)
    check(result == report and encode(files) == gzip.decompress(
        (PREV/'out'/f'amd64-{side}.json.gz').read_bytes()), 'inventory drift')
    rev = desc['annotations']['org.opencontainers.image.revision']
    listing = json.loads((prior/'source'/(rev+'.json')).read_bytes())
    for name in ('Dockerfile', 'docker-ensure-initdb.sh', 'docker-entrypoint.sh'):
        path = prior/'source'/(rev+'-'+name)
        item, = [item for item in listing if item['name'] == name]
        check(run('git', 'hash-object', str(path)) == item['sha'], 'source')
        if name == 'docker-entrypoint.sh':
            check(files['usr/local/bin/'+name][1] == checksum(path), 'entrypoint')
    return dict(revision=rev, inventory=result['inventory_sha256'], entries=len(files),
                packages=len(result['packages']), controls=result['control_count'])


def archive(root, idx, path):
    meta = root/'metadata'
    verified(meta/idx, idx)
    desc = select(json.loads((meta/idx).read_bytes()), 'amd64')
    key = digest(desc)
    verified(meta/key, key, desc['size'])
    child = json.loads((meta/key).read_bytes())
    config = digest(child['config'])
    blobs = [(desc, meta), (child['config'], meta)] + [(m, root/'layers') for m in child['layers']]
    prefix = 'blobs/sha256/'
    with tarfile.open(path, 'x') as tar:
        for item, folder in blobs:
            name = digest(item)
            verified(folder/name, name, item['size'])
            info = tarfile.TarInfo(prefix+name)
            info.size = item['size']
            with (folder/name).open('rb') as f:
                tar.addfile(info, f)
        manifest = {k: desc[k] for k in ('mediaType', 'digest', 'size', 'platform')}
        for name, obj in {
            'oci-layout': {'imageLayoutVersion': '1.0.0'},
            'index.json': {'schemaVersion': 2, 'mediaType': 'application/vnd.oci.image.index.v1+json',
                           'manifests': [manifest]},
            'manifest.json': [{'Config': prefix+config, 'RepoTags': None,
                               'Layers': [prefix+digest(m) for m in child['layers']]}],
        }.items():
            info = tarfile.TarInfo(name)
            data = encode(obj)
            info.size = len(data)
            tar.addfile(info, io.BytesIO(data))
    cfg = json.loads((meta/config).read_bytes())
    check(cfg['architecture'] == 'amd64' and cfg['os'] == 'linux', 'config platform')
    return dict(index=idx, manifest=key, config=config, diff_ids=cfg['rootfs']['diff_ids'],
                archive=checksum(path))


def findings(payload, side):
    pkgs = json.loads((PREV/'out/report.json').read_bytes())['amd64'][side]['packages']
    rows = []
    for result in payload['Results']:
        for v in result.get('Vulnerabilities', []):
            name, version = v['PkgName'], v['InstalledVersion']
            if result['Type'] == 'debian':
                check([p[0] for k, p in pkgs.items() if k.split(':')[0] == name] == [version], 'dpkg')
            rows.append((result['Type'], v['VulnerabilityID'], v['Severity'], name, version,
                         v.get('FixedVersion', '')))
    check(rows, 'empty scan')
    return Counter(rows)


def scan(root):
    prior = root.parent/'u9-pg19-45160'
    report = dict(preflight=guard(root))
    check(prior.resolve() == prior and all((prior/name).resolve() == prior/name
          for name in ('metadata', 'layers', 'source')), 'indirect input')
    subprocess.run(['shasum', '-a', '256', '-c', str(PREV/'source/inputs.sha256')],
                   cwd=prior/'source', check=True)
    scanner = root.parent/'u9-job-ea98eff1.y9Tr3YZ2/scanner/trivy'
    hashes = json.loads((PREV/'scan/bindings.json').read_bytes())['hashes']
    check(checksum(scanner) == hashes['trivy'], 'scanner')
    cache = root/'cache'
    cache.mkdir()
    (cache/'db').mkdir()
    for name in ('trivy.db', 'metadata.json'):
        shutil.copyfile(prior/'cache/db'/name, cache/'db'/name)
        check(checksum(cache/'db'/name) == hashes[name], 'scanner DB')
    report['hashes'] = hashes
    rows = []
    for i, label in enumerate(('old', 'new')):
        capacity = guard(root)
        inv = inventory(prior, i)
        path = root/(label+'.tar')
        binding = archive(prior, INDEX[i], path)
        check(binding['manifest'] == CHILD[i], 'wrong manifest')
        binding.update(preflight=capacity, source=inv)
        out = root/(label+'-scan.json')
        check(not out.exists() and not out.is_symlink(), 'prior report')
        subprocess.run([scanner, '--cache-dir', cache, 'image', '--input', path, '--scanners', 'vuln',
                        '--skip-db-update', '--skip-java-db-update', '--offline-scan', '--skip-version-check',
                        '--no-progress', '--timeout', '8m', '--parallel', '2', '--severity', 'HIGH,CRITICAL',
                        '--format', 'json', '--output', out], check=True, cwd=cache,
                       env={'HOME': str(cache), 'TMPDIR': str(root), 'PATH': '/usr/bin:/bin:/usr/sbin:/sbin'})
        payload = json.loads(out.read_bytes())
        meta = payload['Metadata']
        check(meta['ImageID'] == 'sha256:'+binding['config'] and meta['DiffIDs'] == binding['diff_ids']
              and meta['ImageConfig']['architecture'] == 'amd64', 'scanner input')
        check(checksum(cache/'db/trivy.db') == hashes['trivy.db'], 'db changed')
        binding['scan'] = checksum(out)
        check(checksum(path) == binding['archive'], 'changed input')
        counts = findings(payload, ('before', 'after')[i])
        rows.append(counts)
        binding['severities'] = Counter(row[2] for row in counts.elements())
        binding['ids'] = len({row[1] for row in counts})
        report[label] = binding
        print(label, binding['archive'], binding['scan'], binding['severities'], flush=True)
    report['removed'] = sorted((rows[0]-rows[1]).elements())
    report['added'] = sorted((rows[1]-rows[0]).elements())
    with (root/'bindings.json').open('x') as f:
        json.dump(report, f, indent=2)
        f.write('\n')


if __name__ == '__main__':
    scan(Path(sys.argv[1]).resolve())
