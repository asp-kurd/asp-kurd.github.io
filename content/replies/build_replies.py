"""content/replies/replies.txt ➔ assets/replies.json"""
import json
from pathlib import Path
R = Path(__file__).resolve().parents[2]
units = {u["id"] for u in json.loads((R / "assets/curriculum.json").read_text(encoding="utf-8"))["units"]}
out = {}
for ln in (R / "content/replies/replies.txt").read_text(encoding="utf-8").splitlines():
    if not ln.strip() or ln.startswith("#"): continue
    a, _, b = ln.partition("||")
    u, q, ok, w1, w2, qk, ak = [x.strip() for x in a.split("|")]
    u = "unit_" + u
    assert u in units, u
    assert len({ok, w1, w2}) == 3, ln
    e = dict(de=[q, ok, w1, w2], ku=[qk, ak])
    if b.strip():
        e["en"] = [x.strip() for x in b.split("|")]
        assert len(e["en"]) == 4 and len(set(e["en"][1:])) == 3, ln
    out[u] = e
miss = [u for u in units if u not in out and not any(k in u for k in ("alpha", "abc"))]
assert not miss, miss
(R / "assets/replies.json").write_text(json.dumps({"items": out}, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
print(len(out), "replies")
