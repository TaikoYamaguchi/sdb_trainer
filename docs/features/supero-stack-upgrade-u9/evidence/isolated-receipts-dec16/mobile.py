"""Child of observe.py. Run the exact fixture first, then add observations in scratch."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess

S = Path(__file__).resolve().parent
repo = Path.cwd()
lab = S/'mobile'
work = lab/'work'
app = work/'flutter'
cache = S.parent/'u9-cache-a2413d'
sdk = S.parent/'u9-registry-refresh-R0JmcqbI/new-sdk/flutter'
rev = 'e84c61d39f7e69b85f0c7b32e972fe80163bb952'
evidence = repo/'docs/features/supero-stack-upgrade-u9/evidence'
projector = repo/'docs/features/supero-stack-upgrade-u3/evidence/prepare_ios.py'
fixture = evidence/'mobile-append/append_lost_reply_test.dart'


def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


assert __debug__ and not work.exists()
prior = cache/'candidate/receipt.json'
assert digest(prior) == '8e13caa444e5a13e3c8fda7bbf9cc5c573a51d80fc7c2d9b1ed50dbfc13f8210'
control = json.loads(prior.read_bytes())
assert digest(projector) == control['projector']
assert digest(fixture) == 'd56ad9914dd1b4e52b7b31d1389ba3fef9e02c0d4460c3e7293b3ffadfa760d2'
assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=sdk).decode().strip() == control['framework']
assert all(digest(sdk/p) == h for p, h in control['sdk'].items())
for name, key in [('run', 'runner_sha256'), ('offline.sb', 'sandbox_sha256')]:
    shutil.copy2(cache/'candidate'/name, lab/name)
    assert digest(lab/name) == control[key]
for name in ('home', 'tmp', 'xdg'):
    (lab/name).mkdir()
(lab/'sdk').symlink_to(sdk)
subprocess.run(['cp', '-cR', cache/'preflight/pub-cache', lab/'pub-cache'], check=True)
subprocess.run(['git', 'clone', '--quiet', '--local', '--no-checkout', repo, work], check=True)
subprocess.run(['python3', '-B', projector, rev], cwd=work, check=True)
projected = work/'projection-hashes.json'
assert digest(projected) == control['projected_inputs']
inputs = json.loads(projected.read_bytes())
options = app/'analysis_options.yaml'
lint = options.read_bytes()
report = dict(revision=rev, projection=digest(projected), inputs=len(inputs), fixture=digest(fixture),
              framework=control['framework'], lock=digest(app/'pubspec.lock'))


def intact():
    assert all(digest(work/p) == h for p, h in inputs.items())
    assert digest(app/'pubspec.lock') == control['tracked']['lock']


def run(label, *args):
    p = subprocess.run([lab/'run', 'flutter', *args], capture_output=True)
    record = report[label] = dict(args=list(args), exit=p.returncode)
    for suffix, data in [('stdout', p.stdout), ('stderr', p.stderr)]:
        log = lab/(label+'.'+suffix)
        log.write_bytes(data)
        record[suffix] = digest(log)
    print(label, p.returncode, flush=True)
    p.check_returncode()
    return p.stdout


intact()
version = json.loads(run('sdk', '--version', '--machine'))
assert version['frameworkVersion'] == '3.50.3' and version['dartSdkVersion'].split()[0] == '3.14.3'
report['versions'] = [version['frameworkVersion'], version['dartSdkVersion']]
run('resolve', 'pub', 'get', '--offline', '--enforce-lockfile')
report['after_get_options'] = digest(options)
options.write_bytes(lint)
intact()
target = app/'test'/fixture.name
assert not target.exists()
target.write_bytes(fixture.read_bytes())
original = target.read_text()


def replay(label):
    intact()
    report[label+'_source'] = digest(target)
    stream = run(label, 'test', '--no-pub', '--machine', 'test/'+fixture.name)
    intact()
    events = [json.loads(line) for line in stream.splitlines() if line.startswith(b'{')]
    cases = [e['test'] for e in events if e['type'] == 'testStart' and not e['test']['name'].startswith('loading ')]
    case, = cases
    assert case['name'] == original.split("testWidgets(\n    '")[1].split("'")[0]
    assert not any(e['type'] == 'error' or e.get('skipped') for e in events)
    end, = [e for e in events if e['type'] == 'testDone' and e['testID'] == case['id']]
    assert end['result'] == 'success' and end['skipped'] is False and not end['hidden']
    assert [e['success'] for e in events if e['type'] == 'done'] == [True]
    report[label].update(case=fixture.name+'::'+case['name'], passed=1, skipped=0)
    return [json.loads(e['message'][len('OBS '):]) for e in events
            if e['type'] == 'print' and e['testID'] == case['id'] and e['message'].startswith('OBS ')]


assert replay('control') == []
observed = original
for anchor, addition in [
    ('final methods = <String>[];', '''
      var dropped = false;
      var byteMatch = false;
      var count = 0;'''),
    ('receipt.add(body);', '''
            byteMatch = latin1.decode(body).contains(latin1.decode(bytes));'''),
    ('socket.destroy();', '''
            dropped = true;'''),
    ('await server.close(force: true);', '''
          count = receipt.length;'''),
    ('expect(selection.images.single.path, image.path);', '''
      print('OBS ' + jsonEncode({
        'accepted_at_receiver': count,
        'ordered_observations': methods.map((m) => m.replaceAll(email, '<synthetic-account>')).toList(),
        'selected_file': selection.images.single.name,
        'multipart_bytes_checked': byteMatch,
        'response_dropped_before_headers': dropped,
        'pending_selection_after_refresh': selection.images.single.path == image.path,
      }));''')]:
    assert observed.count(anchor) == 1
    observed = observed.replace(anchor, anchor+addition)
try:
    target.write_text(observed)
    result, = replay('observer')
    report['supplemental'] = {'append-lost-reply': result}
finally:
    target.write_bytes(fixture.read_bytes())
assert digest(target) == report['fixture']
(S/'mobile.json').write_text(json.dumps(report, indent=2, sort_keys=True)+'\n')
