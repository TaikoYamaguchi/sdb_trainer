"""One isolated measurement at the pinned parent. Requires macOS, APFS and G0."""
import hashlib
import json
import os
from pathlib import Path
import select
import shutil
import socket
import socketserver
import subprocess
import sys
import threading
from urllib.parse import urljoin, urlsplit, unquote

if not __debug__:
    sys.exit("Assertions required")

BASE = 'fb0a849b1b944fce8d9f264033e4891c9ab85d54'
REPO = Path('/Users/chanwook.lee/PJ/sdb_trainer-issue-14')
SCRATCH = REPO.parent / 'scratch'
EVIDENCE = REPO / 'docs/features/supero-stack-upgrade-u9/evidence'
SDK_NAMES = {'flutter', 'flutter_localizations', 'flutter_test', 'flutter_web_plugins', 'sky_engine'}
ROOT = 'sdb_trainer'
STORAGE = 'flutter_secure_storage'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_bytes())


def write(path, data):
    path.write_text(json.dumps(data, indent=2, sort_keys=True) + '\n')


def fresh(cache):
    assert cache.is_dir() and cache.resolve() == cache
    names = sorted(p.name for p in cache.iterdir())
    assert names == []
    return dict(entries=names, inode=cache.stat().st_ino)


def pins(lock):
    assert len(lock) == 239
    hosted = {}
    for name, pin in lock.items():
        source, desc = pin['source'], pin['description']
        if name in SDK_NAMES:
            assert source == 'sdk' and desc == 'flutter'
        elif name == STORAGE:
            assert source == 'path' and desc == dict(relative=True, path='../third_party/'+STORAGE)
        else:
            assert source == 'hosted' and desc['url'] == 'https://pub.dev' and desc['name'] == name
            hosted[name+'-'+pin['version']] = desc['sha256']
    assert len(hosted) == 233 and SDK_NAMES | {STORAGE} <= lock.keys()
    return hosted


def verify(lock, graph, observed):
    assert observed == pins(lock)
    versions = {n: p['version'] for n, p in lock.items()}
    versions[ROOT] = '1.5.9+121'
    assert graph['roots'] == [ROOT] and len(graph['packages']) == len(versions)
    assert {p['name']: p['version'] for p in graph['packages']} == versions


def inventory(app, sdk, cache, lock):
    config = app/'.dart_tool/package_config.json'
    graph = app/'.dart_tool/package_graph.json'
    data = read(config)
    assert data['pubCache'] == cache.as_uri() and data['flutterRoot'] == sdk.as_uri()
    assert data['generatorVersion'] == '3.14.3' and data['flutterVersion'] == '3.50.3'
    expected = {ROOT: app, STORAGE: app.parent/'third_party'/STORAGE}
    for name, pin in lock.items():
        if name in SDK_NAMES:
            expected[name] = sdk/('bin/cache/pkg' if name == 'sky_engine' else 'packages')/name
        elif name != STORAGE:
            expected[name] = cache/'hosted/pub.dev'/(name+'-'+pin['version'])
    assert len(data['packages']) == len(expected)
    assert {p['name'] for p in data['packages']} == expected.keys()
    roots = {}
    for package in data['packages']:
        name = package['name']
        uri = urlsplit(urljoin(config.as_uri(), package['rootUri']))
        assert uri.scheme == 'file' and not uri.netloc
        root = Path(unquote(uri.path)).resolve(strict=True)
        assert root == expected[name] and (root/'pubspec.yaml').is_file()
        roots[name] = str(root.relative_to(sdk.parent))
    receipts = cache/'hosted-hashes/pub.dev'
    observed = {p.stem: p.read_text().strip() for p in receipts.glob('*.sha256')}
    verify(lock, read(graph), observed)
    return dict(roots=roots, hashes=observed, graph=read(graph)), dict(
        config=sha(config), graph=sha(graph), verified_roots=len(roots),
        hosted=len(observed), sdk=len(SDK_NAMES), local=1, versions=len(lock))


def permitted(line):
    return line == b'CONNECT pub.dev:443 HTTP/1.1\r\n'


class Tunnel(socketserver.StreamRequestHandler):
    """No TLS interception or arbitrary destinations. Record only counts."""
    timeout = 30
    rbufsize = 0

    def handle(self):
        if not permitted(self.rfile.readline(1024)):
            self.server.denied.append(1)
            return
        for _ in range(32):
            if self.rfile.readline(4096) == b'\r\n':
                break
        else:
            self.server.denied.append(1)
            return
        with socket.create_connection(('pub.dev', 443), timeout=30) as upstream:
            self.server.opened.append(1)
            self.wfile.write(b'HTTP/1.1 200 Connection established\r\n\r\n')
            peers = {self.connection: upstream, upstream: self.connection}
            while ready := select.select(list(peers), [], [], 60)[0]:
                for src in ready:
                    chunk = src.recv(65536)
                    if not chunk:
                        return
                    peers[src].sendall(chunk)


def measure(parent):
    assert Path.cwd() == REPO and parent.parent == SCRATCH and parent.resolve() == parent
    assert parent.stat().st_mode & 0o077 == 0
    assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip() == BASE
    g0 = {}
    for name in ('u6.txt', 'u8.txt', 'u0.json', 'refusals.json'):
        g0[name] = sha(parent/name)
        assert g0[name] == sha(EVIDENCE/'matrix-dec16'/name)
    prior = SCRATCH/'u9-cache-a2413d/candidate/receipt.json'
    assert sha(prior) == '8e13caa444e5a13e3c8fda7bbf9cc5c573a51d80fc7c2d9b1ed50dbfc13f8210'
    control = read(prior)
    projector = REPO/'docs/features/supero-stack-upgrade-u3/evidence/prepare_ios.py'
    assert sha(projector) == control['projector']
    lab = parent/'lab'
    lab.mkdir(mode=0o700)
    logs = lab/'logs'
    for name in ('logs', 'home', 'tmp', 'xdg', 'setup'):
        (lab/name).mkdir()
    sdk, work, cache = lab/'sdk', lab/'work', lab/'pub-cache'
    app = work/'flutter'
    free = shutil.disk_usage(lab).free
    assert free > 10 * 1024**3
    source = SCRATCH/'u9-registry-refresh-R0JmcqbI/new-sdk/flutter'
    subprocess.run(['cp', '-cR', source, sdk], check=True)
    (sdk/'.pub-preload-cache').rename(lab/'unused-preloads')
    tools = dict(control['sdk'])
    tools['bin/cache/flutter_tools.snapshot'] = '6875152772f588145f14b22a97a47479ca6f60d72b00cc254f012d43137b604d'
    tools['bin/cache/dart-sdk/bin/snapshots/dartdev_aot.dart.snapshot'] = 'c29c2ffd293096c0eb20f17b03405b3baf63d5cc788391467c5c39e4466aba9e'
    tools['bin/cache/dart-sdk/bin/dartaotruntime'] = '771e5f5ea7a17ad5c2a2754e148acf52a13965abca2d0c05ac8ca4806a00ccea'
    assert subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=sdk, text=True).strip() == control['framework']
    subprocess.run(['git', 'diff', '--quiet', 'HEAD'], cwd=sdk, check=True)
    subprocess.run(['git', 'clone', '--quiet', '--local', '--no-checkout', REPO, work], check=True)
    subprocess.run(['python3', '-B', projector, BASE], cwd=work, check=True)
    projection = work/'projection-hashes.json'
    assert sha(projection) == control['projected_inputs']
    inputs = read(projection)
    options = app/'analysis_options.yaml'
    original = options.read_bytes()
    lockfile = app/'pubspec.lock'
    lock = json.loads(subprocess.check_output([
        '/usr/bin/ruby', '-ryaml', '-rjson', '-e', 'puts JSON.generate(YAML.safe_load(STDIN.read))'
    ], input=lockfile.read_bytes()))['packages']
    pins(lock)
    report = dict(base=BASE, driver=sha(Path(__file__)), g0=g0, sdk=tools, prior=sha(prior),
                  free_bytes=free, projector=sha(projector), projection=sha(projection),
                  inputs=len(inputs), preloads_excluded=len(list((lab/'unused-preloads').iterdir())))

    def save():
        write(logs/'measurement.json', report)

    def before():
        assert not (sdk/'.pub-preload-cache').exists()
        assert all(sha(sdk/p) == h for p, h in tools.items())
        assert all(sha(work/p) == h for p, h in inputs.items())
        assert sha(lockfile) == control['tracked']['lock']
        assert sha(app/'pubspec.yaml') == control['tracked']['manifest']
        return dict(lock=sha(lockfile), manifest=sha(app/'pubspec.yaml'), options=sha(options))

    def invoke(label, args, port=None):
        env = dict(HOME=str(lab/'home'), TMPDIR=str(lab/'tmp'), XDG_CONFIG_HOME=str(lab/'xdg'),
                   PATH='/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin', CI='true',
                   PUB_CACHE=str(lab/'setup' if label == 'setup' else cache),
                   FLUTTER_SUPPRESS_ANALYTICS='true', DART_SUPPRESS_ANALYTICS='true')
        profile = '(version 1)(allow default)(deny network-outbound)(allow network-outbound (remote unix-socket))'
        profile += '(deny process-exec (regex #"/simctl$"))'
        if port:
            env['https_proxy'] = f'http://127.0.0.1:{port}'
            profile += f'(allow network-outbound (remote tcp "localhost:{port}"))'
        record = report[label] = dict(args=args, before=before())
        if port:
            assert not (app/'.dart_tool').exists()
            assert not cache.exists()
            cache.mkdir(mode=0o700)
            record['initial_cache'] = fresh(cache)
        save()
        proc = subprocess.run(['/usr/bin/sandbox-exec', '-p', profile, sdk/'bin/flutter', *args],
                              cwd=app, env=env, capture_output=True)
        record['exit'] = proc.returncode
        for stream in ('stdout', 'stderr'):
            log = logs/(label+'.'+stream)
            log.write_bytes(getattr(proc, stream))
            record[stream] = sha(log)
        record['after'] = dict(lock=sha(lockfile), manifest=sha(app/'pubspec.yaml'), options=sha(options))
        save()
        print(label, proc.returncode, flush=True)
        proc.check_returncode()
        options.write_bytes(original)
        assert before() == record['before']
        if label == 'setup':
            return json.loads(proc.stdout)
        assert cache.stat().st_ino == report['online']['initial_cache']['inode']
        capture, record['verified'] = inventory(app, sdk, cache, lock)
        write(logs/(label+'.json'), capture)
        record['capture'] = sha(logs/(label+'.json'))
        save()
        return capture

    version = invoke('setup', ['--version', '--machine'])
    assert version['frameworkVersion'] == '3.50.3' and version['frameworkRevision'] == control['framework']
    assert version['dartSdkVersion'].split()[0] == '3.14.3'
    with socketserver.ThreadingTCPServer(('127.0.0.1', 0), Tunnel) as proxy:
        proxy.opened, proxy.denied = [], []
        thread = threading.Thread(target=proxy.serve_forever)
        thread.start()
        try:
            online = invoke('online', ['pub', 'get', '--enforce-lockfile'], proxy.server_address[1])
        finally:
            proxy.shutdown()
            thread.join()
            report['tunnels'] = dict(pub_dev=len(proxy.opened), denied=len(proxy.denied))
            save()
    assert proxy.opened and not proxy.denied
    offline = invoke('offline', ['pub', 'get', '--offline', '--enforce-lockfile'])
    assert online == offline
    report['same_inventory'] = True
    save()


if __name__ == '__main__':
    measure(Path(sys.argv[1]))
