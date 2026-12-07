import json
from pathlib import Path
import sys
cwd=Path.cwd()
sys.path.insert(0,str(cwd/"scripts"))
import u0_baseline as b
folder=Path(__file__).resolve().parent
token=json.loads((folder/"backlog-prepare.json").read_text())["token"]
assert all(code==0 for code in json.loads((folder/"backlog-baseline.json").read_text())["results"].values())
b.endpoint()
b.resource_check(token,require_runner=True)
runner=b.identities(token)[1][-1]
b.command(b.DOCKER+["exec",runner,"mkdir","/tmp/u5-backlog"])
for name,target in (("backlog.py","/app/backlog.py"),("sitecustomize.py","/tmp/u5-backlog/sitecustomize.py")):
    b.command(b.DOCKER+["cp",str(folder/name),runner+":"+target])
proc=b.command(b.DOCKER+["exec",runner,"python","backlog.py"],check=False)
if proc.returncode:
    print(proc.stdout[-3000:],file=sys.stderr)
    sys.exit(proc.returncode)
b.resource_check(token,require_runner=True)
print(json.dumps(dict(token=token,result=json.loads(proc.stdout.splitlines()[-1])),indent=2))
