"""Check both compiled Runner products, effective build settings and tracked input stability."""
import hashlib
import json
import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys

from macho import load_graph

root = Path.cwd()
ios = root / "flutter/ios"
receipt = Path(os.environ["RUNNER_TEMP"]) / "receipt"
sdk, configuration, platform = sys.argv[1], sys.argv[2], sys.argv[3]
app = root / "flutter/build/ios" / sdk / "Runner.app"


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def run(*args, cwd=ios):
    return subprocess.check_output(args, cwd=cwd, text=True)


def settings(args, config, target):
    records = json.loads(run("xcodebuild", *args, "-configuration", config, "-sdk", sdk,
                             "-showBuildSettings", "-json"))
    return next(row["buildSettings"] for row in records if row["target"] == target)


def plist(path):
    return plistlib.loads(path.read_bytes())


product = plist(app / "Info.plist")
fixture = plist(ios / "Runner/Info.plist")
service = plist(app / "GoogleService-Info.plist")
expected = "com.tklck.sdbTrainer"
require(service == plist(ios / "GoogleService-Info.plist"), "Firebase resource differs")
require(service["BUNDLE_ID"] == product["CFBundleIdentifier"] == expected, "Bundle identity differs")
require(product["MinimumOSVersion"] == "15.0" and set(product["UIDeviceFamily"]) == {1, 2},
        "Unexpected product floor or device families")
require(product["CFBundleSupportedPlatforms"] == ["iPhoneSimulator" if sdk == "iphonesimulator" else "iPhoneOS"],
        "Unexpected built platform")
require(product["CFBundleURLTypes"] == fixture["CFBundleURLTypes"], "Built callback schemes differ")
schemes = [s for entry in product["CFBundleURLTypes"] for s in entry["CFBundleURLSchemes"]]
require(sorted(schemes) == sorted([service["REVERSED_CLIENT_ID"], "kakao" + product["KAKAO_APP_KEY"]]),
        "Missing or duplicated callback scheme")
require("remote-notification" in product["UIBackgroundModes"], "Background notification mode absent")
require(product.get("FirebaseAppDelegateProxyEnabled", True), "Firebase delegate forwarding disabled")
scene = product["UIApplicationSceneManifest"]
require(not scene["UIApplicationSupportsMultipleScenes"], "Unexpected multiple-scene configuration")
scene_config, = scene["UISceneConfigurations"]["UIWindowSceneSessionRoleApplication"]
require((scene_config["UISceneDelegateClassName"], scene_config["UISceneStoryboardFile"]) ==
        ("FlutterSceneDelegate", "Main"), "Incorrect Flutter scene route")
require(any(app.rglob("Main.storyboardc")), "Main storyboard was not packaged")
entitlement = digest(ios / "Runner/Runner.entitlements")
require(entitlement == "194400f31db6abd7c0fa181de74685f7615cdaaba23cbc319258614e820e819e", "Entitlement drift")

manifest = run("ruby", "-ryaml", "-rjson", "-e", 'puts YAML.load_file("Podfile.lock").to_json')
pods = json.loads(manifest)["PODS"]
resolved = {key for item in pods for key in ([item] if isinstance(item, str) else item.keys())}
require("Firebase/CoreOnly (12.19.3)" in resolved, "Unexpected Firebase CocoaPods SDK")
require(not any("KakaoSDKAuth (" in item or "KakaoSDKUser (" in item for item in resolved), "Stale manual Kakao Pods")
require(not list((ios / "Runner.xcodeproj").rglob("Package.resolved")) and
        not list((ios / "Runner.xcworkspace").rglob("Package.resolved")) and
        "XCSwiftPackageProductDependency" not in (ios / "Runner.xcodeproj/project.pbxproj").read_text(),
        "Unexpected SwiftPM integration")
require(digest(ios / "Podfile.lock") == digest(ios / "Pods/Manifest.lock"), "Installed Pods differ from lock")

build_settings = {}
for config in ("Debug", "Profile", "Release"):
    runner = settings(["-workspace", "Runner.xcworkspace", "-scheme", "Runner"], config, "Runner")
    permission = settings(["-project", "Pods/Pods.xcodeproj", "-target", "permission_handler_apple"],
                          config, "permission_handler_apple")
    require(runner["PRODUCT_BUNDLE_IDENTIFIER"] == expected and runner["IPHONEOS_DEPLOYMENT_TARGET"] == "15.0"
            and runner["CODE_SIGN_ENTITLEMENTS"] == "Runner/Runner.entitlements", f"{config} identity/floor")
    flags = permission["GCC_PREPROCESSOR_DEFINITIONS"].split()
    require("PERMISSION_NOTIFICATIONS=1" in flags and "PERMISSION_NOTIFICATIONS=0" not in flags,
            f"{config} notification permission disabled")
    build_settings[config] = [runner["IPHONEOS_DEPLOYMENT_TARGET"], runner["TARGETED_DEVICE_FAMILY"],
                              runner["CODE_SIGN_ENTITLEMENTS"], "PERMISSION_NOTIFICATIONS=1"]

binaries = [app / product["CFBundleExecutable"]]
for framework in sorted((app / "Frameworks").glob("*.framework")):
    binaries.append(framework / plist(framework / "Info.plist")["CFBundleExecutable"])
binaries.extend(sorted(app.glob("*.dylib")))
binaries.extend(sorted((app / "Frameworks").glob("*.dylib")))
mach = {}
registrant = (ios / "Runner/GeneratedPluginRegistrant.m").read_text()
classes = re.findall(r'\[(\w+) registerWithRegistrar:\[registry registrarForPlugin:@"\1"\]\]', registrant)
expected_classes = {"FPPDeviceInfoPlusPlugin", "FirebaseAnalyticsPlugin", "FlutterEmailSenderPlugin",
                    "FlutterKeyboardVisibilityPlugin", "FluttertoastPlugin", "InAppReviewPlugin",
                    "FPPPackageInfoPlusPlugin", "FPPSharePlusPlugin", "SharedPreferencesPlugin", "SqflitePlugin",
                    "URLLauncherPlugin", "VibrationPlugin", "WebViewFlutterPlugin", "FLTGoogleMobileAdsPlugin",
                    "FLTFirebaseCorePlugin", "FLTFirebaseMessagingPlugin", "FLTFirebaseAuthPlugin",
                    "KakaoFlutterSdkAuthPlugin", "KakaoFlutterSdkCommonPlugin", "GoogleSignInPlugin",
                    "SignInWithApplePlugin", "FlutterLocalNotificationsPlugin", "PermissionHandlerPlugin",
                    "FlutterSecureStorageDarwinPlugin", "ImagePickerPlugin", "FilePickerPlugin"}
require(expected_classes == set(classes) and len(classes) == len(set(classes)), "Generated plugin registration differs")
runner_archs = set(run("xcrun", "lipo", "-archs", str(binaries[0])).split())
require(bool(runner_archs), "Missing Runner architecture")
require(sdk != "iphoneos" or "arm64" in runner_archs, "Release Runner lacks arm64")
binary_archs = {binary: set(runner_archs) for binary in binaries}
asset_manifest = app / "Frameworks/App.framework/flutter_assets/NativeAssetsManifest.json"
asset_targets = json.loads(asset_manifest.read_bytes())["native-assets"]
require(bool(asset_targets), "Empty native asset manifest")
linkage = {}
sdk_root = Path(run("xcrun", "--sdk", sdk, "--show-sdk-path").strip())
for arch in runner_archs:
    target = "ios_" + ("x64" if arch == "x86_64" else arch)
    entry = asset_targets[target]["package:objective_c/objective_c.dylib"]
    require(entry[0] == "absolute" and entry[1].startswith("@rpath/") and
            app / "Frameworks" / entry[1].removeprefix("@rpath/") in binary_archs,
            f"{target} Objective-C asset mapping has no packaged binary: {entry}")
    linkage[arch] = load_graph(binaries[0], arch, set(classes), entry[1], sdk_root)
    for name in set(linkage[arch]["loads"]) | set(linkage[arch]["asset_loads"]):
        binary_archs.setdefault(app / name, set()).add(arch)
for binary, required_archs in binary_archs.items():
    name = str(binary.relative_to(app))
    slices = run("xcrun", "lipo", "-archs", str(binary)).split()
    require(required_archs <= set(slices),
            f"Incompatible architectures for {name}: {slices}, required: {required_archs}")
    builds = run("xcrun", "vtool", "-show-build", str(binary))
    platforms = re.findall(r'^\s*platform\s+(\S+)', builds, re.M)
    floors = re.findall(r'^\s*minos\s+([\d.]+)', builds, re.M)
    require(len(platforms) == len(floors) == len(slices) and set(platforms) == {platform},
            f"{name}: platform {platforms}, minOS {floors}, slices {slices}")
    require(all(tuple(int(n) for n in (v.split(".") + ["0", "0"])[:3]) <= (15, 0, 0) for v in floors),
            f"{name} needs a higher iOS minimum: {floors}")
    mach[name] = {"archs": slices, "platform": platforms, "minos": floors, "sha256": digest(binary)}
require({"Frameworks/App.framework/App", "Frameworks/Flutter.framework/Flutter"} <= set(mach),
        "App or Flutter engine framework missing")
require("MinimumOSVersion" not in plist(ios / "Flutter/AppFrameworkInfo.plist"), "Stale source framework floor")
framework_minimum = plist(app / "Frameworks/App.framework/Info.plist").get("MinimumOSVersion")
require(framework_minimum == "15.0", f"Packaged App.framework minimum is {framework_minimum}")
inputs = json.loads((root / "projection-hashes.json").read_text())
drift = [name for name, sha in inputs.items() if not Path(name).is_file() or digest(Path(name)) != sha]
# The frozen SDK inserts analysis exclusions for the build and iOS scaffolds during pub get.
# Record this exact non-native migration without changing the product analyzer policy.
analysis_path = "flutter/analysis_options.yaml"
analysis_hash = digest(root / analysis_path)
analysis_migration = None
if (analysis_path in drift and inputs[analysis_path] == "8d5495befc5cfbf19180cf122f6884f8337e2b26371c2445602df41fe547ed62"
        and analysis_hash == "566e00492c17d5216aabf65c0a3f2f968d141e8ee982742e752cb2a9496db8cb"):
    drift.remove(analysis_path)
    analysis_migration = {"source_sha256": inputs[analysis_path], "generated_sha256": analysis_hash,
                          "added_exclusions": ["build/**", "ios/**"]}
report = {"framework_minimum": framework_minimum, "lab_analyzer_migration": analysis_migration, "revision": os.environ["GITHUB_SHA"], "sdk": sdk, "configuration": configuration,
          "bundle": expected, "floor": "15.0", "settings": build_settings, "binaries": mach,
          "registrant_classes": classes, "linkage": linkage, "pub_lock_sha256": digest(root / "flutter/pubspec.lock"),
          "pods_lock_sha256": digest(ios / "Podfile.lock"), "entitlements_sha256": entitlement,
          "system_image_check": "Named image or linker stub exists in the selected platform SDK. "
                                "Stub architecture declarations and individual API availability are untested.",
          "tracked_input_drift": drift}
(receipt / f"{sdk}.json").write_text(json.dumps(report, indent=2, sort_keys=True) + "\n")
require(not drift, f"Build changed projected inputs: {drift}")
print(f"{configuration} {platform}: validated {len(mach)} Mach-O images, {len(classes)} registered plugins, all three configurations")
