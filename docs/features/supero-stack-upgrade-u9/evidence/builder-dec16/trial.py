import re,hashlib,sys,pathlib
d=pathlib.Path('.')
def load(name):
 s=pathlib.Path(name).read_text()
 wanted={p.split('/')[-1]:h for p,h in re.findall(r'^Filename: (.+)\nSHA256: (\w+)$',s,re.M)}
 got={p.replace('%3a',':'):h for h,p in re.findall(r'^(\w{64})  (\S+\.deb)$',s,re.M)}
 assert len(got)==len(wanted) and got and set(got.values())==set(wanted.values()),(len(got),len(wanted))
 for n,h in got.items():
  assert wanted[re.sub(r'_[0-9]+:', '_', n)]==h,n
 return sorted(x.strip().split(':')[0]+'='+x.split('=')[1] if ':' in x.split('=')[0] else x for x in s.splitlines() if re.fullmatch(r'[\w.+-]+(?::arm64)?=\S+',x))
pins=load('full3.log')
assert len(pins)==6,pins
src=(d/'control/backend/Dockerfile').read_text()
def install(pins):
 return 'RUN apt-get update -o APT::Update::Error-Mode=any && apt-get install -y --no-install-recommends --no-remove '+' '.join(pins)+' && rm -rf /var/lib/apt/lists/*\n'
(d/'full.dockerfile').write_text(src.replace('WORKDIR /build',install(pins)+'WORKDIR /build'))
load('slim4.log')
for name in ('slim4','full3'):
 s=pathlib.Path(name+'.log').read_text()
 items=re.findall(r'^Package: (\S+)\n(?:Source: .*\n)?Version: (\S+)\nArchitecture: (\S+)$',s,re.M)
 assert len(items)==len(re.findall(r'^(\w{64})  (\S+\.deb)$',s,re.M))
 pins={arch:{p+'='+v for p,v,a in items if a in ('all',arch)} for arch in ['arm64','amd64']}
 common=set.intersection(*pins.values())
 print(name,len(items),len(common),{k:sorted(v-common) for k,v in pins.items()})
 for arch,values in pins.items():
  (d/(name+'-'+arch+'.pins')).write_text('\n'.join(sorted(values))+'\n')
