"""Offline comparison of the two preserved captures. Never invokes Flutter."""
import gzip
import hashlib
import json
from pathlib import Path
import subprocess
from measure import BASE, read, sha, verify

here = Path(__file__).resolve().parent


def digest(data):
    return hashlib.sha256(data).hexdigest()


def pub_bytes(graph):
    """Recover Dart's key order without changing any list or dropping fields."""
    packages = []
    for row in graph['packages']:
        keys = ['name', 'version', 'dependencies', 'devDependencies']
        packages.append({k: row[k] for k in keys if k in row})
    doc = dict(roots=graph['roots'], packages=packages, configVersion=graph['configVersion'])
    assert doc == graph
    return json.dumps(doc, indent=2).encode()


def by_name(capture):
    graph = capture['graph']
    index = {row['name']: row for row in graph['packages']}
    assert len(index) == len(graph['packages']) == 240
    return {**capture, 'graph': {**graph, 'packages': index}}


def compare():
    path = here/'measurement.json'
    assert sha(path) == '52e70b69cdfac4aa269ed4c49bd8be1196c49a192d2567c25626b8f52be0d5ac'
    run = read(path)
    assert run['driver'] == sha(here/'measure.py') and run['base'] == BASE
    assert run['online']['initial_cache']['entries'] == []
    assert run['tunnels']['pub_dev'] > 0 and run['tunnels']['denied'] == 0
    for name, expected in run['g0'].items():
        assert sha(here.parent/'matrix-dec16'/name) == expected
    lockfile = subprocess.check_output(['git', 'show', BASE+':flutter/pubspec.lock'])
    lock = json.loads(subprocess.check_output([
        '/usr/bin/ruby', '-ryaml', '-rjson', '-e', 'puts JSON.generate(YAML.safe_load(STDIN.read))'
    ], input=lockfile))['packages']
    reference = read(here.parent/'native-resolution-dec16/plugins.json')
    observed = []
    for label in ['online', 'offline']:
        receipt = run[label]
        assert type(receipt['exit']) is int and receipt['exit'] == 0
        assert receipt['before']['lock'] == digest(lockfile) == receipt['after']['lock']
        assert sha(here/(label+'.stdout')) == receipt['stdout'] and receipt['stderr'] == digest(b'')
        raw = gzip.decompress((here/(label+'.json.gz')).read_bytes())
        assert digest(raw) == receipt['capture']
        capture = json.loads(raw)
        verify(lock, capture['graph'], capture['hashes'])
        assert digest(pub_bytes(capture['graph'])) == receipt['verified']['graph']
        assert digest(json.dumps(capture['hashes'], sort_keys=True).encode()) == reference['checksums_sha256']
        observed.append(capture)
    assert run['offline']['verified']['graph'] == reference['package_graph_sha256']
    online, offline = observed
    assert online != offline and by_name(online) == by_name(offline)
    rows = online['graph']['packages']
    other = offline['graph']['packages']
    moved = [x['name'] for x, y in zip(rows, other, strict=True) if x != y]
    assert len(moved) == 84
    print('Two captures reproduced. Ordered comparison failed. Package positions changed:', len(moved))
    print('Identical by name including all fields, roots, dependency lists and checksums:', len(rows))
    print('G1/resolution locked-dart-graph [0] resolution.exit =', run['online']['exit'])
    # Same-size edge change and duplicate must not survive the keyed comparison.
    rows[0]['dependencies'][0] = 'x' * len(rows[0]['dependencies'][0])
    assert by_name(online) != by_name(offline)
    rows[0] = rows[1]
    try:
        by_name(online)
    except AssertionError:
        print('Changed edge and duplicate refused')
    else:
        raise AssertionError('duplicate accepted')


if __name__ == '__main__':
    compare()
