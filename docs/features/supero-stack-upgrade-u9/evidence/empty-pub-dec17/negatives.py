"""Offline driver controls. No Flutter or application runs."""
from copy import deepcopy
from pathlib import Path
import json
import subprocess
import sys
import tempfile
from measure import BASE, ROOT, SCRATCH, STORAGE, fresh, permitted, pins, verify


def refused(case, call, *args):
    try:
        call(*args)
    except AssertionError:
        print(case, 'refused')
        return
    raise RuntimeError(case)


lock = json.loads(subprocess.check_output([
    '/usr/bin/ruby', '-ryaml', '-rjson', '-e', 'puts JSON.generate(YAML.safe_load(STDIN.read))'
], input=subprocess.check_output(['git', 'show', BASE+':flutter/pubspec.lock'])))['packages']
hosted = pins(lock)
graph = dict(roots=[ROOT], packages=[dict(name=ROOT, version='1.5.9+121')] + [
    dict(name=k, version=v['version']) for k, v in lock.items()])
verify(lock, graph, hosted)
assert permitted(b'CONNECT pub.dev:443 HTTP/1.1\r\n')
for target in ['pub.dev.invalid:443', 'pub.dev:80', '127.0.0.1:443', 'pub.dev@localhost:443']:
    assert not permitted(f'CONNECT {target} HTTP/1.1\r\n'.encode())
print('four other CONNECT destinations refused')
parent = Path(sys.argv[1])
assert parent.parent == SCRATCH and parent.resolve() == parent
with tempfile.TemporaryDirectory(dir=parent) as tmp:
    root = Path(tmp)
    assert fresh(root)['entries'] == []
    (root/'.hidden').touch()
    refused('hidden seed', fresh, root)
    (root/'alias').symlink_to(root)
    refused('aliased cache', fresh, root/'alias')
for key, field, value in [('_flutterfire_internals', 'url', 'https://example.invalid'),
                          (STORAGE, 'path', '../other')]:
    changed = deepcopy(lock)
    changed[key]['description'][field] = value
    refused(field, pins, changed)
changed = deepcopy(lock)
changed['flutter']['source'] = 'hosted'
refused('SDK substitution', pins, changed)
damaged = hosted.copy()
damaged[next(iter(damaged))] = '0'*64
refused('wrong hash', verify, lock, graph, damaged)
damaged.pop(next(iter(damaged)))
refused('missing hash', verify, lock, graph, damaged)
bad = deepcopy(graph)
bad['packages'][1]['version'] = '0.0.0'
refused('version drift', verify, lock, bad, hosted)
bad['packages'][1] = bad['packages'][2]
refused('duplicate replacing package', verify, lock, bad, hosted)
