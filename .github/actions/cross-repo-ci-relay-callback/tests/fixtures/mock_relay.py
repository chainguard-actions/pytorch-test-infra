#!/usr/bin/env python3
"""Local stand-in for the GitHub OIDC token endpoint and the CRCR relay.

Usage: mock_relay.py <record_dir>

Binds an ephemeral port on 127.0.0.1 and writes it to <record_dir>/port.
  GET  /health          -> 200 "ok"
  GET  /token?...       -> {"value": "mock-oidc-token-abc123"}  (OIDC endpoint)
  POST /callback        -> 200, records the request
  POST /fail            -> 500, records the request
Each POST is recorded as <record_dir>/req-<n>.json with path, auth and body.
"""

import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

RECORD_DIR = sys.argv[1]
OIDC_TOKEN = "mock-oidc-token-abc123"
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
        elif self.path.startswith("/token"):
            with open(os.path.join(RECORD_DIR, "token-requests.log"), "a") as f:
                f.write(self.path + "\n")
            self._send(200, {"value": OIDC_TOKEN})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length).decode()
        COUNTER["n"] += 1
        try:
            body = json.loads(raw)
        except ValueError:
            body = raw
        record = {
            "path": self.path,
            "auth": self.headers.get("Authorization", ""),
            "content_type": self.headers.get("Content-Type", ""),
            "body": body,
        }
        with open(os.path.join(RECORD_DIR, f"req-{COUNTER['n']}.json"), "w") as f:
            json.dump(record, f, indent=2)

        if self.path.startswith("/fail"):
            self._send(500, {"error": "mock relay failure"})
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
        sys.stderr.write("mock-relay: " + (fmt % args) + "\n")


def main():
    os.makedirs(RECORD_DIR, exist_ok=True)
    server = HTTPServer(("127.0.0.1", 0), Handler)
    with open(os.path.join(RECORD_DIR, "port"), "w") as f:
        f.write(str(server.server_address[1]))
    server.serve_forever()


if __name__ == "__main__":
    main()
