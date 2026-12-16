from pathlib import Path
from collections import Counter
import hashlib,json,subprocess,sys
root=Path('/Users/chanwook.lee/PJ/sdb_trainer-issue-14')
here=Path(__file__).resolve().parent
label=sys.argv[1]
rev=sys.argv[2]
def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def git(*args): return subprocess.check_output(['git','-C',str(root),*args]).decode().strip()
def summary(f, expected):
    events=[json.loads(l) for l in f.read_text().splitlines() if l.startswith('{')]
    suites={e['suite']['id']:Path(e['suite']['path']).name for e in events if e['type']=='suite'}
    tests={e['test']['id']:e['test'] for e in events if e['type']=='testStart'}
    cases=[]
    for e in events:
        if e['type']=='testDone' and not e['hidden']:
            t=tests[e['testID']]
            cases.append((suites[t['suiteID']]+'::'+t['name'],e['result'],e['skipped']))
    assert sorted(c[0] for c in cases)==sorted(expected) and all(c[1:] == ('success',False) for c in cases)
    assert [e['success'] for e in events if e['type']=='done']==[True]
    return {'log_sha256':digest(f),'passed_ids':sorted(c[0] for c in cases),'failed':0,'skipped':0}
if __name__=='__main__':
    logs=here/'logs'
    analyzer=logs/(label+'-analyze')
    entries=[l.strip().split(' • ') for l in analyzer.read_text().splitlines() if any(l.lstrip().startswith(s+' • ') for s in ('info','warning','error'))]
    ref=json.loads((root/'docs/features/supero-stack-upgrade-u9/evidence/mobile-current/receipt-3bef523e.json').read_text())
    old=[t['id'] for t in ref['ordinary']['tests']]
    suites=summary(logs/(label+'-tests'),old)
    projected=here/'work'
    schema=json.loads((projected/'synthetic-inputs.json').read_text()); assert schema['revision']==rev
    srcs=json.loads((projected/'projection-hashes.json').read_text())
    drift=[p for p,h in srcs.items() if digest(projected/p)!=h]
    assert drift==['flutter/analysis_options.yaml'],drift
    report={'revision':rev,'flutter_lib_tree':git('rev-parse',rev+':flutter/lib'),'flutter_test_tree':git('rev-parse',rev+':flutter/test'),'sdk':{'flutter':'3.50.2','dart':'3.14.2','framework':'7ba05ddf9b7af365a5d690bd7c42718d74a17a75','binary_sha256':{p:digest(here/'sdk'/p) for p in ['bin/flutter','bin/dart','bin/cache/dart-sdk/bin/dart']}},'projection':{'command':'python3 docs/features/supero-stack-upgrade-u3/evidence/prepare_ios.py '+rev,'inputs_sha256':digest(projected/'projection-hashes.json'),'synthetic_manifest_sha256':digest(projected/'synthetic-inputs.json'),'offline_sandbox_sha256':digest(here/'offline.sb'),'pub_get':'flutter pub get --offline --enforce-lockfile','pub_get_exit':0,'lock_sha256':digest(projected/'flutter/pubspec.lock'),'analyzer_options_source':srcs[drift[0]],'analyzer_options_after_sdk_migration':digest(projected/drift[0])},'analyzer':{'command':'flutter analyze --no-pub','exit':int((logs/(label+'-analyze.exit')).read_text()),'raw_sha256':digest(analyzer),'severities':dict(sorted(Counter(x[0] for x in entries).items())),'rules':dict(sorted(Counter(x[-1] for x in entries).items()))},'ordinary':{'command':'flutter test --no-pub --machine','exit':int((logs/(label+'-tests.exit')).read_text()),**suites}}
    assert sum(report['analyzer']['rules'].values()) and report['ordinary']['exit']==0
    (here/(label+'.json')).write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n')
    print(report['analyzer']['severities'],len(suites['passed_ids']))
