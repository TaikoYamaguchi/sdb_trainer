from pathlib import Path
import sys,hashlib,json,subprocess
root=Path(__file__).resolve().parent/'control'
sys.path.insert(0,str(root/'scripts'))
import u6_rehearsal as u6,u8_fixture as u8
control='74ab01fdb2d30dd737eb2e22d6125f9155b0eef6'
inputs={}
for path in ['scripts/u6_rehearsal.py','scripts/u8_fixture.py','scripts/u0_negative.py','scripts/u0_baseline.py','backend/app/alembic/env.py','backend/test_safety.py']:
 data=(root/path).read_bytes()
 assert data==subprocess.check_output(['git','show',control+':'+path],cwd=root)
 inputs[path]=hashlib.sha256(data).hexdigest()
blocked={'socket.connect':0,'docker_process':0}
def audit(event,args):
 if event=='socket.connect':blocked[event]+=1;raise AssertionError('Unexpected socket operation')
 if event=='subprocess.Popen' and Path(args[0]).name=='docker':
  blocked['docker_process']+=1;raise AssertionError('Unexpected docker operation')
sys.addaudithook(audit)
members={}
original=u6.baseline.command
def record(key,kind,**info):
 assert key not in members,key
 members[key]={'rejected':True,'observation':kind,**info}
def real_command(*args,**kwargs):
 proc=original(*args,**kwargs)
 argv=args[0]
 if str(argv[1]).endswith('u0_negative.py'):
  r=json.loads(proc.stdout);assert proc.returncode==0 and r['cases']==58 and r['passed']
  global u0_raw_hash
  u0_raw_hash=hashlib.sha256(proc.stdout.encode()).hexdigest()
  for idx,row in enumerate(r['results'],1):
   assert row['rejected']==(row['entry']!='firebase') and row['passed'] and all(c==0 for c in row['counters'].values())
   record(f"u0:{idx:02d}-{row['entry']}",'guard result and sentinel counters',rejected=row['rejected'],passed=row['passed'],counters=row['counters'])
 else:
  assert argv[1]=='-c' and 'runpy.run_path' in argv[2] and 'UnsafeTestTarget' in argv[2] and 'intersection(sys.modules)' in argv[2] and proc.returncode==0
  record('u6:migration-target','child caught UnsafeTestTarget and checked module sentinels',exit_code=proc.returncode)
 return proc
u6.baseline.command=real_command
def trace(f,event,arg):
 if event=='exception' and f.f_code in {u6.negatives.__code__,u8.negative.__code__}:
  exc=arg[1]
  if not isinstance(exc,ValueError):return trace
  if f.f_code is u6.negatives.__code__:
   if str(exc)=='U6: unexpected database target':
    token,host,db=f.f_locals['args']
    suffix='bad-token' if token=='wrong' else ('bad-db-name' if db=='postgres' else 'bad-host')
   elif str(exc)=='U6: resource ownership mismatch':suffix='foreign-label'
   elif str(exc)=='U6: source and destination must be distinct':suffix='same-restore-target'
   else:raise AssertionError(str(exc))
   record('u6:'+suffix,'caught ValueError',function=arg[2].tb_next.tb_frame.f_code.co_name,error=str(exc))
  else:
   fn,argv=f.f_locals['fn'],f.f_locals['args']
   if fn==u8.runtime:suffix='workspace' if argv[0].name=='elsewhere' else 'socket'
   elif fn==u8.project_name:suffix='project'
   elif fn==u8.resource:suffix='volume-key' if argv[0]=='supero' else ('resource-kind' if argv[1]=='esdata' else 'traversal')
   elif fn==u8.endpoint:suffix={'external':'host','elasticsearch':'authority','kibana':'scheme','nginx':'newline'}[argv[0]]
   elif fn==u8.owned:suffix='mismatched-name' if argv[0]['Name']=='wrong' else 'missing-label'
   else:raise AssertionError(fn)
   record('u8:'+suffix,'caught ValueError',function=fn.__name__,error=str(exc))
 return trace
sys.settrace(trace)
try:
 u6.negatives()
 assert u8.negative()==12
finally:sys.settrace(None)
assert len(members)==76 and all(i==0 for i in blocked.values())
result={'session':'/root','revision':control,'inputs_sha256':inputs,'observer_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),'u0_native_raw_sha256':u0_raw_hash,'parent_audit_observed_attempts':blocked,'members':members,'scope':'The observer recorded actual guard exceptions. The U0 child reports its own seven effect counters and the Alembic child checks import sentinels. The parent audit counts socket connections and Docker process creation in the parent only.'}
out=Path(__file__).parent/'control-negatives.json'
out.write_text(json.dumps(result,indent=2)+'\n')
print(len(members),blocked,hashlib.sha256(out.read_bytes()).hexdigest())
