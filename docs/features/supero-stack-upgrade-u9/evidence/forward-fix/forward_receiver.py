"""Per-cohort loopback receiver with a host-observable post-write journal."""
import json
from pathlib import Path
import secrets
import sys
from threading import Lock
from http.server import ThreadingHTTPServer

lab = Path(__file__).resolve().parents[3] / "supero-stack-upgrade-u2/evidence/android-rehearsal"
sys.path.insert(0, str(lab))
import receiver as prior
from product_receiver import ACCOUNT, Product


class Forward(Product):
    restore_modes = {"forward-write", "forward-read"}
    marker = "u9-" + secrets.token_hex(8)
    journal = {"creates": 0, "edits": 0, "attempts": 0}
    lock = Lock()

    def do_GET(self):
        if self.path == "/lab/marker":
            return self.reply(200, self.marker)
        if self.path == "/lab/snapshot":
            with self.lock:
                return self.reply(200, {**self.journal, "marker": self.marker, "workout": prior.stored})
        super().do_GET()

    def do_POST(self):
        if self.path != "/api/workoutcreate":
            return super().do_POST()
        with self.lock:
            self.journal["attempts"] += 1
            empty = prior.stored is None
            super().do_POST()
            if empty and prior.stored is not None:
                self.journal["creates"] += 1

    def do_PUT(self):
        with self.lock:
            self.journal["attempts"] += 1
            if self.path != "/api/workout" or prior.mode.read_text().strip() != "forward-write":
                return self.reply(409, {})
            if not prior.stored or self.journal["edits"]:
                return self.reply(409, {})
            body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
            rows = json.loads(body["routinedatas"])
            expected = json.loads(prior.stored["routinedatas"])
            expected[0]["name"] = self.marker
            if rows != expected or body["user_email"] != ACCOUNT or body["id"] != prior.stored["id"]:
                return self.reply(422, {})
            prior.stored = {**prior.stored, "routinedatas": body["routinedatas"]}
            self.journal["edits"] += 1
            self.reply(200, prior.stored)


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", 19127), Forward).serve_forever()
