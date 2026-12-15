#!/usr/bin/env python3
"""Local stand-in for the OIDC token endpoint and the CRCR relay server.

Usage: mock_relay.py PORT OUTDIR

  GET  /health          -> 200 "ok"
  GET  /token?...       -> 200 {"value": "fake-oidc-jwt"}  (logs query + auth to OUTDIR/token_requests.log)
  POST /callback        -> 200 {"status": "ok"}             (body saved to OUTDIR/request-N.json)
  POST /late            -> 200 {"status": "ok", "results": [attached per report]}
  POST /fail            -> 500 {"error": "boom"}
Every POST also appends its Authorization header to OUTDIR/auth.log.
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(sys.argv[1])
OUTDIR = sys.argv[2]
os.makedirs(OUTDIR, exist_ok=True)
COUNTER = {"n": 0}


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, body):
        data = body.encode() if isinstance(body, str) else json.dumps(body).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path.startswith("/health"):
            self._send(200, "ok")
            return
        if self.path.startswith("/token"):
            with open(os.path.join(OUTDIR, "token_requests.log"), "a") as f:
                f.write(f"{self.path} auth={self.headers.get('Authorization', '')}\n")
            self._send(200, {"value": "fake-oidc-jwt"})
            return
        self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0") or "0")
        body = self.rfile.read(length).decode()
        COUNTER["n"] += 1
        with open(os.path.join(OUTDIR, f"request-{COUNTER['n']}.json"), "w") as f:
            f.write(body)
        with open(os.path.join(OUTDIR, "auth.log"), "a") as f:
            f.write(f"{self.path} {self.headers.get('Authorization', '')}\n")
        if self.path.startswith("/fail"):
            self._send(500, {"error": "boom"})
            return
        if self.path.startswith("/late"):
            try:
                reports = json.loads(body).get("reports", [])
            except Exception:
                reports = []
            results = [
                {
                    "result": "attached",
                    "job_name": r.get("job_name"),
                    "delivery_id": r.get("delivery_id"),
                }
                for r in reports
            ]
            self._send(200, {"status": "ok", "results": results})
            return
        self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stdout.write("mock: " + (fmt % args) + "\n")
        sys.stdout.flush()


HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
