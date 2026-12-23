"""سێرڤەرەکێ وەکی GitHub Pages: gzip بۆ js/json/wasm/ttf (بۆ پیڤانا راستا لەزێ)"""
import gzip, http.server, os, sys
from functools import lru_cache

GZ = (".js", ".json", ".html", ".css", ".wasm", ".ttf", ".otf", ".svg", ".txt")


@lru_cache(maxsize=256)
def packed(p, _m): return gzip.compress(open(p, "rb").read(), 6)


class H(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        p = self.translate_path(self.path)
        if os.path.isdir(p): p = os.path.join(p, "index.html")
        if os.path.isfile(p) and p.endswith(GZ) and "gzip" in self.headers.get("Accept-Encoding", ""):
            b = packed(p, os.path.getmtime(p))
            self.send_response(200)
            self.send_header("Content-Type", self.guess_type(p)); self.send_header("Content-Encoding", "gzip"); self.send_header("Content-Length", str(len(b)))
            self.end_headers(); self.wfile.write(b); return
        super().do_GET()

    def log_message(self, *a): pass


os.chdir(sys.argv[2])
http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), H).serve_forever()
