#!/usr/bin/env python3
"""Local mock for the GitHub OIDC token endpoint and the CRCR relay callback.

act does not provide an OIDC token endpoint, so the action's
core.getIDToken() call needs ACTIONS_ID_TOKEN_REQUEST_URL pointed somewhere.
This server answers:
  GET  /token...   -> {"value": "mock-oidc-token"}
  GET  /health     -> 200 ok
  POST anything    -> records the request under /tmp/mock/requests/<n>.json
                      and replies with the configured status code / body.

Usage: mock_server.py PORT [STATUS_CODE] [RESPONSE_BODY_FILE]
"""
import json
import os
import sys
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(sys.argv[1])
CODE = int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2] else 200
BODY_FILE = sys.argv[3] if len(sys.argv) > 3 and sys.argv[3] else ""
OUT = "/tmp/mock/requests"
LOCK = threading.Lock()

os.makedirs(OUT, exist_ok=True)


def response_body() -> bytes:
    if BODY_FILE:
        with open(BODY_FILE, "rb") as f:
            return f.read()
    return b'{"status": "ok"}'


class Handler(BaseHTTPRequestHandler):
    def _send(self, code: int, body: bytes) -> None:
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):  # noqa: N802
        if self.path.startswith("/token"):
            with open("/tmp/mock/token-requests.log", "a") as f:
                f.write(self.path + " " + str(self.headers.get("Authorization")) + "\n")
            self._send(200, json.dumps({"value": "mock-oidc-token"}).encode())
        elif self.path.startswith("/health"):
            self._send(200, b'{"ok": true}')
        else:
            self._send(404, b'{"error": "not found"}')

    def do_POST(self):  # noqa: N802
        length = int(self.headers.get("Content-Length", "0") or "0")
        raw = self.rfile.read(length).decode("utf-8", "replace")
        try:
            body = json.loads(raw)
        except json.JSONDecodeError:
            body = raw
        with LOCK:
            n = len(os.listdir(OUT)) + 1
            with open(os.path.join(OUT, f"{n:04d}.json"), "w") as f:
                json.dump(
                    {
                        "path": self.path,
                        "authorization": self.headers.get("Authorization"),
                        "content_type": self.headers.get("Content-Type"),
                        "body": body,
                    },
                    f,
                    indent=2,
                )
        self._send(CODE, response_body())

    def log_message(self, fmt, *args):
        sys.stderr.write("mock: " + (fmt % args) + "\n")


ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
