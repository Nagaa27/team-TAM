import os
import threading
from pathlib import Path

from arduino.app_utils import App, Bridge
from dotenv import load_dotenv

from http_service import create_server


load_dotenv(Path(__file__).with_name(".env"))


def process_value(_name, value):
    return Bridge.call("process_demo_value", value, timeout=5)


server = create_server(
    ("0.0.0.0", int(os.environ.get("PORT", "8081"))),
    os.environ.get("DEVICE_API_TOKEN", ""),
    process_value,
)
threading.Thread(target=server.serve_forever, daemon=True).start()
print("UNO Q demo API listening on port", server.server_port, flush=True)
App.run()