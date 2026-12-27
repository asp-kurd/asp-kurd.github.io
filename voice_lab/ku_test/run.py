"""تاقیکرن: ئایا دەنگێ بادینی ل سەر CPU دروست دبیت، و چەند دەم دڤێت (ب دەنگێ نموونەیی یێ مۆدێلی)"""
import re, time
from pathlib import Path
import soundfile as sf, torch
from huggingface_hub import snapshot_download
from omnivoice import OmniVoice

torch.set_num_threads(4)
out = Path("ku_out"); out.mkdir(exist_ok=True)
got = {}
for repo in ("Dezheen89/omnivoice", "k2-fsa/OmniVoice"):
    try: d = got[repo] = Path(snapshot_download(repo))
    except Exception as e: print("NO", repo, type(e).__name__, str(e)[:200]); continue
    print("==", repo, [str(p.relative_to(d)) for p in d.rglob("*") if p.is_file()][:80])
    for p in d.glob("*.md"):
        for l in p.read_text(encoding="utf-8").splitlines():
            if re.search("licen|commerc|CC-BY|non-comm", l, re.I): print("LIC", repo, "|", l[:500])
b = got.get("Dezheen89/omnivoice")
refs = sorted(p for p in b.rglob("*.wav") if p.with_suffix(".txt").exists()) if b else []
print("refs", [str(r.relative_to(b)) for r in refs][:40])
ref = next((r for r in refs if "abdullah" in str(r).lower()), refs[0] if refs else None)
S = ["سێڤ", "پەرتووک", "ناڤێ هەوە چییە؟", "ناڤێ من سەفینە.", "چاوا دهێتە نڤیسین؟", "هەمی ناڤ ب پیتا مەزن دهێنە نڤیسین."]
for name, d in got.items():
    t = time.time(); m = OmniVoice.from_pretrained(str(d), device_map="cpu", dtype=torch.float32); print("load", name, round(time.time() - t))
    for i, s in enumerate(S):
        t = time.time()
        kw = dict(ref_audio=str(ref), ref_text=ref.with_suffix(".txt").read_text(encoding="utf-8").strip()) if ref else {}
        a = m.generate(text=s, language="kmr", **kw)[0]
        a = a.squeeze() if hasattr(a, "squeeze") else a
        sf.write(out / f"{name.split('/')[0]}_{i}.wav", a, 24000); print(i, s, "audio", round(len(a) / 24000, 2), "took", round(time.time() - t, 1), flush=True)
    del m
