#!/usr/bin/env python3
"""Local stand-in for the CRCR relay server and the Actions OIDC token endpoint.

Usage: mock_relay.py PORT OUTDIR

GET  /health            -> 200 {"ok": true}
GET  /token?...         -> OIDC token endpoint used by core.getIDToken()
POST /fail/...          -> 500 (simulates a relay error)
POST /late-invalid/...  -> 200 with every late report answered "invalid"
POST anything else      -> 200; late reports are answered "attached"

Every POST is recorded to OUTDIR/req-N.json (path, auth header, parsed body).
Token requests are appended to OUTDIR/token-requests.log.
"""
import json
import os
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(sys.argv[1])
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)

LOCK = threading.Lock()
COUNTER = [0]


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        data = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path.startswith("/health"):
            return self._send(200, {"ok": True})
        if self.path.startswith("/token"):
            auth = self.headers.get("Authorization", "")
            with LOCK:
                with open(os.path.join(OUT, "token-requests.log"), "a") as f:
                    f.write(json.dumps({"path": self.path, "auth": auth}) + "\n")
            if auth != "Bearer mock-request-token":
                return self._send(401, {"error": "bad request token"})
            return self._send(200, {"value": "mock-oidc-token-xyz"})
        return self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0) or 0)
        raw = self.rfile.read(length).decode("utf-8", "replace")
        try:
            body = json.loads(raw)
        except Exception:
            body = None
        with LOCK:
            COUNTER[0] += 1
            n = COUNTER[0]
            with open(os.path.join(OUT, "req-%d.json" % n), "w") as f:
                json.dump(
                    {
                        "path": self.path,
                        "auth": self.headers.get("Authorization", ""),
                        "content_type": self.headers.get("Content-Type", ""),
                        "body": body,
                        "raw": raw,
                    },
                    f,
                )
        if self.path.startswith("/fail"):
            return self._send(500, {"error": "mock relay failure"})
        if isinstance(body, dict) and body.get("event_type") == "late-report":
            result = "invalid" if self.path.startswith("/late-invalid") else "attached"
            results = [
                {
                    "result": result,
                    "job_name": r.get("job_name"),
                    "delivery_id": r.get("delivery_id"),
                    "detail": "mock invalid" if result == "invalid" else None,
                }
                for r in body.get("reports", [])
                if isinstance(r, dict)
            ]
            return self._send(200, {"status": "ok", "results": results})
        return self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock_relay: " + (fmt % args) + "\n")


ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
