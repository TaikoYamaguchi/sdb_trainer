"""Observe the unchanged negative functions. Never invoke a runtime mode."""
from contextlib import redirect_stdout
import json
from pathlib import Path
import sys

if not __debug__:
    sys.exit("Assertions required")

sys.path.insert(0, str(Path('scripts').resolve()))
import u6_rehearsal as u6
import u8_fixture as u8

events = []
attempts = {'socket.connect': 0, 'docker_process': 0}


def audit(event, args):
    if event == 'socket.connect':
        attempts[event] += 1
        raise RuntimeError('Unexpected socket')
    if event == 'subprocess.Popen' and Path(args[0]).name == 'docker':
        attempts['docker_process'] += 1
        raise RuntimeError('Unexpected Docker command')


def observe(frame, event, arg):
    parent = frame.f_back
    if not parent or parent.f_code not in (u6.negatives.__code__, u8.negative.__code__):
        return
    if event == 'exception' and arg[0] is ValueError:
        events.append(dict(function=frame.f_code.co_name, error=str(arg[1]),
                           observation='caught ValueError', rejected=True))
    if event == 'return' and frame.f_code == u6.baseline.command.__code__:
        assert arg.returncode == 0
        if arg.args[1] == '-c':
            assert 'except UnsafeTestTarget' in arg.args[2]
            events.append(dict(rejected=True, exit_code=arg.returncode,
                               observation='child caught UnsafeTestTarget and checked module sentinels'))
        else:
            assert json.loads(arg.stdout) == json.loads(Path(__file__).with_name('u0.json').read_bytes())
    return observe


sys.addaudithook(audit)
sys.settrace(observe)
try:
    with redirect_stdout(sys.stderr):
        u6.negatives()
        assert u8.negative() == 12
finally:
    sys.settrace(None)
names = ('u6:bad-host u6:bad-db-name u6:bad-token u6:foreign-label u6:migration-target '
         'u6:same-restore-target u8:workspace u8:socket u8:project u8:volume-key u8:resource-kind '
         'u8:traversal u8:host u8:authority u8:scheme u8:newline u8:missing-label u8:mismatched-name')
print(json.dumps(dict(members=dict(zip(names.split(), events, strict=True)),
                      parent_audit_observed_attempts=attempts), indent=2))
