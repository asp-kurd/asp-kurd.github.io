"""پشتی flutter build web: build_id.txt + ?v=<id> بۆ main.dart.js و flutter_bootstrap.js (دا کاش کەڤن نەمینیت)."""
import re, sys
from pathlib import Path

bid = sys.argv[1]
web = Path("build/web")
(web / "build_id.txt").write_text(bid, encoding="utf-8")

boot = web / "flutter_bootstrap.js"
if boot.exists():
    s = boot.read_text(encoding="utf-8")
    n = s.count('"mainJsPath":"main.dart.js"')
    s = s.replace('"mainJsPath":"main.dart.js"', f'"mainJsPath":"main.dart.js?v={bid}"')
    boot.write_text(s, encoding="utf-8")
    print("bootstrap mainJsPath patched:", n)

# 🛑 Flutter ژی «flutter_service_worker.js» ل هەمان جهی (/) تۆمار دکەت؛ ئەو خۆ ژێدبەت و پەڕی دووبارە بار دکەت
# (شاشا دەستپێکێ دووبارە دبوو، ئەپ درەنگ ڤەدبوو و کاشێ asp-sw نەدما). تنێ asp-sw.js دمینیت.
if boot.exists():
    s = boot.read_text(encoding="utf-8")
    s, k = re.subn(r"serviceWorkerSettings\s*:\s*\{[^{}]*\}\s*,?", "", s)
    boot.write_text(s, encoding="utf-8")
    print("flutter service worker disabled:", k)
fsw = web / "flutter_service_worker.js"
if fsw.exists():
    print("---- original flutter_service_worker.js ----\n" + fsw.read_text(encoding="utf-8")[:1500])
fsw.write_text("importScripts('/asp-sw.js');\n", encoding="utf-8")  # تۆمارکرنێن کەڤن ژی دبنە asp-sw

idx = web / "index.html"
s = idx.read_text(encoding="utf-8")
s = re.sub(r'src="flutter_bootstrap\.js(\?v=[^"]*)?"', f'src="flutter_bootstrap.js?v={bid}"', s)
s = re.sub(r'src="main\.dart\.js(\?v=[^"]*)?"', f'src="main.dart.js?v={bid}"', s)
s = re.sub(r'href="main\.dart\.js(\?v=[^"]*)?"', f'href="main.dart.js?v={bid}"', s)  # ⚡ preload
# 🖼️ ئایکۆنێ نوو: ژمارەکا نوو د لینکی دا، دا مۆبایل یێ کەڤن ژ کاشی نەئینن
ICON_V = "3"
s = re.sub(r'href="apple-touch-icon\.png(\?v=[^"]*)?"', f'href="apple-touch-icon.png?v={ICON_V}"', s)
idx.write_text(s, encoding="utf-8")
import json as _j
_m = _j.loads((web / "manifest.json").read_text(encoding="utf-8"))
for _i in _m.get("icons", []): _i["src"] = _i["src"].split("?")[0] + f"?v={ICON_V}"
(web / "manifest.json").write_text(_j.dumps(_m, ensure_ascii=False, indent=2), encoding="utf-8")
print("build id:", bid)

# 🛡️ پەڕێ ئەدمینی یێ جودا: /asp-d7k2/ — manifest و ناڤێ خۆ هەنە دا ل Home Screen وەکی «ASP Admin» بمینیت
import json
adm = web / "asp-d7k2"
adm.mkdir(exist_ok=True)
a = s
a = re.sub(r"<title>.*?</title>", "<title>ASP Admin</title>", a, flags=re.S)
a = re.sub(r'(name="apple-mobile-web-app-title" content=")[^"]*', r"\1ASP Admin", a)
a = re.sub(r'<link rel="manifest"[^>]*>', '<link rel="manifest" href="/asp-d7k2/manifest.json">', a)
a = a.replace("</head>", "  <script>window.__aspAdmin=true;</script>\n</head>", 1)
(adm / "index.html").write_text(a, encoding="utf-8")
man = json.loads((web / "manifest.json").read_text(encoding="utf-8"))
man.update(name="ASP Admin", short_name="ASP Admin", start_url="/asp-d7k2/", scope="/asp-d7k2/", id="/asp-d7k2/")
for ic in man.get("icons", []):
    ic["src"] = "/" + ic["src"].lstrip("/")
(adm / "manifest.json").write_text(json.dumps(man, ensure_ascii=False, indent=2), encoding="utf-8")
print("admin page: /asp-d7k2/")

# 🔊 وەشانا دەنگان د ناڤێ کاشی دا: دەنگێن نوو ➔ کاشێ کەڤن ل سەر هەمی مۆبایلان دهێتە ژێبرن
import hashlib
rev = hashlib.sha1("".join(f"{p.parent.name}:{p.read_text().strip()};" for p in sorted(Path("assets/tts").glob("*/.version"))).encode()).hexdigest()[:8]
sw = web / "asp-sw.js"
if sw.exists():
    t = sw.read_text(encoding="utf-8")
    assert "'asp-media-v2'" in t, "asp-sw.js: MEDIA not found"
    sw.write_text(t.replace("'asp-media-v2'", f"'asp-media-{rev}'"), encoding="utf-8")
    print("voice cache:", f"asp-media-{rev}")

# 🔊 دەنگ ب هەمان لینکی دمینن (assets/assets/tts/…) بەلێ نە د AssetManifest دا ➔ دەستپێکا زووتر
import shutil
src, dst = Path("assets/tts"), web / "assets/assets/tts"
if src.exists() and not dst.exists():
    shutil.copytree(src, dst)
    print("tts copied:", sum(1 for _ in dst.rglob("*.mp3")))
