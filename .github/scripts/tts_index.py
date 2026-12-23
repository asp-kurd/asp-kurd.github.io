"""⚡ پێرستا دەنگان: ١٢ هزار ناڤێن فایلان ➔ ٤٨ کیلۆبایت (ل جهێ ١.١ مێگابایت د AssetManifest دا ل دەستپێکا ئەپی).
python3 .github/scripts/tts_index.py            ➔ assets/tts_index.bin
python3 .github/scripts/tts_index.py --web      ➔ + دەنگ ژ pubspec دەردکەڤن (پشتی build ب دەستی دهێنە کۆپیکرن بۆ هەمان جهی)"""
import json, re, sys
from pathlib import Path

root = Path("assets/tts")
head, blob = {}, b""
for d in sorted(p for p in root.iterdir() if p.is_dir()):
    hs = sorted(int(f.stem, 16) for f in d.glob("*.mp3") if re.fullmatch(r"[0-9a-f]{8}", f.stem))
    head[d.name] = len(hs)
    blob += b"".join(h.to_bytes(4, "big") for h in hs)
Path("assets/tts_index.bin").write_bytes(json.dumps(head).encode() + b"\n" + blob)
print("tts index", head, len(blob))
if "--web" in sys.argv:
    p = Path("pubspec.yaml")
    s = p.read_text(encoding="utf-8")
    s = re.sub(r"^ *- assets/tts/\S+/\n", "", s, flags=re.M)
    p.write_text(s, encoding="utf-8")
    print("tts removed from pubspec (web)")
