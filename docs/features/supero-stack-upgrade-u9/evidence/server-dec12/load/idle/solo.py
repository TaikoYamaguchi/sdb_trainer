from pathlib import Path
import hashlib,json,os,sys,subprocess,tarfile
j=Path(__file__).resolve().parent; w=j.parents[1]/'sdb-u9-server-test-b81e03a4';s=j.parent/'u9-server-cutoff-b81e03a4'; vm=j.parents[1]/'.u8-41ebbedff1';g=j.parent/'u9-server-graph-review-b81e03a4'
assert vm.resolve()==vm and w.resolve()==w and (j/'joined.log').read_text().endswith('vm-stop 0\n')
env={'HOME':os.environ['HOME'],'PATH':os.environ['PATH'],'LANG':'C','TMPDIR':str(vm/'tmp'),'COLIMA_HOME':str(vm/'c'),'LIMA_HOME':str(vm/'l'),'DOCKER_CONFIG':str(vm/'cli'),'XDG_CACHE_HOME':str(vm/'cache'),'PYTHONDONTWRITEBYTECODE':'1'}
cli=['docker','--config',str(vm/'cli'),'--host','unix://'+str(vm/'c/u8/docker.sock')]
def run(*args,cwd=w,data=None):return subprocess.check_output(args,cwd=cwd,input=data,env=env)
def read(*args):return run(*cli,*args).decode().strip()
def empty(label):
 q={'containers':read('ps','-aq').splitlines(),'volumes':read('volume','ls','-q').splitlines(),'networks':sorted(read('network','ls','--format','{{.Name}}').splitlines())}
 (j/('solo-'+label+'.json')).write_text(json.dumps(q)+'\n')
 assert q==dict(containers=[],volumes=[],networks=['bridge','host','none'])
for n in ('u6','u8'):print(run(sys.executable,'-B','scripts/'+n+'_rehearsal.py','negative').decode(),flush=True)
assert run('git','rev-parse','HEAD').decode().strip()=='be749c730fe6ea5362d7f6afa63599ca679515c6'
try:
 run('colima','start','u8','--activate=false','--ssh-agent=false','--ssh-config=false',cwd=vm/'share')
 assert read('info','--format','{{.Name}} {{.OSType}} {{.Architecture}}')=='colima-u8 linux aarch64'
 empty('before')
 bindings=json.loads((g/'scan-bindings.json').read_bytes()); archive=g/'before-image.tar'
 assert hashlib.file_digest(archive.open('rb'),'sha256').hexdigest()=='350db62902aff225715531b5828913b3dd163c33c88b34c6f23f58e58d4d3f04'
 loaded=read('image','load','-i',str(archive))
 assert loaded=='Loaded image ID: '+bindings['before']['saved_OCI_arm64_manifest']
 result={}
 for side,data in bindings.items():
  pin=data['saved_OCI_arm64_manifest'];inv=json.loads((s/('installed-'+side+'.json')).read_bytes())
  assert data['source']==inv['image_id'] and len(data['matched_layers'])==12
  assert json.loads(read('image','inspect',pin,'--format','{{json .RootFS.Layers}}'))==data['matched_layers']
  raw=run(*cli,'run','--rm','--pull=never','--network','none','--read-only','--cap-drop=ALL','--security-opt','no-new-privileges','-e','PYTHONDONTWRITEBYTECODE=1','-i','--entrypoint','python',pin,'-',data=(s/'installed.py').read_bytes())
  assert all(inv[k]==v for k,v in json.loads(raw).items())
  result[side]=dict(image=pin,index=data['source'],layers=data['matched_layers'],inventory_sha256=hashlib.sha256(raw).hexdigest())
 (j/'solo-bindings.json').write_text(json.dumps(result,indent=2)+'\n')
 subprocess.run([sys.executable,'-B',j/'solo-run.py',w],env=env,cwd=w,check=True)
finally:
 try:empty('after')
 finally:run('colima','stop','u8',cwd=vm/'share')
print('stopped',flush=True)
