"""Inside a guarded disposable runner shared only with its own worker projection."""
import json
import os
import sys
import time
from http.server import ThreadingHTTPServer
from pathlib import Path

from test_safety import require_test_target
require_test_target()
from fastapi.testclient import TestClient
from app.main import app
from product_matrix import Receiver, create_events, snapshot


class Recorder(Receiver):
    def do_POST(self):
        raw = self.rfile.read(int(self.headers["Content-Length"]))
        message = json.loads(raw)["message"]
        prefix = message["token"].removesuffix("follower")
        row = dict(token=message["token"], time=time.monotonic(), utc=time.time(), accepted=True)
        journal = Path("/tmp/u5-overlay-effects")
        existing = journal.read_text().splitlines() if journal.exists() else []
        with journal.open("a") as f:
            f.write(json.dumps(row) + "\n")
        if prefix.endswith("amb") and not any(json.loads(s)["token"] == row["token"] for s in existing):
            time.sleep(20)  # observer accepted; old child must die before durable success
        body = b'{"name":"projects/u5/messages/overlay"}'
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        try:
            self.wfile.write(body)
        except BrokenPipeError:
            pass


if sys.argv[1] == "serve":
    with ThreadingHTTPServer(("127.0.0.1", 21874), Recorder) as server:
        server.serve_forever()
elif sys.argv[1] == "produce":
    with TestClient(app) as client:
        print(json.dumps(create_events(client, sys.argv[2], [["ok"],None,None])))
else:
    print(json.dumps(snapshot()))
