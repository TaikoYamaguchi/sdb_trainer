"""Loopback-only acceptance recorder and worker adapter for the joined test fixture."""
import json
import os
from pathlib import Path
from http.server import BaseHTTPRequestHandler, HTTPServer

from test_safety import require_test_target

require_test_target()
PORT = 21874
URL = f"http://127.0.0.1:{PORT}/v1/projects/u5/messages:send"
JOURNAL = Path("/tmp/u9-accepts.jsonl")


def send(message):
    from app.core.firebase import post_message
    return post_message(URL, "synthetic", message)


class Recorder(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        if self.path != "/v1/projects/u5/messages:send" or self.headers.get("Authorization") != "Bearer synthetic":
            self.send_error(400)
            return
        message = json.loads(self.rfile.read(int(self.headers["Content-Length"])))["message"]
        with JOURNAL.open("a") as log:
            print(json.dumps({"token": message["token"], "accepted": True}), file=log, flush=True)
        body = b'{"name":"projects/u5/messages/observed"}'
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    if JOURNAL.exists():
        raise RuntimeError("receiver journal already exists")
    with HTTPServer(("127.0.0.1", PORT), Recorder) as http:
        JOURNAL.touch(exist_ok=False)
        http.serve_forever()
elif os.environ.get("U9_WORKER_OBSERVER") == "1":
    from app.core import firebase
    firebase.send_message = send
