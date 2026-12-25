"""📦 هەمی کتێبان بۆ مالپەڕی بەرهەڤ دکەت: قفلکری + نموونەیا ٥ وانێن ئێکێ. BOOK_KEYS=… python3 content/kurs/publish.py [id…]"""
import json, os, subprocess, sys
from pathlib import Path
H = Path(__file__).resolve().parent; W = H.parent.parent / "branding/web"
B = {"de-a1": (H, "Deutsch-mit-Poya-Probe"), "en-a1-uk": (H / "en/work_uk", "English-with-Poya-UK-Probe"), "en-a1-us": (H / "en/work_us", "English-with-Poya-US-Probe")}
for lang, t in (("de", "Deutsch-mit-Poya"), ("en", "English-with-Poya")):
    for lv in ("a2", "b1"):
        for ed in (("uk", "us") if lang == "en" else ("de",)):
            B[f"{lang}-{lv}" + (f"-{ed}" if lang == "en" else "")] = (H / f"{lang}_{lv}/work_{ed}", t + f"-{lv.upper()}" + (f"-{ed.upper()}" if lang == "en" else "") + "-Probe")
for i in sys.argv[1:] or B:
    d, probe = B[i]
    if not (d / "buch.pdf").exists(): continue
    last = json.loads((d / "pages.json").read_text())["6"] - 1
    subprocess.run([sys.executable, "-W", "ignore", str(H / "lock.py"), str(d / "buch.pdf"), str(W / f"books/{i}.bin"), str(W / f"{probe}.pdf"), str(last)], check=True)
