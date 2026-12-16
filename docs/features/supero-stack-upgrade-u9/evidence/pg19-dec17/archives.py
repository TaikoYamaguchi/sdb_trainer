"""Build untagged ARM64 archives from the measured blobs and scan offline."""
from collect import HERE, INDEX, check, digest, preflight, select
from compare import encode, verified
import hashlib
import io
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile


def checksum(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def guard(root):
    check(__debug__, 'assertions required')
    for name in ('u6', 'u8'):
        data = subprocess.check_output([sys.executable, '-B', 'scripts/'+name+'_rehearsal.py', 'negative'])
        check(data == (HERE.parent/'matrix-dec16'/(name+'.txt')).read_bytes(), 'G0')
    return preflight(root)


def archive(root, idx, path):
    meta = root/'metadata'
    verified(meta/idx, idx)
    desc = select(json.loads((meta/idx).read_bytes()), 'arm64')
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
    check(cfg['architecture'] == 'arm64' and cfg['os'] == 'linux', 'config platform')
    return dict(index=idx, manifest=key, config=config, diff_ids=cfg['rootfs']['diff_ids'],
                archive=checksum(path))


def scan(root):
    capacity = guard(root)
    scanner = root.parent/'u9-job-ea98eff1.y9Tr3YZ2/scanner/trivy'
    prior = root.parent/'u9-uvicorn-5d2ab5/db'
    hashes = {'trivy.db': '67f734782ff74ce9279c93ef3e65d550eb8b2b1f6afbc48c8e072d20d6ddf261',
              'metadata.json': 'b0d55883cc20e2ba82d83b46cf59de8637ea20ac01de262634cc556ee613bc36',
              'trivy': 'eb265d494ade6a6a90dbd0af98b3443e4c8787bd3e2b6f2c7863d73b253a84b2'}
    check(checksum(scanner) == hashes['trivy'], 'scanner')
    cache = root/'cache'
    cache.mkdir()
    (cache/'db').mkdir()
    for name in ('trivy.db', 'metadata.json'):
        target = cache/'db'/name
        shutil.copyfile(prior/name, target)
        check(checksum(target) == hashes[name], 'scanner database')
    report = dict(hashes=hashes, preflight=capacity)
    for label, idx in zip(('old', 'new'), INDEX, strict=True):
        path = root/(label+'.tar')
        binding = archive(root, idx, path)
        out = root/(label+'-scan.json')
        subprocess.run([scanner, '--cache-dir', cache, 'image', '--input', path, '--scanners', 'vuln',
                        '--skip-db-update', '--skip-java-db-update', '--offline-scan', '--skip-version-check',
                        '--no-progress', '--timeout', '8m', '--parallel', '2', '--severity', 'HIGH,CRITICAL',
                        '--format', 'json', '--output', out], check=True, cwd=cache,
                       env={'HOME': str(cache), 'TMPDIR': str(root), 'PATH': '/usr/bin:/bin:/usr/sbin:/sbin'})
        payload = json.loads(out.read_bytes())
        meta = payload['Metadata']
        check(meta['ImageID'] == 'sha256:'+binding['config'] and meta['DiffIDs'] == binding['diff_ids']
              and meta['ImageConfig']['architecture'] == 'arm64', 'scanner input')
        check(checksum(cache/'db/trivy.db') == hashes['trivy.db'], 'db changed')
        binding['scan'] = checksum(out)
        binding['rows'] = sum(len(r.get('Vulnerabilities', [])) for r in payload['Results'])
        check(binding['rows'] > 0, 'empty scan')
        report[label] = binding
        print(label, binding['archive'], binding['scan'], binding['rows'], flush=True)
    (root/'bindings.json').write_text(json.dumps(report, indent=2)+'\n')


if __name__ == '__main__':
    scan(Path(sys.argv[1]).resolve())
