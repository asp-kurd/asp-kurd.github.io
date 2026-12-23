"""🎧 تاقیکرنا دەنگان: هەر دەنگەک هەمان پەیڤ و رستان دخوینیت ➔ F0 (زەلام/ژن) + ASR (دروستیا خواندنێ) + نموونە.
python voice_lab/audition.py out/"""
import json, os, re, subprocess, sys, tempfile, time, wave
from pathlib import Path
import numpy as np, soundfile as sf

OUT = Path(sys.argv[1]); OUT.mkdir(parents=True, exist_ok=True)
T = {
 "de": ["der Tisch", "die Wohnung", "das Mädchen", "schön", "fünf", "Tschüss!", "der Schlüssel", "Österreich", "Ich", "zwei", "die Straße", "aufstehen",
        "Guten Morgen! Wie geht es Ihnen?", "Ich möchte bitte einen Kaffee und ein Stück Kuchen.", "Meine Schwester wohnt seit zwei Jahren in München.",
        "Können Sie das bitte wiederholen?", "Der Zug fährt um halb neun ab.", "Ich habe gestern mit meiner Mutter telefoniert."],
 "en": ["the table", "the apartment", "the girl", "beautiful", "five", "Goodbye!", "the key", "Austria", "I", "two", "the street", "to get up",
        "Good morning! How are you?", "I would like a coffee and a piece of cake, please.", "My sister has lived in Munich for two years.",
        "Could you repeat that, please?", "The train leaves at half past eight.", "I talked to my mother on the phone yesterday."],
}
HF = "https://huggingface.co/rhasspy/piper-voices/resolve/main/"
PIPER = {"de": ["de/de_DE/thorsten/high/de_DE-thorsten-high", "de/de_DE/karlsson/low/de_DE-karlsson-low"],
         "en": ["en/en_US/ryan/high/en_US-ryan-high", "en/en_US/hfc_male/medium/en_US-hfc_male-medium", "en/en_US/norman/medium/en_US-norman-medium",
                "en/en_US/john/medium/en_US-john-medium", "en/en_US/lessac/high/en_US-lessac-high"]}

def f0(x, sr):
    out = []; n = int(sr * .064); h = int(sr * .02); lo = sr // 400; hi = sr // 60; pk = np.abs(x).max() + 1e-9
    for i in range(0, len(x) - n, h):
        w = x[i:i+n] / pk
        if np.sqrt((w**2).mean()) < .08: continue
        w = (w - w.mean()) * np.hanning(n); ac = np.fft.irfft(np.abs(np.fft.rfft(w, 4 * n))**2)[:hi + 2]; ac = ac / ac[0]
        k = lo + int(np.argmax(ac[lo:hi]))
        if ac[k] > .5: out.append(sr / k)
    return float(np.median(out)) if len(out) > 5 else 0.

makers = {}
def add(lang, name, fn): makers[(lang, name)] = fn

try:
    from supertonic import TTS
    st = TTS(auto_download=True)
    for v in ["M1", "M2", "M3", "M4", "M5", "F1", "F2", "F3", "F4", "F5"]:
        sty = st.get_voice_style(voice_name=v)
        for lang in T:
            def fn(t, p, lang=lang, sty=sty):
                w, _ = st.synthesize(t, voice_style=sty, lang=lang, total_steps=16, speed=0.95)
                sf.write(p, np.asarray(w).squeeze(), st.sample_rate)
            add(lang, "st_" + v, fn)
except Exception as e: print("supertonic", repr(e))
try:
    from kokoro import KPipeline
    ka, kb = KPipeline(lang_code="a"), KPipeline(lang_code="b")
    for v in ["am_michael", "am_fenrir", "am_puck", "bm_george", "af_heart", "af_bella", "bf_emma"]:
        def fn(t, p, v=v):
            sf.write(p, np.concatenate([np.asarray(r.audio) for r in (kb if v[0] == "b" else ka)(t, voice=v, speed=.92)]), 24000)
        add("en", "ko_" + v, fn)
except Exception as e: print("kokoro", repr(e))
try:
    from piper import PiperVoice, SynthesisConfig
    for lang, ns in PIPER.items():
        for n in ns:
            b = "/tmp/" + Path(n).name
            for ext in (".onnx", ".onnx.json"): subprocess.run(["curl", "-sSfL", "-o", b + ext, HF + n + ext], check=True)
            pv = PiperVoice.load(b + ".onnx")
            def fn(t, p, pv=pv):
                with wave.open(p, "wb") as wf: pv.synthesize_wav(t, wf, syn_config=SynthesisConfig(length_scale=1.15, noise_scale=.5, noise_w_scale=.6))
            add(lang, "pi_" + Path(n).name.split("-")[1], fn)
except Exception as e: print("piper", repr(e))

from faster_whisper import WhisperModel
wm = WhisperModel("small", device="cpu", compute_type="int8")
norm = lambda s: re.sub(r"[^\wäöüß ]", "", s.lower()).replace("ß", "ss").split()
def cer(a, b):
    a, b = " ".join(norm(a)), " ".join(norm(b)); d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        p, d[0] = d[0], i
        for j, y in enumerate(b, 1): p, d[j] = d[j], min(d[j] + 1, d[j-1] + 1, p + (x != y))
    return d[-1] / max(1, len(a))
res = []
for (lang, name), fn in makers.items():
    fs, cs, cw, bad = [], [], [], []; t0 = time.time(); dur = 0; parts = []
    for i, t in enumerate(T[lang]):
        p = f"/tmp/a.wav"
        try: fn(t, p)
        except Exception as e: print(lang, name, t, repr(e)); continue
        x, sr = sf.read(p); x = x if x.ndim == 1 else x[:, 0]; dur += len(x) / sr
        fs.append(f0(x, sr)); parts += [x, np.zeros(int(sr * .5))]
        hyp = " ".join(s.text for s in wm.transcribe(p, language=lang, beam_size=5)[0]); c = cer(t, hyp)
        (cw if i < 12 else cs).append(c)
        if c > .15: bad.append(f"{t}→{hyp.strip()}")
    if not parts: continue
    sf.write("/tmp/all.wav", np.concatenate(parts), sr)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", "/tmp/all.wav", "-af", "loudnorm=I=-16:TP=-1.5", "-ac", "1", "-ar", "44100", "-b:a", "96k", str(OUT / f"{lang}_{name}.mp3")], check=True)
    g = [f for f in fs if f]
    r = dict(lang=lang, voice=name, sr=sr, f0=round(float(np.median(g))), f0_min=round(min(g)), f0_max=round(max(g)), cer_words=round(float(np.mean(cw)), 3), cer_sent=round(float(np.mean(cs)), 3), sec=round(dur, 1), bad=bad[:6])
    res.append(r); print(json.dumps(r, ensure_ascii=False), flush=True)
(OUT / "report.json").write_text(json.dumps(res, ensure_ascii=False, indent=1), encoding="utf-8")
