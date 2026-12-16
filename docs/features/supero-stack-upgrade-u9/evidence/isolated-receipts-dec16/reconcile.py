"""Read-only crosswalk for the 75 missing observations. No gate or review output."""
from collections import Counter
import hashlib
import json
from pathlib import Path
import sys
import tarfile

if not __debug__:
    sys.exit('Assertions required')
here = Path(__file__).resolve().parent
evidence = here.parent
matrix = evidence/'matrix-dec16'
uv = evidence/'uvicorn-dec16'
revision = 'e84c61d39f7e69b85f0c7b32e972fe80163bb952'
server = '54dc721fd911bc3b068bcbe5d5f832781fb34ba6'
hashes = {}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(path):
    data = path.read_bytes()
    hashes[str(path.relative_to(evidence.parent))] = sha(data)
    return json.loads(data)


def encoded(value):
    return json.dumps(value, sort_keys=True).encode()


def archived(name, expected):
    path = uv/(name+'.tar.gz')
    assert sha(path.read_bytes()) == expected
    hashes[str(path.relative_to(evidence.parent))] = expected
    index = read(uv/(name+'-members.json'))
    with tarfile.open(path) as archive:
        assert sorted(archive.getnames()) == sorted(index)
        for filename, digest in index.items():
            assert archive.getmember(filename).isfile()
            assert sha(archive.extractfile(filename).read()) == digest
        return {p: json.load(archive.extractfile(p)) for p in index
                if p.endswith('.json') and (name == 'joined' or p.startswith('exact-'))}


review = read(evidence.parent/'qualification-review.json')['member_oracles']
previous = read(matrix/'comparison.json')['groups']
joined = archived('joined', '970c2ffc0cd4ecc8efb55ec70583910257c9c573ab18abf4eb6a1bbcb541f8e3')
workers = archived('workers', '6aaedf7be2e40adce7fbb96b3478debe3344ffe9ba3ea293276ba8556f15dbee')
pinned = joined['joined-run-receipt.json']
rebuilt = joined['joined-exact-receipt.json']
image = joined['joined-image.json']
context = read(here/'context.json')
comments = read(here/'comments.json')
mobile = read(here/'mobile.json')
overlays = {mode: read(here/(mode+'.json')) for mode in ['dev', 'prod']}
for data in [comments, read(here/'mobile-preflight.json'), *overlays.values()]:
    assert data['revision'] == revision
    for n in ['u6', 'u8']:
        assert data['guards'][n] == sha((matrix/(n+'.txt')).read_bytes())
    assert data['engine'][:3] == ['colima', 'linux', 'aarch64']
for data in [comments, *overlays.values()]:
    assert data['context'] == sha(encoded(context)) == pinned['joined']['build_context_sha256']
    assert data['owned_cleanup'] is True and data['image'] == image['index']
assert comments['positive']['result']['counts'] == {'provider': 0, 'credential_read': 0}
assert comments['positive']['result']['all_ddl_targets_verified']
assert all(comments[k]['exit'] == 0 for k in ['positive', 'control', 'capture'])
assert ' PASSED' in comments['control']['case']
capture = comments['capture']['result']
assert capture['source'] == context['app/api/api_v1/routers/tests/test_comments.py']
assert all(r['errors'] == [] for r in capture['observations'].values())
assert len(capture['observations']) == 4
assert mobile['revision'] == revision and mobile['control_source'] == mobile['fixture']
assert mobile['lock'] == '44747b0db4a1a98459c0e122ffc9412d056b91902634ada8620e76a1ee206ae6'
assert mobile['versions'] == ['3.50.3', '3.14.3'] and mobile['resolve']['exit'] == 0
for name in ('control', 'observer'):
    path = here/(name+'.jsonl')
    hashes[str(path.relative_to(evidence.parent))] = sha(path.read_bytes())
    stream = [json.loads(line) for line in path.read_text().splitlines() if line.startswith('{')]
    assert not any(e.get('skipped') or e['type'] == 'error' for e in stream)
    case, = [e['test'] for e in stream if e['type'] == 'testStart' and not e['test']['name'].startswith('loading ')]
    assert mobile[name]['case'] == 'append_lost_reply_test.dart::'+case['name']
    assert mobile[name]['exit'] == mobile[name]['skipped'] == 0 and mobile[name]['passed'] == 1
    complete, = [e for e in stream if e['type'] == 'testDone' and not e['hidden']]
    assert complete['testID'] == case['id'] and complete['result'] == 'success'
    assert [e['success'] for e in stream if e['type'] == 'done'] == [True]
    observations = [json.loads(e['message'][4:]) for e in stream
                    if e.get('message', '').startswith('OBS ') and e['testID'] == case['id']]
    assert observations == ([] if name == 'control' else [mobile['supplemental']['append-lost-reply']])

for mode, data in overlays.items():
    prior = workers['exact-'+mode+'/result.json']
    assert prior['image'] == data['image'] and prior['project'] != data['project']
    assert sorted(data['services']) == data['runtime_services']
    assert data['members'] == sorted(item['id'] for item in data['services'].values())
    assert len(data['members']) == len(set(data['members'])) == 6
    assert len({encoded(item['networks']) for item in data['services'].values()}) == 1
    for item in data['services'].values():
        assert list(item['networks']) == [data['project']+'_net']
        assert item['health'] == 'healthy' and item['ports'] == {} and item['privileged'] is False
    assert data['services']['backend']['image'] == data['services']['worker']['image'] == image['index']

timings = {}
for name, data in [('pinned', pinned), ('rebuilt', rebuilt)]:
    j = data['joined']
    assert data['source'] == server and j['build_context_sha256'] == sha(encoded(context))
    assert j['comment_query_sha256'] == context['app/db/crud_comment.py']
    assert j['server_cleanup'] == 'removed and ownership checked'
    for stage, budget in [('postgres', 120), ('full', 240)]:
        assert j[stage]['exit'] == 0 and j[stage]['within_budget'] is True
        assert j[stage]['wait_budget_seconds'] == budget and 0 < j[stage]['elapsed_seconds'] <= budget
    timings[name] = {k: j[k] for k in ['project', 'postgres', 'full']}
assert timings['pinned']['project'] != timings['rebuilt']['project']
assert pinned['payload_sha256'] == rebuilt['payload_sha256']
j = pinned['joined']
obs = j['observed']
services = obs['services']
assert sorted(services) == sorted(j['health']) and len(services) == 9
assert obs['members'] == sorted(item['id'] for item in services.values()) and len(set(obs['members'])) == 9
assert obs['network'] == j['project']+'_net' and obs['internal'] is True
for name, item in services.items():
    assert item['networks'] == [obs['network']] and item['ports'] == {} and item['privileged'] is False
    assert item['health'] == j['health'][name] == 'healthy'
assert services['worker']['image'] == services['backend']['image'] == image['loaded']
assert joined['before.json'] == joined['after.json'] == dict(containers=[], networks=['bridge', 'host', 'none'], volumes=[])
journal = j['journal']
assert journal['worker'] == services['worker']['id']
intents = j['journey']['notifications']['intents']
assert [i['kind'] for i in intents] == ['history', 'comment', 'mention']
assert len(journal['rows']) == j['journey']['receiver_accepts'] == 3
assert encoded(journal['rows']) == encoded([dict(token=i['destination'], accepted=True) for i in intents])


def lookup(group, member, key):
    if group.startswith('G2/'):
        return 'comments.json / capture.result', capture['observations'][key[1]][key[2]]
    if group.startswith('G4/'):
        assert member == mobile['observer']['case']
        return 'mobile.json / supplemental.append-lost-reply', mobile['supplemental']['append-lost-reply'][key[-1]]
    if member in overlays:
        return member+'.json', overlays[member][key[-1]]
    if member == 'owned-teardown':
        return 'after.json', joined['after.json'].get(key[0])
    if member == 'candidate-inputs':
        if key == ['revision']:
            return 'joined-run-receipt.json / source', pinned['source']
        return 'context.json', context[key[0]]
    if member == 'receiver-posts':
        return 'joined-run-receipt.json / joined.journal', journal.get({'worker_id': 'worker'}.get(key[0], key[0]))
    prefix = 'joined-run-receipt.json / joined.observed'
    if key[0] == 'networks':
        return prefix, obs['internal' if key[-1] == 'internal' else 'members']
    item = services[key[1]]
    if key[2] == 'networks':
        return prefix+' / network name joined to ID', {item['networks'][0]: obs['network_id']}
    if key[2] == 'mounts':
        mount, = [m for m in item['mounts'] if m[1] == '/var/log/nginx']
        assert mount == [j['project']+'_logs', '/var/log/nginx', key[1] == 'nginx']
        return prefix+' / volume by destination', dict(type='volume', source=mount[0], destination=mount[1], read_write=mount[2])
    return prefix, item[key[2]]


rows = []
for group, details in previous.items():
    if not group.startswith(('G2/', 'G4/', 'G6/')):
        continue
    for member, marks in details['predicates'].items():
        for index, mark in enumerate(marks):
            if mark != '?':
                continue
            oracle = review[group][member][index]
            source, value = lookup(group, member, oracle['keys'])
            status = 'missing' if value is None else 'equal' if encoded(value) == encoded(oracle['equals']) else 'different'
            if group.startswith(('G2/', 'G4/')) or member in overlays:
                assert status == 'equal'
            rows.append(dict(group=group, member=member, index=index, historical_keys=oracle['keys'],
                             source=source, value=value, comparison=status))
assert Counter(r['group'][:2] for r in rows) == {'G2': 12, 'G4': 6, 'G6': 57}
assert sorted(r['historical_keys'][0] for r in rows if r['comparison'] == 'missing') == [
    'exit', 'private_profile_list_after_deletion', 'vm_socket_exists_after_deletion']
print(json.dumps(dict(revision=revision, source_hashes=hashes, timings=timings, observations=rows,
                      counts=Counter(r['comparison'] for r in rows)), indent=2, sort_keys=True))
