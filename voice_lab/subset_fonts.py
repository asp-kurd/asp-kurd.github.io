"""⚡ فۆنتا Roboto کورت بکە: تنێ لاتینی (ئەلمانی/ئینگلیزی/کورمانجی/تورکی) + نیشان — ل جهێ ٣٣٠٠ پیتێن سیریلی و یونانی.
pip install fonttools; python3 voice_lab/subset_fonts.py (ئەسلی: https://github.com/googlefonts/roboto, Apache-2.0)"""
import json
from pathlib import Path
from fontTools import subset
from fontTools.ttLib import TTFont

R = Path(__file__).resolve().parent.parent
used = set()
for f in [*R.glob("assets/*.json"), *R.glob("lib/**/*.dart")]:
    used |= set(f.read_text(encoding="utf-8"))
keep = set(range(0x20, 0x180)) | {0x192, 0x218, 0x219, 0x21A, 0x21B, 0x2C6, 0x2DA, 0x2DC, 0x300, 0x301, 0x302, 0x303, 0x308, 0x327, 0x1E9E}
keep |= set(range(0x2000, 0x2070)) | set(range(0x20A0, 0x20C0)) | set(range(0x2190, 0x2194)) | {0x2116, 0x2122, 0x2202, 0x2212, 0x2215, 0x221A, 0x221E, 0x2248, 0x2260, 0x2264, 0x2265, 0x25CA, 0x25CF, 0xFEFF, 0xFFFD}
keep |= {ord(c) for c in used}
for p in sorted(R.glob("assets/fonts/Roboto-*.ttf")):
    b = p.stat().st_size
    o = subset.Options(layout_features=["kern", "liga", "mark", "mkmk", "ccmp", "locl", "tnum", "lnum"], hinting=False, notdef_outline=True, name_IDs=["*"])
    f = TTFont(p)
    s = subset.Subsetter(o); s.populate(unicodes=keep); s.subset(f); f.save(p)
    print(p.name, b, "➔", p.stat().st_size)
