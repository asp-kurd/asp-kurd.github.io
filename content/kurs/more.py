"""➕ «پتر راهێنان»: ژ پەیڤ و رستێن پشکنی یێن وانێ دهێنە چێکرن (هەر جار هەمان ئەنجام)."""
import random, re
AR = re.compile('[\u0620-\u06d5]')


def pairs(l):
    """ژ خشتان: خانەیا لاتینی + ستوونا «رامان» یا ل تەنشتێ"""
    for b in l['blocks']:
        if b['k'] != 't': continue
        for r in b['rows']:
            for i in range(1, min(len(r), len(b['head']))):
                a, k = r[i - 1].replace('**', '').strip(), r[i].strip()
                if b['head'][i] == 'رامان' and re.search('[A-Za-z]', a) and not AR.search(a) and AR.search(k) and not re.search(r"[+=→➔/]|^-|n't|\bnot\b", a) and '،' not in k: yield a, k


def words(l, wbase):
    out = [(a, k) for a, k in pairs(l) if len(k) <= 24 and '/' not in k and ',' not in a and len(a.split()) <= 4 and not re.search(r'[.?!…]|\d', a) and '؛' not in k]
    out = [(a, re.sub(r'\s*\([^)]*\)', '', k)) for a, k in out]
    for b in l['blocks']:
        if b['k'] != 'w': continue
        for x in b['items']:
            w, k = wbase(x[0]).strip(), x[1].strip()
            if ' / ' in w or '…' in w or len(k) > 26 or len(w) > 24 or re.search(r'[.?!]$', w) or re.search(r'\d', w): continue
            out.append((w, re.sub(r'\s*\([^)]*\)', '', k)))
    seen, res = set(), []
    for w, k in out:
        if w.lower() in seen or k in seen: continue
        seen |= {w.lower(), k}; res.append((w, k))
    return res


def sents(l):
    out = [(a, k) for a, k in pairs(l) if re.fullmatch(r"[A-ZÄÖÜ][A-Za-zÄÖÜäöüßéç'’ ,-]+[.?]", a) and 4 <= len(a.split()) <= 8 and ' / ' not in k and len(re.findall(r'[.؟!]', k)) <= 1]
    for b in l['blocks']:
        ps = [(x[0], x[1]) for x in b['items']] if b['k'] == 's' else [(x[1], x[2]) for x in b['lines']] if b['k'] == 'd' else []
        for s, k in ps:
            if not re.fullmatch(r"[A-ZÄÖÜ][A-Za-zÄÖÜäöüßéç'’ ,-]+[.?]", s) or not 4 <= len(s.split()) <= 8: continue
            if ' / ' in k or len(re.findall(r'[.؟!]', k)) > 1: continue
            out.append((s, k))
    return out


def more(l, pool, wbase, en):
    """pool = وانێن پەیڤ ژێ دهێن (بۆ پێداچوونێ: هەمی یێن پشکێ)"""
    if l['n'] == 40: return []
    r = random.Random(l['n'] * 7 + en)
    W, S = [], []
    for x in pool:
        W += words(x, wbase); S += sents(x)
    ks = set(); W = [w for w in W if not (w[1] in ks or ks.add(w[1]))]
    used = ' '.join(str(e) for e in l['ex'])
    fresh = [w for w in W if w[0] not in used]
    r.shuffle(fresh); rest = [w for w in W if w not in fresh]; r.shuffle(rest)
    q = fresh + rest; ex = []
    for i in range(2):  # گرێدان
        p = q[i * 5:i * 5 + 5]
        if len(p) == 5: ex.append(dict(t='match', pairs=[list(x) for x in p]))
    for w, k in (q[10:13] if len(q) >= 13 else []):  # رامان
        o = [y for x, y in W if y != k]; r.shuffle(o); o = o[:2] + [k]; r.shuffle(o)
        ex.append(dict(t='sel', q=w, o=o, a=o.index(k)))
    norm = lambda s: re.sub(r'[^a-zäöüß]', '', s.lower())
    have = {norm(''.join(e['tok'])) for e in l['ex'] if e['t'] == 'ord'}
    S = [s for s in dict.fromkeys(S) if norm(s[0]) not in have]; r.shuffle(S)
    for s, k in S[:5]:  # رێزکرنا رستێ
        ex.append(dict(t='ord', tok=s[:-1].split() + [s[-1]], ku=k))
    for w, k in (q[13:17] if len(q) >= 14 else q[10:] if len(q) > 10 else q[5:9] if len(q) < 10 else []):  # وەرگێڕان
        ex.append(dict(t='de', q=k, a=[w]))
    return ex
