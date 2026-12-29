"""📗 پەرتووکا «Deutsch mit ASP» ➔ assets/kurs.json (بەشێ «کتێب» د ئەپی دا).
python3 content/kurs/export.py
هەمان ژێدەر (src/*.txt) بۆ PDF ـێ و بۆ ئەپی ➔ هەردەم وەکهەڤن. دەنگ: voice_lab/make_ai_voices.py ڤی فایلی دخوینیت."""
import json, random, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import os
os.chdir(HERE)
import cfg, mails, parse
from parse import laut
from bidi import cuts
WORK = Path(cfg.WORK or HERE)
OUT = f"assets/kurs/en-{cfg.LEVEL.lower()}-{cfg.ED}.json" if cfg.EN else ("assets/kurs.json" if cfg.LEVEL == "A1" else f"assets/kurs/de-{cfg.LEVEL.lower()}.json")

ROOT = HERE.parent.parent
AR = re.compile("[\u0620-\u06d5]")
LAT = "A-Za-zÀ-ÖØ-öø-ÿ"
RUN = re.compile(rf"(?:[„“\"(]*[+\-–]?)(?:[{LAT}*][{LAT}0-9 ,.'’:\-–/!?…&→➔„“\"+()=£€$%*]*[{LAT}*!?.…\-“)]|[{LAT}]\d(?!\d)|[{LAT}])")


def iso(t):
    """لاتینی د ناڤ کوردی دا: ⁦…⁩ دا رێزا پەیڤان تێک نەچیت"""
    t = t.replace("...", "…")
    if not AR.search(t):
        return t.replace("➔", "→")

    def f(m):
        p = cuts(m.group(0).replace("**", "\x01"))
        return "".join(x.replace("\x01", "**").replace("➔", "←") if i % 2 or not re.search(f"[{LAT}]", x) else f1(x.replace("\x01", "**").replace("➔", "→")) for i, x in enumerate(p))

    def f1(s):
        tail, head = "", ""
        while s and ((s.endswith(")") and s.count(")") > s.count("(")) or s[-1] == " "):
            tail, s = s[-1] + tail, s[:-1]
        while s.startswith("(") and s.count("(") > s.count(")"):
            head, s = head + s[0], s[1:]
        if s.count("**") % 2:
            if s.endswith("**"): s, tail = s[:-2], "**" + tail
            elif s.endswith("**."): s, tail = s[:-3], "**." + tail
            elif s.startswith("**"): s, head = s[2:], head + "**"
            else: s, tail = s.replace("**", ""), tail
        if s.endswith(".") and not re.match(r"[A-ZÄÖÜ„][^.]* ", s):
            s, tail = s[:-1], "." + tail
        return f"{head}\u2066{s}\u2069{tail}" if re.search(f"[{LAT}]", s) else head + s + tail
    out, i = "", 0
    for m in RUN.finditer(t):
        out += t[i:m.start()].replace("➔", "←") + f(m)
        i = m.end()
    return out + t[i:].replace("➔", "←")


def wbase(w):
    if cfg.EN: return w
    return re.sub(r", (¨?-\S*|-)", "", re.sub(r" \(Pl\.\)", "", w))


def pages():
    """لاپەڕێ هەر پارچەیەکێ د PDF ـێ دا — ب نڤیسینا ئەلمانی دهێتە دیتن"""
    from pypdf import PdfReader
    nz = lambda s: re.sub(r"[^a-zäöüß0-9]", "", s.lower())
    return {t: [nz(p.extract_text()) for p in PdfReader(WORK / f"roh{t}.pdf").pages] for t in (1, 2)}, nz   # دوو کتێب: وانێن ١–٢٠ و ٢١–٤٠


def ex_page(l, a, z, PG, nz):
    """لاپەڕێ «نۆرا تە یە»: پرسیارێن ئەلمانی یێن وانێ ل کیژ لاپەڕی نە"""
    ks = [nz(e["q"].split("___")[-1]) if e["t"] == "gap" else nz("".join(e.get("o", []))) for e in l["ex"] if e["t"] in ("gap", "sel")]
    sc = {p: sum(len(k) > 5 and k in PG[p - 1] for k in ks) for p in range(a, z + 1)}
    return max(sc, key=lambda p: (sc[p], p)) if any(sc.values()) else z


def first_de(b):
    k = b["k"]
    if k in ("w", "s"): return [x[0] for x in b["items"]]
    if k in ("n", "v7", "clk"): return [x[1] for x in b["items"]]
    if k == "col": return [x[0] for x in b["items"]]
    if k == "abc": return [x[2] for x in b["items"]]
    if k == "d": return [x[1] for x in b["lines"]]
    if k == "z": return [b["de"][:40]]
    if k == "mail": return [b["body"][1][:40]]
    if k == "art": return [y[0] for x in b["items"] for y in x[2]]
    if k == "t": return [c for r in b["rows"] for c in r if not AR.search(c) and re.search(f"[{LAT}]", c)]
    if k == "sign": return b["lines"][:1]
    if k in ("p", "r", "warn", "info"): return sorted(re.findall(rf"[{LAT}][{LAT} ,.?!]+[{LAT}]", b["text"].replace("**", "")), key=len, reverse=True)
    if k == "pm": return [x[0] for x in b["items"]]
    if k == "cs": return [" ".join(t for _, t in ps) for ps, _ in b["items"]]
    if k == "b": return [re.sub(r"\d+\*? |\*", "", " ".join(b["parts"]))]
    return []


# 🔊 هەمی تشتێ بیانی د وانێ دا دهێتە خواندن: رستێن ناڤ شرۆڤەیان ژی (نە یێن خەلەت: «نەبێژە …»)
OK = re.compile(rf"[{LAT}][{LAT}0-9 ,.'’:!?–„“\"-]*")
NO = re.compile(r"(?:نەبێژە|نابێژن|نابێژیت|خەلەت\S*)[\s:(«]*$|\(نە:?\s*$|(?:^|\s)نە\s*$")
RHO = re.compile(r"^\s*(?:✗|نابیت:|خەلەت|\)?\s*ناهێت|رامانا وێ ناکەت)")


DROP = {"ing", "nach, dass", "e – st – t – en – t – en", "Sie", "halb neun!", "halb neun", "der", "die", "das", "kein", "good. However,"} if cfg.EN else {"become", "nach, dass", "e – st – t – en – t – en"}


def sayable(s):
    """دەقێ خواندنێ یێ پاک، یان «»: «the: by bus» ➔ «by bus» · «who / which» ➔ «who, which» · «thirTEEN» ➔ «thirteen»"""
    s = s.replace("**", "").strip().replace(" = ", ", ")
    if re.search(r"\w\(|\)\w|[_=]|^-|\+ s$|/n?s?$", s): return ""
    s = re.sub(r"\(([^()]*)$", "", s) if s.count("(") > s.count(")") else s   # «sechzehn (s»
    s = re.sub(r"^([^()]*)\)$", r"\1", s)
    s = re.sub(r"\s*\(-[^)]*\)", "", s)
    s = re.sub(r"(?<=\S) \(([^()]*)\)(?=$| [·/→])", r", \1", s); s = re.sub(r"[()„“”\"]", "", s)
    s = re.sub(r"(?<=[.?!]) [/·] ", " ", s); s = re.sub(r" [/·→] ", ", ", s)
    s = re.sub(r"^.*-ing: (?=\w)", "", s)
    s = re.sub(r"\s*…\s*[?!]?$", "", s).strip(" …:+"); s = re.sub(r" … ", ", ", s)
    s = re.sub(r"^[\w' +]{1,24}: (?=.)", "", s).replace(" + ", ", ").replace(", ing", "")
    s = re.sub(r"([.?!,]), ", r"\1 ", re.sub(r"^s\. ", "", s))
    s = re.sub(r"^(.*\w[.?!]) [a-zäöü]+(?: [a-zäöü]+)?$", r"\1", s).replace("?.", "?")
    s = re.sub(r", [-¨][-\w]*$", "", s)
    if re.search(r"[a-z][A-Z]|[A-Z]{2}[a-z]", s): s = s.lower()
    return s if OK.fullmatch(s) and len(s) > 2 and not s.endswith("-") and "_" not in s and s not in DROP and "er, es Auto" not in s and len(s) < 170 else ""


def inline(t):
    """پارچێن بیانی د شرۆڤەیێ دا (د ناڤ ⁦…⁩ دا)، بێ نموونێن خەلەت. جودا بیت ➔ [نڤیسین، خواندن]"""
    t, out, bad, end = t.replace("**", ""), [], False, 0
    def add(raw):
        s = sayable(raw)
        if s and s not in [x if isinstance(x, str) else x[1] for x in out]: out.append(s if s == raw else [raw, s])
    if not AR.search(t):
        add(t.strip()); return out
    for m in re.finditer("\u2066([^\u2069]*)\u2069", t):
        b0 = re.search(r"\sنە\s*$", t[:m.start()]) and re.match(r"\w+: \w", m[1])   # «نە has: He doesn't have a car»
        bad = not b0 and bool(NO.search(t[:m.start()]) or RHO.search(t[m.end():]) or (bad and t[end:m.start()].strip() in ("یان", "،", "و")))
        end = m.end()
        raw = m[1].strip()
        if " = " in raw and re.search(r"\d\.?\s*(?:=\s*)?$", t[:m.start()].rstrip("\u2066 ")):   # «14 April = the fourteenth …» ➔ تنێ لایێ راستێ
            s = sayable(raw.split(" = ", 1)[1])
            if s and not bad: out.append([raw, s])
            continue
        if not bad or m[1] in ("I never smoke.", "he works"): add(raw)
    return out


# 🎭 دەنگێ هەر کەسەکی د دیالۆگێ دا: f · m، و f2 · m2 ئەگەر هەردوو ژن یان هەردوو زەلام بن
FEM = re.compile(r"(Frau|Mrs|Ms|Woman|Grandmother|Landlady|Bnar|Avin|Dilin|Dilhin|Huda|Petra|Lana)\b|\w+in$|B$")
FEM_NOT = {"Safin", "Metin"}
NEUTRAL = {"Praxis", "Rezeption", "Notruf", "Shop assistant", "Assistant", "Officer", "Teacher", "Doctor", "Boss", "Operator", "Manager", "Clerk", "Agent"}


def voices(lines):
    who = list(dict.fromkeys(x[0] for x in lines)); g = {}
    for w in who:
        if w not in NEUTRAL: g[w] = "f" if w not in FEM_NOT and FEM.match(w) else "m"
    for w in who:
        if w not in g: g[w] = "m" if "f" in g.values() else "f"
    # A/B: ناڤێ ئەو دبێژیت دەنگی دیار دکەت («Ich heiße Safin» ➔ زەلام)
    for x in lines:
        n = re.search(r"(?:heiße|name's|name is) (\w+)", x[1])
        if n and len(x[0]) == 1 and len(who) == 2:
            s = "f" if n[1] not in FEM_NOT and FEM.match(n[1]) else "m"
            g = {w: s if w == x[0] else ("m" if s == "f" else "f") for w in who}
    seen = set()
    for w in who:
        if g[w] in seen: g[w] += "2"
        seen.add(g[w])
    return g


def quiz(l, rng):
    """پرسیارێن وانێ ب جۆرێن ExamQuestion"""
    q = []
    ex = l["ex"] or [b["ex"] for b in l["blocks"] if b["k"] == "ex"]
    listen = [x for b in l["blocks"] if b["k"] == "listen" for x in b["items"]]
    signs = [b["lines"] for b in l["blocks"] if b["k"] == "sign"]
    rev = any(b["k"] == "rev" for b in l["blocks"]) or cfg.LEVEL != "A1"
    SIGN = 7 if cfg.LEVEL == "A1" else 6  # پرسیارا ئێکێ یا نیشانا دووێ د ئەزموونا دووماهیێ دا
    text = next((b["de"] for b in l["blocks"] if b["k"] == "z"), "\n".join(f"{x[0]}: {x[1]}" for b in l["blocks"] if b["k"] == "d" for x in b["lines"]))
    if cfg.LEVEL != "A1":
        text = "\n\n".join([b["de"] for b in l["blocks"] if b["k"] == "z"] or (["\n".join(x) for x in signs] if l["n"] != 40 else []) + ["\n".join(f"{x[0]}: {x[1]}" for b in l["blocks"] if b["k"] == "d" for x in b["lines"])])
    for i, e in enumerate(ex):
        t = e["t"]
        if t == "sel":
            d = dict(type="choice", q=iso(e["q"]).replace("___", "_____"), options=[iso(o) for o in e["o"]], answer=e["a"])
            full = re.sub(r"\s*\([^)]*\)\s*$", "", e["q"])
            full = full.replace("___", e["o"][e["a"]], 1) if full.count("___") == 1 else e["o"][e["a"]]
            if sayable(re.sub(r" ([.?!,])", r"\1", full)): d["say"] = sayable(re.sub(r" ([.?!,])", r"\1", full))
            if listen and i < len(listen): d.update(type="listen", audio=listen[i])
            elif l["n"] == 40: d["prompt"] = "\n".join(signs[0] if i < SIGN else signs[1]) if i <= SIGN else text
            elif rev and re.match(r"[A-ZÄÖÜ][^_.\u0620-\u06d5]*\?(?: \(|$)", e["q"]): d.update(prompt=text, q=re.sub(r" \([^)]*\)$", "", e["q"]))
            q.append(d)
        elif t == "gap":
            if AR.search(e["a"]) or " " in e["a"].replace(" / ", "/") or e["q"].count("___") > 1:
                if AR.search(e["a"]):
                    q.append(dict(type="choice", q="ناڤێ پیتا J ب ئەلمانی چییە؟", options=["جێی", "یۆت", "یا"], answer=1))
                elif e["a"] == "am um":
                    q.append(dict(type="choice", q="Der Termin ist _____ Montag _____ 14 Uhr.", options=["am … um", "um … am", "im … um"], answer=0))
                else:
                    q.append(dict(type="type", q=iso(e["q"]).replace("___", "_____"), options=[], answer=e["a"]))
            else:
                full = re.sub(r"\s*\([^)]*\)\s*$", "", e["q"]).replace("___", e["a"].split(" / ")[0], 1)
                d = dict(type="type", q=iso(e["q"]).replace("___", "_____"), options=[], answer=e["a"])
                if not AR.search(full) and not re.search(r"[=+]|\(", full): d["explain"] = full
                q.append(d)
        elif t in ("ord", "de"):
            s = re.sub(r" ([.?!,])", r"\1", " ".join(e["tok"])) if t == "ord" else e["a"][0]
            if "…" in s or "," in s.split()[0]: continue
            q.append(dict(type="order", q="|".join(re.sub(r"[.?!]$", "", s).split()), options=[], answer=s, prompt=iso(e["ku"] if t == "ord" else e["q"])))
        elif t == "match":
            ps = e["pairs"]
            for k, (a, b) in enumerate(rng.sample(ps, min(2, len(ps)))):
                o = [y for _, y in ps]; rng.shuffle(o)
                q.append(dict(type="listen" if k else "choice", q="🎧" if k else a, options=o, answer=o.index(b), audio=a))
    # 🎧 گوهداری ژ رستێن وانێ
    pool = [(x[0], x[1]) for b in l["blocks"] if b["k"] in ("s", "w") for x in b["items"] if "/" not in x[0] and "€" not in x[0]]
    pool += [(x[1], x[2]) for b in l["blocks"] if b["k"] == "d" for x in b["lines"]]
    pool = [(wbase(a), b) for a, b in pool if len(b) < 60]
    if len(pool) >= 4 and l["n"] != 40:
        for a, b in rng.sample(pool, 2):
            o = sorted({y for x, y in pool if y != b}, key=lambda y: (abs(len(y) - len(b)), y))[:4]; o = rng.sample(o, 2) + [b]; rng.shuffle(o)
            q.append(dict(type="listen", q="🎧", options=[iso(y) for y in o], answer=o.index(b), audio=a))
    if l["n"] != 40:  # ژ ساناهی بۆ زەحمەت
        rank = dict(choice=0, listen=1, order=2, type=3)
        q.sort(key=lambda d: rank[d["type"]] + rng.random() * 1.6)
    return q


def main():
    L, GR, out, gram = parse.load(), parse.gram(), [], []
    seq = [x for l in L for x in [l] + [g for g in GR if g["after"] == l["n"]]]
    PAG, nz = pages()
    raw = {t: json.loads((WORK / f"pages{t}.json").read_text()) for t in (1, 2)}
    start = {int(k): v for t in (1, 2) for k, v in raw[t].items() if k.isdigit()}
    nxt = {a["n"]: start[b["n"]] for a, b in zip(seq, seq[1:])}; nxt[[x for x in seq if x.get("after", x["n"]) <= 20][-1]["n"]] = raw[1]["T1"]; nxt[seq[-1]["n"]] = raw[2]["A7"]
    for l in seq:
        rng = random.Random(l["n"])
        bl = []
        PG = PAG[1 if l.get("after", l["n"]) <= 20 else 2]
        a = cur = start[l["n"]]; z = nxt[l["n"]] - 1
        for b in l["blocks"]:
            k = b["k"]; c = json.loads(json.dumps(b))
            for t in first_de(b)[:3]:
                key = nz(wbase(t))
                hit = [p for p in range(cur, z + 1) if len(key) > 5 and key in PG[p - 1]]
                if hit: cur = hit[0]; break
            c["pg"] = cur
            if k == "ex": continue
            if k in ("p", "r", "warn", "info"): c["text"] = iso(b["text"]); c["say"] = inline(c["text"])
            if k in ("w",): c["items"] = [[x[0], iso(x[1]), x[2], laut(wbase(x[0]))] for x in b["items"]]
            if k == "s": c["items"] = [[x[0], iso(x[1]), laut(x[0]) if "€" not in x[0] else ""] for x in b["items"]]
            if k == "n": c["items"] = [[*x, laut(x[1])] for x in b["items"]]
            if k == "col": c["items"] = [[*x, laut(x[0])] for x in b["items"]]
            if k == "t": c["head"], c["rows"] = [iso(x) for x in b["head"]], [[iso(x) for x in r] for r in b["rows"]]
            if k == "d": V = voices(b["lines"]); c["lines"] = [[x[0], x[1], iso(x[2]), V[x[0]]] for x in b["lines"]]
            if k == "tea": c["text"] = iso(b["text"]); c["say"] = inline(c["text"])
            if k == "st": c["items"] = [iso(x) for x in b["items"]]
            if k == "pm": c["items"] = [[x[0], iso(x[1]), x[2], iso(x[3])] for x in b["items"]]
            if k == "cs": c["items"] = [[ps, iso(ku)] for ps, ku in b["items"]]
            if k == "ref": g = next(g for g in GR if g["n"] == b["n"]); c.update(ku=iso(g["ku"]), gram=g["gram"], page=start[g["n"]], after=g["after"]); c.pop("pg")
            if k == "v7": c["items"] = [[x[0], x[1], iso(x[2])] for x in b["items"]]
            if k == "rev": c["items"] = [[x[0], iso(x[1])] for x in b["items"]]
            if k == "h":
                c["ku"] = iso(b["ku"])
                if sayable(b["de"]) and not re.search(r"[+=]", b["de"]) and not b["de"].startswith("Wh-"): c["say"] = 1
            if k in ("b", "z", "mail") and b.get("ku"): c["ku"] = iso(b["ku"])
            bl.append(c)
        for i in range(len(bl) - 2, -1, -1):  # سەردێڕ دگەل پارچەیا پشتی خۆ یە
            if bl[i]["k"] == "h": bl[i]["pg"] = bl[i + 1].get("pg", bl[i]["pg"])
        (gram if "gram" in l else out).append(dict(**({"gram": l["gram"], "after": l["after"]} if "gram" in l else {}), n=l["n"], de=l["de"], ku=iso(l["ku"]), pose=l["pose"], goal=[iso(g) for g in l["goal"]], page=a, exPage=max(ex_page(l, a, z, PG, nz), max(b.get("pg", a) for b in bl)), blocks=bl, quiz=quiz(l, rng), **({"say": 1} if sayable(l["de"]) else {})))
    (ROOT / OUT).parent.mkdir(exist_ok=True)
    (ROOT / OUT).write_text(json.dumps(dict(version=1, lessons=out, **({"grammar": gram} if gram else {}), mailPage=raw[2]["A7"], mails=[dict(m, taskKu=iso(m["taskKu"]), tr=iso(m["tr"])) for m in mails.load()]), ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    from collections import Counter
    print(len(out), "lessons", Counter(q["type"] for l in out for q in l["quiz"]), min(len(l["quiz"]) for l in out), max(len(l["quiz"]) for l in out))


main()
