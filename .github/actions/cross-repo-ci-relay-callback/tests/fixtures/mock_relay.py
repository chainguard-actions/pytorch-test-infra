#!/usr/bin/env python3
"""Local mock for the GitHub OIDC token endpoint and the CRCR relay server.

Usage: mock_relay.py <port> <record_dir>

GET  /health          -> 200 "ok"
GET  /token?...        -> {"value": "fake-oidc-token"}  (logged to token.log)
POST /callback         -> 200 {"status": "ok"}  or, for late reports,
                          {"status": "ok", "results": [{"result": "attached", ...}]}
POST /fail             -> 500 {"error": "boom"}
Every POST is appended as one JSON line to <record_dir>/requests.jsonl.
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(sys.argv[1])
RECORD_DIR = sys.argv[2]
os.makedirs(RECORD_DIR, exist_ok=True)


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        data = json.dumps(obj).encode() if not isinstance(obj, str) else obj.encode()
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
            with open(os.path.join(RECORD_DIR, "token.log"), "a") as f:
                f.write(self.path + "\n")
            self._send(200, {"value": "fake-oidc-token"})
            return
        self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        raw = self.rfile.read(length).decode()
        try:
            body = json.loads(raw)
        except Exception:
            body = raw
        record = {
            "path": self.path,
            "auth": self.headers.get("Authorization", ""),
            "content_type": self.headers.get("Content-Type", ""),
            "body": body,
        }
        with open(os.path.join(RECORD_DIR, "requests.jsonl"), "a") as f:
            f.write(json.dumps(record) + "\n")
        if self.path.startswith("/fail"):
            self._send(500, {"error": "boom"})
            return
        if isinstance(body, dict) and body.get("event_type") == "late-report":
            results = [
                {
                    "result": "attached",
                    "job_name": r.get("job_name"),
                    "delivery_id": r.get("delivery_id"),
                }
                for r in body.get("reports", [])
            ]
            self._send(200, {"status": "ok", "results": results})
            return
        self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock: " + (fmt % args) + "\n")


ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
