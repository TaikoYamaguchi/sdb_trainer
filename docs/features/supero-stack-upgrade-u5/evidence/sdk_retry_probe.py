"""Run in the package-only container with --network none."""
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from importlib.metadata import version
from threading import Thread
from types import SimpleNamespace

from firebase_admin import messaging
from google.auth.credentials import AnonymousCredentials


class Receiver(BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def do_POST(self):
        body = self.rfile.read(int(self.headers["Content-Length"]))
        self.server.receipts.append(json.loads(body))
        if len(self.server.receipts) == 1:
            self.close_connection = True
            return
        data = b'{"name":"synthetic-acceptance-2"}'
        self.send_response(200)
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)


with HTTPServer(("127.0.0.1", 0), Receiver) as server:
    server.receipts = []
    thread = Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        app = SimpleNamespace(project_id="synthetic", options={"httpTimeout": 2},
                              credential=SimpleNamespace(get_credential=AnonymousCredentials))
        service = messaging._MessagingService(app)
        service._fcm_url = f"http://127.0.0.1:{server.server_port}/messages:send"
        result = service.send(messaging.Message(token="synthetic-token",
                              notification=messaging.Notification(title="synthetic")))
        assert len(server.receipts) == 2 and server.receipts[0] == server.receipts[1]
        assert result == "synthetic-acceptance-2"
        print(json.dumps(dict(firebase_admin=version("firebase-admin"), send_calls=1,
                              accepted_posts=len(server.receipts), same_payload=True,
                              response=result), indent=2))
    finally:
        server.shutdown()
        thread.join()
