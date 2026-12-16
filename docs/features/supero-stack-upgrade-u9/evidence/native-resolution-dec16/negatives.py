"""Mutate private copies only. Require refusal at the intended checksum, before output."""
from pathlib import Path
import subprocess
import sys
import tempfile

if not __debug__:
    sys.exit('Assertions required')

cache = Path(sys.argv[1])
driver = Path(__file__).with_name('reconcile.py')
with tempfile.TemporaryDirectory() as folder:
    isolated = Path(folder)
    for name in ['17003325542.zip', '17003929454.zip', '17004451405.zip', '17004860671.zip', '153434398697.log']:
        (isolated/name).write_bytes((cache/name).read_bytes())
    command = [sys.executable, '-B', str(driver), str(isolated)]
    assert subprocess.check_output(command) == driver.with_name('crosswalk.json').read_bytes()
    for name, guard in [('17004451405.zip', "sha(data) == artifact['archive_sha256']"),
                        ('153434398697.log', "sha(log) == job['log']['sha256']")]:
        path = isolated / name
        raw = path.read_bytes()
        path.write_bytes(raw[:-1] + bytes([raw[-1] ^ 1]))
        result = subprocess.run(command, capture_output=True)
        assert result.returncode == 1 and not result.stdout
        assert guard.encode() in result.stderr and b'AssertionError' in result.stderr
        print(name, 'same-length tamper refused')
        path.write_bytes(raw)
    result = subprocess.run([sys.executable, '-O', *command[1:]], capture_output=True)
    assert result.returncode == 1 and not result.stdout and result.stderr == b'Assertions required\n'
    print('disabled assertions refused')
