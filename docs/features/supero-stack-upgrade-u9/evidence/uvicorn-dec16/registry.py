import json,hashlib,io,zipfile,urllib.request as u,email,concurrent.futures as cf,subprocess
from pathlib import Path
h=lambda b:hashlib.sha256(b).hexdigest()
def get(url,p,data=None):
 req=u.Request(url,data=data,headers={'Content-Type':'application/json'} if data else {})
 raw=u.urlopen(req,timeout=30).read();Path(p).write_bytes(raw);return json.loads(raw)
def one(line):
 name,v=line.split('==');r=get('https://pypi.org/pypi/'+name+'/json',name+'.latest.json')
 return name,dict(current=v,published=r['info']['version'],url='https://pypi.org/pypi/'+name+'/json',sha256=h(Path(name+'.latest.json').read_bytes()))
with cf.ThreadPoolExecutor(6) as pool: direct=dict(pool.map(one,Path('control/backend/requirements.txt').read_text().splitlines()))
r={'direct':direct,'release':{},'wheels':{}}
for v,expected in [('0.57.0','b43db6f4fd31710c256e4f026f06c04a3a299e41941894a5ceba3b96c137e374'),('0.58.0','438461e63406d4d7688c70cfe5b83ac9bbb3dae0554e653fe4d154c64665603e')]:
 p='uvicorn-'+v; meta=get('https://pypi.org/pypi/uvicorn/'+v+'/json',p+'.json'); wheel,=[x for x in meta['urls'] if x['packagetype']=='bdist_wheel'];assert not wheel['yanked'] and wheel['url'].startswith('https://files.pythonhosted.org/')
 raw=u.urlopen(wheel['url'],timeout=30).read();assert h(raw)==expected==wheel['digests']['sha256'];Path(wheel['filename']).write_bytes(raw)
 z=zipfile.ZipFile(io.BytesIO(raw));m=z.read(p+'.dist-info/METADATA');msg=email.message_from_bytes(m);lic=z.read(p+'.dist-info/licenses/LICENSE.md')
 r['wheels'][v]=dict(url=wheel['url'],sha256=h(raw),uploaded=wheel['upload_time_iso_8601'],metadata=h(m),python=msg['Requires-Python'],requirements=msg.get_all('Requires-Dist'),license=msg['License-Expression'],license_sha256=h(lic),classifiers=msg.get_all('Classifier'),vulnerabilities=meta['vulnerabilities'])
r['release']=json.loads(subprocess.check_output(['gh','api','repos/Kludex/uvicorn/releases/tags/0.58.0','--jq','{html_url,published_at,tag_name,prerelease,draft,body}']))
Path('registry.json').write_text(json.dumps(r,indent=2)+'\n')
for v in r['wheels']:
 q={'package':{'name':'uvicorn','ecosystem':'PyPI'},'version':v}
 get('https://api.osv.dev/v1/query','osv-'+v+'.json',json.dumps(q).encode())
