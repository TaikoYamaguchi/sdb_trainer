"""Loopback-only synthetic account and workout receiver for the full-product update."""
import base64
from hashlib import sha256
import hmac
import json
from pathlib import Path
import sys
from http.server import ThreadingHTTPServer
from urllib.parse import parse_qs, unquote, urlsplit

ACCOUNT = 'prior7@example.invalid'

def encoded(data):
    return base64.urlsafe_b64encode(data).decode().rstrip('=')

def lab_token():
    # This receipt belongs only to this local receiver. No external signer or production identity.
    body = '.'.join(encoded(json.dumps(part, separators=(',', ':')).encode()) for part in (
        {'alg': 'HS256', 'typ': 'JWT'}, {'sub': ACCOUNT, 'iss': 'supero-offline-u2'}))
    return body + '.' + encoded(hmac.new(b'published-disposable-u2-lab-key', body.encode(), sha256).digest())

if __name__ == '__main__' and sys.argv[1:] == ['--fixture-token']:
    print(lab_token())
    sys.exit(0)

from receiver import Receiver

class Product(Receiver):
    restore_modes = {'product-restore', 'product-logout', 'product-after-retry'}

    def path_name(self):
        return unquote(urlsplit(self.path).path)

    def do_GET(self):
        path = self.path_name()
        if path in ['/api/history', '/api/historyallget', '/api/comments', '/api/users',
                    '/api/notification', '/api/famous', '/api/exercise/', '/api/interview',
                    '/api/history/'+ACCOUNT, '/api/historyFriends/'+ACCOUNT, '/api/friends/'+ACCOUNT]:
            self.reply(200, [])
        elif path == '/api/exercise/'+ACCOUNT:
            self.reply(200, {'id': 7, 'user_email': ACCOUNT, 'exercises': [
                dict(name=name, custom=False, goal=52.0, onerm=66.0, category='근력',
                     target=['다리'], image='', note='') for name in
                ['바벨 스쿼트', '바벨 데드리프트', '바벨 벤치 프레스', '가상 운동']
            ], 'date': '2026-01-03T12:00:00', 'modified_number': 0})
        else:
            super().do_GET()

    def do_POST(self):
        if self.path_name() == '/api/token':
            fields = parse_qs(self.rfile.read(int(self.headers['Content-Length'])).decode())
            if fields != {'username':[ACCOUNT], 'password':['synthetic']}:
                return self.reply(401, {})
            return self.reply(200, {'access_token':lab_token(), 'token_type':'bearer'})
        super().do_POST()

    def do_PATCH(self):
        if self.path_name() != '/api/user/'+ACCOUNT:
            return self.reply(404, {})
        if not hmac.compare_digest(self.headers.get('Authorization',''), 'Bearer '+lab_token()):
            return self.reply(401, {})
        mode = Path(sys.argv[1]).read_text().strip()
        if mode == 'product-expired': return self.reply(401, {})
        if mode == 'product-outage': return self.reply(503, {})
        if mode not in self.restore_modes:
            return self.reply(409, {})
        self.reply(200, dict(id=731, email=ACCOUNT, username='Synthetic', nickname='Synthetic',
            height=170.0, weight=66.0, height_unit='cm', weight_unit='kg', is_active=True,
            is_superuser=False, isMan=True, level=1, point=0, history_cnt=0,
            created_at='2026-01-03T12:00:00', like=[], liked=[], image='', dislike=[],
            disliked=[], selfIntroduce='', favor_exercise=[], body_stats=[]))

if __name__ == '__main__':
    ThreadingHTTPServer(('127.0.0.1',19127),Product).serve_forever()
