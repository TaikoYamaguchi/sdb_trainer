"""Materialize the reviewed application with synthetic provider configuration for compilation."""
import hashlib
import json
import plistlib
import re
import subprocess
import sys
from pathlib import Path

revision = sys.argv[1]
if Path("flutter").exists() or not re.fullmatch(r"[0-9a-f]{40}", revision):
    raise SystemExit("Expected an empty disposable checkout and a full commit")
paths = subprocess.check_output(["git", "ls-tree", "-rz", revision, "--", "flutter", "third_party/flutter_secure_storage"])
allowed = ("flutter/assets/", "flutter/fonts/", "flutter/lib/", "flutter/ios/", "flutter/test/",
           "third_party/flutter_secure_storage/")
manifests = {"flutter/.flutter-version", "flutter/pubspec.yaml", "flutter/pubspec.lock", "flutter/analysis_options.yaml"}
excluded = {"GoogleService-Info.plist", "firebase_app_id_file.json", "firebase_options.dart"}
selected = []
for row in paths.split(b"\0"):
    if not row:
        continue
    meta, name = row.decode().split("\t", 1)
    path = Path(name)
    if name not in manifests and not name.startswith(allowed):
        continue
    if path.name in excluded or name.startswith("flutter/lib/localhost") or path.name.startswith(".env"):
        continue
    if path.suffix.lower() in {".pem", ".key", ".p12", ".p8", ".cer", ".jks", ".mobileprovision"}:
        continue
    if meta.split()[0] not in {"100644", "100755"}:
        raise SystemExit(f"Unexpected file mode in projection: {name}")
    selected.append(name)
subprocess.run(["git", "restore", "--source=" + revision, "--worktree", "--pathspec-from-file=-", "--pathspec-file-nul"],
               input=b"\0".join(name.encode() for name in selected) + b"\0", check=True)

app = Path("flutter")
runner = app / "ios/Runner"
project = "demo-supero-u3"
sender = "770000000008"
app_id = f"1:{sender}:ios:0000000000000000000008"
key = "AIza" + "0" * 35
bundle = "com.tklck.sdbTrainer"
client = sender + "-lab.apps.googleusercontent.com"
reversed_client = ".".join(reversed(client.split(".")))
kakao = "0" * 31 + "8"

(app / "lib/localhost.dart").write_text("class LocalHost { static String getLocalHost() => 'http://127.0.0.1:19127'; }\n")
(app / "lib/firebase_options.dart").write_text(f"""import 'package:firebase_core/firebase_core.dart';
class DefaultFirebaseOptions {{
  static const currentPlatform = FirebaseOptions(apiKey: '{key}', appId: '{app_id}',
    messagingSenderId: '{sender}', projectId: '{project}', iosBundleId: '{bundle}');
}}
""")
service = {"PROJECT_ID": project, "API_KEY": key, "GOOGLE_APP_ID": app_id, "GCM_SENDER_ID": sender,
           "BUNDLE_ID": bundle, "CLIENT_ID": client, "REVERSED_CLIENT_ID": reversed_client, "PLIST_VERSION": "1"}
pbx = (app / "ios/Runner.xcodeproj/project.pbxproj").read_text()
if pbx.count('path = "GoogleService-Info.plist"; sourceTree = SOURCE_ROOT;') != 1:
    raise SystemExit("Unexpected Firebase resource location")
service_file = app / "ios/GoogleService-Info.plist"
service_file.write_bytes(plistlib.dumps(service))
info_file = runner / "Info.plist"
info = plistlib.loads(info_file.read_bytes())
expected_kakao = "kakao" + info["KAKAO_APP_KEY"]
entries = [e["CFBundleURLSchemes"] for e in info["CFBundleURLTypes"]]
if sorted(map(len, entries)) != [1, 1]:
    raise SystemExit("Unexpected callback schema")
google = [e for e in entries if e[0].startswith("com.googleusercontent.apps.")]
talk = [e for e in entries if e[0] == expected_kakao]
if len(google) != 1 or len(talk) != 1:
    raise SystemExit("Unexpected callback ownership")
google[0][0] = reversed_client
talk[0][0] = "kakao" + kakao
info["KAKAO_APP_KEY"] = kakao
if not re.fullmatch(r"ca-app-pub-\d{16}~\d+", info.get("GADApplicationIdentifier", "")):
    raise SystemExit("Missing or invalid source ad application identifier")
info["GADApplicationIdentifier"] = "ca-app-pub-3940256099942544~1458002511"
info_file.write_bytes(plistlib.dumps(info, sort_keys=False))
main = app / "lib/main.dart"
source, count = re.subn(r"""(KakaoSdk\.init\(nativeAppKey:\s*)["'][^"']+["']""",
                        lambda m: m[1] + repr(kakao), main.read_text())
if count != 1:
    raise SystemExit("Unexpected Kakao initialization")
main.write_text(source)
ad_replacements = {}
for path in (app / "lib").rglob("*.dart"):
    source = path.read_text()
    rewritten, count = re.subn(r"ca-app-pub-\d{16}/\d+", "ca-app-pub-3940256099942544/2934735716", source)
    if count:
        ad_replacements[str(path)] = count
        path.write_text(rewritten)
expected_ads = {"flutter/lib/pages/exercise/exercise.dart": 4, "flutter/lib/pages/app.dart": 2,
                "flutter/lib/src/utils/feedCard.dart": 4}
feed_page = app / "lib/pages/feed/feed.dart"
if "google_mobile_ads" in feed_page.read_text():
    # Earlier revisions also allocated an unrendered banner from the parent feed.
    expected_ads[str(feed_page)] = 4
if ad_replacements != expected_ads:
    raise SystemExit("Unexpected ad configuration locations or counts")
generated = [str(service_file), "flutter/lib/localhost.dart", "flutter/lib/firebase_options.dart"]
substitutions = {**ad_replacements, str(main): 1, str(info_file): 4}
manifest = {"revision": revision, "generated": generated, "substitution_counts": substitutions,
            "fixture_sha256": {p: hashlib.sha256(Path(p).read_bytes()).hexdigest()
                               for p in sorted([*generated, *substitutions])}}
Path("synthetic-inputs.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
# Only hashes are needed to detect product input rewrites by Flutter or CocoaPods.
baseline = {p: hashlib.sha256(Path(p).read_bytes()).hexdigest() for p in [*selected, *generated]}
Path("projection-hashes.json").write_text(json.dumps(baseline, sort_keys=True))
print(f"Projected {len(selected)} tracked paths at {revision} with synthetic configuration")
