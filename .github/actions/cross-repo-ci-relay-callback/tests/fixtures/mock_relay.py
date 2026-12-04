#!/usr/bin/env python3
"""Local stand-in for the GitHub OIDC token endpoint and the CRCR relay.

act provides no OIDC token service, so the test points
ACTIONS_ID_TOKEN_REQUEST_URL at this server, and passes a callback-url that
also points here.  Every POST is recorded to /tmp/relay-requests.jsonl so the
tests can assert on exactly what the action sent.
"""
import json
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

LOG = "/tmp/relay-requests.jsonl"
TOKEN = "fake-oidc-token-for-test"


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        data = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path.startswith("/oidc"):
            self._send(200, {"value": TOKEN})
        elif self.path.startswith("/health"):
            self._send(200, {"ok": True})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0) or 0)
        body = self.rfile.read(length).decode("utf-8", "replace")
        with open(LOG, "a") as f:
            f.write(
                json.dumps(
                    {
                        "path": self.path,
                        "auth": self.headers.get("Authorization", ""),
                        "body": body,
                    }
                )
                + "\n"
            )
        if self.path.startswith("/fail"):
            self._send(500, {"error": "simulated relay failure"})
            return
        try:
            parsed = json.loads(body)
        except ValueError:
            parsed = {}
        if isinstance(parsed, dict) and parsed.get("event_type") == "late-report":
            results = [
                {
                    "result": "attached",
                    "job_name": r.get("job_name"),
                    "delivery_id": r.get("delivery_id"),
                }
                for r in parsed.get("reports", [])
            ]
            self._send(200, {"status": "ok", "results": results})
        else:
            self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write("mock-relay: " + (fmt % args) + "\n")


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8765), Handler).serve_forever()
