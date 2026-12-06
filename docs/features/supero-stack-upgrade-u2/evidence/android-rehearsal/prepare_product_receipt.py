"""Change only the expected synthetic test receipt in the prior application's two lab assertions."""
import hashlib
from pathlib import Path
import sys
from product_receiver import lab_token

root = Path(sys.argv[1]).resolve()
if root.name != 'prior' or not (root/'prior-inputs.json').is_file():
    raise SystemExit('Expected the prepared prior lab application')
for name, count in [('lib/main.dart',2),('lib/prior_restore.dart',1)]:
    path = root/name
    source = path.read_text()
    if source.count("'synthetic-session-7'") != count:
        raise SystemExit('Unexpected test fixture at '+name)
    path.write_text(source.replace("'synthetic-session-7'",repr(lab_token())))
    print(name,hashlib.sha256(path.read_bytes()).hexdigest())
