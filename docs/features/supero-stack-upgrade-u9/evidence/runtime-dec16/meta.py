import json,hashlib,urllib.request,concurrent.futures,pathlib,re
d=pathlib.Path('../u9-g7-47ba51')
o=json.load(open(d/'official.json'))
o={re.sub("[-_.]+","-",k.lower()):v for k,v in o.items()}
def get(u):
 for attempt in range(3):
  try:return urllib.request.urlopen(u,timeout=45).read()
  except Exception:
   if attempt==2:raise
def read(p):
 n,_,v=p.partition('==')
 ref='https://pypi.org/pypi/'+n+('/'+v if v else '')+'/json'
 raw=get(ref)
 obj=json.loads(raw);i=obj['info'];v=i['version']
 if n in ('setuptools','wheel'):names=[x['filename'] for x in obj['urls'] if x['filename'].endswith('none-any.whl')]
 else:
  p=re.sub("[-_.]+","-",p.lower());assert p in o,p
  f=o[p]['selected'];names=[f]
  assert o[p]['archives'][f]['sha256']==next(x['digests']['sha256'] for x in obj['urls'] if x['filename']==f)
  if 'aarch64' in f:
   alt=f.replace('aarch64','x86_64')
   if not any(x['filename']==alt for x in obj['urls']):
    opts=[x['filename'] for x in obj['urls'] if 'x86_64' in x['filename'] and 'manylinux' in x['filename'] and x['filename'].split('manylinux')[0]==f.split('manylinux')[0]]
    print(n,opts,flush=True);alt=sorted(opts)[-1]
   names.append(alt)
 files={x['filename']:x['digests']['sha256'] for x in obj['urls'] if x['filename'] in names and not x['yanked']}
 assert len(files)==len(names) and files
 return n+'=='+v,dict(url=ref,sha256=hashlib.sha256(raw).hexdigest(),license=i.get('license_expression') or str(i.get('license'))[:100],files=files,advisories=[x['id'] for x in obj['vulnerabilities'] if not x['withdrawn']])
with concurrent.futures.ThreadPoolExecutor(6) as pool:
 res=dict(pool.map(read,[p for p in json.load(open(d/'after-image.json'))['packages'] if not p.startswith('pip==')]+['setuptools','wheel']))
print([p for p in res if p.startswith(('setuptools','wheel','packaging'))],[(n,x['advisories']) for n,x in res.items() if x['advisories']])
json.dump(res,open('metadata.json','w'),indent=2)
