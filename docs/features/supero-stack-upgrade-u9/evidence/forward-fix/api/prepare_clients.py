"""Build historical and repaired workout clients from Git blobs and lock-verified pub archives."""
import hashlib
import io
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import urllib.request

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[5]
REVISIONS = {
    "cbc": "2fb329303f3863d2c5846e54b2985c52d2fe6ba1",
    "gcm": "b1f1add7ec9d9ba1fe2ed5b77975696b34427f3f",
    "repair": "c9d43ad86ab872b4d5ca0bb048e6c5a442263d24",
}
PACKAGES = "http http_parser async collection typed_data web meta source_span path string_scanner term_glyph".split()
SOURCES = ("repository/workout_repository.dart", "src/model/workoutdata.dart")
STUBS = {
    "flutter/material.dart": "class TextEditingController {}",
    "flutter/services.dart": """const rootBundle = Bundle(); class Bundle { const Bundle();
Future<String> loadString(String _) => throw UnsupportedError('asset'); }""",
    "material_ui/material_ui.dart": "class TextEditingController {}",
    "just_the_tooltip/just_the_tooltip.dart": "class JustTheController {}",
    "flutter_secure_storage/flutter_secure_storage.dart": """import 'dart:io';
class FlutterSecureStorage { const FlutterSecureStorage();
Future<String?> read({required String key}) async {
  if (key != 'sdb_email') throw UnsupportedError(key);
  return Platform.environment['FIXTURE_ACCOUNT'];
}}""",
    "sdb_trainer/localhost.dart": "class LocalHost { static String getLocalHost() => 'http://127.0.0.1:8888'; }",
    "sdb_trainer/src/utils/app_storage.dart": """import 'package:flutter_secure_storage/flutter_secure_storage.dart';
const appStorage = FlutterSecureStorage();""",
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(rev, path):
    return subprocess.check_output(["git", "show", f"{rev}:flutter/{path}"], cwd=REPO)


def pub_package(directory, name, entry):
    version = entry["version"]
    checksum = entry["description"]["sha256"]
    assert entry["source"] == "hosted" and entry["description"]["url"] == "https://pub.dev"
    assert re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version) and re.fullmatch("[0-9a-f]{64}", checksum)
    archive = directory / (checksum + ".tar.gz")
    if not archive.exists():
        with urllib.request.urlopen(f"https://pub.dev/api/archives/{name}-{version}.tar.gz", timeout=60) as response:
            data = response.read()
        assert sha(data) == checksum
        archive.write_bytes(data)
    data = archive.read_bytes()
    assert sha(data) == checksum
    target = directory / checksum
    if not target.exists():
        target.mkdir()
        with tarfile.open(fileobj=io.BytesIO(data)) as bundle:
            for member in bundle:
                path = Path(member.name)
                if member.isfile() and path.parts[:1] == ("lib",) and path.suffix == ".dart":
                    assert ".." not in path.parts and not path.is_absolute()
                    dest = target / path
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    dest.write_bytes(bundle.extractfile(member).read())
            # Respect each dependency's own language version.
            spec = bundle.extractfile("pubspec.yaml").read().decode()
            (target/"pubspec.yaml").write_text(spec)
    spec = subprocess.check_output(["ruby", "-ryaml", "-e",
        'puts YAML.load_file(ARGV[0]).fetch("environment").fetch("sdk")', str(target/"pubspec.yaml")], text=True)
    language = re.search(r"[0-9]+\.[0-9]+", spec)[0]
    return target, language


def main(work, dart):
    assert __debug__ and work.is_relative_to(REPO.parent/"scratch") and work.resolve() == work
    assert dart.resolve().is_relative_to(REPO.parent) and dart.is_file()
    work.mkdir()
    cache = work / "archives"
    cache.mkdir()
    report = {"dart": subprocess.check_output([dart, "--version"], text=True).strip(), "clients": {}}
    assert "3.14.2" in report["dart"]
    sdk_commit = subprocess.check_output(["git", "-C", dart.parents[4], "rev-parse", "HEAD"], text=True).strip()
    assert sdk_commit == "7ba05ddf9b7af365a5d690bd7c42718d74a17a75"
    report.update(flutter_sdk_commit=sdk_commit, compiler_sha256=sha(dart.read_bytes()))
    for name, revision in REVISIONS.items():
        directory = work/name
        directory.mkdir()
        lock = blob(revision, "pubspec.lock")
        packages = json.loads(subprocess.check_output(["ruby","-ryaml","-rjson","-e",
                'puts JSON.generate(YAML.load(STDIN.read).fetch("packages"))'],input=lock))
        roots = {}
        hashes = {}
        language = {}
        for package in PACKAGES:
            roots[package], language[package] = pub_package(cache, package, packages[package])
        for key, source in STUBS.items():
            package, path = key.split("/", 1)
            roots[package] = directory/package
            dest = roots[package]/"lib"/path
            dest.parent.mkdir(exist_ok=True, parents=True)
            dest.write_text(source + "\n")
        for rel in SOURCES:
            path = roots["sdb_trainer"]/"lib"/rel
            path.parent.mkdir(exist_ok=True, parents=True)
            data = blob(revision, "lib/"+rel)
            path.write_bytes(data)
            hashes[rel] = sha(data)
        config = directory/"packages.json"
        config.write_text(json.dumps({"configVersion":2,"packages":[
            {"name":pkg, "rootUri":path.as_uri()+"/","packageUri":"lib/",
             "languageVersion":language.get(pkg, "3.4")} for pkg,path in sorted(roots.items())]}))
        executable = directory/"workout"
        env = {"PATH": os.environ["PATH"], "XDG_CACHE_HOME":str(work/"cache"),
               "PUB_CACHE":str(work/"pub"), "DART_SUPPRESS_ANALYTICS":"true"}
        subprocess.run([dart,"compile","exe","--target-os=linux","--target-arch=arm64",
            "--packages="+str(config),"-o",executable,HERE/"client.dart"],cwd=work,env=env,check=True)
        report["clients"][name] = {"source":revision,"source_sha256":hashes,
            "lock_sha256":sha(lock),"executable_sha256":sha(executable.read_bytes()),
            "archives":{p:{"version":packages[p]["version"],"sha256":packages[p]["description"]["sha256"]} for p in PACKAGES}}
    (work/"builds.json").write_text(json.dumps(report,indent=2)+"\n")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
