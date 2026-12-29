import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit


RESPONSES = {
    "/healthz": {"status": "ok"},
    "/hello": {"message": "Hello, world!", "platform": "OKE"},
}


class HelloHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_json(include_body=True)

    def do_HEAD(self):
        self.send_json(include_body=False)

    def send_json(self, *, include_body):
        try:
            payload = RESPONSES.get(urlsplit(self.path).path)
        except ValueError:
            payload = None

        status = 200
        if payload is None:
            status = 404
            payload = {"error": "not found"}

        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        if include_body:
            self.wfile.write(body)


if __name__ == "__main__":
    address = os.getenv("BIND_ADDRESS", "0.0.0.0")
    port = int(os.getenv("PORT", "8080"))
    with ThreadingHTTPServer((address, port), HelloHandler) as server:
        server.serve_forever()
