import hmac
import json
from http.server import BaseHTTPRequestHandler, HTTPServer

from pipeline import PipelineError, analyze


def create_server(address, token, process_value, generate=None):
    if not token:
        raise ValueError("DEVICE_API_TOKEN is required")

    class Handler(BaseHTTPRequestHandler):
        def send_json(self, status, data):
            encoded = json.dumps(data, ensure_ascii=False).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(encoded)))
            self.end_headers()
            self.wfile.write(encoded)

        def log_message(self, _format, *_args):
            return

        def do_GET(self):
            if self.path == "/api/health":
                self.send_json(200, {"status": "ok", "mode": "DEMO"})
            else:
                self.send_json(404, {"status": "error", "error_code": "NOT_FOUND"})

        def do_POST(self):
            if self.path != "/api/analyze":
                self.send_json(404, {"status": "error", "error_code": "NOT_FOUND"})
                return
            supplied = self.headers.get("X-Device-Token", "")
            if not hmac.compare_digest(supplied.encode("utf-8"), token.encode("utf-8")):
                self.send_json(401, {"status": "error", "error_code": "UNAUTHORIZED"})
                return
            try:
                length = int(self.headers.get("Content-Length", "0"))
                if length < 1 or length > 16384:
                    raise ValueError("Invalid body size")
                payload = json.loads(self.rfile.read(length))
            except (ValueError, UnicodeDecodeError):
                self.send_json(400, {"status": "error", "error_code": "INVALID_JSON"})
                return
            try:
                options = {"generate": generate} if generate is not None else {}
                result = analyze(payload, process_value, **options)
                self.send_json(200, result)
            except PipelineError as error:
                self.send_json(error.status, {"status": "error", "error_code": error.code})

    return HTTPServer(address, Handler)