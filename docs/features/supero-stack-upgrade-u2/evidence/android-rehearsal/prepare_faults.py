"""Create a separate instrumented package for deterministic lab-only process interruptions."""
import hashlib
import json
from pathlib import Path
import shutil
import sys

candidate = Path(sys.argv[1]).resolve()
reviewed = candidate.parent/'reviewed'
source = reviewed/'third_party/flutter_secure_storage'
fixture = Path(__file__).resolve().parent
target = candidate.parent/'fault-package'
if candidate.name != 'candidate' or target.exists() or not (candidate/'pubspec.lock').is_file():
    raise SystemExit('Expected a built candidate and a new isolated instrumentation directory')
manifest = json.loads((reviewed/'flutter/tool/storage-sources.json').read_text())
for name, expected in manifest['files'].items():
    raw = (source/name).read_bytes()
    if hashlib.sha256(raw).hexdigest() != expected:
        raise SystemExit('Original source changed: '+name)
    dest = target/name
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_bytes(raw)
native = target/'android/src/main/java/com/it_nomads/fluttersecurestorage'
def edit(p, old, new):
    s=p.read_text()
    if s.count(old)!=1: raise SystemExit('Unexpected injection site '+str(p.name))
    p.write_text(s.replace(old,new))
edit(target/'pubspec.yaml','version: 11.2.0+supero.1','version: 11.2.0+supero.1.lab')
edit(candidate/'pubspec.yaml','../reviewed/third_party/flutter_secure_storage','../fault-package')
edit(candidate/'pubspec.lock','../reviewed/third_party/flutter_secure_storage','../fault-package')
edit(candidate/'pubspec.lock','11.2.0+supero.1','11.2.0+supero.1.lab')
classfile=native/'SuperoStorage.java'
edit(classfile,'        require(!needsColdOpen,','''        if ("labFingerprint".equals(method)) return LabStore.fingerprint(context);
        if ("labAdd".equals(method) || "labRemove".equals(method)) {
            LabStore.fixture(context, (String) args.get("kind"), "labAdd".equals(method));
            return true;
        }
        if ("armLabFault".equals(method)) {
            LabFault.arm((String) args.get("site"));
            return true;
        }
        require(!needsColdOpen,''')
# Each hook can terminate only this instrumented process and never changes the original.
for name, anchor, before, site in [
    ('GenerationMigration','        JSONObject state;\n        if (pending())',True,'before-stage'),
    ('SuperoStorage','        commit(replacement);',True,'before-pointer'),
    ('SuperoStorage','        commit(replacement);',False,'after-pointer'),
    ('GenerationMigration','        if (!journal.delete())',True,'before-cleanup'),
    ('AccountGeneration','        JSONObject record = new JSONObject().put("version", 1)',True,'before-account'),
    ('AccountGeneration','            values.put(TOKEN, token);',True,'before-token'),
    ('SuperoStorage','        commit(encrypted);',True,'before-session-commit'),
    ('SuperoStorage','        commit(encrypted);',False,'after-session-commit'),
    ('SuperoStorage','        if (!editor.commit())',True,'precommit-error'),
]:
    line='        LabFault.hit("'+site+'");\n'
    f=native/(name+'.java')
    current=f.read_text()
    if current.count(anchor)!=1: raise SystemExit('Changed original hook '+site)
    start=current.index(anchor)
    if not before: start=current.index('\n',start)+1
    f.write_text(current[:start]+line+current[start:])
edit(classfile, 'if (!editor.commit())', 'if (!LabFault.commit(context, prefs, editor))')
edit(classfile, '        PreferenceDisk.syncCommitted(context, PriorStorage.DATA);', '''        LabFault.hit("sync-error");
        PreferenceDisk.syncCommitted(context, PriorStorage.DATA);''')
for filename in ['LabFault.java','LabStore.java']:
    shutil.copyfile(fixture/filename, native/filename)
# A separate CI-only entry point drives real method-channel calls into the instrumented copy.
shutil.copyfile(fixture/'race.dart',candidate/'lib/race.dart')
shutil.copyfile(fixture/'MultiEngineActivity.kt',candidate/'android/app/src/main/kotlin/com/tk_lck/supero/MainActivity.kt')
(candidate/'lib/main.dart').write_bytes((fixture/'fault_main.dart').read_bytes())
inventory = {str(p.relative_to(target)):hashlib.sha256(p.read_bytes()).hexdigest()
             for p in sorted(target.rglob('*')) if p.is_file()}
print('Original manifest sha256', hashlib.sha256((reviewed/'flutter/tool/storage-sources.json').read_bytes()).hexdigest())
print('Fault package inventory sha256',hashlib.sha256(json.dumps(inventory,sort_keys=True).encode()).hexdigest())
