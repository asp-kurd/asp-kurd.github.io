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

# ── دەنگێن کورمانجی یێن ب لیسانسا ئازاد ──
import json, wave, io
from huggingface_hub import snapshot_download
from piper import PiperVoice, SynthesisConfig
d = Path(snapshot_download("atenax/kurmanci-tts-piper"))
print("CARD\n" + (d / "README.md").read_text(encoding="utf-8")[:3500] + "\nCARDEND")
c = json.load(open(d / "model.onnx.json")); print("CFG", {k: (v if len(str(v)) < 300 else str(v)[:300]) for k, v in c.items()})
pv = PiperVoice.load(str(d / "model.onnx"), config_path=str(d / "model.onnx.json")); sr = pv.config.sample_rate
def say(s, k, ls=1.15):
    b = io.BytesIO(); w = wave.open(b, "wb"); pv.synthesize_wav(s, w, syn_config=SynthesisConfig(speaker_id=k, length_scale=ls, noise_scale=.5, noise_w_scale=.6)); w.close()
    b.seek(0); return np.frombuffer(wave.open(b).readframes(10 ** 9), np.int16).astype(np.float32) / 32768
def f0(x):
    r = []
    for i in range(0, len(x) - 1200, 600):
        w = x[i:i + 1200] * np.hanning(1200)
        if (w ** 2).mean() < 2e-4: continue
        a = np.correlate(w, w, "full")[1199:]; lo, hi = sr // 350, sr // 70; k = lo + int(a[lo:hi].argmax())
        if a[k] > .45 * a[0]: r.append(sr / k)
    return (np.median(r), len(r)) if r else (0, 0)
T = "Ez li Dihokê dijîm û bi Kurdî diaxivim. Navê hewe çiye?"; R = []
for k in range(c.get("num_speakers", 1)):
    x = say(T, k); e = np.sort(np.array([np.sqrt((x[i:i + 512] ** 2).mean()) for i in range(0, len(x) - 512, 512)]))
    snr = 20 * np.log10(e[int(len(e) * .8)] / max(e[int(len(e) * .05)], 1e-5)); h, n = f0(x); R.append((k, round(float(h)), n, round(float(snr), 1), round(len(x) / sr, 2)))
print("SPK", R)
men = sorted([r for r in R if 85 < r[1] < 155], key=lambda r: -(r[3] + r[2] / 4))[:5]; wom = sorted([r for r in R if 180 < r[1] < 270], key=lambda r: -(r[3] + r[2] / 4))[:4]
print("MEN", men, "WOMEN", wom)
for tag, L in (("m", men), ("w", wom)):
    for j, r in enumerate(L):
        parts = []
        for s in S: parts += [lvl(say(s, r[0])), np.zeros(int(sr * .7), np.float32)]
        sf.write(out / f"p_{tag}{j + 1}.wav", np.clip(np.concatenate(parts), -1, 1), sr)
