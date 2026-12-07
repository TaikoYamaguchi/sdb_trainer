"""Internal-only upstream used to observe the proxy's request and 60 s read timeout."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import time


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/api/wait":
            time.sleep(65)
            return
        payload = json.dumps(dict(path=self.path,host=self.headers["X-Forwarded-Host"],
                                  server=self.headers["X-Forwarded-Server"],scheme=self.headers["X-Forwarded-Proto"],
                                  real=self.headers["X-Real-IP"],forwarded=self.headers["X-Forwarded-For"])).encode()
        self.send_response(200)
        self.end_headers()
        self.wfile.write(payload)


ThreadingHTTPServer(("0.0.0.0",8888), Handler).serve_forever()
