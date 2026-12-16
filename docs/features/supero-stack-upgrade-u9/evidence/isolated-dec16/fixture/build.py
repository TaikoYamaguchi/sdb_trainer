"""Prepare the synthetic shell from the event's sparse Git projection."""
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import shutil
from urllib.parse import unquote, urlparse

from device import APP, BUNDLE, require, resources, run, stage

HERE = Path(__file__).resolve().parent
LOCK = json.loads((HERE / "inputs.json").read_text())
SHELL = Path("shell")
IOS = SHELL / "ios"
LOCAL = Path("third_party/flutter_secure_storage")
DARWIN = "flutter_secure_storage_darwin"
PLUGIN = DARWIN + "-0.4.3"
CACHE = Path(os.environ["PUB_CACHE"])
PACKAGE = CACHE / "hosted/pub.dev" / PLUGIN
POD = IOS / "Podfile.lock"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inventory(root):
    files = {}
    for path in sorted(root.rglob("*")):
        require(not path.is_symlink(), "unexpected source link")
        if path.is_file():
            files[str(path.relative_to(root))] = digest(path)
    return files


def yaml(path):
    return json.loads(run("ruby", "-ryaml", "-rjson", "-e",
                          "puts JSON.generate(YAML.load_file(ARGV.fetch(0)))", str(path)))


def inputs(copy=False):
    require(inventory(LOCAL) == LOCK["local"], "local storage drift")
    for name, expected in LOCK["sources"].items():
        path = Path(name)
        require(digest(path) == expected, "source drift " + path.name)
        if path.name in ("Podfile.lock", "pubspec.lock"):
            continue
        target = SHELL / ("lib/main.dart" if path.name == "simulator.dart"
                          else path.relative_to("flutter"))
        if copy:
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(path, target)
        require(digest(target) == expected, "copy drift " + target.name)
    for name in ("pubspec.yaml", "pubspec.lock"):
        if copy:
            shutil.copyfile(HERE / name, SHELL / name)
        require(digest(HERE / name) == digest(SHELL / name), "fixture drift")
    project = (IOS / "Runner.xcodeproj/project.pbxproj").read_text()
    require(set(re.findall(r"IPHONEOS_DEPLOYMENT_TARGET = (.*?);", project)) == {"15.0"}
            and project.count(f"PRODUCT_BUNDLE_IDENTIFIER = {BUNDLE};") == 3
            and not any(x in project for x in ("DEVELOPMENT_TEAM =", "CODE_SIGN_ENTITLEMENTS",
                                               "FlutterGeneratedPluginSwiftPackage")),
            "unexpected target configuration")


def packages():
    baseline = yaml("flutter/pubspec.lock")["packages"]
    chosen = yaml(SHELL / "pubspec.lock")["packages"]
    require(len(chosen) == 45 and {"flutter_secure_storage", DARWIN} <= chosen.keys(),
            "unexpected dependency set")
    for key, item in chosen.items():
        def identity(entry):
            return {k: v for k, v in entry.items() if k != "dependency"}
        require(identity(item) == identity(baseline[key]), "package drift " + key)
        if item["source"] == "hosted":
            checksum = CACHE / "hosted-hashes/pub.dev" / (key + "-" + item["version"] + ".sha256")
            require(checksum.read_text().strip() == item["description"]["sha256"],
                    "archive drift " + key)
    config = SHELL / ".dart_tool/package_config.json"
    roots = {p["name"]: (config.parent / unquote(urlparse(p["rootUri"]).path)).resolve()
             for p in json.loads(config.read_text())["packages"]}
    require(roots["flutter_secure_storage"] == LOCAL.resolve() and roots[DARWIN] == PACKAGE.resolve()
            and inventory(PACKAGE) == LOCK["darwin"], "storage source mismatch")
    reg = (IOS / "Runner/GeneratedPluginRegistrant.m").read_text()
    require(re.findall(r'\[(\w+) registerWithRegistrar:', reg) == ["FlutterSecureStorageDarwinPlugin"],
            "registration mismatch")
    print("verified 45 package identities, local 51, Darwin 0.4.3, sole storage registration",
          digest(SHELL / "pubspec.lock"), flush=True)


def pods():
    original, selected = yaml("flutter/ios/Podfile.lock"), yaml(POD)
    require(POD.read_bytes() == (IOS / "Pods/Manifest.lock").read_bytes(), "manifest drift")
    require(set(selected["SPEC CHECKSUMS"]) == {"Flutter", DARWIN}, "unexpected pod")
    for field in ("PODS", "DEPENDENCIES"):
        require(len(selected[field]) == 2 and all(x in original[field] for x in selected[field]),
                "pod version or dependency drift")
    for field in ("SPEC CHECKSUMS", "EXTERNAL SOURCES"):
        for key in ("Flutter", DARWIN):
            require(selected[field][key] == original[field][key], "pod source drift")
    require(selected["COCOAPODS"] == "1.17.0" and
            selected["PODFILE CHECKSUM"] == original["PODFILE CHECKSUM"] and
            (IOS / ".symlinks/plugins" / DARWIN).resolve(strict=True) == PACKAGE.resolve(),
            "pod binding drift")
    print("verified storage pod 10.0.0", selected["SPEC CHECKSUMS"][DARWIN], digest(POD), flush=True)


def product():
    info = plistlib.loads((APP / "Info.plist").read_bytes())
    require(info["CFBundleIdentifier"] == BUNDLE and info["DTPlatformName"] == "iphonesimulator"
            and info["MinimumOSVersion"] == "15.0", "product mismatch")
    for binary in (APP / "Runner", APP / f"Frameworks/{DARWIN}.framework/{DARWIN}"):
        require("arm64" in run("lipo", "-archs", str(binary)).split(), "missing arm64")
        require("IOSSIMULATOR" in run("xcrun", "vtool", "-arch", "arm64", "-show-build",
                                      str(binary)), "not simulator")
    print("verified", BUNDLE, "arm64 simulator minimum 15.0", digest(APP / "Runner"), flush=True)


def main():
    resources()
    with stage("toolchain"):
        require(run("xcodebuild", "-version") == "Xcode 27.2\nBuild version 27B52"
                and run("xcrun", "--sdk", "iphonesimulator", "--show-sdk-version") == "27.2"
                and run("pod", "--version") == "1.17.0", "Apple toolchain drift")
        run("flutter", "--version", timeout=300)
        sdk = json.loads(run("flutter", "--version", "--machine"))
        require(sdk["frameworkVersion"] == "3.50.3" and sdk["dartSdkVersion"] == "3.14.3"
                and sdk["frameworkRevision"] == "493b58a7f990b9f69491a0116208c713946ece77",
                "SDK drift")
        print("Xcode 27.2 27B52 simulator 27.2 CocoaPods 1.17.0 Flutter 3.50.3 Dart 3.14.3",
              sdk["frameworkRevision"], digest(HERE / "inputs.json"), flush=True)
    with stage("shell"):
        run("flutter", "config", "--no-enable-swift-package-manager")
        run("flutter", "precache", "--ios", timeout=420)
        require(not SHELL.exists() and not PACKAGE.exists(), "unexpected prior shell or plugin")
        run("flutter", "create", "--no-pub", "--platforms=ios", "--org", "dev.supero",
            "--project-name", "storageprobe", "shell")
        inputs(copy=True)
    with stage("pub"):
        run("flutter", "pub", "get", "--enforce-lockfile", cwd=SHELL, timeout=180)
        inputs()
        packages()
    with stage("pods"):
        run("pod", "install", cwd=IOS, timeout=180)
        pods()
        before = digest(POD)
    with stage("build"):
        run("flutter", "build", "ios", "--simulator", "--no-pub", cwd=SHELL, timeout=480)
    with stage("parity"):
        inputs()
        packages()
        pods()
        require(before == digest(POD), "post-build lock drift")
        product()


if __name__ == "__main__":
    main()
