"""🎙️ لیستا هەمی دەقێن کوردی یێن کو مامۆستا د کتێبەکێ دا دبێژیت (بێ شرۆڤەیێن درێژ).  python3 voice_lab/ku_texts.py assets/kurs.json"""
import json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from ku_teacher import fnv, plain

isku = lambda c: bool(re.search("[\u0620-\u06d5]", c))
IX = {"w": 1, "s": 1, "col": 1, "n": 2, "v7": 2, "clk": 2, "abc": 3}


def texts(path):
    """[(جۆر، وانە، دەق)] — هەر دەق جارەکێ"""
    out, seen = [], set()

    def a(k, n, t):
        t = plain(str(t))
        if t and isku(t) and t not in seen:
            seen.add(t)
            out.append((k, n, t))
    for l in json.loads(Path(path).read_text(encoding="utf-8"))["lessons"]:
        n = l["n"]
        a("title", n, l["ku"])
        for g in l["goal"]:
            a("goal", n, g)
        for b in l["blocks"]:
            k = b["k"]
            if k == "h":
                a("head", n, b.get("ku") or "")
            if k in IX:
                for x in b["items"]:
                    if len(x) > IX[k]:
                        a("word", n, x[IX[k]])
            if k == "d":
                for x in b["lines"]:
                    a("line", n, x[2])
            if k == "t":
                for r in b["rows"]:
                    for c in r:
                        a("cell", n, c)
        for q in l.get("quiz", []):
            if isinstance(q, dict):
                a("quiz", n, q.get("q") or "")
    return out


if __name__ == "__main__":
    xs = [x for x in texts(sys.argv[1]) if not (Path("assets/tts/ku_t") / f"{fnv(x[2])}.mp3").exists()]
    print(len(xs), sum(len(x[2]) for x in xs))
