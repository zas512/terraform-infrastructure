import importlib.util
import tempfile
import threading
import unittest
import urllib.request
import urllib.error
import json
from pathlib import Path
from http.server import ThreadingHTTPServer

spec = importlib.util.spec_from_file_location("app", Path(__file__).resolve().parents[1] / "app/server.py")
app = importlib.util.module_from_spec(spec)
spec.loader.exec_module(app)


class CounterTest(unittest.TestCase):
    def test_counter_and_recovery(self):
        with tempfile.TemporaryDirectory() as tmp:
            app.DB = Path(tmp) / "counter.sqlite3"
            app.initialize()
            server = ThreadingHTTPServer(("127.0.0.1", 0), app.Handler)
            thread = threading.Thread(target=server.serve_forever, daemon=True)
            thread.start()
            url = f"http://127.0.0.1:{server.server_port}"

            def request(path, method="GET"):
                with urllib.request.urlopen(urllib.request.Request(url + path, method=method), timeout=3) as response:
                    return json.load(response)

            try:
                self.assertEqual(request("/health"), {"status": "ok"})
                initial = request("/")["count"]
                self.assertEqual(request("/increment", "POST")["count"], initial + 1)
                app.initialize()
                self.assertEqual(request("/")["count"], initial + 1)
                # Point the app to a nonexistent directory: healthy HTTP alone is not enough.
                original_db = app.DB
                app.DB = Path(tmp) / "missing" / "counter.sqlite3"
                with self.assertRaises(urllib.error.HTTPError) as exc:
                    request("/health")
                self.assertEqual(exc.exception.code, 503)
                app.DB = original_db
                self.assertEqual(request("/health"), {"status": "ok"})
            finally:
                server.shutdown()
                server.server_close()
                thread.join()


if __name__ == "__main__":
    unittest.main()
