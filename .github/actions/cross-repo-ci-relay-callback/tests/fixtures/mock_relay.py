#!/usr/bin/env python3
"""Local stand-in for the CRCR relay server and the OIDC token endpoint.

Usage: mock_relay.py PORT MODE OUT_DIR

GET  /token...  -> {"value": "fake-oidc-jwt"}   (ACTIONS_ID_TOKEN_REQUEST_URL)
POST anything   -> records body + headers into OUT_DIR/request-N.{json,headers}
                   and answers according to MODE:
  ok            200 {"status": "ok"}
  late-ok       200 {"status": "ok", "results": [attached for every report]}
  late-invalid  200 {"status": "ok", "results": [invalid for every report]}
  error         500 {"error": "boom"}
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(sys.argv[1])
MODE = sys.argv[2]
OUT_DIR = sys.argv[3]
os.makedirs(OUT_DIR, exist_ok=True)
COUNTER = {"n": 0}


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
            with open(os.path.join(OUT_DIR, "token-request.headers"), "w") as f:
                f.write(str(self.headers))
            self._send(200, {"value": "fake-oidc-jwt"})
        elif self.path.startswith("/health"):
            self._send(200, {"ok": True})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length).decode()
        COUNTER["n"] += 1
        n = COUNTER["n"]
        with open(os.path.join(OUT_DIR, f"request-{n}.json"), "w") as f:
            f.write(raw)
        with open(os.path.join(OUT_DIR, f"request-{n}.headers"), "w") as f:
            f.write(f"PATH: {self.path}\n")
            f.write(str(self.headers))
        if MODE == "error":
            self._send(500, {"error": "boom"})
            return
        try:
            data = json.loads(raw)
        except Exception:
            data = {}
        if MODE in ("late-ok", "late-invalid"):
            result = "attached" if MODE == "late-ok" else "invalid"
            results = []
            for r in data.get("reports", []):
                results.append(
                    {
                        "result": result,
                        "job_name": r.get("job_name"),
                        "delivery_id": r.get("delivery_id"),
                        "detail": "bad report" if result == "invalid" else None,
                    }
                )
            self._send(200, {"status": "ok", "results": results})
            return
        self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock_relay: " + (fmt % args) + "\n")


HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
