#!/usr/bin/env python3
"""Small streaming reverse proxy that protects mistral.rs with NEXUS_API_KEY."""
import hmac
import http.client
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

API_KEY = os.environ["NEXUS_API_KEY"]
BACKEND_HOST = "127.0.0.1"
BACKEND_PORT = int(os.environ.get("MODEL_PORT", "8081"))
HOP_BY_HOP = {"connection", "keep-alive", "proxy-authenticate",
              "proxy-authorization", "te", "trailers", "transfer-encoding",
              "upgrade"}

class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_GET(self): self.forward()
    def do_POST(self): self.forward()
    def do_DELETE(self): self.forward()
    def do_OPTIONS(self): self.forward()

    def forward(self):
        supplied = self.headers.get("Authorization", "")
        expected = "Bearer " + API_KEY
        if not hmac.compare_digest(supplied, expected):
            body = b'{"error":{"message":"Unauthorized","type":"auth_error"}}'
            self.send_response(401)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(body)
            self.close_connection = True
            return

        length = int(self.headers.get("Content-Length", "0") or "0")
        payload = self.rfile.read(length) if length else None
        conn = http.client.HTTPConnection(BACKEND_HOST, BACKEND_PORT, timeout=3600)
        headers = {k: v for k, v in self.headers.items()
                   if k.lower() not in HOP_BY_HOP and k.lower() not in {"host", "authorization", "content-length"}}
        if payload is not None:
            headers["Content-Length"] = str(len(payload))
        try:
            conn.request(self.command, self.path, body=payload, headers=headers)
            response = conn.getresponse()
            self.send_response(response.status, response.reason)
            for key, value in response.getheaders():
                if key.lower() not in HOP_BY_HOP and key.lower() not in {"content-length", "server", "date"}:
                    self.send_header(key, value)
            if response.getheader("Content-Length") is not None:
                self.send_header("Content-Length", response.getheader("Content-Length"))
            self.send_header("Connection", "close")
            self.end_headers()
            while True:
                chunk = response.read1(65536)
                if not chunk:
                    break
                self.wfile.write(chunk)
                self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError):
            pass
        except Exception as exc:
            print(f"Proxy error: {exc}", flush=True)
            if not self.wfile.closed:
                try:
                    self.send_error(502, "Inference backend unavailable")
                except Exception:
                    pass
        finally:
            conn.close()
            self.close_connection = True

    def log_message(self, fmt, *args):
        print("AUTH-PROXY " + (fmt % args), flush=True)

ThreadingHTTPServer(("127.0.0.1", int(os.environ.get("PORT", "8080"))), Handler).serve_forever()
