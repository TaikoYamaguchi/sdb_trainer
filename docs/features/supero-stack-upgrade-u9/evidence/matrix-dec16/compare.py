"""Reproduce the frozen comparison on stdout. No qualification decisions or writes."""
import hashlib
import json
import math
from pathlib import Path
import re
import runpy
import subprocess
import sys
import tarfile

if not __debug__:
    sys.exit('Assertions required')

HERE = Path(__file__).parent
DOC = Path('docs/features/supero-stack-upgrade-u9')
E = DOC / 'evidence'
BASE = '941d3258d77cf9af2ddd186b59a708f33926c7d4'
REVIEW = 'db32ba0ec848743e82e9f6db6f63e92edfc235b1'
SERVER = '54dc721fd911bc3b068bcbe5d5f832781fb34ba6'
MOBILE = 'a78c1a74b66a3e16505d28cef55a31cd6e59bac0'
ANDROID = 'a00c3acde03c1aa627a1a7646ed70d7cf2fe7533'
report = {'comparison': BASE, 'review_publication': REVIEW, 'qualification': 'BLOCKED'}
sources = report['sha256'] = {}


def git(*args):
    return subprocess.check_output(['git', *args])


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def canonical(value):
    return json.dumps(value, sort_keys=True, separators=(',', ':')).encode()


def read(path, revision=BASE):
    raw = path.read_bytes()
    assert git('show', f'{revision}:{path}') == raw, path
    sources[str(path)] = sha(raw)
    return raw


def tree(rev):
    entries = git('ls-tree', '-rz', '--full-tree', rev).split(b'\0')
    return {e.split(b'\t', 1)[1].decode(): e for e in entries
            if e and not e.split(b'\t', 1)[1].startswith(f'{DOC}/'.encode())}


def fingerprint(entries):
    return sha(b''.join(e + b'\0' for e in entries.values()))


def changes(left, right):
    return {p: [t[p].split(b'\t')[0].decode() if p in t else None for t in (left, right)]
            for p in sorted(left.keys() | right.keys()) if left.get(p) != right.get(p)}


matrix = json.loads(read(DOC / 'qualification.json'))
review = json.loads(read(DOC / 'qualification-review.json'))
old = review['reviewed_revision']
assert git('show', f'{REVIEW}:{DOC}/qualification-review.json') == (DOC / 'qualification-review.json').read_bytes()
assert sha(git('show', f'{old}:{DOC}/qualification.json')) == review['matrix_raw_sha256'] == sources[str(DOC / 'qualification.json')]
assert sha(canonical(matrix)) == review['matrix_sha256']
past, now = tree(old), tree(BASE)
assert fingerprint(past) == review['candidate'] == matrix['candidate']
assert fingerprint(now) == 'd2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f'
report.update(historical=old, canonical_matrix=review['matrix_sha256'],
              fingerprints={old: fingerprint(past), BASE: fingerprint(now)}, delta=changes(past, now))
report['reviewed_documents'] = {}
for path, digest in review['reviewed_artifacts_sha256'].items():
    assert sha(git('show', f'{old}:{DOC}/{path}')) == digest
    report['reviewed_documents'][path] = [digest, sha(git('show', f'{BASE}:{DOC}/{path}'))]
report['projection_deltas'] = {rev: changes(tree(rev), now) for rev in (SERVER, MOBILE, ANDROID)}
for path in sorted(now):
    if path.startswith('.github/workflows/') or path in (
        'scripts/u9_gate.py', 'scripts/tests/test_u9_gate.py', 'scripts/tests/test_u9_freeze.py',
        'scripts/u9_freeze.py', 'scripts/u0_negative.py', 'scripts/u6_rehearsal.py', 'scripts/u8_fixture.py',
        'scripts/u8_rehearsal.py', 'backend/requirements.txt', 'backend/runtime.lock', 'backend/Dockerfile',
        'backend/app/api/api_v1/routers/tests/test_comments.py', 'docker-compose.yml',
        'flutter/pubspec.lock', 'flutter/pubspec.yaml', 'flutter/ios/Podfile.lock'):
        read(Path(path))
# Workflow inputs within the excluded documentation directory need independent bindings.
for folder in ('maven-dec16/fixture', 'android-guava', 'forward-fix', 'clear-dec16', 'isolated-dec16/fixture', 'transitives', 'analyzer'):
    for name in git('ls-tree', '-r', '--name-only', BASE, str(E / folder)).decode().splitlines():
        if Path(name).parent == E / folder and (name.endswith(('.py', '.dart', '.sh', '.gradle', '.kt', '.swift')) or '/fixture/' in name):
            read(Path(name))

archives = {}
for label in ('local', 'expanded', 'native', 'graph', 'regression', 'workers', 'joined', 'load'):
    folder = E / ('image-cache-dec16' if label in ('local', 'expanded', 'native') else 'uvicorn-dec16')
    hashes = json.loads(read(folder / f'{label}-members.json'))
    archive = folder / f'{label}.tar.gz'
    read(archive)
    with tarfile.open(archive) as stream:
        assert sorted(stream.getnames()) == sorted(hashes)
        archives[label] = {}
        for item in stream:
            assert item.isfile()
            data = stream.extractfile(item).read()
            assert sha(data) == hashes[item.name], item.name
            archives[label][item.name] = data
report['archive_members'] = {k: len(v) for k, v in archives.items()}


def obj(label, path):
    return json.loads(archives[label][path])


def candidate_file(suffix):
    path, = [k for k in archives['regression'] if k.startswith('candidate/') and k.endswith('/' + suffix)]
    return archives['regression'][path]


def local(name):
    data = (HERE / name).read_bytes()
    sources['matrix-dec16/' + name] = sha(data)
    return data


for name in ('u6.txt', 'u8.txt', 'gate.txt', 'checker.txt', 'freeze.txt', 'refusals.py'):
    local(name)
audit = json.loads(local('refusals.json'))
refs = audit['members']
u0 = json.loads(local('u0.json'))
assert u0['passed'] and len(u0['results']) == 58
for index, event in enumerate(u0['results'], 1):
    entry = event.pop('entry')
    assert event['passed'] and not any(event['counters'].values())
    refs[f'u0:{index:02}-{entry}'] = dict(event, observation='guard result and sentinel counters')
ids = review['required_ids']
assert sorted(refs) == sorted(ids['G0/preconnection'])

suite = obj('regression', 'after/result.json')
assert suite['revision'] == SERVER
api = json.loads(read(E / 'server-current/api-comparison.json'))
for pg, side in suite['checks'].items():
    assert side['cleanup_verified'] and side['g0']['passed']
    for action in ('collect', 'run'):
        raw = archives['regression'][f'after/{pg}-{action}.log']
        assert sha(raw) == side[action]['stdout_sha256'] and side[action]['exit'] == 0
        names = [line.split(' PASSED')[0] for line in raw.decode().splitlines()
                 if line.startswith('app/') and '::' in line and (action == 'collect' or ' PASSED' in line)]
        assert sorted(names) == sorted(side[action]['members']) == sorted(ids['G2/backend-suite'])
        if action == 'run':
            assert b'52 passed, 20 warnings' in raw
    for path, digest in api['targets'][pg]['observed_capture_sha256'].items():
        assert sha(candidate_file(path)) == digest
assert set(suite['checks']) == {'pg12', 'pg19'}
assert set(ids['G0/positive-binds']) <= set(ids['G2/backend-suite'])
assert suite['checks']['pg12']['g0'] == suite['checks']['pg19']['g0']
restore = json.loads(candidate_file('data-result.json'))
restore['manifest_sha256'] = {name: sha(candidate_file(name)) for name in ('source.json', 'forward.json')}
assert len(set(restore['manifest_sha256'].values())) == 1
report['restore'] = restore['manifest_sha256']
worker = obj('workers', 'g6-observations.json')
assert worker['product'] == SERVER
assert sorted(worker['audit']['expanded']['members']) == sorted(ids['G6/worker-acceptances'])
rows = worker['receiver']['rows']
assert len(rows) == 33
for member, key in worker['audit']['expanded']['members'].items():
    row = rows[key]
    assert member == f"{row['producer']}/" + ','.join(r['action'] for r in row['receiver']) + f'/intent-{key}'
    counts = dict(slots=len(row['slots']), posts=len(row['receiver']),
                  accepts=sum(r['accepted'] for r in row['receiver']))
    assert counts == row['before_terminal_duplicate'] == row['after_terminal_duplicate']
    assert counts['slots'] <= 3 and row['terminal_redelivery_ack']
delays = report['minimum_retry_seconds'] = []
for index, limit in enumerate((60, 300), 1):
    gaps = [r['receiver'][index]['seconds_after_first'] - r['receiver'][index-1]['seconds_after_first']
            for r in rows.values() if len(r['receiver']) > index]
    assert min(gaps) >= limit
    delays.append(dict(interval=index, observations=len(gaps), minimum=round(min(gaps), 6)))
assert len({r['terminal_redelivery_ack'] for r in rows.values()}) == 33
report['receiver'] = {k: sum(r['after_terminal_duplicate'][k] for r in rows.values()) for k in counts}
joined = obj('joined', 'joined-exact-receipt.json')
assert joined['source'] == SERVER
image = obj('joined', 'joined-image.json')
scan = obj('graph', 'scan-bindings.json')['after']
assert image['index'] == suite['image']
assert image['config'] == scan['config'] and image['layers'] == scan['matched_layers']
for file, digest in joined['payload_sha256'].items():
    assert sha(read(Path('scripts') / file)) == digest
assert obj('graph', 'strict-result.json')['exit'] == 1
assert b'ResolutionImpossible' in archives['graph']['strict-pip.log']
python = json.loads(read(E / 'uvicorn-dec16/python-freeze.json'))
assert image['loaded'] == python['arm64_manifest']
assert len(python['packages']) == 104 and python['image_id'] == suite['image']

# Read actual Flutter machine events. Ignore only successful hidden infrastructure events.
streams = report['mobile_streams'] = {}


def parse(name, raw, receipt):
    assert sha(raw) == receipt['log_sha256'] and receipt['exit'] == receipt['failed'] == receipt['skipped'] == 0
    suites, starts, ends, tests, done = {}, {}, set(), {}, []
    for line in raw.splitlines():
        if not line or line == b'[{"event":"test.startedProcess","params":{"vmServiceUri":null}}]':
            continue
        event = json.loads(line)
        kind = event['type']
        assert kind != 'error'
        if kind == 'suite':
            suite_info = event['suite']
            assert suite_info['id'] not in suites
            suites[suite_info['id']] = Path(suite_info['path']).name
        elif kind == 'testStart':
            test = event['test']
            assert test['id'] not in starts
            starts[test['id']] = test
        elif kind == 'testDone':
            index = event['testID']
            assert index in starts and index not in ends
            ends.add(index)
            assert event['result'] == 'success' and event['skipped'] is False
            if event['hidden'] is False:
                test = starts[index]
                file = suites[test['suiteID']]
                key = file + '::' + test['name']
                assert key not in tests
                tests[key] = dict(suite=file, name=test['name'], id=key, result=event['result'], skipped=event['skipped'])
        elif kind == 'done':
            done.append(event['success'])
    assert ends == set(starts) and done == [True] and tests and sorted(tests) == sorted(receipt['passed_ids'])
    streams[name] = dict(raw_sha256=sha(raw), ids=sorted(tests), executed=len(tests), passed=len(tests),
                         skipped=0, failed=0, hidden=len(ends)-len(tests))
    return dict(tests=[tests[k] for k in sorted(tests)], discovered_count=len(tests), executed_count=len(tests),
                passed_count=len(tests), failed_count=0, skipped_count=0, done=done, exit=receipt['exit'])


mobile = obj('local', 'candidate/receipt.json')
supp = obj('expanded', 'regression/supplements.json')
assert mobile['revision'] == supp['revision'] == MOBILE
assert mobile['get']['exit'] == 0 and mobile['analyze']['exit'] == 1 and mobile['severities'] == {'info': 194}
assert sha(archives['local']['candidate/logs/analyze']) == mobile['analyze']['stdout_sha256']
assert mobile['tracked'] == mobile['before_analyze'] == mobile['after_analyze'] == mobile['after_tests']
assert mobile['tracked']['lock'] == sources['flutter/pubspec.lock']
projection = obj('local', 'candidate/work/projection-hashes.json')
assert projection == obj('expanded', 'regression/work/projection-hashes.json')
synthetic = obj('local', 'candidate/work/synthetic-inputs.json')['fixture_sha256']
assert synthetic == obj('expanded', 'regression/work/synthetic-inputs.json')['fixture_sha256']
assert len(projection) == 628 and len(synthetic) == 8 and synthetic.items() <= projection.items()
for name in projection.keys() - synthetic.keys():
    assert name.startswith(('flutter/', 'third_party/flutter_secure_storage/')) and '..' not in Path(name).parts
    assert sha(Path(name).read_bytes()) == projection[name], name
app = dict(ordinary=parse('ordinary', archives['local']['candidate/logs/tests'], mobile['ordinary']),
           supplemental={k: parse(k, archives['expanded']['regression/logs/supplement-' + k], v)
                         for k, v in supp['suites'].items()})
original = set(ids['G3/flutter-suite'])
regular = set(streams['ordinary']['ids'])
assert original - regular == set(streams['u4']['ids']) and len(original & regular) == 61
assert len(regular - original) == 13 and all(k.startswith('ios_revocation') for k in regular - original)
report['additional_clear'] = sorted(regular - original)
graph = obj('local', 'graph.json')['candidate']
assert graph['revision'] == MOBILE and graph['pod_lock'] == sources['flutter/ios/Podfile.lock']
locked = set(re.findall(r'^  ([a-zA-Z0-9_]+):$', Path('flutter/pubspec.lock').read_text(), re.M))
assert len(locked) == 239 and set(graph['dependencies']) == locked | {Path('flutter/pubspec.yaml').read_text().splitlines()[0].split()[1]}
assert graph['pub'] == sources['flutter/pubspec.lock']

logs = json.loads(local('log-digests.json'))
jobs = report['jobs'] = {}
for batch, rev in [('image-cache-dec16', MOBILE), ('maven-dec16', ANDROID)]:
    for workflow, run in json.loads(read(E / batch / 'hosted.json')).items():
        assert run['head_sha'] == rev and run['run_attempt'] == len(run['attempts']) == 1
        for job in run['attempts'][0]['jobs']:
            key = str(job['id'])
            assert key not in jobs and logs[key] == job['log']['sha256']
            jobs[key] = dict(source=batch, workflow=workflow, run=run['id'], result=job['conclusion'],
                             unsuccessful=[step[0] for step in job['steps'] if step[2] != 'success'])
            if rev == ANDROID and workflow in ('updates', 'forward'):
                assert job['conclusion'] == 'success'
                checks = job['checks']
                jobs[key]['cohort'] = checks['cohort']
                if workflow == 'updates':
                    assert len(checks['process_boundaries']) == 10 and checks['same_signer_sha256']
                else:
                    installs = checks['installed_version_uid_hash_certificate']
                    assert [r[0] for r in installs] == ['121', '122', '123', '123']
                    assert len({(r[1], r[3]) for r in installs}) == 1 and len({r[2] for r in installs}) == 3
                    assert checks['downgrade_refused'] and checks['creates'] == checks['edits'] == 1
            if workflow == 'android':
                android = job['checks']
                assert android['apk_sha256'] != android['aab_sha256'] and android['candidate_maven_modules'] == 177
            if workflow == 'ios':
                assert job['conclusion'] == 'failure'
                for product in job['checks']['products'].values():
                    assert product['pub_lock_sha256'] == sources['flutter/pubspec.lock']
                    assert product['pods_lock_sha256'] == graph['pod_lock']
assert set(logs) - set(jobs) == {'153490144824'}
assert sorted((j['workflow'], j['cohort']) for j in jobs.values() if 'cohort' in j) == [
    (w, c) for w in ('forward', 'updates') for c in ('CBC', 'GCM')]

load = report['synthetic_load'] = {}
for arm in ('baseline', 'candidate'):
    samples = []
    for name, raw in archives['load'].items():
        if name.endswith('-' + arm + '.json'):
            leg = json.loads(raw)
            assert len(leg['rows']) == 400 and all(r[5] is True for r in leg['rows'])
            measured = [r[-1] for r in leg['rows'] if r[1] >= 50]
            assert len(measured) == 300 and sorted(measured)[284] == leg['p95_ms']
            samples.extend(measured)
    assert len(samples) == 600
    load[arm] = dict(measured=len(samples), errors=0, p95_ms=sorted(samples)[math.ceil(.95*len(samples))-1])

# Recompute all capture differences. Preserve the two actual workout dates.
u1 = Path(api['comparison_tool']).parent
assert sha(read(u1 / 'compare.py')) == api['comparator_sha256']
diff = runpy.run_path(str(u1 / 'compare.py'))['changes']
targets = {}
for pg, prior in api['targets'].items():
    response = json.loads(candidate_file(pg + '-capture.py.json'))
    assert response['openapi']['status'] == 200
    values = dict(openapi=response.pop('openapi')['body'], responses=response,
                  wire=json.loads(candidate_file(pg + '-capture_wire.py.json')))
    targets[pg] = {}
    for section, current in values.items():
        before, approved = [read(u1 / f'{arm}-{section}.json') for arm in ('baseline', 'candidate')]
        assert sha(before) == prior[section]['baseline_sha256']
        assert sha(approved) == prior[section]['approved_u1_sha256']
        baseline, reference = json.loads(before), json.loads(approved)
        delta = list(diff(reference, current))
        for change in delta:
            if change['path'] == '/read_workout/body/date' and change['op'] == 'replace':
                change['date_observation'] = [change.pop('old'), change.pop('value')]
        targets[pg][section] = dict(current_delta_from_approved=delta,
                                    documented_delta_count=len(list(diff(baseline, reference))),
                                    current_baseline_delta_count=len(list(diff(baseline, current))))
report['api'] = targets
append_hash = supp['suites']['append-lost-reply']['fixtures']['test/append_lost_reply_test.dart']
assert append_hash == sha(read(E / 'mobile-append/append_lost_reply_test.dart'))
app['supplemental']['append-lost-reply']['fixture_sha256'] = append_hash
app['resolution'] = dict(offline_exit=mobile['get']['exit'], sha256_before=mobile['tracked']['lock'],
                         sha256_after=mobile['after_get']['lock'])
overlays = {}
for name in ('dev', 'prod'):
    raw = obj('workers', f'exact-{name}/result.json')
    overlays[name] = dict(raw, http_status=raw['root']['http'], tls_status=raw['root']['tls'],
                          proxy_timeout_status=raw['proxy']['timeout'])
envelopes = report['envelope_order'] = {}
for label, recovery in [('historical', json.loads(read(E / 'worker/recovery.json'))),
                        ('current', worker['recovery'])]:
    env = recovery['envelope']
    envelopes[label] = [[key, event['event']] for event in env['events']
                        for key in ('legacy', 'expired', 'invalid') if event['id'] == env[key]]
    assert len(envelopes[label]) == len(env['events'])
for key in ('legacy', 'expired', 'invalid'):
    assert [event for k, event in envelopes['historical'] if k == key] == [
        event for k, event in envelopes['current'] if k == key]
native = json.loads(local('native.json'))
local('native.py')
freeze = native['G1/native-freeze']
freeze['flutter-enforced-plugin-graph'] = dict(platform_android=len(graph['plugins']['android']),
    platform_ios=len(graph['plugins']['ios']), lock_sha256=graph['pub'])
freeze['ios-pods-resolution'].update(pod_root_count=len(graph['pods']), swiftpm_enabled=graph['spm']['ios'])
assert freeze['ios-pods-resolution']['pods_lock_sha256'] == graph['pod_lock']
# These are adapters for comparing values only. No historical approval is copied.
adapters = {
    'native-members-3bef523e.json': {'members': native},
    'preconnection-members.json': audit,
    'pytest-members.json': {'members': dict.fromkeys(suite['checks']['pg19']['run']['members'], 'PASS')},
    'suite.json': {'suite': {'probe': suite['checks']['pg19']['g0'],
                            'pip_check': suite['checks']['pg19']['pip_check']}},
    'python-freeze.json': python,
    'receipt-3bef523e.json': app,
    'restore.json': restore,
    'receiver-expanded.json': worker['receiver'],
    'recovery.json': worker['recovery'],
    'overlays.json': {'overlays': overlays},
    'api-comparison.json': {'targets': targets},
    'runtime.json': joined,
}


def lookup(data, path):
    for key in path:
        data = data[key]
    return data


def compare(check, case, member):
    path = check['keys'].copy()
    file = Path(check['file']).name
    if file not in adapters:
        return '?'
    current = adapters[file]
    if file == 'receipt-3bef523e.json' and 'tests' in path:
        pos = path.index('tests') + 1
        if len(path) > pos:
            # The additional 13 cases changed indexes. Require the same stream and identity.
            key = member.split('/', 1)[1] if case == 'G4/timer-retry' else member
            entries = lookup(current, path[:pos])
            path[pos], = [i for i, test in enumerate(entries) if test['id'] == key]
    if file == 'runtime.json' and path[:2] == ['elk', 'snapshots']:
        del path[1]
    try:
        observed = lookup(current, path)
    except (KeyError, TypeError, IndexError):
        return '?'
    return '=' if canonical(observed) == canonical(check['equals']) else '!'


groups = report['groups'] = {}
historical_receipts = {}
for case, row in matrix['cases'].items():
    for file, digest in row.get('evidence', {}).items():
        assert sha(read(DOC / file)) == sha(git('show', f'{old}:{DOC}/{file}')) == digest
        if file.endswith('.json'):
            historical_receipts[file] = json.loads((DOC / file).read_bytes())
    members = {}
    groups[case] = dict(historical=row['status'], current='WITHHELD' if row['status'] == 'PASS' else row['status'],
                        predicates=members)
    if row['status'] != 'PASS':
        assert review['withheld_cases'][case] == row['status']
        continue
    required = ids[case]
    assert sorted(set(required)) == sorted(row['executed_ids']) == sorted(review['member_oracles'][case])
    assert row['counts'] == dict(expected=len(required), executed=len(required), passed=len(required), failed=0, skipped=0)
    for member in required:
        comparisons = []
        for check in review['member_oracles'][case][member]:
            assert check['file'] in row['evidence']
            assert canonical(lookup(historical_receipts[check['file']], check['keys'])) == canonical(check['equals'])
            comparisons.append(compare(check, case, member))
        members[member] = ''.join(comparisons)
assert len(groups) == 34 and sum(len(g['predicates']) for g in groups.values()) == 313
assert sum(len(s) for g in groups.values() for s in g['predicates'].values()) == 1904
print(json.dumps(report, indent=2, ensure_ascii=False, sort_keys=True))
