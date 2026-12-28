#!/usr/bin/env python3
"""Run the v1.1 browser regression suite in headless Chrome.

Usage: python3 tests/run_tests.py
Set CHROME_PATH if Chrome/Chromium is not in a standard location.
"""

from __future__ import annotations

import functools
import html
import http.server
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def find_chrome() -> str | None:
    candidates = [
        os.environ.get("CHROME_PATH"),
        "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
        "/Applications/Chromium.app/Contents/MacOS/Chromium",
        shutil.which("google-chrome"),
        shutil.which("google-chrome-stable"),
        shutil.which("chromium"),
        shutil.which("chromium-browser"),
    ]
    return next((c for c in candidates if c and Path(c).exists()), None)


def main() -> int:
    chrome = find_chrome()
    if not chrome:
        print("Chrome/Chromium not found. Set CHROME_PATH to a browser executable.", file=sys.stderr)
        return 2

    class QuietHandler(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *_args):
            pass

    handler = functools.partial(QuietHandler, directory=str(ROOT))
    httpd = http.server.ThreadingHTTPServer(("127.0.0.1", 0), handler)
    port = httpd.server_address[1]
    thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    thread.start()
    profile = tempfile.mkdtemp(prefix="savetoday-tests-")
    try:
        url = f"http://127.0.0.1:{port}/tests/v11.test.html"
        cmd = [
            chrome,
            "--headless=new",
            "--no-sandbox",
            "--disable-gpu",
            "--disable-dev-shm-usage",
            "--user-data-dir=" + profile,
            "--virtual-time-budget=20000",
            "--dump-dom",
            url,
        ]
        try:
            run = subprocess.run(cmd, capture_output=True, text=True, timeout=120)
            dom = run.stdout
        except subprocess.TimeoutExpired as exc:
            dom = exc.stdout or ""
            if isinstance(dom, bytes):
                dom = dom.decode("utf-8", "replace")

        match = re.search(r'<h1 id="status"[^>]*>([^<]+)</h1>', dom)
        status = match.group(1).strip() if match else "NO STATUS"
        print("STATUS:", status)
        out = re.search(r'<pre id="out">(.*?)</pre>', dom, re.S)
        out_text = html.unescape(re.sub(r"<[^>]+>", "", out.group(1))) if out else ""
        lines = re.findall(r"^(?:PASS|FAIL)  .+$", out_text, re.M)
        for line in lines:
            print(line[:500])
        done = re.search(r"DONE (\d+) passed, 0 failed", status)
        if not done or len(lines) != int(done.group(1)):
            if not lines:
                print(dom[:3000], file=sys.stderr)
            return 1
        print(f"OK: {done.group(1)} browser tests passed.")
        return 0
    finally:
        httpd.shutdown()
        try:
            shutil.rmtree(profile)
        except OSError:
            pass


if __name__ == "__main__":
    raise SystemExit(main())
