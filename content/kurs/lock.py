"""🔒 PDF ـا تەمام قفل دکەت (AES-256-GCM) و نموونەیا بێ پارە چێدکەت.
python3 content/kurs/lock.py <pdf> <books/id.bin> [<Probe.pdf> <دووماهیا نموونەیێ>]
کلیل: BOOK_KEYS (فایلەکێ json ل دەرڤەی repo)؛ هەمان کلیل د book_keys دا ل سەر سێرڤەرییە. قەت نەخە د git دا."""
import json, os, secrets, sys
from pathlib import Path
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from pypdf import PdfReader, PdfWriter

pdf, out = Path(sys.argv[1]), Path(sys.argv[2])
kf = Path(os.environ["BOOK_KEYS"])
keys = json.loads(kf.read_text()) if kf.exists() else {}
k = keys.setdefault(out.stem.removesuffix("-5"), secrets.token_hex(32))
kf.touch(0o600); kf.write_text(json.dumps(keys)); kf.chmod(0o600)
iv = secrets.token_bytes(12)
out.parent.mkdir(parents=True, exist_ok=True)
out.write_bytes(b"ASPB1" + iv + AESGCM(bytes.fromhex(k)).encrypt(iv, pdf.read_bytes(), None))
if len(sys.argv) < 5:
    print(out.name, out.stat().st_size // 1024, "KB"); sys.exit()
probe, last = Path(sys.argv[3]), int(sys.argv[4])
r, w = PdfReader(pdf), PdfWriter()
for i in [*range(last), len(r.pages) - 1]:
    w.add_page(r.pages[i])
w.compress_identical_objects(remove_identicals=True, remove_orphans=True)
w.write(probe)
print(out.name, out.stat().st_size // 1024, "KB ·", probe.name, len(w.pages), "p", probe.stat().st_size // 1024, "KB")
