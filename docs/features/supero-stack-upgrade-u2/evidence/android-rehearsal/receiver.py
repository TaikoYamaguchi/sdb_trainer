"""Loopback fixture for the isolated API 30 rehearsal."""
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import json
import sys
from urllib.parse import parse_qs, unquote

mode = Path(sys.argv[1]) if len(sys.argv) > 1 else None
account = "prior7@example.invalid"
stored = None

class Receiver(BaseHTTPRequestHandler):
    def reply(self, code, data):
        raw = json.dumps(data,ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def do_GET(self):
        if self.path == "/lab":
            self.reply(200,{"isolation":"u2-api30-loopback","mode":mode.read_text().strip()})
        elif self.path == "/api/notification":
            self.reply(200,[])
        elif self.path == "/api/version":
            self.reply(200,"0.9.1g")
        elif unquote(self.path) == "/api/workout/"+account and stored is not None:
            self.reply(200,stored)
        else:
            self.reply(404,{})

    def do_POST(self):
        global stored
        body=self.rfile.read(int(self.headers.get("Content-Length","0")))
        if self.path == "/api/token" and parse_qs(body.decode()) == {"username":[account],"password":["synthetic"]}:
            self.reply(200,{"access_token":"synthetic-session-7","token_type":"bearer"})
        elif self.path == "/api/workoutcreate":
            data=json.loads(body)
            if stored or data.get("user_email")!=account or not isinstance(data.get("routinedatas"),str):
                self.reply(409,{})
                return
            rows=json.loads(data["routinedatas"])
            if [s["weight"] for s in rows[0]["exercises"][0]["sets"]]!=[66,52]:
                self.reply(422,{})
                return
            stored=dict(data,id=731,date="2026-01-03T12:00:00")
            self.reply(200, stored)
        else:
            self.reply(404,{})

if __name__ == "__main__":
    HTTPServer(("127.0.0.1",19127),Receiver).serve_forever()
