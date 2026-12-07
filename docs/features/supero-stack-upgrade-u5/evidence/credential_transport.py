"""Exercise the installed credential and HTTP APIs with a generated in-memory identity."""
import json
import sys

import jwt
from http.server import BaseHTTPRequestHandler, HTTPServer
from threading import Thread
from urllib.parse import parse_qs

from test_safety import require_test_target
require_test_target()
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from firebase_admin import credentials
from google.auth.transport.requests import Request
from app.core.firebase import post_message


file_accesses = []


def observe(event, args):
    if event == "open" and isinstance(args[0], str) and args[0].lower().endswith(
            ("serviceaccountkey.json", "application_default_credentials.json", "/credentials.json")):
        file_accesses.append(args[0])
        raise AssertionError("Unexpected credential file access")


sys.addaudithook(observe)


class Receiver(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        content = self.rfile.read(int(self.headers["Content-Length"]))
        if self.path == "/token":
            self.server.oauth += 1
            parsed = parse_qs(content.decode())
            assert parsed["grant_type"] == ["urn:ietf:params:oauth:grant-type:jwt-bearer"]
            claims = jwt.decode(parsed["assertion"][0], ephemeral.public_key(), algorithms=["RS256"],
                                audience="https://oauth2.googleapis.com/token")
            assert claims["iss"] == "fixture@u5.invalid"
            assert "https://www.googleapis.com/auth/cloud-platform" in claims["scope"].split()
            code = 503 if self.server.oauth == 1 else 200
            body = ({"error":"temporarily_unavailable"} if code == 503 else
                    {"access_token":"synthetic","expires_in":3600,"token_type":"Bearer"})
        else:
            assert self.path == "/v1/projects/u5/messages:send"
            assert self.headers["Authorization"] == "Bearer synthetic"
            assert json.loads(content)["message"]["token"] == "installation"
            self.server.sends += 1
            code, body = 401, {}
        raw = json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type","application/json")
        self.send_header("Content-Length",str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)


with HTTPServer(("127.0.0.1",0), Receiver) as receiver:
    receiver.oauth = receiver.sends = 0
    Thread(target=receiver.serve_forever,daemon=True).start()
    try:
        root = f"http://127.0.0.1:{receiver.server_port}"
        ephemeral = rsa.generate_private_key(public_exponent=65537,key_size=2048)
        info = dict(type="service_account",project_id="u5",client_email="fixture@u5.invalid",
                    private_key=ephemeral.private_bytes(serialization.Encoding.PEM,
                        serialization.PrivateFormat.PKCS8,serialization.NoEncryption()).decode(),
                    token_uri=root+"/token")
        identity = credentials.Certificate(info)
        credential = identity.get_credential()
        credential.refresh(Request())
        result = post_message(f"{root}/v1/projects/{identity.project_id}/messages:send",credential.token,
                              {"token":"installation","notification":{"title":"synthetic","body":"fixture"}})
        assert (receiver.oauth,receiver.sends,result.outcome,result.reason) == (2,1,"retryable","http_401")
        assert not file_accesses
        print(json.dumps(dict(signed_claims_verified=True,oauth_posts=receiver.oauth,send_posts=receiver.sends,
                              outcome=result.outcome,reason=result.reason,credential_files_opened=len(file_accesses))))
    finally:
        receiver.shutdown()
