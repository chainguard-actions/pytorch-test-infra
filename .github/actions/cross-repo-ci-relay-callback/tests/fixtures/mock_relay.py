#!/usr/bin/env python3
"""Local stand-in for the OIDC token endpoint and the CRCR relay server.

Usage: mock_relay.py PORT OUTDIR

GET  /token...   -> {"value": "fake-oidc-jwt"} (what core.getIDToken expects);
                    each request path is appended to OUTDIR/token-requests.log
GET  /health     -> 200
POST /fail...    -> records the request, answers HTTP 500
POST anything    -> records the request to OUTDIR/req-N.json and answers 200.
                    Late reports get a "results" array: "invalid" for a report
                    whose job_name is "make-invalid", "attached" otherwise.
"""
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(sys.argv[1])
OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
COUNT = 0


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, obj):
        data = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path.startswith("/token"):
            with open(os.path.join(OUT, "token-requests.log"), "a") as f:
                f.write(self.path + "\n")
            self._send(200, {"value": "fake-oidc-jwt"})
        elif self.path.startswith("/health"):
            self._send(200, {"ok": True})
        else:
            self._send(404, {"error": "not found"})

    def do_POST(self):
        global COUNT
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length).decode()
        COUNT += 1
        try:
            body = json.loads(raw) if raw else None
        except json.JSONDecodeError:
            body = {"_unparsed": raw}
        record = {
            "path": self.path,
            "authorization": self.headers.get("Authorization", ""),
            "content_type": self.headers.get("Content-Type", ""),
            "body": body,
        }
        with open(os.path.join(OUT, f"req-{COUNT}.json"), "w") as f:
            json.dump(record, f, indent=2)
        if self.path.startswith("/fail"):
            self._send(500, {"error": "mock relay failure"})
            return
        payload = body if isinstance(body, dict) else {}
        if payload.get("event_type") == "late-report":
            results = []
            for r in payload.get("reports", []):
                bad = r.get("job_name") == "make-invalid"
                results.append(
                    {
                        "job_name": r.get("job_name"),
                        "delivery_id": r.get("delivery_id"),
                        "result": "invalid" if bad else "attached",
                        "detail": "mock invalid report" if bad else None,
                    }
                )
            self._send(200, {"status": "ok", "results": results})
            return
        self._send(200, {"status": "ok"})

    def log_message(self, fmt, *args):
        sys.stderr.write((fmt % args) + "\n")


HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
