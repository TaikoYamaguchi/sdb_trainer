"""Admit complete, pinned Maven Central families for the prior Flutter build only."""
from contextlib import contextmanager
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
PINS = json.loads((HERE / 'central.json').read_bytes())
FAMILIES = {
    'javawriter': ('com/squareup/javawriter/', 'org/sonatype/oss/oss-parent/'),
    'asm': ('org/ow2/asm/asm/', 'org/ow2/ow2/'),
    'kotlin-bom': ('org/jetbrains/kotlin/kotlin-gradle-plugins-bom/',),
}
WRAPPERS = {
    'b0850beeb25f6d5b10426284f506557f66181b36': 'bd985a66ea96bf601f3ae01780290d783330704d8d717a344224b89e96f735f3',
    '7ba05ddf9b7af365a5d690bd7c42718d74a17a75': 'b6af85f4d33860b32baaa0b95368061157e4374b190b81cb658f8757b2db88df',
}
SETTINGS = '56fe45270044d31615e1d9b8aa1410511a05b83ef431c24613b7907f225f9779'


def read_cached(home, name):
    size, lookup, digest = PINS[name]
    *group, artifact, version, filename = name.split('/')
    coordinate = ('.'.join(group), artifact, version)
    path = home
    for part in ('caches', 'modules-2', 'files-2.1', *coordinate, lookup, filename):
        path = path / part
        if path.is_symlink():
            raise ValueError('Unexpected Maven cache link')
        if not path.exists():
            return None
    if not path.is_file() or path.stat().st_size != size:
        raise ValueError('Unexpected Maven cache entry')
    data = path.read_bytes()
    if sha256(data).hexdigest() != digest:
        raise ValueError('Maven Central digest mismatch')
    return coordinate, data


def project(home, repo):
    repo.mkdir()
    allowed = set()
    for family, prefixes in FAMILIES.items():
        entries = {name: read_cached(home, name) for name in PINS if name.startswith(prefixes)}
        if not entries or None in entries.values():
            print('Maven standard resolution:', family, flush=True)
            continue
        for name, (coordinate, data) in entries.items():
            dest = repo / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
            allowed.add(coordinate)
        print('Maven verified:', family, len(entries), flush=True)
    return sorted(allowed)


@contextmanager
def prior_build(home, sdk, root):
    with TemporaryDirectory(dir=root) as tmp:
        repo = Path(tmp) / 'central'
        allowed = project(home, repo)
        if not allowed:
            yield {}
            return
        (repo.parent / 'allowed.json').write_text(json.dumps(allowed))
        hook = home / 'init.d' / 'u9-prior.gradle'
        if hook.parent.is_symlink():
            raise ValueError('Unexpected init link')
        hook.parent.mkdir(parents=True, exist_ok=True)
        with hook.open('x') as out:
            out.write((HERE / 'prior.gradle').read_text())
        try:
            yield {'U9_MAVEN_ROOT': tmp, 'U9_TOOLS': str(sdk / 'packages/flutter_tools/gradle')}
        finally:
            hook.unlink()
            print('Maven prior hook removed', flush=True)
            activated = (repo.parent / 'activated').is_file()
            print('Maven prior activation:', 'observed' if activated else 'unconfirmed', flush=True)
        if not activated:
            raise RuntimeError('Missing prior Gradle activation')


def check_inputs(sdk, prior):
    revision = subprocess.check_output(['git', '-C', sdk, 'rev-parse', 'HEAD'], text=True).strip()
    settings = sdk / 'packages/flutter_tools/gradle/settings.gradle.kts'
    wrapper = prior / 'android/gradle/wrapper/gradle-wrapper.properties'
    if (sha256(settings.read_bytes()).hexdigest() != SETTINGS
            or sha256(wrapper.read_bytes()).hexdigest() != WRAPPERS.get(revision)):
        raise ValueError('Unexpected prior build inputs')


if __name__ == '__main__':
    sdk = Path(sys.argv[1]).resolve(strict=True)
    check_inputs(sdk, Path.cwd())
    home = Path.home() / '.gradle'
    if home.is_symlink() or Path(os.environ.get('GRADLE_USER_HOME', home)) != home:
        raise ValueError('Unexpected Gradle home')
    with prior_build(home, sdk, os.environ['RUNNER_TEMP']) as extra:
        result = subprocess.run(sys.argv[2:], env={**os.environ, **extra})
        if result.returncode:
            sys.exit(result.returncode)
