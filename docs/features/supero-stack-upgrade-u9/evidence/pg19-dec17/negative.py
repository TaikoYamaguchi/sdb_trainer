"""Offline fixture checks. No registry or Docker operations."""
from compare import delta, inspect_layer, overlay, packages, relative, select, sha, verified
from pathlib import Path
import gzip
import io
import tarfile
import tempfile


def reject(label, fn, *args):
    try:
        fn(*args)
    except ValueError:
        print('refused', label)
    else:
        raise RuntimeError(label)


desc = {'platform': {'os': 'linux', 'architecture': 'arm64'}}
reject('ambiguous', select, {'manifests': [desc, desc]}, 'arm64')
reject('absent', select, {'manifests': [desc]}, 'amd64')
reject('escape', relative, '../bad')
reject('absolute', relative, '/bad')
reject('no installed rows', packages, b'')
reject('non-directory', overlay, {'a': ['sym']}, {'a/b': ['file']}, set(), set())
with tempfile.TemporaryDirectory() as work:
    p = Path(work)/'layer'
    reject('missing', verified, p, '0'*64)
    tar = io.BytesIO()
    with tarfile.open(fileobj=tar, mode='w') as t:
        for name in ['top/.wh..wh..opq', '.wh.gone', 'top/new', 'link', 'hard']:
            m = tarfile.TarInfo(name)
            if name in ('link', 'hard'):
                m.type = tarfile.SYMTYPE if name == 'link' else tarfile.LNKTYPE
                m.linkname = 'top/new'
            t.addfile(m)
    p.write_bytes(gzip.compress(tar.getvalue()))
    reject('size', verified, p, sha(p.read_bytes()), 1)
    reject('hash', verified, p, '0'*64)
    reject('uncompressed identity', inspect_layer, p, 'sha256:'+'0'*64, {}, {})
    files = {'top/old': [], 'gone/sub': [], 'keep': ['file']}
    inspect_layer(p, 'sha256:'+sha(tar.getvalue()), files, {})
    if (set(files) != {'top/new', 'link', 'hard', 'keep'} or files['hard'][1] != ['top/new', sha(b'')]
            or files['link'][1] != 'top/new' or delta({'a': 1}, {'b': 2}) != {'a': [1, None], 'b': [None, 2]}):
        raise RuntimeError('overlay or delta')
    print('verified opaque directory, whiteout, links and delta')
