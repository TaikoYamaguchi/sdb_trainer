"""Verify every source file in the vendored storage dependency before Android compilation."""
from pathlib import Path
import hashlib
import json
import sys

source = Path(__file__).resolve().parents[2] / 'third_party/flutter_secure_storage'
expected = json.loads((Path(__file__).with_name('storage-sources.json')).read_text())['files']
def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def inventory(root):
    # Pub and Gradle may generate these directories after the initial clean verification.
    generated = {'.dart_tool', '.gradle', 'build'}
    files = {}
    for path in root.rglob('*'):
        name = path.relative_to(root)
        if name.parts[0] in generated or name.parts[:2] in [('android', '.gradle'), ('android', 'build')]:
            continue
        if path.is_symlink():
            raise ValueError(f'Unexpected link: {name}')
        if path.is_file():
            files[name.as_posix()] = digest(path)
    return files

actual = inventory(source)
bad = [name for name in sorted(set(actual) | set(expected)) if actual.get(name) != expected.get(name)]
if bad:
    raise SystemExit('Storage dependency integrity mismatch: ' + ', '.join(bad))
print(f'Verified {len(actual)} local storage source files')
