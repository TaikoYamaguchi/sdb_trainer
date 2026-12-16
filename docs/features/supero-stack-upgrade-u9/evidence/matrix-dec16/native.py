"""Extract only selected fields from the prior hosted evidence ZIPs and job log."""
import hashlib
import json
from pathlib import Path
import re
import sys
import zipfile

if not __debug__:
    sys.exit("Assertions required")

root = Path(sys.argv[1])
hosted = json.loads((Path(__file__).parent.parent / 'image-cache-dec16/hosted.json').read_bytes())
files = {}


def digest(b):
    return hashlib.sha256(b).hexdigest()


for label in ('ios', 'android'):
    for artifact in hosted[label]['artifacts']:
        path = root / f"{artifact['id']}.zip"
        assert digest(path.read_bytes()) == artifact['archive_sha256']
        with zipfile.ZipFile(path) as z:
            assert sorted(z.namelist()) == sorted(artifact['members'])
            for file, sha in artifact['members'].items():
                raw = z.read(file)
                assert digest(raw) == sha and file not in files
                files[file] = raw
ios = hosted['ios']['attempts'][0]['jobs'][0]
android = hosted['android']['attempts'][0]['jobs'][0]
log = (root / f"{android['id']}.log").read_bytes()
assert digest(log) == android['log']['sha256']
text = log.decode()
app = android['checks']
assert app['apk_aab_signer'] in text
for field in ('apk_sha256', 'aab_sha256', 'universal_apk_sha256'):
    assert app[field] in text
package = re.findall(r"Z package: name='([^']+)' versionCode='(\d+)' versionName='([^']+)'.*compileSdkVersion='(\d+)'", text)
assert len(package) == 2 and package[0] == package[1]
name, version, release, compile_sdk = package[0]
sdk = dict(min_sdk=int(re.search(r"Z sdkVersion:'(\d+)'", text)[1]),
           target_sdk=int(re.search(r"Z targetSdkVersion:'(\d+)'", text)[1]), compile_sdk=int(compile_sdk))
markers = re.findall(r'Z (U2_PRODUCT_LOGIN_READY (?:first|cold) API24) PID=|I flutter : (U2_KAKAO_CANCEL_PASS)', text)
assert len(markers) == 3
maven = json.loads(files['candidate.json'])
assert maven['configuration'] == 'releaseRuntimeClasspath'
assert maven['modules'] == json.loads(files['previous.json'])['modules']
assert len(maven['modules']) == app['candidate_maven_modules']
sim, device = [json.loads(files[k + '.json']) for k in ('iphonesimulator', 'iphoneos')]
for product in (sim, device):
    assert product['revision'] == hosted['ios']['head_sha']
    assert product['pods_lock_sha256'] == digest(files['Podfile.lock'])
    assert product['pub_lock_sha256'] == digest(Path('flutter/pubspec.lock').read_bytes())
    assert product['binaries']['Runner'] == ios['checks']['products'][product['sdk']]['runner']
    assert len(product['binaries']) == ios['checks']['products'][product['sdk']]['mach_o_count']
assert sim['floor'] == device['floor'] and sim['registrant_classes'] == device['registrant_classes']
step, = [s for s in ios['steps'] if s[0] == 'Compile and verify the simulator product']
pods = files['Podfile.lock'].decode()
freeze = {
    'android-runtime-gav': dict(observed_resolved_coordinates=len(maven['modules'])),
    'android-package-and-floor': dict(package=name, version_code=int(version), version_name=release,
        java_temurin=re.search(r'Runtime Environment Temurin-([0-9.+]+)', text)[1],
        gradle=re.search(r'Z Gradle ([\d.]+)', text)[1],
        agp=maven['attributes']['com.android.build.api.attributes.AgpVersionAttr'], **sdk),
    'ios-pods-resolution': dict(pods_lock_sha256=digest(files['Podfile.lock']),
        pod_and_subspec_count=pods.split('DEPENDENCIES:')[0].count('\n  - '),
        dependency_count=pods.split('DEPENDENCIES:')[1].split('SPEC REPOS:')[0].count('\n  - ')),
    'ios-packaged-linkage-and-floor': dict(simulator_images=len(sim['binaries']), release_images=len(device['binaries']),
        simulator_architectures=sorted(sim['binaries']['Runner']['archs']),
        release_architectures=sorted(device['binaries']['Runner']['archs']), floor=sim['floor'])
}
results = {
    'G1/native-freeze': freeze,
    'G3/ios-simulator': {
        'simulator-debug-build': dict(step=step[0], conclusion=step[2], configuration=sim['configuration'],
                                      runner_sha256=sim['binaries']['Runner']['sha256']),
        'simulator-mach-o-floor': dict(image_count=len(sim['binaries']), input_drift=sim['tracked_input_drift'],
            runner_architectures=sorted(sim['binaries']['Runner']['archs']),
            unique_image_floors=sorted({v for binary in sim['binaries'].values() for v in binary['minos']})),
        'simulator-plugin-linkage': dict(registered_classes=len(sim['registrant_classes']),
            ffi_asset_by_architecture={arch: link['asset'] for arch, link in sim['linkage'].items()})},
    'G3/android-release': {
        'release-apk': dict(sha256=app['apk_sha256'], ephemeral_cert_sha256=app['apk_aab_signer'], app_version_code=int(version)),
        'release-aab': dict(sha256=app['aab_sha256']),
        'bundle-package-contract': dict(universal_apk_sha256=app['universal_apk_sha256']),
        'api24-first-cold': dict(observed=[a or b for a, b in markers], run=hosted['android']['id'])}
}
print(json.dumps(results, sort_keys=True, indent=2))
