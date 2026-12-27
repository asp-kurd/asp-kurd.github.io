"""تاقیکرن: بادینی ب هەمان دەنگێ مامۆستای (پیتێن بادینی ➔ رێنڤیسا زمانەکێ نێزیک)"""
import re
from pathlib import Path
import numpy as np, soundfile as sf
from supertonic import TTS

S = ["Silav!", "Sipêde baş!", "Navê hewe çiye?", "Navê min Sefîne.", "Çawa dihête nivîsîn?", "Ez başim, sipas. Û tu?", "Sêv.", "Pertûk.", "Xanî.", "Qehwe.",
     "Ez dê panzde xulekan direngtir hêm.", "Ez li Dihokê dijîm û bi Kurdî diaxivim.", "Gelek xoşe! Ro ya derkeftî."]

def tr(s):
    s = s.lower()
    for a, b in (("i", "ı"), ("î", "i"), ("ê", "e"), ("û", "u"), ("q", "k"), ("x", "h"), ("w", "v")): s = s.replace(a, b)
    return s
def hr(s):
    s = s.lower()
    for a, b in (("j", "ž"), ("y", "j"), ("î", "i"), ("ê", "e"), ("û", "u"), ("ç", "č"), ("ş", "š"), ("c", "dž"), ("q", "k"), ("x", "h"), ("w", "v")): s = s.replace(a, b)
    return s
def ro(s):
    s = s.lower()
    s = re.sub(r"k(?=[eêiî])", "ch", s); s = re.sub(r"g(?=[eêiî])", "gh", s)
    s = re.sub(r"q(?=[eêiî])", "ch", s).replace("q", "c")
    s = re.sub(r"ç(?=[eêiî])", "c", s); s = re.sub(r"ça", "cea", s).replace("ç", "ci")
    s = re.sub(r"(?<![ch])i", "\u00e2", s); s = re.sub(r"(?<=[ch])i(?!$)", "i", s); s = re.sub(r"\b\u00e2", "\u00ee", s)
    for a, b in (("î", "i") if False else ("ê", "e"), ("û", "u"), ("ş", "ș"), ("x", "h"), ("w", "u"), ("y", "i")): s = s.replace(a, b)
    return s
def ro2(s):  # î یا کوردی = i
    return ro(s.lower().replace("î", "\u0001")).replace("\u0001", "i")

out = Path("ku_out"); out.mkdir()
t = TTS(auto_download=True)
def lvl(w): return w / max(1e-6, np.sqrt((w ** 2).mean())) * .08
for name, f, lang, v in (("1", tr, "tr", "M4"), ("2", ro2, "ro", "M4"), ("3", hr, "hr", "M4"), ("4", tr, "tr", "F1"), ("5", ro2, "ro", "F1")):
    st = t.get_voice_style(voice_name=v); parts = []
    for s in S:
        x, _ = t.synthesize(f(s), voice_style=st, lang=lang, total_steps=20, speed=.88)
        x = np.asarray(x, np.float32).squeeze(); parts += [lvl(x), np.zeros(int(t.sample_rate * .7), np.float32)]
        print(name, f(s), round(len(x) / t.sample_rate, 2))
    sf.write(out / f"{name}.wav", np.clip(np.concatenate(parts), -1, 1), t.sample_rate)
try:
    from huggingface_hub import snapshot_download, HfApi
    d = Path(snapshot_download("atenax/kurmanci-tts-piper", allow_patterns=["*.md", "LICENSE*", "*CARD*"])); print("FILES", HfApi().list_repo_files("atenax/kurmanci-tts-piper")[:30])
    for p in d.rglob("*"):
        if p.is_file(): print("CARD", p.name, p.read_text(encoding="utf-8")[:2500])
except Exception as e: print("CARD none", str(e)[:200])
