from pathlib import Path
import json, re, sys, gzip, hashlib
def read(log):
    found=[]
    for line in Path(log).read_text().splitlines():
        line=line.strip()
        if not line.startswith(('error • ','warning • ','info • ')):continue
        sev,msg,location,code=line.split(' • ')
        path,row,col=location.rsplit(':',2)
        found.append([path,int(row),int(col),sev,code,msg])
    return sorted(found)
if __name__=='__main__':
    path=Path(sys.argv[2])
    path.write_bytes(gzip.compress((json.dumps(read(sys.argv[1]),ensure_ascii=False,separators=(',',':'))+'\n').encode(),mtime=0))
