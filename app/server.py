"""Small counter API. SQLite lives on the mounted volume."""

import json
import os
import sqlite3
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

DB = Path(os.environ.get("COUNTER_DB", "/data/counter.sqlite3"))


def connect():
    return sqlite3.connect(DB, timeout=10)


def initialize():
    DB.parent.mkdir(parents=True, exist_ok=True)
    with connect() as db:
        db.execute("CREATE TABLE IF NOT EXISTS counter (id INTEGER PRIMARY KEY CHECK (id=1), value INTEGER NOT NULL)")
        db.execute("INSERT OR IGNORE INTO counter VALUES (1, 0)")


class Handler(BaseHTTPRequestHandler):
    def respond(self, status, payload):
        body = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def count(self, increment=False):
        with connect() as db:
            if increment:
                db.execute("UPDATE counter SET value=value+1 WHERE id=1")
            return db.execute("SELECT value FROM counter WHERE id=1").fetchone()[0]

    def do_GET(self):
        try:
            if self.path == "/health":
                self.count()
                self.respond(200, {"status": "ok"})
            elif self.path == "/":
                self.respond(200, {"count": self.count()})
            else:
                self.respond(404, {"error": "not found"})
        except sqlite3.Error:
            self.respond(503, {"error": "storage unavailable"})

    def do_POST(self):
        if self.path != "/increment":
            self.respond(404, {"error": "not found"})
            return
        try:
            self.respond(200, {"count": self.count(increment=True)})
        except sqlite3.Error:
            self.respond(503, {"error": "storage unavailable"})


if __name__ == "__main__":
    initialize()
    ThreadingHTTPServer(("0.0.0.0", int(os.environ.get("PORT", "8080"))), Handler).serve_forever()
