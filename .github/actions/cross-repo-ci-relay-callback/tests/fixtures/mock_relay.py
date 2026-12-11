#!/usr/bin/env python3
"""Local test double for the OIDC token endpoint and the CRCR relay callback.

Usage: mock_relay.py PORT RECORD_FILE

  GET  /health          -> 200 "ok"
  GET  /token?...       -> {"value": "fake-oidc-token-for-tests"}  (core.getIDToken)
  POST /callback        -> 200, records the request (one JSON line per request)
  POST /fail            -> 500, records the request
Late reports (event_type == "late-report") are answered with one "attached"
result per report.
"""
import json
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(sys.argv[1])
RECORD = sys.argv[2]
TOKEN = "fake-oidc-token-for-tests"


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        data = json.dumps(obj).encode() if not isinstance(obj, bytes) else obj
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path.startswith("/health"):
            self._send(200, b"ok")
        elif self.path.startswith("/token"):
            with open(RECORD + ".token", "a") as f:
                f.write(json.dumps({"path": self.path,
                                    "auth": self.headers.get("Authorization", "")}) + "\n")
            self._send(200, {"value": TOKEN})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0") or "0")
        raw = self.rfile.read(length).decode("utf-8", "replace")
        try:
            body = json.loads(raw)
        except ValueError:
            body = raw
        with open(RECORD, "a") as f:
            f.write(json.dumps({
                "path": self.path,
                "auth": self.headers.get("Authorization", ""),
                "content_type": self.headers.get("Content-Type", ""),
                "body": body,
            }) + "\n")
        if self.path.startswith("/fail"):
            self._send(500, {"error": "simulated relay failure"})
            return
        if isinstance(body, dict) and body.get("event_type") == "late-report":
            results = [
                {"result": "attached",
                 "job_name": r.get("job_name"),
                 "delivery_id": r.get("delivery_id")}
                for r in body.get("reports", [])
            ]
            self._send(200, {"status": "ok", "results": results})
            return
        self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock-relay: " + (fmt % args) + "\n")


ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
