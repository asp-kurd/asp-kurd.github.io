"""🎙️ تۆمارەکا درێژ ➔ جهێن برینێ: [long pause] د ناڤبەرا هەر دوو رستان دا.
  python3 voice_lab/ku_cut.py <status.json> <texts.json> <out.json> <پۆلدەر>
texts.json: [{"id": "<session>", "file": "de02a.mp3", "texts": [دەق یان [دەق، …]]}] — رێز هەمان رێزا prompt ـی."""
import json, re, subprocess, sys
from pathlib import Path


def silences(f, d):
    o = subprocess.run(["ffmpeg", "-hide_banner", "-i", str(f), "-af", f"silencedetect=n=-42dB:d={d}", "-f", "null", "-"], capture_output=True, text=True).stderr
    return list(zip([float(x) for x in re.findall(r"silence_start: ([\d.]+)", o)], [float(x) for x in re.findall(r"silence_end: ([\d.]+)", o)]))


def main(status, texts, out, d):
    st = json.loads(Path(status).read_text(encoding="utf-8"))
    takes = []
    for t in json.loads(Path(texts).read_text(encoding="utf-8")):
        m = next(m for m in st["media"] if t["id"] in json.dumps(m) or t["key"] in m.get("prompt", ""))
        f = Path(d) / t["file"]
        if not f.exists():
            subprocess.run(["curl", "-sfL", "-o", str(f), m["url"]], check=True)
        dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(f)], capture_output=True, text=True).stdout)
        say = [re.sub(r"\[[^\]]*\]", "", x).strip() for x in m["prompt"].split("[long pause]")]
        assert len(say) == len(t["texts"]), (t["file"], len(say), len(t["texts"]))
        # درێژترین n-1 بێدەنگی = سنۆرێن رستان
        mid = sorted((s for s in silences(f, .3) if .2 < s[0] and s[1] < dur - .2), key=lambda s: s[0] - s[1])
        need = len(say) - 1
        got = sorted(mid[:need])
        gaps = [round(b - a, 2) for a, b in mid]
        print(t["file"], round(dur, 1), "gap:", gaps[need - 1:need + 2], "min/next")
        bd = [(a + b) / 2 for a, b in got]
        b = [0] + bd + [dur + .1]
        takes.append({"file": t["file"], "cuts": [[round(x, 3), round(y, 3)] for x, y in zip(b, b[1:])], "texts": t["texts"], "say": say})
        for (x, y), s in zip(takes[-1]["cuts"], say):
            v = sum(max(0, min(y, e) - max(x, a)) for a, e in silences(f, .15))
            r = (y - x - v) / max(4, len(s))
            if not .035 < r < .16:
                print("   ?", s, round(y - x - v, 2), "s")
    Path(out).write_text(json.dumps({"voice": "IKne3meq5aSn9XLyUdCD", "takes": takes}, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main(*sys.argv[1:5])
