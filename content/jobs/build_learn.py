"""💼 فێربوونا نوو یا کاران ➔ assets/jobs.json (بەشێ «learn» یێ هەر کارەکی)
T = رۆژەکا کاری · Q = تێگەهشتن · S = چ دبێژی؟ · G = رێزمان · I = هەڤپەیڤینا کاری
python3 content/jobs/build_learn.py"""
import json, random, re
from pathlib import Path

H = Path(__file__).resolve().parent
P = H.parents[1] / "assets/jobs.json"
out, cur = {}, None
for n, r in enumerate((H / "learn.txt").read_text(encoding="utf-8").splitlines(), 1):
    if not r.strip(): continue
    if r[0] == "#": cur = out[r[1:].strip()] = dict(text=[], q=[], say=[], gap=[], talk=[]); continue
    k, f = r[0], [x.strip() for x in r[1:].split("|")]
    need = dict(T=2, Q=4, S=5, G=4, I=4)[k]
    assert len(f) == need and all(f), (n, r)
    rng = random.Random(n)
    def opts(right, wrong):
        o = [right, *wrong]; rng.shuffle(o); assert len(set(o)) == 3, (n, r); return dict(options=o, answer=o.index(right))
    if k == "T": cur["text"].append(f)
    if k == "Q": cur["q"].append(dict(q=f[0], **opts(f[1], f[2:])))
    if k == "S": cur["say"].append(dict(q=f[0], ku=f[4], **opts(f[1], f[2:4])))
    if k == "G": assert f[0].count("___") == 1, (n, r); cur["gap"].append(dict(q=f[0], **opts(f[1], f[2:])))
    if k == "I": cur["talk"].append(f)
d = json.loads(P.read_text(encoding="utf-8"))
ids = [j["id"] for j in d["jobs"]]
assert set(out) == set(ids), set(out) ^ set(ids)
for j in d["jobs"]:
    l = out[j["id"]]; assert [len(l[k]) for k in ("text", "q", "say", "gap", "talk")] == [5, 3, 5, 4, 3], (j["id"], {k: len(v) for k, v in l.items()})
    j["learn"] = l
P.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
print(len(out), "jobs", sum(len(v) for l in out.values() for v in l.values()), "new entries")
