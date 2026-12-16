"""Read two retained synthetic projections. Emit no cache paths or timestamps."""
import hashlib
import json
from pathlib import Path
import sys
import subprocess

if not __debug__:
    sys.exit("Assertions required")

root = Path(sys.argv[1])
lock = json.loads(subprocess.check_output([
    '/usr/bin/ruby', '-ryaml', '-rjson', '-e', 'puts JSON.generate(YAML.safe_load(STDIN.read))'
], input=Path('flutter/pubspec.lock').read_bytes()))['packages']
graphs = []
raw = {}
for label, expected in [
    ('candidate', '836b7906391cc2ff31f62c8f99d02a64b82863587d55aea7406893f1e0d44db3'),
    ('confirmed', '06bbdc5fbb9a7f2d1748eb61fd2e4ad1d4bb9e8c1934d4f4a2c4597f6e3db662'),
]:
    app = root / label / 'work/flutter'
    data = (app / '.flutter-plugins-dependencies').read_bytes()
    raw[label] = hashlib.sha256(data).hexdigest()
    assert raw[label] == expected
    assert (app / 'pubspec.lock').read_bytes() == Path('flutter/pubspec.lock').read_bytes()
    doc = json.loads(data)
    assert doc['version'] == '3.50.3'
    for entries in doc['plugins'].values():
        for item in entries:
            del item['path']
    graph = (app / '.dart_tool/package_graph.json').read_bytes()
    packages = json.loads(graph)['packages']
    versions = {p['name']: p['version'] for p in packages if p['name'] != 'sdb_trainer'}
    assert versions == {k: v['version'] for k, v in lock.items()}
    hosted = {}
    for name, pin in lock.items():
        if pin['source'] != 'hosted':
            continue
        archive = name + '-' + pin['version']
        assert pin['description']['url'] == 'https://pub.dev'
        cached = root / label / 'pub-cache/hosted-hashes/pub.dev' / (archive+'.sha256')
        hosted[archive] = cached.read_text().strip()
        assert hosted[archive] == pin['description']['sha256']
    assert len(hosted) == 233
    graphs.append(dict(platforms=doc['plugins'], dependencies=doc['dependencyGraph'],
                       hosted_receipts=len(hosted), package_graph_sha256=hashlib.sha256(graph).hexdigest(),
                       checksums_sha256=hashlib.sha256(json.dumps(hosted, sort_keys=True).encode()).hexdigest()))
assert graphs[0] == graphs[1]
print(json.dumps(dict(raw=raw, **graphs[0]), sort_keys=True, indent=2))
