from pathlib import Path
import contextlib,hashlib,json,os,struct,subprocess,threading,zlib
from http.server import ThreadingHTTPServer,BaseHTTPRequestHandler
from email.parser import BytesParser
from email.policy import default

base=Path(__file__).resolve().parent
app=base/'work/flutter'
def png(color):
 def chunk(t,data):
  return struct.pack('!I',len(data))+t+data+struct.pack('!I',zlib.crc32(t+data)&0xffffffff)
 return b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('!IIBBBBB',1,1,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(bytes([0,*color])))+chunk(b'IEND',b'')
original=app/'test/original-poster.png'; replacement=app/'test/replacement-poster.png'
original.write_bytes(png([30,60,90]));replacement.write_bytes(png([120,100,80]))
expected=hashlib.sha256(replacement.read_bytes()).hexdigest()
events=[]; program={}
class Handler(BaseHTTPRequestHandler):
 def log_message(self,*args): pass
 def reply(self, code, value):
  body=json.dumps(value).encode()
  self.send_response(code);self.send_header('Content-Type','application/json');self.send_header('Content-Length',str(len(body)));self.end_headers();self.wfile.write(body)
 def do_GET(self):
  events.append(dict(method='GET',path=self.path)); self.reply(503,{}) if sum(e['method']=='GET' for e in events)==1 else self.reply(200,[program] if program else [])
 def do_POST(self):
  body=self.rfile.read(int(self.headers.get('Content-Length',0)));event=dict(method='POST',path=self.path);events.append(event)
  if self.path=='/api/famouscreate':
   program.update(json.loads(body));program['id']=71;original.unlink();self.reply(200,program);return
  if self.path=='/api/temp/famousimages/71':
   parsed=BytesParser(policy=default).parsebytes(b'Content-Type: '+self.headers['Content-Type'].encode()+b'\r\n\r\n'+body)
   parts=list(parsed.iter_parts())
   event['parts']=[dict(field=p.get_param('name',header='content-disposition'),filename=p.get_filename(),mime=p.get_content_type(),sha256=hashlib.sha256(p.get_payload(decode=True)).hexdigest()) for p in parts]
   event['bearer_matches_synthetic_owner']=self.headers.get('Authorization')=='Bearer fixture'
   if len(parts)!=1 or event['parts'][0]['sha256']!=expected or not event['bearer_matches_synthetic_owner']: self.reply(422,{});return
   program['image']='loopback-poster.png';self.reply(200,program);return
  self.reply(404,{})
with ThreadingHTTPServer(('127.0.0.1',0),Handler) as server:
 endpoint=app/'lib/localhost.dart'
 orig=endpoint.read_text()
 endpoint.write_text("class LocalHost { static String getLocalHost() => 'http://127.0.0.1:%d'; }\n" % server.server_port)
 srv=threading.Thread(target=server.serve_forever,daemon=True);srv.start()
 try:
  with (base/'poster.log').open('w') as f:
   run=subprocess.run([str(base/'run.sh'),'test','--no-pub','--reporter','expanded','test/independent_program_repair_test.dart'],cwd=base,stdout=f,stderr=subprocess.STDOUT,timeout=90)
 finally:
  endpoint.write_text(orig)
  server.shutdown();srv.join()
  (base/'requests.json').write_text(json.dumps({'expected_replacement_sha256':expected,'events':events},indent=2)+'\n')
posts=[(e['method'],e['path']) for e in events if e['method']=='POST']
if [e['path'] for e in events if e['method']=='GET']!=['/api/famous','/api/famous']: raise SystemExit(1)
if run.returncode or posts != [('POST','/api/famouscreate'),('POST','/api/temp/famousimages/71')]: raise SystemExit(1)
