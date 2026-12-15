import os
import re
import ssl
import threading
import time
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

repo = "DaryaKlyukvina/devops-terraform-lab"
url = f"https://github.com/{repo}.git/info/refs?service=git-upload-pack"
snapshot = "github_fetch_success 0\n"
hits = 0


def refresh():
    global snapshot
    latest = ""
    while True:
        try:
            with urllib.request.urlopen(url, timeout=15, context=ssl.create_default_context()) as r:
                body = r.read(2000000)
            refs = re.findall(rb"([0-9a-f]{40}) refs/heads/([^\x00\n ]+)", body)
            sha = next(h for h, name in refs if name == b"main").decode()
            latest = (f'github_main_info{{repo="{repo}",sha="{sha[:12]}"}} 1\n'
                      f'github_branch_count {len(refs)}\n'
                      f'github_last_success_seconds {int(time.time())}\n')
            snapshot = "github_fetch_success 1\n" + latest
            print(repo, "main", sha, "branches", len(refs), flush=True)
        except Exception as exc:
            snapshot = "github_fetch_success 0\n" + latest
            print("GitHub fetch failed", exc, flush=True)
        time.sleep(30)


class Metrics(BaseHTTPRequestHandler):
    def do_GET(self):
        global hits
        if self.path == "/metrics":
            body = snapshot + f"lab_requests_total {hits}\n"
        elif self.path == "/demo":
            hits += 1
            body = f"{repo} | {os.uname().nodename} | requests: {hits}\n"
        else:
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; version=0.0.4; charset=utf-8")
        self.end_headers()
        self.wfile.write(body.encode())


threading.Thread(target=refresh, daemon=True).start()
ThreadingHTTPServer(("0.0.0.0", 8080), Metrics).serve_forever()
