"""Offline comparison of the two named Linux image pairs. Never unpack to disk."""
from collect import ARCH, INDEX, MiB, check, digest, select
from email.parser import BytesHeaderParser
import gzip
import hashlib
import json
from pathlib import Path, PurePosixPath
import sys
import tarfile

STATUS = 'var/lib/dpkg/status'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def encode(value):
    return (json.dumps(value, sort_keys=True, separators=(',', ':'))+'\n').encode()


def verified(path, key, size=None):
    check(path.is_file() and not path.is_symlink(), 'missing object')
    check(path.stat().st_size == size if size is not None else path.stat().st_size <= MiB, 'size')
    with path.open('rb') as f:
        check(hashlib.file_digest(f, 'sha256').hexdigest() == key, 'content')


def relative(name):
    path = PurePosixPath(name)
    check(not path.is_absolute() and '..' not in path.parts, 'path')
    return str(path)


def overlay(files, entries, removed, opaque):
    for path in list(files):
        parents = PurePosixPath(path).parents
        if path in removed or any(str(p) in removed or str(p) in opaque for p in parents):
            del files[path]
    files.update(entries)
    for name in entries:
        for p in PurePosixPath(name).parents:
            check(str(p) not in files or files[str(p)][0] == 'dir', 'non-directory parent')


def inspect_layer(path, diff, files, statuses):
    h = hashlib.sha256()
    total = 0
    with gzip.open(path, 'rb') as stream:
        while data := stream.read(MiB):
            total += len(data)
            check(total <= 768*MiB, 'expanded layer')
            h.update(data)
    check('sha256:'+h.hexdigest() == diff, 'diff ID')
    entries, removed, opaque = {}, set(), set()
    with tarfile.open(path, 'r|gz') as tar:
        for i, m in enumerate(tar):
            check(i < 100000 and 0 <= m.size <= 256*MiB, 'member bound')
            name = relative(m.name)
            part = PurePosixPath(name)
            if part.name.startswith('.wh.'):
                check(m.isfile() and not m.size, 'whiteout')
                if part.name == '.wh..wh..opq':
                    opaque.add(str(part.parent))
                else:
                    removed.add(str(part.with_name(part.name[4:])))
                continue
            check(name not in entries, 'duplicate member')
            if m.isfile():
                content = tar.extractfile(m).read()
                check(len(content) == m.size, 'file length')
                kind, value = 'file', sha(content)
                if name == STATUS:
                    statuses[value] = content
            elif m.islnk():
                target = relative(m.linkname)
                original = entries.get(target)
                check(original and original[0] in ('file', 'hard'), 'hardlink')
                kind, value = 'hard', [target, original[1] if original[0] == 'file' else original[1][1]]
            elif m.issym():
                kind, value = 'sym', m.linkname
            else:
                check(m.isdir(), 'special member')
                kind, value = 'dir', None
            entries[name] = [kind, value, m.mode, m.uid, m.gid]
    overlay(files, entries, removed, opaque)
    return [total, len(entries), len(removed), len(opaque)]


def packages(status):
    result, states = {}, {}
    for block in status.strip().split(b'\n\n'):
        fields = BytesHeaderParser().parsebytes(block)
        state = fields['Status']
        check(state and len(state.split()) == 3, 'unknown package state')
        states[state] = states.get(state, 0)+1
        if state.split()[-1] != 'installed':
            continue
        key = fields['Package']+':'+fields['Architecture']
        check(key not in result and fields['Version'], 'package')
        result[key] = [fields['Version'], fields['Source']]
    check(result, 'empty dpkg inventory')
    return result, states


def delta(before, after):
    return {p: [before.get(p), after.get(p)] for p in sorted(before.keys() | after.keys())
            if before.get(p) != after.get(p)}


def image(root, index, arch):
    meta = root/'metadata'

    def read(item):
        key = digest(item)
        verified(meta/key, key, item['size'])
        return json.loads((meta/key).read_bytes())

    desc = select(index, arch)
    child = read(desc)
    config = read(child['config'])
    check(config['os'] == 'linux' and config['architecture'] == arch, 'wrong config')
    files, statuses, layers = {}, {}, []
    for layer, diff in zip(child['layers'], config['rootfs']['diff_ids'], strict=True):
        check(layer['mediaType'] == 'application/vnd.oci.image.layer.v1.tar+gzip', 'layer format')
        key = digest(layer)
        path = root/'layers'/key
        verified(path, key, layer['size'])
        layers.append(inspect_layer(path, diff, files, statuses))
    for name in files:
        for p in PurePosixPath(name).parents:
            check(str(p) not in files or files[str(p)][0] == 'dir', 'final non-directory parent')
    pkgs, states = packages(statuses[files[STATUS][1]])
    check('postgresql-19:'+arch in pkgs, 'missing server')
    groups = {
        'pg_bin': 'usr/lib/postgresql/19/bin/', 'pg_lib': 'usr/lib/postgresql/19/lib/',
        'pg_share': 'usr/share/postgresql/19/', 'extension': 'usr/share/postgresql/19/extension/',
        'locale': 'usr/lib/locale/', 'system_lib': 'usr/lib/'+{'arm64': 'aarch64', 'amd64': 'x86_64'}[arch]+'-linux-gnu/',
    }
    inventory = {}
    for kind, prefix in groups.items():
        rows = {k: v for k, v in files.items() if k.startswith(prefix)}
        check(rows, 'missing '+kind)
        inventory[kind] = [len(rows), sha(encode(rows))]
    result = dict(child=digest(desc), config=digest(child['config']), layers=layers,
                  entries=len(files), inventory_sha256=sha(encode(files)), groups=inventory,
                  packages=pkgs, states=states, control_count=sum(k.endswith('.control') and k.startswith(groups['extension'])
                                                   for k in files))
    return result, files, config['config']


def compare(root, out):
    out.mkdir()
    meta = root/'metadata'
    tag = json.loads((meta/'preflight.json').read_bytes())['tag_sha256']
    verified(meta/'tag.json', tag)
    indexes = []
    platforms = {}
    for key in INDEX:
        verified(meta/key, key)
        index = json.loads((meta/key).read_bytes())
        indexes.append(index)
        platforms[key] = [m['platform'] for m in index['manifests'] if m['platform']['os'] == 'linux']
    report = dict(tag=tag, platforms=platforms)
    for arch in ARCH:
        (before, a, ca), (after, b, cb) = [image(root, idx, arch) for idx in indexes]
        for name, files in [('before', a), ('after', b)]:
            (out/f'{arch}-{name}.json.gz').write_bytes(gzip.compress(encode(files), mtime=0))
        report[arch] = dict(before=before, after=after, file_delta=delta(a, b),
                            package_delta=delta(before['packages'], after['packages']),
                            config_delta=delta(ca, cb))
    (out/'report.json').write_text(json.dumps(report, sort_keys=True, indent=2)+'\n')


if __name__ == '__main__':
    compare(Path(sys.argv[1]), Path(sys.argv[2]))
