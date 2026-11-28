import json
import threading
import unittest
from urllib.error import HTTPError
from urllib.request import Request, urlopen

from http_service import create_server
from test_pipeline import PAYLOAD


class HTTPTests(unittest.TestCase):
    def setUp(self):
        self.server = create_server(
            ("127.0.0.1", 0), "test-token", lambda _, value: value,
            lambda _: '{"summary":"Simulasi", "next_step":"Periksa secara visual"}',
        )
        self.thread = threading.Thread(target=self.server.serve_forever)
        self.thread.start()
        self.url = "http://127.0.0.1:" + str(self.server.server_port)

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()
        self.thread.join()

    def test_post_returns_json(self):
        request = Request(self.url + "/api/analyze", data=json.dumps(PAYLOAD).encode(),
                          headers={"Content-Type": "application/json", "X-Device-Token": "test-token"})
        with urlopen(request) as response:
            result = json.load(response)
        self.assertEqual(result["request_id"], "demo-001")
        self.assertEqual(result["processed_telemetry"], PAYLOAD["sensor_telemetry"])

    def test_unauthorized_post_is_rejected(self):
        request = Request(self.url + "/api/analyze", data=b"{}")
        with self.assertRaises(HTTPError) as raised:
            urlopen(request)
        self.assertEqual(raised.exception.code, 401)
        raised.exception.close()


if __name__ == "__main__":
    unittest.main()