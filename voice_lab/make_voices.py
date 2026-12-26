"""🔊 دەنگێن ئەلمانی و ئینگلیزی (٢.٢٣): Supertonic 3 — زەلام M4، ژن F1، هەمان کەس ب هەردوو زمانان.
   فۆلدەر: de (👨) · de_f (👩) · en (👩) · en_m (👨)  +  <فۆلدەر>_w = هەر پەیڤەک ب تنێ (بۆ خواندنا هێدی: پەیڤ ب پەیڤ)
   هەر دەنگەک ب ASR (Whisper) و F0 دهێتە پشکنین؛ یێ خراب ژ نوو دهێتە چێکرن.

   python voice_lab/make_voices.py gen <shard> <shards> <out>     (CI matrix)
   python voice_lab/make_voices.py apply <in>                     (کۆمکرن + ژێبرنا یێن کەڤن)"""
import json, os, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
TTS = ROOT / "assets/tts"
VERSION = "5-st3"
VOICE = {"de": ("M4", "de"), "de_f": ("F1", "de"), "en": ("F1", "en"), "en_m": ("M4", "en"),
         "de_m2": ("M1", "de"), "de_f2": ("F2", "de"), "en_m2": ("M1", "en"), "en_f2": ("F2", "en")}  # 🎭 کەسێ دووێ د دیالۆگێ دا
F0 = {"M4": (78, 158), "F1": (145, 290), "M1": (80, 230), "F2": (150, 340)}
TOKEN = re.compile(r"[A-Za-zÀ-ÿ]+(?:['’-][A-Za-zÀ-ÿ]+)*|\d+(?:[.,:]\d+)*")  # هەمان tokenRe د VoiceService دا
SR = 24000

src = (HERE / "make_ai_voices.py").read_text(encoding="utf-8").split('if __name__ == "__main__"')[0]
g = {"__name__": "m", "__file__": str(HERE / "make_ai_voices.py")}
_argv, sys.argv = sys.argv, ["x", str(ROOT)]
exec(compile(src, "make_ai_voices", "exec"), g)
sys.argv = _argv
fnv = g["fnv"]


# 🔤 پیت و کورتکری: نڤیسینا کو مۆدێل ب دروستی دخوینیت
_L = dict(a="Ah", b="Beh", c="Zeh", d="Deh", e="Eh", f="Eff", g="Geh", h="Hah", i="Ih", j="Jott", k="Kah", l="Ell", m="Emm", n="Enn", o="Oh",
          p="Peh", q="Kuh", r="Err", s="Ess", t="Teh", u="Uh", v="Fau", w="Weh", x="Ix", y="Ypsilon", z="Zett", **{"ä": "Äh", "ö": "Öh", "ü": "Üh", "ß": "Eszett"})
FIX = {"de": {"km": "Kilometer", "Lkw": "Ell Kah Weh", "LKW": "Ell Kah Weh", "Pkw": "Peh Kah Weh", "sch": "sch, wie in Schule", "Ö / ö": "Öh", "Ä / ä": "Äh", "Ü / ü": "Üh",
              "Ä ä": "Äh", "Ö ö": "Öh", "Ü ü": "Üh", "Ä Ö Ü ß.": "Äh, Öh, Üh, Eszett", "Ä, Ö, Ü, ß": "Äh, Öh, Üh, Eszett", "0": "Null", "1961": "neunzehnhunderteinundsechzig", "sie, Sie": "sie. Sie", "er, sie, es": "er. sie. es", "sechs, sechzehn": "sechs. sechzehn"}, "en": {"0": "zero", "five, fifteen": "five. fifteen", "three, thirteen": "three. thirteen", "like + -ing": "like, plus ing"}}


def fixed(k, lang):
    """دەقێ خواندنێ یێ تایبەت بۆ ڤێ کلیلێ (یان None)"""
    if k in FIX[lang]: return FIX[lang][k] + "."
    if lang == "de" and len(k) == 1 and k.lower() in _L: return _L[k.lower()] + "."
    return None


def tasks():
    """[(فۆلدەر، کلیل، دەقێ خواندنێ، پەیڤە؟)]"""
    jobs = {**g["collect"](), **{f: {} for f in VOICE if f[-1] == "2"}, **g["second_voices"]()}
    out = []
    for f in VOICE:
        lang = VOICE[f][1]
        words = {}
        for k, t in jobs[f].items():
            c = g["say_as"](" ".join(g["clean"](t).split()), lang)
            c = fixed(k, lang) or re.sub(r"[„“”«»\"]", "", c).replace("ß.", "Eszett.")
            if not c:
                continue
            out.append((f, k, c, False))
            for w in TOKEN.findall(k) if f[-1] != "2" else ():
                words[w] = g["LETTER_NAMES"][lang].get(w, w) if len(w) == 1 and w.isupper() and not (lang == "en" and w in "AI") else g["say_as"](w, lang)
        out += [(f + "_w", w, fixed(w, lang) or s, True) for w, s in words.items()]
    return out


def norm(s, lang):
    from num2words import num2words
    s = s.lower().replace("ß", "ss").replace("’", "'")
    s = re.sub(r"(\d+)[:.](\d\d)(?!\d)", r"\1 \2", s)
    s = re.sub(r"\d+", lambda m: " " + num2words(int(m.group()), lang=lang) + " " if len(m.group()) < 7 else m.group(), s)
    return re.sub(r"[^a-zäöüß]", "", s)


def cer(a, b):
    d = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        p, d[0] = d[0], i
        for j, y in enumerate(b, 1):
            p, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, p + (x != y))
    return d[-1] / max(1, len(a))


def f0(x, sr):
    import numpy as np
    out = []; n = int(sr * .064); h = int(sr * .02); lo = sr // 400; hi = sr // 60; pk = np.abs(x).max() + 1e-9
    for i in range(0, len(x) - n, h):
        w = x[i:i + n] / pk
        if np.sqrt((w ** 2).mean()) < .08: continue
        w = (w - w.mean()) * np.hanning(n); ac = np.fft.irfft(np.abs(np.fft.rfft(w, 4 * n)) ** 2)[:hi + 2]; ac = ac / (ac[0] + 1e-12)
        k = lo + int(np.argmax(ac[lo:hi]))
        if ac[k] > .5: out.append(sr / k)
    return float(np.median(out)) if len(out) > 3 else 0.


def finish(x, sr, word):
    """بێدەنگیێ دبڕیت، بلندیێ وەکهەڤ دکەت، دەستپێک و دوماهیێ نەرم دکەت"""
    import numpy as np
    x = np.asarray(x, dtype=np.float32).squeeze()
    n = int(sr * .01); e = np.sqrt(np.convolve(x ** 2, np.ones(n) / n, "same")); on = np.where(e > e.max() * .02)[0]
    if len(on) == 0: return x
    a, b = max(0, on[0] - int(sr * .035)), min(len(x), on[-1] + int(sr * .09)); x = x[a:b].copy(); e = e[a:b]
    rms = np.sqrt((x[e > e.max() * .1] ** 2).mean()); x *= .13 / (rms + 1e-9)
    pk = np.abs(x).max()
    if pk > .84: x = np.where(np.abs(x) > .6, np.sign(x) * (.6 + .24 * np.tanh((np.abs(x) - .6) / .24)), x)
    k = int(sr * .008); x[:k] *= np.linspace(0, 1, k); k2 = int(sr * .03); x[-k2:] *= np.linspace(1, 0, k2)
    return np.concatenate([np.zeros(int(sr * (.05 if word else .12)), np.float32), x, np.zeros(int(sr * (.04 if word else .2)), np.float32)])


def gen(shard, shards, out):
    import numpy as np, soundfile as sf
    from faster_whisper import WhisperModel
    from supertonic import TTS as ST
    st = ST(auto_download=True); sty = {v: st.get_voice_style(voice_name=v) for v in F0}
    wm = WhisperModel("small", device="cpu", compute_type="int8")
    todo = [t for t in tasks() if int(fnv(t[0] + "|" + t[1]), 16) % shards == shard
            and not (version(t[0]) == VERSION and (TTS / t[0] / f"{fnv(t[1])}.mp3").exists())]
    print(len(todo), "clips", flush=True)
    redo = {(b[0], b[1]) for b in json.loads((ROOT / "voice_lab/voice_report.json").read_text(encoding="utf-8"))}  # یێن جارا بەرێ گومان ل سەر: پتر هەول
    bad, t0, tmp = [], time.time(), tempfile.mktemp(suffix=".wav")
    for i, (f, key, text, word) in enumerate(todo, 1):
        v, lang = VOICE[f.removesuffix("_w")]; lo, hi = F0[v]; best = None
        want = norm(text, lang); tries = (12 if (f, key) in redo else 4) if len(want) > 1 else 2
        for k in range(tries):
            say = text if re.search(r"[.!?]$", text) or k % 2 == 0 else text + "."
            try:
                x, _ = st.synthesize(say, voice_style=sty[v], lang=lang, total_steps=16 if k < 2 else 24, speed=(.86 if word else .92) - .03 * (k % 4))
            except Exception as e:
                print("!", f, repr(text), e, flush=True); continue
            x = finish(x, st.sample_rate, word); sf.write(tmp, x, st.sample_rate)
            hyp = " ".join(s.text for s in wm.transcribe(tmp, language=lang, beam_size=1, condition_on_previous_text=False, without_timestamps=True)[0])
            c = min(cer(want, norm(hyp, lang)), 3); p = f0(x, st.sample_rate)
            score = c + (0 if p == 0 or lo <= p <= hi else .5)
            if best is None or score < best[0]: best = (score, x, hyp, p)
            if score <= (.2 if len(want) > 4 else .34): break
        if best is None: bad.append([f, key, "FAILED", 9, 0]); continue
        score, x, hyp, p = best
        if score > .34: bad.append([f, key, hyp.strip(), round(score, 2), round(p)])
        dst = Path(out) / f / f"{fnv(key)}.mp3"; dst.parent.mkdir(parents=True, exist_ok=True); sf.write(tmp, x, st.sample_rate)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-af", f"aresample={SR}", "-ac", "1", "-ar", str(SR), "-codec:a", "libmp3lame", "-b:a", "56k", str(dst)], check=True)
        if i % 100 == 0: print(i, "/", len(todo), round((time.time() - t0) / i, 2), "s/clip · bad", len(bad), flush=True)
    Path(out).mkdir(parents=True, exist_ok=True)
    (Path(out) / f"report_{shard}.json").write_text(json.dumps(dict(n=len(todo), bad=bad), ensure_ascii=False), encoding="utf-8")
    print("done", len(todo), "bad", len(bad), json.dumps(bad[:40], ensure_ascii=False))


def version(f):
    p = TTS / f / ".version"
    return p.read_text().strip() if p.exists() else ""


def apply(inp):
    inp = Path(inp); n = 0; keep = {}
    for f, k, _, _ in tasks(): keep.setdefault(f, set()).add(fnv(k) + ".mp3")
    for f, ks in keep.items():
        d = TTS / f; d.mkdir(parents=True, exist_ok=True); new = {p.name: p for p in inp.glob(f"*/{f}/*.mp3")} | {p.name: p for p in inp.glob(f"{f}/*.mp3")}
        have = {p.name for p in d.glob("*.mp3")} if version(f) == VERSION else set()
        miss = ks - set(new) - have
        if len(miss) > len(ks) * .01: raise SystemExit(f"{f}: {len(miss)} clips missing — nothing applied")
        for p in d.glob("*.mp3"):
            if p.name not in ks or p.name not in have: p.unlink()
        for name, p in new.items(): shutil.copy(p, d / name); n += 1
        (d / ".version").write_text(VERSION); print(f, len(ks), "missing", len(miss))
    bad = [b for p in inp.glob("**/report_*.json") for b in json.loads(p.read_text(encoding="utf-8"))["bad"]]
    (ROOT / "voice_lab/voice_report.json").write_text(json.dumps(sorted(bad, key=lambda b: -b[3]), ensure_ascii=False, indent=0), encoding="utf-8")
    print("applied", n, "· to check", len(bad))


if __name__ == "__main__":
    if sys.argv[1] == "gen": gen(int(sys.argv[2]), int(sys.argv[3]), sys.argv[4])
    elif sys.argv[1] == "apply": apply(sys.argv[2])
    else:
        t = tasks(); c = {}
        for x in t: c[x[0]] = c.get(x[0], 0) + 1
        print(c, len(t))
