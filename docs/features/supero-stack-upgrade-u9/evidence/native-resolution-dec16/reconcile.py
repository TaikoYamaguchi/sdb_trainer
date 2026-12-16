"""Read-only comparison. Run from the repository root with the cached public job inputs."""
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tarfile
import zipfile

if not __debug__:
    sys.exit('Assertions required')

BASE = '0e31384951e303098a5437b59f9e7d92edf5f806'
MOBILE = 'a78c1a74b66a3e16505d28cef55a31cd6e59bac0'
SERVER = '54dc721fd911bc3b068bcbe5d5f832781fb34ba6'
D = Path('docs/features/supero-stack-upgrade-u9')
E = D / 'evidence'
N = E / 'native-resolution-dec16'
CACHE = Path(sys.argv[1])
hashes = {}
report = dict(revision=BASE, mobile=MOBILE, server=SERVER, hashes=hashes, qualification='BLOCKED')


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def git(*args):
    return subprocess.check_output(['git', *args])


def source(path, revision=BASE):
    data = Path(path).read_bytes()
    assert data == git('show', f'{revision}:{path}') == git('show', f'{BASE}:{path}'), path
    hashes[str(path)] = sha(data)
    return data


def receipt(path, expected):
    data = path.read_bytes()
    assert sha(data) == expected
    hashes[str(path)] = expected
    return json.loads(data)


def archive(folder, label, wanted):
    path = E / folder / (label + '.tar.gz')
    index = json.loads(source(path.with_name(label + '-members.json')))
    source(path)
    with tarfile.open(path) as stream:
        assert sorted(stream.getnames()) == sorted(index)
        result = {}
        for key in wanted:
            assert stream.getmember(key).isfile()
            data = stream.extractfile(key).read()
            assert sha(data) == index[key]
            hashes[f'{path}#{key}'] = index[key]
            result[key] = data
        return result


def one(pattern, text):
    match, = re.findall(pattern, text, re.M)
    return match


def canonical(pins):
    result = {}
    for pin in pins:
        name, version = pin.split('==')
        name = re.sub('[-_.]+', '-', name.lower())
        assert name not in result and version
        result[name] = version
    return {f'{k}=={v}' for k, v in result.items()}


def classify(raw, modules):
    header = 'releaseRuntimeClasspath - '
    assert raw.count(header) == 1
    tree = raw.split(header)[1].split('\n\n', 1)[0].splitlines()[1:]
    selected, constraints, projects = set(), set(), set()
    kinds = Counter()
    for line in tree:
        edge = one(r'^(?:\|    |     )*[+\\]--- (.+)$', line)
        if re.fullmatch(r'project :[\w.-]+(?: \(\*\))?', edge):
            projects.add(edge.split()[1])
            kinds['project'] += 1
            continue
        match = re.fullmatch(r'([\w.-]+:[\w.-]+)(?::([\w.+-]+))?(?: -> ([\w.+-]+))?(?: \(([c*])\))?', edge)
        assert match, edge
        ga, requested, selected_version, marker = match.groups()
        assert selected_version or requested
        gav = ga + ':' + (selected_version or requested)
        (constraints if marker == 'c' else selected).add(gav)
        kinds[{'c': 'constraint', '*': 'repeated', None: 'external'}[marker]] += 1
    assert tree and sum(kinds.values()) == len(tree)
    assert constraints <= selected and selected == set(modules), (constraints-selected, selected ^ set(modules))
    return dict(edges=len(tree), kinds=kinds, projects=sorted(projects), coordinates=sorted(selected),
                unclassified=len(tree)-sum(kinds.values()))


# The comparison is scoped to the same product, including every non-U9 path.
entries = git('ls-tree', '-rz', '--full-tree', 'HEAD').split(b'\0')
fingerprint = sha(b''.join(v+b'\0' for v in entries if v and not v.split(b'\t', 1)[1].startswith(f'{D}/'.encode())))
assert fingerprint == 'd2f9d9ea947231d82228c839180148b4a56cc651d0b979ff4616bdfc4eedfa7f'
report['fingerprint'] = fingerprint
for rev, paths in [(SERVER, ['backend']), (MOBILE, ['flutter', 'third_party', 'docs/features/supero-stack-upgrade-u2',
                                                   'docs/features/supero-stack-upgrade-u3'])]:
    assert not git('diff', '--name-only', rev, BASE, '--', *paths)
review = json.loads(source(D / 'qualification-review.json'))
assert sha(source(D / 'qualification.json')) == review['matrix_raw_sha256']
matrix = json.loads(source(E / 'matrix-dec16/comparison.json'))
previous = json.loads(source(E / 'isolated-receipts-dec16/crosswalk.json'))
unknown = {(g, m, i) for g, row in matrix['groups'].items()
           for m, pattern in row.get('predicates', {}).items() for i, mark in enumerate(pattern) if mark == '?'}
prior = {(r['group'], r['member'], r['index']) for r in previous['observations']}
assert len(unknown) == 97 and len(prior) == len(previous['observations']) == 75 and prior < unknown
remaining = unknown - prior
assert Counter(g for g, _, _ in remaining) == {'G1/resolution': 3, 'G1/native-freeze': 14, 'G3/android-release': 5}

# Recover the same two directions, with pip included and version changes visible on both sides.
old = json.loads(source(E / 'server-current/python-freeze.json'))
u1 = source('docs/features/supero-stack-upgrade-u1/evidence/candidate-pip-freeze.txt')
assert sha(u1) == old['u1_reference_sha256']
reference = canonical(u1.decode().splitlines())
historic = canonical(old['packages'])
assert sorted(historic-reference) == old['missing_from_u1'] and sorted(reference-historic) == old['missing_from_u9']
freeze = json.loads(source(E / 'uvicorn-dec16/python-freeze.json'))
installed = json.loads(archive('uvicorn-dec16', 'graph', ['installed-after.json'])['installed-after.json'])
assert all(freeze[k] == v for k, v in installed.items()) and installed['revision'] == SERVER
for name, digest in {**freeze['build_inputs'], 'requirements.txt': freeze['requirements_sha256'],
                     'Dockerfile': freeze['dockerfile_sha256']}.items():
    assert sha(source('backend/'+name, SERVER)) == digest
current = canonical(installed['packages'])
pins = canonical(line.split()[0] for line in Path('backend/runtime.lock').read_text().splitlines()
                 if line and not line.startswith('#'))
assert current == canonical(d['name']+'=='+d['version'] for d in installed['distributions'])
assert current - pins == {'pip==26.3'} and pins < current and len(current) == 104
report['python'] = dict(u1=len(reference), installed=len(current), image=installed['image_id'],
                        shared=len(reference & current), pip_check=installed['pip_check'])

# Never extract archive paths or publish runner logs.
hosted = json.loads(source(E / 'image-cache-dec16/hosted.json'))
remote = receipt(N / 'artifacts.json', 'ec16fa6cef927a86c6a846bba4ef9336606530bafa304757021f8ebec815db2a')
files = {}
for platform in ['android', 'ios']:
    run = hosted[platform]
    assert run['head_sha'] == MOBILE
    for artifact in run['artifacts']:
        path = CACHE / f"{artifact['id']}.zip"
        data = path.read_bytes()
        assert sha(data) == artifact['archive_sha256'] and len(data) == artifact['bytes']
        remote.remove(dict(id=artifact['id'], head=MOBILE, size_in_bytes=len(data), digest='sha256:'+sha(data)))
        hashes[path.name] = sha(data)
        with zipfile.ZipFile(path) as z:
            assert sorted(z.namelist()) == sorted(artifact['members'])
            for name, digest in artifact['members'].items():
                assert name not in files
                files[name] = z.read(name)
                assert sha(files[name]) == digest
                hashes[path.name+'#'+name] = digest
assert not remote
job, = hosted['android']['attempts'][0]['jobs']
assert job['id'] == 153434398697 and job['conclusion'] == 'success'
log = (CACHE / '153434398697.log').read_bytes()
assert sha(log) == job['log']['sha256'] and len(log) == job['log']['bytes']
hashes['153434398697.log'] = sha(log)
text = log.decode()
app = job['checks']
lab = 'docs/features/supero-stack-upgrade-u2/evidence/android-rehearsal/'
workflow = source('.github/workflows/supero-u2-product.yml', MOBILE).decode()
verify = source(lab+'verify_product.py', MOBILE).decode()
source(lab+'prepare_product.py', MOBILE)
source('.github/workflows/supero-u3-ios.yml', MOBILE)

graph = json.loads(files['candidate.json'])
assert graph['configuration'] == 'releaseRuntimeClasspath' and files['candidate.json'] == files['previous.json']
tree = files['u2-runtime.txt']
report['maven'] = classify(tree.decode(), graph['modules'])
assert len(graph['modules']) == app['candidate_maven_modules']

# Use original logs and command semantics. The local cache was seeded.
local = archive('image-cache-dec16', 'local', [
    'graph.json', 'project.py', 'confirm.py', 'confirm.log', 'confirmed/logs/enforced',
    'confirmed/logs/enforced.err', 'confirmed/projection.json', 'confirmed/work/projection-hashes.json',
    'candidate/receipt.json', 'candidate/work/projection-hashes.json', 'graph.py'])
dart = json.loads(local['graph.json'])['candidate']
lock = source('flutter/pubspec.lock', MOBILE)
assert dart['pub'] == sha(lock) and dart['revision'] == MOBILE
for label, key in [('candidate', 'candidate/receipt.json'), ('confirmed', 'confirmed/projection.json')]:
    projection = json.loads(local[key])
    assert projection['revision'] == MOBILE and projection['framework'] == '493b58a7f990b9f69491a0116208c713946ece77'
    assert projection['tracked']['lock'] == projection['after_get']['lock'] == sha(lock)
    assert projection['projected_inputs'] == sha(local[label+'/work/projection-hashes.json'])
    assert projection['projector'] == sha(source('docs/features/supero-stack-upgrade-u3/evidence/prepare_ios.py', MOBILE))
assert b"invoke('enforced','pub','get','--enforce-lockfile')" in local['confirm.py']
assert b'check=True' in local['confirm.py'] and b"old/'pub-cache'" in local['project.py']
assert (MOBILE+' enforced online, identical inventory and projection').encode() in local['confirm.log']
assert b'Got dependencies!' in local['confirmed/logs/enforced']
assert 'flutter pub get --enforce-lockfile' in workflow and 'flutter pub get --enforce-lockfile' in text
assert ['Resolve exact graph and run app regressions', 'completed', 'success'] in job['steps']
report['dart'] = dict(online_exit_by_checked_command=0, clean_cache_proven=False,
                      hosted_exit_by_errexit=0, lock=dart['pub'])
plugins = receipt(N / 'plugins.json', 'f24ce808f57a574fcc7504ab5ce2c4b9273c63ed7340df67b9b110472ed7ed58')
assert plugins['platforms'] == dart['plugins']
dependencies = {row['name']: sorted(row['dependencies']) for row in plugins['dependencies']}
locked = set(re.findall(r'^  ([a-zA-Z0-9_]+):$', lock.decode(), re.M))
assert len(locked) == 239 and set(dart['dependencies']) == locked | {'sdb_trainer'}
assert len(dependencies) == len(plugins['dependencies']) and dependencies.keys() <= locked
for name, targets in dependencies.items():
    assert targets == sorted(set(dart['dependencies'][name]) & dependencies.keys())
platform_names = {row['name'] for rows in dart['plugins'].values() for row in rows}
assert platform_names <= dependencies.keys()
report['plugins'] = dict(packages=len(dependencies), edges=sum(map(len, dependencies.values())),
                         platform_union=len(platform_names), outside_union=sorted(dependencies.keys()-platform_names),
                         platform_entries={k: len(v) for k, v in dart['plugins'].items()})

pods = source('flutter/ios/Podfile.lock', MOBILE)
assert files['Podfile.lock'] == pods and sha(pods) == dart['pod_lock']
pod_text = pods.decode()
checksums = dict(re.findall(r'^  ([^ :\n]+): ([a-f0-9]{40})$', pod_text.split('SPEC CHECKSUMS:')[1], re.M))
assert checksums == dart['pods'] and dart['spm']['ios'] is False
report['pods'] = dict(roots=len(checksums), specifications=pod_text.split('DEPENDENCIES:')[0].count('\n  - '),
                      dependencies=pod_text.split('DEPENDENCIES:')[1].split('SPEC REPOS:')[0].count('\n  - '))
linkage = report['registrants'] = {}
for sdk, arches in [('iphoneos', {'arm64'}), ('iphonesimulator', {'arm64', 'x86_64'})]:
    product = json.loads(files[sdk+'.json'])
    assert product['revision'] == MOBILE and product['sdk'] == sdk and not product['tracked_input_drift']
    assert product['pods_lock_sha256'] == sha(pods) and product['pub_lock_sha256'] == sha(lock)
    assert set(product['linkage']) == set(product['binaries']['Runner']['archs']) == arches
    for arch, info in product['linkage'].items():
        assert sorted(info['classes']) == sorted(product['registrant_classes'])
        linkage[sdk+'/'+arch] = sorted(info['classes'])
classes, = {tuple(v) for v in linkage.values()}
assert classes

# The universal APK and standalone APK have distinct badging. Only the former is the bundle check.
apk_cert = one(r'Z V2 Signer: certificate SHA-256 digest: ([a-f0-9]{64})$', text)
bundle_cert = one(r'Z Verified AAB signature and APK certificate SHA-256 ([a-f0-9]{64})$', text)
assert apk_cert == bundle_cert == app['apk_aab_signer'] and '"$bundle_cert" == "$apk_cert"' in workflow
assert 'Z jar verified.' in text and 'Manifest is missing when reading via JarInputStream' in text
libraries = defaultdict(list)
for arch, lib in re.findall(r'Z\s+File: lib/([^/\s]+)/([^/\s]+)$', text, re.M):
    libraries[arch].append(lib)
assert libraries and all(len(v) == len(set(v)) for v in libraries.values())
manifest = one(r'Z ([a-f0-9]{64})  \S+/bundle-manifest.xml$', text)
standalone, universal = re.findall(r"Z package: name='com.tk_lck.supero' versionCode='122' .*?compileSdkVersion='(\d+)'", text)
assert 'dump badging "$universal"' in workflow and 'verify_product.py "$universal" "$RUNNER_TEMP/bundle-manifest.xml"' in workflow
assert 'dump manifest --bundle="$aab" --module=base' in workflow
minimum, target = one(r"check\(sdk.get\(ns\+'minSdkVersion'\)=='(\d+)' and sdk.get\(ns\+'targetSdkVersion'\)=='(\d+)'", verify)
assert 'Z Verified application identity, SDK '+minimum+'/'+target in text.split('Z package: name=')[2].split(manifest)[0]
assert ['Verify the emitted app bundle and its packaged application', 'completed', 'success'] in job['steps']
for key, suffix in [('apk_sha256', 'app-release.apk'), ('aab_sha256', 'app-release.aab'),
                    ('universal_apk_sha256', 'bundle-universal.apk')]:
    assert re.search('Z '+app[key]+r'  \S+/'+re.escape(suffix)+'$', text, re.M)
report['android'] = dict(job=job['id'], certificate=apk_cert, manifest=manifest,
                         standalone_compile=int(standalone), universal_compile=int(universal),
                         apk=app['apk_sha256'], aab=app['aab_sha256'], universal=app['universal_apk_sha256'],
                         inconsistent_jar_entries=text.count('is signed in JarFile but is not signed in JarInputStream'))
kotlin = one(r'id "org.jetbrains.kotlin.android" version "([\d.]+)"', source('flutter/android/settings.gradle', MOBILE).decode())
ndk = one(r"ndkVersion '([\d.]+)'", source('flutter/android/app/build.gradle', MOBILE).decode())

# No outcome, approval, or mutation of the historical matrix.
observed = {
    'missing_from_u1': (sorted(current-reference), 'computed', 'installed-after.json minus U1 candidate-pip-freeze.txt'),
    'missing_from_u9': (sorted(reference-current), 'computed', 'U1 candidate-pip-freeze.txt minus installed-after.json'),
    'exit': (None, 'withheld', 'online exit 0 by confirm.py and hosted shell, clean cache unproven'),
    'outcome': (None, 'withheld', 'requires independent qualification'),
    'release_abis_and_shared_libraries': (libraries, 'direct', '153434398697 lines 3505-3516 bundletool'),
    'app_kotlin_source_pin': (kotlin, 'direct', 'flutter/android/settings.gradle'),
    'ndk_source_pin': (ndk, 'direct', 'flutter/android/app/build.gradle'),
    'aab_signature_fingerprint_matches_apk': (apk_cert == bundle_cert, 'computed', '153434398697 APK and AAB signer outputs'),
    'approach': ('Bundletool filenames, APK badging, base manifest assertions and logged signer comparison only. No per-ELF hashes or ARM execution.',
                 'description', 'supero-u2-product.yml and 153434398697'),
    'unclassified_edges': (report['maven']['unclassified'], 'computed', 'u2-runtime.txt and candidate.json'),
    'graph_sha256': (sha(tree), 'computed', '17004451405/u2-runtime.txt'),
    'all_packages': (len(dependencies), 'computed', 'two dependencyGraph lists and graph.json'),
    'registrant_class_count_per_architecture': (len(classes), 'computed', '17003929454 linkage classes on three slices'),
    'manifest_sha256': (manifest, 'direct', '153434398697 line 3962, base manifest dump'),
    'min_sdk': (int(minimum), 'assertion', 'base bundle manifest via verify_product.py lines 16-22'),
    'target_sdk': (int(target), 'assertion', 'base bundle manifest via verify_product.py lines 16-22'),
    'compile_sdk': (int(universal), 'direct', '153434398697 line 3958 universal APK badging only'),
    'same_cert_as_apk': (bundle_cert == apk_cert, 'computed', '153434398697 lines 2177 and 3108, ephemeral signer'),
}
rows = report['observations'] = []
for group, member, index in sorted(remaining):
    oracle = review['member_oracles'][group][member][index]
    value, basis, source_name = observed[oracle['keys'][-1]]
    expected = oracle['equals']
    comparison = 'withheld' if value is None else (
        'equal' if json.dumps(value, sort_keys=True) == json.dumps(expected, sort_keys=True) else 'different')
    rows.append(dict(group=group, member=member, index=index, historical=oracle, basis=basis,
                     source=source_name, value=value, comparison=comparison))
report['counts'] = Counter(r['comparison'] for r in rows)
print(json.dumps(report, sort_keys=True, indent=2))
