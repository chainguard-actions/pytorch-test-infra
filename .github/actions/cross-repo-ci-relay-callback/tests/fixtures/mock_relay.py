#!/usr/bin/env python3
"""Local stand-in for the OIDC token endpoint and the CRCR relay callback.

GET  /token...  -> {"value": "fake-oidc-jwt"}   (what core.getIDToken expects)
GET  /health    -> {"ok": true}
POST /fail...   -> HTTP 500 (to exercise the error path)
POST anything   -> records the body/auth header, answers 200. For a late
                   report it answers "attached" for each report it got.

Usage: mock_relay.py OUT_DIR   (binds a free port, writes it to OUT_DIR/port)
"""
import json
import os
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

OUT_DIR = sys.argv[1]
os.makedirs(OUT_DIR, exist_ok=True)
_counter = [0]
_lock = threading.Lock()


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path.startswith("/token"):
            with open(os.path.join(OUT_DIR, "token-requests.log"), "a") as f:
                f.write(self.path + "\n")
            self._send(200, {"value": "fake-oidc-jwt"})
        elif self.path.startswith("/health"):
            self._send(200, {"ok": True})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0") or "0")
        raw = self.rfile.read(length)
        with _lock:
            _counter[0] += 1
            n = _counter[0]
        with open(os.path.join(OUT_DIR, f"post-{n}.json"), "wb") as f:
            f.write(raw)
        with open(os.path.join(OUT_DIR, f"post-{n}.auth"), "w") as f:
            f.write(self.headers.get("Authorization", ""))
        with open(os.path.join(OUT_DIR, f"post-{n}.path"), "w") as f:
            f.write(self.path)
        if "/fail" in self.path:
            self._send(500, {"error": "mock relay failure"})
            return
        try:
            data = json.loads(raw)
        except Exception:
            data = {}
        if isinstance(data, dict) and data.get("event_type") == "late-report":
            results = [
                {
                    "result": "attached",
                    "job_name": r.get("job_name"),
                    "delivery_id": r.get("delivery_id"),
                }
                for r in data.get("reports", [])
            ]
            self._send(200, {"results": results})
        else:
            self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock-relay: " + (fmt % args) + "\n")


server = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
port_tmp = os.path.join(OUT_DIR, "port.tmp")
with open(port_tmp, "w") as f:
    f.write(str(server.server_address[1]))
os.rename(port_tmp, os.path.join(OUT_DIR, "port"))
server.serve_forever()
