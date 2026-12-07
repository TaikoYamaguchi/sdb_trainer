"""Check the built APK against the synthetic project before permitting any launch."""
import os
import re
import struct
import subprocess
import sys
import zipfile
from pathlib import Path
from xml.etree import ElementTree as ET

apk, decoded_manifest, resources = map(Path, sys.argv[1:4])
version = sys.argv[4:]
if version not in ([], ["123"]):
    raise SystemExit("Unexpected forward-fix version")
expected_version = version[0] if version else "122"
root = ET.parse(decoded_manifest).getroot()
ns = '{http://schemas.android.com/apk/res/android}'
def check(ok, message):
    if not ok: raise SystemExit(message)
check(root.get('package')=='com.tk_lck.supero' and root.get(ns+'versionCode')==expected_version,'Unexpected package/version')
sdk = root.find('uses-sdk')
check(sdk.get(ns+'minSdkVersion')=='24' and sdk.get(ns+'targetSdkVersion')=='36','Unexpected Android SDK contract')
app = root.find('application')
check(app.get(ns+'allowBackup')=='false','Backup enabled')
meta = {e.get(ns+'name'):e.get(ns+'value') for e in app.findall('meta-data')}
for name in ['firebase_analytics_collection_enabled','firebase_messaging_auto_init_enabled']:
    check(meta.get(name)=='false','Unexpected provider auto-init')
check(meta.get('com.google.android.gms.ads.APPLICATION_ID')=='ca-app-pub-3940256099942544~3347511713','Unknown ads project')
receivers = [a for a in app.findall('activity') for intent in a.findall('intent-filter')
             if any(d.get(ns+'host')=='oauth' for d in intent.findall('data'))]
klass = 'com.kakao.sdk.flutter.auth.AuthCodeHandlerActivity'
check(len(receivers)==1 and receivers[0].get(ns+'name')==klass and receivers[0].get(ns+'exported')=='true','Unexpected OAuth handler')
schemes = [d.get(ns+'scheme') for d in receivers[0].findall('.//data') if d.get(ns+'host')=='oauth']
check(schemes==['kakao'+'0'*31+'7'],'Unknown OAuth scheme')
definitions = set()
with zipfile.ZipFile(apk) as z:
    for dex in (n for n in z.namelist() if re.fullmatch(r'classes\d*\.dex',n)):
        b=z.read(dex)
        def u(offset): return struct.unpack_from('<I',b,offset)[0]
        ids,types,classes,nclasses=u(60),u(68),u(100),u(96)
        for i in range(nclasses):
            index=u(ids+4*u(types+4*u(classes+32*i)))
            while b[index]&0x80: index+=1
            index+=1
            name=b[index:b.index(0,index)]
            if b'kakao' in name or name==b'Lcom/tk_lck/supero/MainActivity;': definitions.add(name)
    check(('L'+klass.replace('.','/')+';').encode() in definitions,'Missing receiver definition')
    check(b'Lcom/tk_lck/supero/MainActivity;' in definitions,'Missing Flutter activity')
    check(any(n.endswith(b'/CustomTabsActivity;') for n in definitions),'Missing callback forwarding activity')
# Check the optimized bytecode that WorkManager uses before starting Flutter.
analyzer = Path(os.environ['ANDROID_HOME'])/'cmdline-tools/latest/bin/apkanalyzer'
room = subprocess.check_output([str(analyzer), 'dex', 'code', '--class',
                                'androidx.work.impl.WorkDatabase_Impl', str(apk)], text=True)
check('.super Landroidx/work/impl/WorkDatabase;' in room, 'Wrong WorkDatabase implementation superclass')
check(re.search(r'^\s*\.method [^\n]*\bpublic\b[^\n]* <init>\(\)V\s*$', room, re.M),
      'WorkDatabase_Impl is missing its public no-argument constructor')
print('Verified optimized WorkDatabase_Impl superclass and public no-argument constructor')
values = resources.read_text()
for key,value in {'google_app_id':'1:770000000007:android:0000000000000000000007','project_id':'demo-supero-u2',
                  'gcm_defaultSenderId':'770000000007','google_api_key':'AIza'+'0'*35}.items():
    part=re.search(r'resource [^\n]*string/'+key+r'\b([^\n]*(?:\n(?!\s*resource )[^\n]*){0,5})',values)
    check(part is not None and value in part[0],'Unexpected compiled Firebase resource '+key)
print('Verified application identity, SDK 24/36, matched test-only provider resources, exported receiver and compiled DEX classes')
