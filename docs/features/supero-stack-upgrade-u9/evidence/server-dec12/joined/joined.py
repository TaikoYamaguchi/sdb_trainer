from pathlib import Path
import json,sys,os,subprocess,hashlib,tarfile
j=Path(__file__).resolve().parent;pj=j.parents[1];s=j.parent/'u9-server-cutoff-b81e03a4'
w=pj/'sdb-u9-server-test-b81e03a4';vm=pj/'.u8-41ebbedff1'
assert vm.resolve()==vm and vm==Path((s/'joined-vm-path').read_text())
env={'HOME':os.environ['HOME'],'PATH':os.environ['PATH'],'LANG':'C','TMPDIR':str(vm/'tmp'),'COLIMA_HOME':str(vm/'c'),'LIMA_HOME':str(vm/'l'),'DOCKER_CONFIG':str(vm/'cli'),'XDG_CACHE_HOME':str(vm/'cache'),'PYTHONDONTWRITEBYTECODE':'1'}
assert subprocess.check_output(['git','rev-parse','HEAD'],cwd=w,text=True).strip()=='be749c730fe6ea5362d7f6afa63599ca679515c6'
def run(label,args,cwd=w):
 with (j/(label+'.log')).open('wb') as f:r=subprocess.run(args,cwd=cwd,env=env,stdout=f,stderr=subprocess.STDOUT)
 print(label,r.returncode,flush=True);r.check_returncode()
for n in ['u6','u8']:run('joined-'+n,[sys.executable,'-B','scripts/'+n+'_rehearsal.py','negative'])
raw=(w/'scripts/u9_stack.py').read_bytes();assert hashlib.sha256(raw).hexdigest()=='52a05283bff6561a3d0589b33fceb17764da74bc82ecf1daacb979f71ce29c0f'
src=raw.decode()
a=src.index('            service["build"]');b=src.index('        for name, service in elk',a)
src=src[:a]+'            service["image"] = PIN\n'+src[b:]
src=src.replace('build_flag = "--build" if stage == "full" else "--no-build"','build_flag = "--no-build"')
src=src.replace('image = pg.prepare(stage / "build")','''image = PIN
        (stage / "build").mkdir()
        base.stage(stage / "build/context")
        shutil.copyfile(REPO / "backend/alembic.ini", stage / "build/context/alembic.ini")''')
src=src.replace('            f.launch(receipt)','''            require(receipt["build_context_sha256"]=="03c30a15d45b8cc6322fc8adc4b5cb767c56c3bf9e60969f95580f6efe358c1d","wrong source")
            f.launch(receipt)
            services={}
            for name,cid in f.ids.items():
                c=base.inspect("container",cid)
                services[name]=dict(id=cid,image=c["Image"],health=c["State"]["Health"]["Status"],networks=list(c["NetworkSettings"]["Networks"]),ports=c["HostConfig"]["PortBindings"],privileged=c["HostConfig"]["Privileged"],mounts=[[m.get("Name"),m["Destination"],m["RW"]] for m in c["Mounts"] if m["Type"]=="volume"])
            net=base.inspect("network",f.network)
            require(set(net["Containers"])==set(f.ids.values()) and net["Internal"],"wrong network")
            require(services["worker"]["image"]==services["backend"]["image"]==PIN,"incorrect live images")
            receipt["observed"]=dict(services=services,network=f.network,internal=net["Internal"],members=sorted(net["Containers"]),network_id=net["Id"])''')
src=src.replace('            wanted = [item','            receipt["journal"]=dict(worker=f.ids["worker"],rows=[json.loads(x) for x in lines])\n            wanted = [item')
def sha(path):return hashlib.file_digest(path.open('rb'),'sha256').hexdigest()
tar=j.parent/'u9-server-graph-review-b81e03a4/after-image.tar'
assert sha(tar)=='80e3d84dd2d2e24472dacbbea8961b6d0b1979ecf9c74257a4d35d02775d5675'
with tarfile.open(tar) as f:
 desc=json.load(f.extractfile('manifest.json'))[0];cfg=f.extractfile(desc['Config']).read()
 config='sha256:'+hashlib.sha256(cfg).hexdigest();layers=json.loads(cfg)['rootfs']['diff_ids']
assert subprocess.check_output(['docker','context','inspect','colima','--format','{{.Endpoints.docker.Host}}'],text=True).strip()=='unix:///Users/chanwook.lee/.colima/default/docker.sock'
iid=json.loads((s/'installed-after.json').read_bytes())['image_id']
assert json.loads(subprocess.check_output(['docker','--context','colima','image','inspect',iid,'--format','{{json .RootFS.Layers}}']))==layers
cli=['docker','--config',str(vm/'cli'),'--host','unix://'+str(vm/'c/u8/docker.sock')]
def read(*args):return subprocess.check_output([*cli,*args],env=env,cwd=w,text=True).strip()
def empty(label):
 a=dict(containers=read('ps','-aq').splitlines(),volumes=read('volume','ls','-q').splitlines(),networks=sorted(read('network','ls','--format','{{.Name}}').splitlines()))
 (j/(label+'.json')).write_text(json.dumps(a)+'\n')
 assert a==dict(containers=[],volumes=[],networks=['bridge','host','none'])
try:
 run('vm-start',['colima','start','u8','--activate=false','--ssh-agent=false','--ssh-config=false'],vm/'share')
 assert read('info','--format','{{.Name}} {{.OSType}} {{.Architecture}}')=='colima-u8 linux aarch64'
 empty('before')
 run('load-image',cli+['image','load','-i',str(tar)])
 manifest='sha256:2dabc50a9c051396d8743f8083c9e1258dca8b366722cdf33391ee65e1e4e8e8'
 with tarfile.open(tar) as f:
  payload=f.extractfile('blobs/sha256/'+manifest[7:]).read()
  assert 'sha256:'+hashlib.sha256(payload).hexdigest()==manifest and json.loads(payload)['config']['digest']==config
 assert (j/'load-image.log').read_text().strip()=='Loaded image ID: '+manifest
 pin=read('image','inspect',manifest,'--format','{{.Id}}')
 assert json.loads(read('image','inspect',pin,'--format','{{json .RootFS.Layers}}'))==layers
 raw_inventory=subprocess.check_output([*cli,'run','--rm','--pull=never','--network','none','--read-only','--cap-drop=ALL','--security-opt','no-new-privileges','-e','PYTHONDONTWRITEBYTECODE=1','-i','--entrypoint','python',pin,'-'],env=env,cwd=w,input=(s/'installed.py').read_bytes())
 inv=json.loads(raw_inventory);frozen=json.loads((s/'installed-after.json').read_bytes());assert all(frozen[k]==v for k,v in inv.items())
 (j/'joined-image.json').write_text(json.dumps(dict(index=iid,archive=sha(tar),config=config,loaded=pin,layers=layers,installed_sha256=sha(s/'installed-after.json'),inventory_sha256=hashlib.sha256(raw_inventory).hexdigest(),distributions=len(inv['distributions'])),indent=2)+'\n')
 code='import sys\nfrom pathlib import Path\nsys.path.insert(0,str(Path.cwd()/"scripts"))\nPIN='+repr(pin)+'\n'+src
 (j/'joined-run.py').write_text(code)
 run('joined-run',[sys.executable,'-B',j/'joined-run.py',str(vm)])
finally:
 try:empty('after')
 finally:run('vm-stop',['colima','stop','u8'],vm/'share')
