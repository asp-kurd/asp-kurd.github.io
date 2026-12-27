"""تاقیکرن: ئایا دەنگێ بادینی ل سەر CPU دروست دبیت، و چەند دەم دڤێت (ب دەنگێ نموونەیی یێ مۆدێلی)"""
import re, time
from pathlib import Path
import soundfile as sf, torch
from huggingface_hub import snapshot_download
from omnivoice import OmniVoice

torch.set_num_threads(4)
out = Path("ku_out"); out.mkdir(exist_ok=True)
for repo in ("Dezheen89/omnivoice-badini", "k2-fsa/OmniVoice"):
    d = Path(snapshot_download(repo, allow_patterns=["*.md", "LICENSE*", "*.txt", "*.py"] + (["*.wav"] if "badini" in repo else [])))
    print("==", repo, [str(p.relative_to(d)) for p in d.rglob("*") if p.is_file()][:60])
    for p in d.glob("*.md"):
        for l in p.read_text(encoding="utf-8").splitlines():
            if re.search("licen|commerc|CC-BY|non-comm", l, re.I): print("LIC", repo, "|", l[:400])
d = Path(snapshot_download("Dezheen89/omnivoice-badini"))
refs = sorted(p for p in d.rglob("*.wav") if p.with_suffix(".txt").exists())
print("refs", [r.name for r in refs])
ref = next((r for r in refs if "abdullah" in str(r).lower()), refs[0])
t = time.time(); m = OmniVoice.from_pretrained(str(d), device_map="cpu", dtype=torch.float32); print("load", round(time.time() - t))
for i, s in enumerate(["سێڤ", "پەرتووک", "ناڤێ هەوە چییە؟", "ناڤێ من سەفینە.", "چاوا دهێتە نڤیسین؟", "هەمی ناڤ ب پیتا مەزن دهێنە نڤیسین."]):
    t = time.time()
    a = m.generate(text=s, language="kmr", ref_audio=str(ref), ref_text=ref.with_suffix(".txt").read_text(encoding="utf-8").strip())[0]
    a = a.squeeze() if hasattr(a, "squeeze") else a
    sf.write(out / f"{i}.wav", a, 24000); print(i, s, "audio", round(len(a) / 24000, 2), "took", round(time.time() - t, 1), flush=True)
