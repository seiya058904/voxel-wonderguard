"""Record the actual WebGL programs in the staged game with a fresh Chrome.
The collector is served in memory only. No browser data ships in the site.
"""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import gzip
import hashlib
import re
import json
import os
import secrets
import shutil
import subprocess
import tempfile
import threading
import time

base = Path(__file__).resolve().parents[1]
site = base / "build/site"
token = secrets.token_hex(24)
collector = (base / "tools/collect_programs.js").read_text(encoding="utf8").replace("@@TOKEN@@", token)
html = (site / "index.html").read_text(encoding="utf8")
html = re.sub(r'const programURL="[^"]*"', 'const programURL=""', html)
page = html.replace('<script src="index.js', '<script>\n' + collector + '\n</script><script src="index.js').encode()
done = threading.Event()
captures = []


class Capture(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        if self.path != "/collect":
            return super().do_GET()
        self.send_response(200)
        self.send_header("Content-Type", "text/html;charset=UTF-8")
        self.send_header("Content-Length", str(len(page)))
        self.end_headers()
        self.wfile.write(page)

    def do_POST(self):
        size = int(self.headers.get("Content-Length", "0"))
        if self.path != "/" + token or self.headers.get("Origin") != origin or not 0 < size < 12_000_000:
            self.send_error(400)
            return
        captures.append(self.rfile.read(size))
        self.send_response(204)
        self.end_headers()
        done.set()


chrome = shutil.which("google-chrome") or shutil.which("chrome") or os.path.join(
    os.environ.get("PROGRAMFILES", ""), "Google/Chrome/Application/chrome.exe")
profile = Path(tempfile.gettempdir()) / f"wonderguard-shader-profile-{os.getpid()}-{time.time_ns()}"
profile.mkdir(parents=True)
with ThreadingHTTPServer(("127.0.0.1", 0), partial(Capture, directory=str(site))) as server:
    origin = f"http://127.0.0.1:{server.server_port}"
    threading.Thread(target=server.serve_forever, daemon=True).start()
    args = [chrome, "--headless", "--disable-background-networking", "--disk-cache-size=1048576", "--no-first-run", "--no-default-browser-check", "--window-size=480,360",
            "--use-gl=angle", "--use-angle=swiftshader", f"--user-data-dir={profile}", origin + "/collect"]
    with (profile / "browser.log").open("w") as output:
        proc = subprocess.Popen(args, stdout=output, stderr=output,
                                creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        try:
            for _ in range(360):
                if done.wait(1) or proc.poll() is not None:
                    break
            if not captures:
                raise RuntimeError("Chrome did not finish the shader capture")
        finally:
            if proc.poll() is None:
                proc.terminate()
                proc.wait(timeout=15)
            server.shutdown()

opening, counts, visited, lines, pairs = json.loads(captures[0])
print("Opening programs", opening, "through each island", counts)
assert 40 <= opening <= len(pairs)
# New islands share materials. Verify the mounted board itself, even if no
# GLSL compilation was required for the transition.
assert visited == list(range(16)), visited
assert len(counts)==len(visited) and all(a<=b for a,b in zip(counts,counts[1:]))
assert 100 < len(pairs) <= 420 and len(lines)<16000
assert all(len(pair)==2 for pair in pairs)
packed = gzip.compress(json.dumps([lines,pairs],separators=(",",":")).encode(), compresslevel=9, mtime=0)
(site / "programs.bin").write_bytes(packed)
revision = hashlib.sha256(packed).hexdigest()[:12]
assert html.count("const openingPrograms=0") == 1
html = html.replace("const openingPrograms=0", f"const openingPrograms={opening}")
assert html.count('const programURL=""') == 1
(site / "index.html").write_text(html.replace('const programURL=""', f'const programURL="programs.bin?v={revision}"'), encoding="utf8")
print("Shader catalogue bytes", len(packed), "programs", len(pairs))
