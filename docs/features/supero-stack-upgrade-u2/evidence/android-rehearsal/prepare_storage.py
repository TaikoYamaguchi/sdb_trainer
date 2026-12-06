"""Prepare a disposable release client of the exact local Android plugin."""
import argparse
from pathlib import Path

args = argparse.ArgumentParser()
args.add_argument('target', type=Path)
args.add_argument('--resolve', action='store_true', help='Generate the initial lab lock under PJ')
options = args.parse_args()
target = options.target.resolve()
fixture = Path(__file__).resolve().parent
gradle = target / 'android/app/build.gradle.kts'
if target.name != 'candidate' or not gradle.is_file() or not (target.parent / 'reviewed/third_party/flutter_secure_storage/pubspec.yaml').is_file():
    raise SystemExit('Expected a separate candidate Flutter template next to the reviewed source')

(target/'pubspec.yaml').write_text("""name: supero_storage_rehearsal
publish_to: none
version: 1.5.9+122
environment:
  sdk: '>=3.10.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
  flutter_secure_storage:
    path: ../reviewed/third_party/flutter_secure_storage
flutter:
  uses-material-design: true
""")
if not options.resolve:
    (target/'pubspec.lock').write_bytes((fixture/'storage.pubspec.lock').read_bytes())
(target/'lib/main.dart').write_bytes((fixture/'storage_main.dart').read_bytes())
manifest = target/'android/app/src/main/AndroidManifest.xml'
manifest.write_text(manifest.read_text().replace('<application',
    '<uses-permission android:name="android.permission.INTERNET" />\n    <application android:allowBackup="false" android:fullBackupContent="false" android:networkSecurityConfig="@xml/rehearsal_network"'))
xml = target/'android/app/src/main/res/xml'
xml.mkdir(exist_ok=True)
(xml/'rehearsal_network.xml').write_text("""<network-security-config>
  <base-config cleartextTrafficPermitted="false"/>
  <domain-config cleartextTrafficPermitted="true"><domain includeSubdomains="false">127.0.0.1</domain></domain-config>
</network-security-config>""")
s = gradle.read_text()
assert s.count('signingConfigs.getByName("debug")') == 1
s = s.replace('    buildTypes {', '''    signingConfigs {
        create("rehearsal") {
            storeFile = file(requireNotNull(System.getenv("U2_TEST_KEYSTORE")))
            storePassword = "u2-local-rehearsal"
            keyAlias = "u2-rehearsal"
            keyPassword = "u2-local-rehearsal"
        }
    }
    buildTypes {''').replace('signingConfigs.getByName("debug")', 'signingConfigs.getByName("rehearsal")')
gradle.write_text(s)
