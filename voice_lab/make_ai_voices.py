"""
دەنگێ AI بۆ هەمی ناڤەرۆکێ ASP — ل GitHub Actions کار دکەت (CPU، بێ GPU).

  ئەلمانی  → Piper  de_DE-thorsten-high   (MIT / CC0)
  ئینگلیزی → Piper  en_US-lessac-high
  بادینی   → Meta MMS-TTS  facebook/mms-tts-kmr-script_latin  (کورمانجی ب پیتێن لاتینی، CC-BY-NC)

فایل: assets/tts/<lang>/<fnv1a32(text)>.mp3 — کلیل ژ دەقێ تەمام دهێتە دروستکرن،
هەمان یێ VoiceService.textKey د Dart دا. تنێ فایلێن کێم دهێنە دروستکرن.
"""
import json
import re, os, re, subprocess, sys, tempfile, wave
from pathlib import Path

ROOT = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
OUT = ROOT / "assets" / "tts"
MODELS = Path(os.environ.get("PIPER_DIR", "/tmp/piper"))
# ([مۆدێل، جهگر…], length_scale) — length_scale > 1 = هێدیتر و ئاشکەراتر بۆ فێرخوازان
# فۆلدەر: de = 👨 (thorsten)، de_f = 👩؛ en = 👩 (lessac)، en_m = 👨
PIPER = {
    "de": (["de/de_DE/thorsten/high/de_DE-thorsten-high"], 1.22),
    "de_f": (["de/de_DE/kerstin/low/de_DE-kerstin-low", "de/de_DE/ramona/low/de_DE-ramona-low"], 1.18),
    "en": (["en/en_US/lessac/high/en_US-lessac-high"], 1.15),
    "en_m": (["en/en_US/ryan/high/en_US-ryan-high", "en/en_US/joe/medium/en_US-joe-medium"], 1.15),
}
SAME_TEXT = {"de_f": "de", "en_m": "en"}  # هەمان دەق، دەنگەکێ دی
MMS_RATE = 0.72  # بادینی: هێدیتر و ئارامتر
# دەمێ شێوازێ دەنگی دگوهۆڕیت، ڤێ ژمارێ زێدە بکە دا هەمی دەنگ ژ نوو بهێنە دروستکرن (بۆ هەر فۆلدەرەکی ب جودا)
VOICE_VERSION = {"de": "3-clean", "en": "3-clean", "ku": "4-clean", "de_f": "3-fem", "en_m": "2-clean"}
HF = "https://huggingface.co/rhasspy/piper-voices/resolve/main/"


# ناڤێ پیتان وەکی دهێنە خواندن (دا AI «A» وەکی پیت بخوینیت، نە وەکی پەیڤ)
LETTER_NAMES = {
    "de": dict(A="A", B="Be", C="Ze", D="De", E="E", F="Eff", G="Ge", H="Ha", I="I", J="Jott", K="Ka", L="El", M="Em",
               N="En", O="O", P="Pe", Q="Ku", R="Er", S="Es", T="Te", U="U", V="Fau", W="We", X="Ix", Y="Ypsilon",
               Z="Zett", **{"Ä": "Ä", "Ö": "Ö", "Ü": "Ü", "ß": "Eszett"}),
    "en": dict(A="ay", B="bee", C="see", D="dee", E="ee", F="eff", G="gee", H="aitch", I="eye", J="jay", K="kay",
               L="el", M="em", N="en", O="oh", P="pee", Q="queue", R="are", S="ess", T="tee", U="you", V="vee",
               W="double you", X="ex", Y="why", Z="zee"),
}


def fnv(text: str) -> str:
    h = 0x811C9DC5
    for b in text.encode("utf-8"):
        h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF
    return f"{h:08x}"


def collect():
    """{lang: {text_key_source: synth_text}}"""
    cur = json.loads((ROOT / "assets/curriculum.json").read_text(encoding="utf-8"))
    jobs = {"de": {}, "en": {}, "ku": {}, "de_f": {}, "en_m": {}}
    for u in cur["units"]:
        only = u.get("only")  # قۆناغێن تایبەت ب زمانەکی (ئەلفوبێ)
        for c in u["concepts"]:
            if only in (None, "de"):
                jobs["de"][c["de"]] = c["de"]
            if only in (None, "en"):
                jobs["en"][c["en"]] = c["en"]
            if only in (None, "ku"):
                jobs["ku"][c["ku"]] = c["kuLat"]  # کلیل: نڤیسینا کوردی؛ دەنگ: لاتینی
            lt = c.get("letter")  # 🔤 ناڤێ پیتێ ب تنێ (C ➔ «تسێ»)
            if lt and only in ("de", "en"):
                jobs[only][lt["L"]] = LETTER_NAMES[only].get(lt["L"], lt["L"])
            cz = c.get("cloze")
            if cz:  # رستا تەمام یا «جهێ ڤالا»
                full = cz["de"]
                for part in cz["a"].split(" … "):
                    full = full.replace("___", part, 1)
                jobs["de"][full] = full
    for l in cur.get("lektionen", []):
        for line in l["dialog"]["lines"]:
            jobs["de"][line["de"]] = line["de"]
    ex = ROOT / "assets/exams.json"
    if ex.exists():
        e = json.loads(ex.read_text(encoding="utf-8"))
        qs = [q for v in e["lektion"].values() for q in v] + [q for p in e["final"]["parts"] for q in p["items"]] + e["placement"]
        for q in qs:
            if q.get("audio"):
                jobs["de"][q["audio"]] = q["audio"]
    summ = ROOT / "assets/a1_summary.json"
    if summ.exists():  # ⚡ A1 mit ASP: رستێن نموونە
        for c in json.loads(summ.read_text(encoding="utf-8"))["cards"]:
            for e in c["examples"] + c.get("more", []):  # ⬇️ نموونەیێن زێدەتر ژی
                jobs["de"][e["de"]] = e["de"]
    cg = ROOT / "lib/screens/games/extra_games.dart"
    if cg.exists():  # 🌈 یاریا ڕەنگان: پەیڤ و رستە (ئەلمانی + ئینگلیزی)
        src = cg.read_text(encoding="utf-8")
        for de, en in re.findall(r"GameColor\('([^']+)', '([^']+)'", src):
            jobs["de"][de] = de
            jobs["en"][en] = en
        for de, en in re.findall(r"\('[^']*', '([^']+\.)', '([^']+\.)', '[^']*'\)", src):
            jobs["de"][de] = de
            jobs["en"][en] = en
    gen = ROOT / "assets/grammar_en.json"
    if gen.exists():  # 📘 English grammar: نموونە و راهێنان
        for l in json.loads(gen.read_text(encoding="utf-8"))["lektionen"]:
            for t in l["topics"]:
                for e in t["examples"] + t.get("more", []):  # ⬇️ نموونەیێن زێدەتر ژی
                    jobs["en"][e["de"]] = e["de"]
                for pr in t.get("practice", []):
                    for k in ("q", "a"):
                        txt = pr[k]
                        if "→" not in txt and ":" not in txt and "(" not in txt and "___" not in txt:
                            jobs["en"][txt] = txt
    gram = ROOT / "assets/grammar.json"
    if gram.exists():  # 📘 رێزمان ل دویف وانێ: نموونە
        for l in json.loads(gram.read_text(encoding="utf-8"))["lektionen"]:
            for t in l["topics"]:
                for e in t["examples"] + t.get("more", []):  # ⬇️ نموونەیێن زێدەتر ژی
                    jobs["de"][e["de"]] = e["de"]
                for row in t.get("rows", []):  # خانێن خشتێ ب تپێ دهێنە خواندن
                    for x in row:
                        if german_only(x):
                            jobs["de"][plain(x)] = plain(x)
                for pr in t.get("practice", []):  # 🎯 راهێنان: پرسیار + بەرسڤ
                    for k in ("q", "a"):
                        txt = pr[k]
                        if "→" not in txt and ":" not in txt and "(" not in txt and "___" not in txt:
                            jobs["de"][txt] = txt
    goe = ROOT / "assets/goethe.json"
    if goe.exists():  # 🎓 Goethe Modelltest: دەنگێ گوهداریێ (ب ڕەگەزێ ئاخفتنکەری)
        gd = json.loads(goe.read_text(encoding="utf-8"))
        for part in gd["parts"] + [p for t in gd.get("tests", []) + gd.get("osd", []) for p in t["parts"]]:
            for sec in part["sections"]:
                for it in sec["items"]:
                    for ln in it.get("audio") or []:
                        key = "de_f" if ln["g"] == "f" else "de"
                        jobs[key][ln["t"]] = ln["t"]
                    for c in it.get("cards") or []:
                        if isinstance(c, dict) and c.get("ex"):
                            jobs["de"][c["ex"]] = c["ex"]
                        if isinstance(c, dict) and c.get("q"):  # ÖSD: پرسیارا مامۆستای
                            jobs["de_f"][c["q"]] = c["q"]
                    if it.get("example"):
                        jobs["de"][it["example"]] = it["example"]
    kom = ROOT / "assets/kommunikation.json"
    if kom.exists():  # 💬 Kommunikation ژ پەرتووکێ
        for l in json.loads(kom.read_text(encoding="utf-8"))["lektionen"]:
            for g in l["groups"]:
                for ln in g["lines"]:
                    if "…" not in ln["de"]:
                        jobs["de"][ln["de"]] = ln["de"]
    book = ROOT / "assets/book.json"
    if book.exists():
        def walk(o):
            if isinstance(o, dict):
                for k, v in o.items():
                    if k in ("de", "speak") and isinstance(v, str) and 0 < len(v) < 160:
                        jobs["de"][v] = v
                    walk(v)
            elif isinstance(o, list):
                for v in o:
                    walk(v)
        bk = json.loads(book.read_text(encoding="utf-8"))
        walk(bk)
        # 🔊 هەر تشتێ د پەرتووکێ دا ب تپێ دهێتە خواندن (هەمان کلیل وەکی book_screen.dart)
        for ch in bk.get("chapters", []):
            for bl in ch.get("blocks", []):
                t = bl.get("t")
                if t == "vocab":  # فەرهەنگۆک: der Vater، die Mutter …
                    for it in bl.get("items", []):
                        jobs["de"][plain(it[0])] = plain(it[0])
                elif t == "table":
                    for row in bl.get("rows", []):
                        for x in row:
                            if german_only(x):
                                jobs["de"][plain(x)] = plain(x)
                elif t in ("ul", "ol"):
                    for s in bl.get("items", []):
                        d = s.find(" — ")
                        if d > 0:
                            left = re.sub(r"^[^:]{1,20}:\s*", "", plain(s[:d]), count=1)
                            if german_only(left):
                                jobs["de"][left] = left
                elif t == "quiz":
                    for it in bl.get("items", []):
                        f = plain(quiz_filled(it["q"], it["a"]))
                        if f:
                            jobs["de"][f] = f
    # 📝 رستەیێن جهێ ڤالا یێن زێدە (assets/cloze.json): رستا تەمام، بێ (…)
    cz_file = ROOT / "assets/cloze.json"
    if cz_file.exists():
        for unit in json.loads(cz_file.read_text(encoding="utf-8"))["units"].values():
            for lang in ("de", "en"):
                for e in unit.get(lang, []):
                    full = e["s"]
                    for part in e["a"].split(" … "):
                        full = full.replace("___", part, 1)
                    full = re.sub(r"\s*\([^)]*\)\s*$", "", full).strip()
                    jobs[lang][full] = full
    # 💼 پەیڤێن کاری (assets/jobs.json): ئەلمانی + ئینگلیزی
    jb = ROOT / "assets/jobs.json"
    if jb.exists():
        for job in json.loads(jb.read_text(encoding="utf-8"))["jobs"]:
            ln = job.get("learn") or {}  # رۆژەکا کاری، چ دبێژی؟، هەڤپەیڤین
            for t in ([x[0] for x in ln.get("text", [])] + [q["options"][q["answer"]] for k in ("q", "say") for q in ln.get(k, [])]
                      + [q["q"].replace("___", q["options"][q["answer"]]) for q in ln.get("gap", [])] + [x for r in ln.get("talk", []) for x in r[:2]]):
                jobs["de"][t] = t
            for it in job["items"]:
                jobs["de"][it["de"]] = it["de"]
                if it.get("en"):
                    jobs["en"][it["en"]] = it["en"]
    # ✨ رستەیێن نموونە (assets/examples.json)
    exf = ROOT / "assets/examples.json"
    if exf.exists():
        for lst in json.loads(exf.read_text(encoding="utf-8"))["items"].values():
            for e in lst:
                jobs["de"][e["de"]] = e["de"]
    # 💬 دیالۆگێن وانەیان (assets/replies.json): پرسیار + بەرسڤا دروست
    rp = ROOT / "assets/replies.json"
    if rp.exists():
        for e in json.loads(rp.read_text(encoding="utf-8"))["items"].values():
            for lang in ("de", "en"):
                for t in (e.get(lang) or [])[:2]:
                    jobs[lang][t] = t
    # 📗 پەرتووکا «Deutsch mit ASP» (assets/kurs.json): هەر تشتێ د وانێ دا ب تپێ دهێتە خواندن
    kf = ROOT / "assets/kurs.json"
    if kf.exists():
        for t in kurs_texts(json.loads(kf.read_text(encoding="utf-8"))):
            jobs["de"].setdefault(t, t)
    # 📚 کتێبێن دی: assets/kurs/<de|en>-<ئاست>[-uk|us].json
    for kf in sorted((ROOT / "assets/kurs").glob("*.json")):
        lang = kf.stem[:2]
        for t in kurs_texts(json.loads(kf.read_text(encoding="utf-8")), lang == "en"):
            jobs[lang].setdefault(t, t)
    # 🧮 رستەیێن کو ئەپ ب خۆ چێدکەت (جهێناڤ، گۆهۆڕینا کاران، خشتێن رێزمانێ، ئەزموون …)
    for lang, ts in generated(cur).items():
        for t in ts:
            jobs[lang].setdefault(t, t)
    # 📃 لیست («mit, aus, bei»): هەر پەیڤەک ب تنێ، دا وەکی رستەکێ نەهێتە خواندن
    for lang in ("de", "en"):
        for t in list(jobs[lang]):
            for x in list_parts(t):
                jobs[lang].setdefault(x, x)
    for k, src in SAME_TEXT.items():
        jobs[k] = {**jobs[src], **jobs[k]}
    return jobs


def list_parts(t):
    """«mit, aus, bei» ➔ [mit، aus، bei]؛ رستە ➔ []. هەمان VoiceService.listParts د Dart دا"""
    s = re.sub(r"\s*…\s*$", "", t.strip())
    if not s or s[-1] in ".?!:":
        return []
    ps = [x.strip() for x in re.split(r", | / | · ", s)]
    if len(ps) < 2 or any(len(x.split()) > 3 or not re.match(r"[A-Za-zÄÖÜäöüß’'(]", x) or re.search(r"[.?!:;…=+]|\d", x) for x in ps):
        return []
    if "/" not in s and "·" not in s and len(ps) == 2 and _sent(ps):
        return []
    return ps


_PRON = re.compile(r"(?:^| )(?:ich|du|er|es|wir|man|I|he|she|it|we|you|they|let's|we'd)(?: |$)")


def _sent(ps):
    """«Hätte ich Zeit, würde ich kommen» · «der Mann, den ich kenne» ➔ رستەیە، نە لیست"""
    if any(len(x.split()) > 1 and _PRON.search(x) for x in ps): return True
    w = ps[1].split()
    return len(w) > 1 and w[0] in ("der", "die", "das", "den", "dem", "who", "which", "that") and w[-1][0].islower() and "ein" not in w and not ps[0].startswith(("the ", "a "))


NO_SAY = re.compile(r"✗|→|[+=]|… -|-(?=,|$| /)|^-")   # «zu + Dativ»، «be-، ver-»: ناهێنە خواندن (هەمان _noSay د kurs_screen.dart دا)


def kurs_texts(k, en=False):
    """هەمان دەقێن kurs_screen.dart (say…) دخوینیت"""
    out = []
    base = (lambda w: w) if en else lambda w: re.sub(r", (¨?-\S*|-)", "", re.sub(r" \(Pl\.\)", "", w))
    for l in k["lessons"] + k.get("grammar", []):
        if l.get("say"): out.append(l["de"])
        for b in l["blocks"]:
            t = b["k"]
            if t == "h" and b.get("say"): out.append(b["de"])
            if t in ("p", "r", "warn", "info", "tea"): out += [x if isinstance(x, str) else x[1] for x in b.get("say", [])]
            if t in ("w", "s"): out += [base(x[0]) for x in b["items"]]
            elif t in ("n", "v7"): out += [x[1] for x in b["items"]]
            elif t == "pm": out += [y for x in b["items"] for y in (x[0], x[2])]
            elif t == "cs": out += [" ".join(p[1] for p in x[0]) for x in b["items"]]
            elif t == "clk": out += [f"It's {x[1]}." if en else f"Es ist {x[1]}." for x in b["items"]]
            elif t == "col": out += [x[0] for x in b["items"]]
            elif t == "abc": out += [x[2] for x in b["items"]] + [x[0] for x in b["items"]]
            elif t == "d": out += [x[1] for x in b["lines"]]
            elif t == "z": out += re.split(r"(?<=[.?!])(?<!\d\.) +", b["de"])
            elif t == "mail": out += [s for p in b["body"] for s in re.split(r"(?<=[.?!])(?<!\d\.) +", p)]
            elif t == "art": out += [y[0] for x in b["items"] for y in x[2]]
            elif t == "b": out.append(re.sub(r"\d+\*? |\*", "", " ".join(b["parts"])))
            elif t == "t": out += [c for r in b["rows"] for c in r if german_only(c) and not NO_SAY.search(c)]
        for q in l["quiz"]:
            out += [x for x in (q.get("audio"), q.get("explain"), q.get("say")) if x]
            a = q["answer"] if q["type"] in ("type", "order") else q["options"][q["answer"]]
            if german_only(a) and not q.get("audio"): out.append(a)
    for m in k.get("mails", []):
        out += [m["hi"], m["bye"]] + [s for _, t in m["body"] for s in re.split(r"(?<=[.?!])(?<!\d\.) +", t)]
    return [t for t in (plain(x) for x in out) if t and "↔" not in t]  # «big ↔ small»: ئەپ پەیڤ ب پەیڤ دخوینیت


def second_voices():
    """🎭 دیالۆگێن دو ژنان یان دو زەلامان: کەسێ دووێ ب دەنگەکێ دی (de_m2، de_f2، en_m2، en_f2)"""
    out = {}
    for kf in [ROOT / "assets/kurs.json", *sorted((ROOT / "assets/kurs").glob("*.json"))]:
        lang = "en" if kf.stem.startswith("en") else "de"
        kj = json.loads(kf.read_text(encoding="utf-8"))
        for l in kj["lessons"] + kj.get("grammar", []):
            for b in l["blocks"]:
                if b["k"] == "d":
                    for x in b["lines"]:
                        if len(x) > 3 and x[3].endswith("2"): out.setdefault(f"{lang}_{x[3]}", {})[x[1]] = x[1]
    return out


def _strs(s):
    return [x.replace("\\'", "'") for x in re.findall(r"'((?:[^'\\\\]|\\\\.)*)'", s)]


def cell_speech(row, c):
    """هەمان cellSpeech د course_screens.dart دا"""
    a = row[0].split("/")[0].strip()
    if a in ("ich", "du", "er", "sie", "es", "wir", "ihr", "Sie"):
        return f"{a} {row[c]}"
    return " ".join(row) if row[0].strip().endswith(",") else row[c]


def generated(cur):
    """دەقێن کو د JSON ـێ دا نینن بەلێ ئەپ دخوینیت. ئەگەر کۆد هاتە گوهۆڕین و چ نەهاتە دیتن ➔ خەلەتی (نە بێدەنگی)"""
    de, en = set(), set()
    cap = lambda x: x[:1].upper() + x[1:]
    # 👤 lib/data/pronouns.dart
    src = (ROOT / "lib/data/pronouns.dart").read_text(encoding="utf-8")
    cut = lambda a: src[src.index(a):src.index("\n];", src.index(a))]
    subj = [("ich", 0), ("du", 1), ("er", 2), ("sie", 2), ("wir", 3), ("ihr", 4), ("sie", 5), ("Sie", 5)]
    n0 = 0
    for _, forms, obj in re.findall(r"_Verb\('([^']+)', \[([^\]]+)\], '([^']+)'", cut("const _verbs = [")):
        fs = _strs(forms); n0 += 1
        for p, k in subj:
            de.add(f"{cap(p)} {fs[k]} {obj}.")
    nouns = re.findall(r"\('([^']+)', (true|false),", cut("const _nouns = ["))
    line = lambda a: re.search(re.escape(a) + r" = \{([^}]*)\}", src).group(1)
    pm, pf = _strs(line("const _possM")), _strs(line("const _possF"))
    for n, f in nouns:
        for w in (pf if f == "true" else pm):
            de.add(f"Das ist {w} {n}.")
    for objs, ts in (("const _acc = [", "const _accT = ["), ("const _dat = [", "const _datT = [")):
        os_ = re.findall(r"^  \('([^']+)',", cut(objs), flags=re.M)
        for t in re.findall(r"^  \('([^']+)',", cut(ts), flags=re.M):
            for o in os_:
                de.add(t.replace("___", o))
    assert n0 >= 15 and len(nouns) >= 10 and len(de) > 200, "pronouns.dart changed"
    for _, forms, obj in re.findall(r"_EnVerb\('([^']+)', \[([^\]]+)\], '([^']+)'", src):
        fs = _strs(forms)
        for p, k in (("I", 0), ("You", 1), ("He", 2), ("She", 2), ("We", 3), ("They", 4)):
            en.add(f"{p} {fs[k]} {obj}.")
    for w in ("my", "your", "his", "her", "our", "their"):
        en.add(f"This is {w} book.")
    for w in ("me", "you", "him", "her", "us", "them"):
        en.add(f"Dilin sees {w}.")
    # 🔤 یاریا Konjugation (de + en)
    ex = (ROOT / "lib/screens/games/extra_games.dart").read_text(encoding="utf-8")
    vs = re.findall(r"_Verb\('[^']+', '[^']+', \[([^\]]+)\]\)", ex)
    qs = re.findall(r"_EnQ\('([^']+)', '[^']+', '([^']+)', \[[^\]]*\], '((?:[^'\\\\]|\\\\.)*)'", ex)
    assert len(vs) >= 20 and len(qs) >= 10, "extra_games.dart changed"
    for forms in vs:
        for p, f in zip(("ich", "du", "er", "wir", "ihr", "sie"), _strs(forms)):
            de.add(f"{p} {f}")
    for a, b, c in qs:
        en.add(f"{a} {b} {c}".replace("\\'", "'"))
    # 🎙️ نموونەیێن ڕێکخستنان
    de.add("Hallo! Wie geht es dir heute?"); en.add("Hello! How are you today?")
    # 📘 کارتێن رێزمانێ: خشتە و دێڕ (هەمان رێکا course_screens.dart)
    frag = re.compile(r"[A-Za-zÄÖÜäöüß][A-Za-zÄÖÜäöüß ,.!?\-|/…]+")
    for u in cur["units"]:
        g = u.get("grammar") or {}
        rows = g.get("table") or []
        for r in rows[1:]:
            for c in range(1, len(r)):
                if german_only(cell_speech(r, c)):
                    de.add(cell_speech(r, c))
        for l in g.get("lines") or []:
            t = ". ".join(m.strip() for m in frag.findall(l) if len(m.strip()) > 2)
            t = re.sub(r"([.?!])\. ", r"\1 ", t).replace("|", " ")
            if t:
                de.add(t)
    # 📝 ئەزموونێن وانەیان: بەرسڤا دروست ژی دهێتە خواندن
    e = json.loads((ROOT / "assets/exams.json").read_text(encoding="utf-8"))
    for q in [q for v in e["lektion"].values() for q in v] + [q for p in e["final"]["parts"] for q in p["items"]] + e["placement"]:
        if q.get("audio") or q["type"] in ("truefalse", "picture"):
            continue
        a = str(q["answer"]) if q["type"] in ("type", "order") else q["options"][int(q["answer"])]
        if german_only(a):
            de.add(a)
    return {"de": de, "en": en}


_LATIN = re.compile(r"[A-Za-zÄÖÜäöüß]")
_ARABIC = re.compile(r"[\u0600-\u06FF]")


def german_only(s: str) -> bool:
    """هەمان isGermanOnly د book_screen.dart دا"""
    return bool(_LATIN.search(s)) and not _ARABIC.search(s)


def plain(s: str) -> str:
    return re.sub("[\u2066\u2069]", "", s.replace("**", "")).strip()


def quiz_filled(q: str, a: str) -> str:
    """هەمان _QuizBlockState.filled: رستا تەمام ب بەرسڤێ"""
    arrow = q.find("→")
    if arrow >= 0:
        q = q[arrow + 1:].strip()
    answers = a.split(" / ")
    k = [0]

    def rep(_m):
        if k[0] < len(answers):
            k[0] += 1
            return answers[k[0] - 1]
        return "…"

    q = re.sub(r"_{3,}", rep, q)
    if k[0] == 0:
        q = re.sub(r"\([^)]*/[^)]*\)", lambda _m: a, q, count=1)
    q = re.sub(r"\s*\([^)]*\)", "", q)
    return re.sub(r"\s+([.?!,])", lambda m: m.group(1), q)


# 🗣️ ناڤێن کوردی بۆ خواندنا دروست ل دەنگێ ئەلمانی / ئینگلیزی (تنێ دەنگ، نە نڤیسین)
SAY_AS = {
    "de": {"Koçer": "Kotscher"}, "de_f": {"Koçer": "Kotscher"},
    "en": {"Koçer": "Kotcher"}, "en_m": {"Koçer": "Kotcher"},
}


def say_as(t: str, lang: str) -> str:
    for a, b in SAY_AS.get(lang, {}).items():
        t = t.replace(a, b)
    return t


def clean(t: str) -> str:
    t = t.replace("...", " ").replace("…", " ").replace("___", " ").replace(" / ", ", ").replace("–", ",")
    return " ".join(t.split()).lstrip(",;: ")


# 🎚️ پاقژکرنا دەنگی (بێ پارە): بڕینا بێدەنگیێ، لابرنا کلیک و خشخشێ، EQ بۆ ئاشکەرایێ،
# کۆمپرێسۆرەکێ نەرم، و بلندیا وەکهەڤ (loudness) بۆ هەمی فایلان.
CLEAN_CHAIN = ",".join([
    "silenceremove=start_periods=1:start_threshold=-50dB",
    "areverse", "silenceremove=start_periods=1:start_threshold=-50dB", "areverse",
    "aresample=48000:resampler=soxr",
    "highpass=f=75", "lowpass=f=11500",
    "adeclick=w=55:o=75",
    "afftdn=nf=-28:tn=1",                       # خشخشا مۆدێلێن low / MMS
    "equalizer=f=220:t=q:w=1.0:g=-2.5",         # کێمکرنا «گڤەگڤ»
    "equalizer=f=3200:t=q:w=1.3:g=2.5",         # ئاشکەرایا پیتان
    "equalizer=f=7500:t=q:w=1.5:g=-1.5",        # کێمکرنا «س»ـا تیژ
    "acompressor=threshold=-21dB:ratio=2.5:attack=6:release=90:makeup=2",
    "loudnorm=I=-16:TP=-1.5:LRA=7",
    # بێدەنگیەکا کورت ل دەستپێکێ دا ئێکەم پیت نەهێتە بڕین (iPhone)
    "adelay=150:all=1", "apad=pad_dur=0.25",
    "aresample=24000:resampler=soxr",
])


# 👩 دەنگێ ئافرەتێ (kerstin) ب سروشتی نزمە (~167Hz) ➔ بلندتر و نازکتر (~196Hz):
#    ١) قەبارێ دەنگی ٦٪ بچووکتر (فۆرمانت)  ٢) ١٠٪ بلندتر ب rubberband (فۆرمانت پاراستی)
#    ئەگەر rubberband نەبیت: تنێ ١٠٪ ب asetrate.
FEMININE = {
    "de_f": ("asetrate={sr}*1.06,aresample={sr},atempo=1/1.06,rubberband=pitch=1.10:formant=preserved:pitchq=quality",
             "asetrate={sr}*1.10,aresample={sr},atempo=1/1.10"),
}


def _wav_rate(path):
    with wave.open(path, "rb") as w:
        return w.getframerate()


def to_mp3(wav_path: str, dst: Path, lang: str = ""):
    dst.parent.mkdir(parents=True, exist_ok=True)
    chains = [CLEAN_CHAIN]
    if lang in FEMININE:
        sr = _wav_rate(wav_path)
        chains = [c.format(sr=sr) + "," + CLEAN_CHAIN for c in FEMININE[lang]] + [CLEAN_CHAIN]
    for k, chain in enumerate(chains):
        r = subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path, "-af", chain,
                            "-ac", "1", "-ar", "24000", "-codec:a", "libmp3lame", "-b:a", "80k", str(dst)])
        if r.returncode == 0:
            return
        if k == len(chains) - 1:
            raise RuntimeError("ffmpeg failed")


def piper_voice(lang):
    from piper import PiperVoice  # noqa
    names, _ = PIPER[lang]
    MODELS.mkdir(parents=True, exist_ok=True)
    for name in names:  # ئەگەر مۆدێلەک نەبیت، یێ دی تاقی بکە
        onnx = MODELS / (Path(name).name + ".onnx")
        try:
            for ext in (".onnx", ".onnx.json"):
                p = MODELS / (Path(name).name + ext)
                if not p.exists():
                    subprocess.run(["curl", "-sSfL", "-o", str(p), HF + name + ext], check=True)
            print(f"[{lang}] model {Path(name).name}", flush=True)
            return PiperVoice.load(str(onnx))
        except Exception as e:
            print(f"[{lang}] ! {name}: {e}", flush=True)
            for ext in (".onnx", ".onnx.json"):
                (MODELS / (Path(name).name + ext)).unlink(missing_ok=True)
    raise RuntimeError(f"no model for {lang}")


def piper_say(voice, text, wav_path, length_scale=1.0):
    with wave.open(wav_path, "wb") as wf:
        if hasattr(voice, "synthesize_wav"):  # piper-tts >= 1.3
            try:
                from piper import SynthesisConfig
                cfg = SynthesisConfig(length_scale=length_scale, noise_scale=0.5, noise_w_scale=0.6)
                voice.synthesize_wav(text, wf, syn_config=cfg)
            except ImportError:
                voice.synthesize_wav(text, wf)
        else:
            voice.synthesize(text, wf, length_scale=length_scale, noise_scale=0.5, noise_w=0.6, sentence_silence=0.35)


def mms_model():
    import torch  # noqa
    from transformers import AutoTokenizer, VitsModel
    name = "facebook/mms-tts-kmr-script_latin"
    m = VitsModel.from_pretrained(name)
    m.speaking_rate = MMS_RATE
    m.noise_scale = 0.5
    return AutoTokenizer.from_pretrained(name), m


def mms_say(model, text, wav_path, _scale=1.0):
    import numpy as np, torch, soundfile as sf
    tok, m = model
    inputs = tok(text.lower(), return_tensors="pt")
    with torch.no_grad():
        audio = m(**inputs).waveform[0].numpy()
    sf.write(wav_path, np.asarray(audio, dtype=np.float32), m.config.sampling_rate)


def main():
    jobs = collect()
    only = os.environ.get("LANGS", "de,en,ku").split(",")
    total_new = 0
    for lang in only:
        vfile = OUT / lang / ".version"
        if not vfile.exists() or vfile.read_text().strip() != VOICE_VERSION[lang]:
            # شێوازێ دەنگی هاتە گوهۆڕین ➔ هەمی فایلێن کەڤن ژێببە
            removed = 0
            for f in (OUT / lang).glob("*.mp3"):
                f.unlink(); removed += 1
            print(f"[{lang}] voice style changed → regenerating all ({removed} old files removed)", flush=True)
        todo = {k: v for k, v in jobs[lang].items() if not (OUT / lang / f"{fnv(k)}.mp3").exists() and clean(v)}
        print(f"[{lang}] {len(jobs[lang])} texts, {len(todo)} missing", flush=True)
        if not todo:
            continue
        engine = piper_voice(lang) if lang in PIPER else mms_model()
        say = piper_say if lang in PIPER else mms_say
        scale = PIPER[lang][1] if lang in PIPER else 1.0
        for i, (key, text) in enumerate(todo.items(), 1):
            with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as t:
                tmp = t.name
            try:
                say(engine, say_as(clean(text), lang), tmp, scale)
                to_mp3(tmp, OUT / lang / f"{fnv(key)}.mp3", lang)
                total_new += 1
            except Exception as e:  # ئێک دەنگ سەرنەکەفت: بەردەوام بە
                print(f"  ! {lang} {text[:40]!r}: {e}", flush=True)
            finally:
                os.unlink(tmp)
            if i % 50 == 0:
                print(f"  {lang} {i}/{len(todo)}", flush=True)
        (OUT / lang).mkdir(parents=True, exist_ok=True)
        vfile.write_text(VOICE_VERSION[lang])
    print(f"done: {total_new} new files")


if __name__ == "__main__":
    main()
