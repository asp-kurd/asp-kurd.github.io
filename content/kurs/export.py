"""📗 پەرتووکا «Deutsch mit Poya» ➔ assets/kurs.json (بەشێ «کتێب» د ئەپی دا).
python3 content/kurs/export.py
هەمان ژێدەر (src/*.txt) بۆ PDF ـێ و بۆ ئەپی ➔ هەردەم وەکهەڤن. دەنگ: voice_lab/make_ai_voices.py ڤی فایلی دخوینیت."""
import json, random, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import os
os.chdir(HERE)
import parse
from lautschrift import laut

ROOT = HERE.parent.parent
AR = re.compile("[\u0620-\u06d5]")
LAT = "A-Za-zÀ-ÖØ-öø-ÿ"
RUN = re.compile(rf"(?:[„“\"(]*[+\-–]?)(?:[{LAT}*][{LAT}0-9 ,.'’:\-–/!?…&→➔„“\"+()·*]*[{LAT}*!?.…\-“)]|[{LAT}])")


def iso(t):
    """لاتینی د ناڤ کوردی دا: ⁦…⁩ دا رێزا پەیڤان تێک نەچیت"""
    t = t.replace("...", "…").replace("➔", "→")
    if not AR.search(t):
        return t

    def f(m):
        s, tail, head = m.group(0), "", ""
        while s and ((s.endswith(")") and s.count(")") > s.count("(")) or s[-1] == " "):
            tail, s = s[-1] + tail, s[:-1]
        while s.startswith("(") and s.count("(") > s.count(")"):
            head, s = head + s[0], s[1:]
        if s.count("**") % 2:
            if s.endswith("**"): s, tail = s[:-2], "**" + tail
            elif s.startswith("**"): s, head = s[2:], head + "**"
            else: s, tail = s.replace("**", ""), tail
        if s.endswith(".") and not re.match(r"[A-ZÄÖÜ„][^.]* ", s):
            s, tail = s[:-1], "." + tail
        return f"{head}\u2066{s}\u2069{tail}" if re.search(f"[{LAT}]", s) else head + s + tail
    out, i = "", 0
    for m in RUN.finditer(t):
        out += t[i:m.start()].replace("→", "←") + f(m)
        i = m.end()
    return out + t[i:].replace("→", "←")


def wbase(w):
    return re.sub(r", (¨?-\S*|-)", "", re.sub(r" \(Pl\.\)", "", w))


def quiz(l, rng):
    """پرسیارێن وانێ ب جۆرێن ExamQuestion"""
    q = []
    ex = l["ex"] or [b["ex"] for b in l["blocks"] if b["k"] == "ex"]
    listen = [x for b in l["blocks"] if b["k"] == "listen" for x in b["items"]]
    signs = [b["lines"] for b in l["blocks"] if b["k"] == "sign"]
    rev = any(b["k"] == "rev" for b in l["blocks"])
    text = next((b["de"] for b in l["blocks"] if b["k"] == "z"), "\n".join(f"{x[0]}: {x[1]}" for b in l["blocks"] if b["k"] == "d" for x in b["lines"]))
    for i, e in enumerate(ex):
        t = e["t"]
        if t == "sel":
            d = dict(type="choice", q=iso(e["q"]).replace("___", "_____"), options=[iso(o) for o in e["o"]], answer=e["a"])
            if listen and i < len(listen): d.update(type="listen", audio=listen[i])
            elif l["n"] == 40: d["prompt"] = "\n".join(signs[0] if i < 7 else signs[1]) if i < 8 else text
            elif rev and re.match(r"[A-ZÄÖÜ][^_.\u0620-\u06d5]*\?(?: \(|$)", e["q"]): d.update(prompt=text, q=re.sub(r" \([^)]*\)$", "", e["q"]))
            q.append(d)
        elif t == "gap":
            if AR.search(e["a"]) or " " in e["a"] or e["q"].count("___") > 1:
                if AR.search(e["a"]):
                    q.append(dict(type="choice", q="ناڤێ پیتا J ب ئەلمانی چییە؟", options=["جێی", "یۆت", "یا"], answer=1))
                elif e["a"] == "am um":
                    q.append(dict(type="choice", q="Der Termin ist _____ Montag _____ 14 Uhr.", options=["am … um", "um … am", "im … um"], answer=0))
                else:
                    q.append(dict(type="type", q=iso(e["q"]).replace("___", "_____"), options=[], answer=e["a"]))
            else:
                full = re.sub(r"\s*\([^)]*\)\s*$", "", e["q"]).replace("___", e["a"], 1)
                d = dict(type="type", q=iso(e["q"]).replace("___", "_____"), options=[], answer=e["a"])
                if not AR.search(full) and not re.search(r"[=+]|\(", full): d["explain"] = full
                q.append(d)
        elif t in ("ord", "de"):
            s = re.sub(r" ([.?!,])", r"\1", " ".join(e["tok"])) if t == "ord" else e["a"][0]
            if "…" in s: continue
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
    L, out = parse.load(), []
    for l in L:
        rng = random.Random(l["n"])
        bl = []
        for b in l["blocks"]:
            k = b["k"]; c = json.loads(json.dumps(b))
            if k == "ex": continue
            if k in ("p", "r", "warn"): c["text"] = iso(b["text"])
            if k in ("w",): c["items"] = [[x[0], iso(x[1]), x[2], laut(wbase(x[0]))] for x in b["items"]]
            if k == "s": c["items"] = [[x[0], iso(x[1]), laut(x[0]) if "€" not in x[0] else ""] for x in b["items"]]
            if k == "n": c["items"] = [[*x, laut(x[1])] for x in b["items"]]
            if k == "col": c["items"] = [[*x, laut(x[0])] for x in b["items"]]
            if k == "t": c["head"], c["rows"] = [iso(x) for x in b["head"]], [[iso(x) for x in r] for r in b["rows"]]
            if k == "d": c["lines"] = [[x[0], x[1], iso(x[2])] for x in b["lines"]]
            if k == "v7": c["items"] = [[x[0], x[1], iso(x[2])] for x in b["items"]]
            if k == "rev": c["items"] = [[x[0], iso(x[1])] for x in b["items"]]
            if k == "h": c["ku"] = iso(b["ku"])
            if k in ("b", "z", "mail") and b.get("ku"): c["ku"] = iso(b["ku"])
            bl.append(c)
        out.append(dict(n=l["n"], de=l["de"], ku=iso(l["ku"]), pose=l["pose"], goal=[iso(g) for g in l["goal"]], blocks=bl, quiz=quiz(l, rng)))
    (ROOT / "assets/kurs.json").write_text(json.dumps(dict(version=1, lessons=out), ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    from collections import Counter
    print(len(out), "lessons", Counter(q["type"] for l in out for q in l["quiz"]), min(len(l["quiz"]) for l in out), max(len(l["quiz"]) for l in out))


main()
