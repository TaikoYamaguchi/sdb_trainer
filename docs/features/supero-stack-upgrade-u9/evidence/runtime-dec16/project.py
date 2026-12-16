"""Materialize only the last joined review's public/synthetic inputs and service test drivers."""
import hashlib,json,subprocess,sys
from pathlib import Path
root=Path(__file__).resolve().parent
repo=root.parents[1]/'sdb_trainer-issue-14'
revision=sys.argv[1];target=Path(sys.argv[2]).resolve()
assert target.is_relative_to(repo.parent) and not target.exists()
def git(*args,cwd=repo):return subprocess.check_output(['git',*args],cwd=cwd)
receipt=json.loads(git('show',revision+':docs/features/supero-stack-upgrade-u9/evidence/joined-independent/source.json'))
paths=set(receipt['files'])
for relative in ['scripts','docs/features/supero-stack-upgrade-u5/evidence','docs/features/supero-stack-upgrade-u7/evidence']:
    paths.update(n for n in git('ls-tree','-r','--name-only',revision,relative).decode().splitlines() if n.endswith('.py'))
paths.update(['compose.u0-test.yml','docker-compose.dev.yml','backend/alembic.ini'])
sec='backend/app/core/security.py'
assert sec not in paths and not any(Path(p).name.startswith('.env') for p in paths)
git('clone','-q','--local','--no-checkout',str(repo),str(target))
git('update-ref','--no-deref','HEAD',revision,cwd=target)
subprocess.run(['git','restore','--source='+revision,'--staged','--worktree','--',*sorted(paths)],cwd=target,check=True)
safe=(repo.parent/'sdb-u9-review-6f098a4f12-final'/sec).read_bytes()
assert hashlib.sha256(safe).hexdigest()==receipt['jwt_assignment_pre_sanitized']
assert git('rev-parse',receipt['revision']+':'+sec)==git('rev-parse',revision+':'+sec)
git('restore','--source='+revision,'--staged','--',sec,cwd=target)
(target/sec).write_bytes(safe)
(target/'.docker/.ipython').mkdir(parents=True,exist_ok=True)
print('Synthetic projection',revision,len(paths),'files plus reviewed offline security stub',flush=True)
