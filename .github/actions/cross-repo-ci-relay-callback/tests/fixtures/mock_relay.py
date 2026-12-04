#!/usr/bin/env python3
"""Local stand-in for the OIDC token endpoint and the CRCR relay callback.

Usage: mock_relay.py PORT OUTDIR

  GET  /token?...      -> {"value": "fake-oidc-jwt"}  (records query to OUTDIR/token_query)
  POST /callback       -> 200, records body to OUTDIR/requests/N.json and
                          the Authorization header to OUTDIR/requests/N.auth
                          late-report bodies get one "attached" result per report
  POST /fail           -> 500 {"error": "boom"} (body still recorded)
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(sys.argv[1])
OUT = sys.argv[2]
REQ_DIR = os.path.join(OUT, "requests")
os.makedirs(REQ_DIR, exist_ok=True)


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
            self._send(200, {"ok": True})
            return
        if self.path.startswith("/token"):
            with open(os.path.join(OUT, "token_query"), "w") as f:
                f.write(self.path)
            self._send(200, {"value": "fake-oidc-jwt"})
            return
        self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0") or "0")
        body = self.rfile.read(length).decode()
        n = len([p for p in os.listdir(REQ_DIR) if p.endswith(".json")]) + 1
        with open(os.path.join(REQ_DIR, f"{n}.json"), "w") as f:
            f.write(body)
        with open(os.path.join(REQ_DIR, f"{n}.auth"), "w") as f:
            f.write(self.headers.get("Authorization", ""))
        with open(os.path.join(REQ_DIR, f"{n}.path"), "w") as f:
            f.write(self.path)
        if self.path.startswith("/fail"):
            self._send(500, {"error": "boom"})
            return
        try:
            payload = json.loads(body)
        except Exception:
            payload = {}
        if isinstance(payload, dict) and payload.get("event_type") == "late-report":
            results = [
                {
                    "result": "attached",
                    "job_name": r.get("job_name"),
                    "delivery_id": r.get("delivery_id"),
                }
                for r in payload.get("reports", [])
            ]
            self._send(200, {"status": "ok", "results": results})
            return
        self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock_relay: " + (fmt % args) + "\n")


HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
