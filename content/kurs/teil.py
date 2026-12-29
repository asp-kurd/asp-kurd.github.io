"""📚 هەر ئاست دوو کتێبن: A1 = وانێن ١–٢٠، A1.5 = وانێن ٢١–٤٠. تشتێن هەڤپشک یێن هەردوو کتێبان: پەڕێ خودانی، ناڤەرۆک، تاقیکرنا مەزن، رستێن هەر رۆژ، تێبینی."""
import json, os, random, re
import cfg
from build import E, L as ALL, cell, exs, kn, mix, one, piko, wbase, word
import more as M

EN, T1 = cfg.EN, cfg.TEIL == 1
RANGE = f'وانە {kn(cfg.VON)}–{kn(cfg.BIS)}'
DAYS = [cfg.VON + i for i in (0, 4, 9, 14, 19)]
PF = f'pages{cfg.TEIL}.json'
PG = json.load(open(PF)) if os.path.exists(PF) else {}
import build as _B; _B.PGS.update({str(k): v for k, v in PG.items()})
OTHER = cfg.LEVEL + ('.5' if T1 else '')
g = lambda s: f'<bdi class="g">{s}</bdi>'
ORT = {'A1.5': 'پرا دەلال، زاخۆ', 'A2.5': 'کەلەها هەولێرێ', 'B1.5': 'ئامێدی'} | dict(zip(('A1', 'A2', 'B1'), {'de': ('دەروازەیا براندنبورگ، بەرلین', 'کاتدرالا کۆلنێ', 'دۆما بەرلینێ و بورجا تەلەفزیۆنێ'), 'uk': ('Big Ben، لەندەن', 'Tower Bridge، لەندەن', 'London Eye، لەندەن'), 'us': ('Capitol، واشنتۆن', 'Golden Gate، سان فرانسیسکۆ', 'نیویۆرک')}[cfg.ED if EN else 'de']))
WB = f'تە کتێبا {cfg.LEVEL} تەمام کر، دەستخۆش! ئەڤە کتێبا دووێ یا هەمان ئاستە: وانێن ٢١ هەتا ٤٠. ل ڤێرێ رستە درێژتر دبن، ئیمەیلان دنڤیسی، و ل دووماهیێ ب ئەزموونەکا نموونەیی خۆ تاقی دکەی. ئەگەر تشتەک ژ کتێبا ئێکێ ژ بیرا تە چووبیت، ل دووماهیا ڤێ کتێبێ رێزمان ب ئێک نێرین هەیە.'

def extra(z):
    x = [('S1', 'رستێن هەر رۆژ'), ('A1', 'رێزمان ب ئێک نێرین'), ('A2', 'کارێن هەرە گرنگ')]
    x = [('T1', f'تاقیکرنا مەزن: {RANGE}')] + x if T1 else [('A7', 'ئیمەیل بۆ ئەزموونێ')] + x + [('A3', z + ' شاشیێن بەربەلاڤ')]
    return x + [('A4', 'بەرسڤێن راهێنانان'), ('A5', 'فەرهەنگۆک'), ('A6', 'باوەرنامە')]

def owner():
    """پەڕێ دووێ: ناڤێ خودانی + هەردوو کتێبێن ئاستی"""
    def b(t, r, on, l): return f'<div class="{"on" if on else ""}"><b class="g">{t}</b><span>{r}</span><small>{l}</small>{"<em>ئەڤ کتێبە</em>" if on else ""}</div>'
    k = lambda a: ' · '.join(mix(re.sub(r':.*|^پێداچوونا.*|^ئەزموونا.*', '', l['ku']).strip()) for l in ALL if l['n'] in a)
    return f'''<section class="fm own" id="F0"><div class="big2"><small class="g" dir="ltr">{cfg.TITLE}</small><b class="g">{cfg.STUFE}</b><span>کتێبا {'١' if T1 else '٢'} · {RANGE}</span></div>
<img src="{piko('wave', 520)}"><div class="nm"><h3><span>ئەڤ کتێبە یا …</span><em class="g" dir="ltr">{"This book belongs to …" if EN else "Dieses Buch gehört …"}</em></h3><p>ناڤ<i></i></p><p>رۆژا دەستپێکێ<i></i></p><p>رۆژا تەمامکرنێ<i></i></p></div>
<h3><span>ئاستێ {g(cfg.LEVEL)} دوو کتێبن</span></h3><div class="two">{b(cfg.LEVEL, 'کتێبا ١ · وانە ١–٢٠', T1, k((2, 9, 16, 19)))}{b(cfg.LEVEL + '.5', 'کتێبا ٢ · وانە ٢١–٤٠', not T1, k((24, 30, 34, 38)))}</div>
<p class="imp">© {kn(2026)} {g('ASP')} · {g('asp-poya.com')}{' · وێنەیێ بەرگی: ' + mix(ORT[cfg.STUFE]) if cfg.STUFE in ORT else ''}<br>هەمی ماف پاراستینە. کۆپیکرن و بەلاڤکرنا ڤێ کتێبێ بێ دەستووری قەدەغەیە.<br><a href="#F3">ناڤەرۆک: لاپەڕێ {kn(PG.get("F3",""))}</a></p></section>'''

def both(): return f'<p>ئەڤ ئاستە دوو کتێبە: {g(cfg.LEVEL)} (وانێن ١–٢٠) و {g(cfg.LEVEL + ".5")} (وانێن ٢١–٤٠). پلان بۆ هەردووکان پێکڤەیە، و ئەڤ کتێبە نیڤا {"ئێکێ" if T1 else "دووێ"} یە.</p>'

def toc(L, EX):
    rv = lambda l: any(x['k'] == 'rev' for x in l['blocks']) or l['n'] == 40
    a = lambda k, n, t, s, c='': f'<a href="#{k}" class="{c}"><b>{n}</b><span>{t}{s}</span><i>{kn(PG.get(k.lstrip("L"), ""))}</i></a>'
    o = f'<section class="fm" id="F3"><h2 class="big">ناڤەرۆک <small>{cfg.TITLE} · {cfg.STUFE}</small></h2><div class="toc t2">'
    o += ''.join(a(k, '•', t, '', 'x') for k, t in (('F0', 'ئەڤ کتێبە یا …'), ('F1', 'چاوا ڤێ پەرتووکێ ب کار بینی؟'), ('F2', 'پلانا خۆ هەلبژێرە')))
    o += ''.join(a(f'L{l["n"]}', 'ر' + kn(l['gram']) if l.get('gram') else kn(l['n']), mix(l['ku']), f'<small>{E(l["de"])}</small>', 'gm' if l.get('gram') else 'rv' if rv(l) else '') for l in _B.seq(L))
    return o + ''.join(a(k, '+', t, '', 'x') for k, t in EX) + f'</div><div class="pkr"><img src="{piko("coach", 420)}"></div></section>'

def _test():
    """٣٠ پرسیار ژ هەمی وانێن ڤێ کتێبێ (هەردەم هەمان ئەنجام)"""
    L = [l for l in ALL if cfg.VON <= l['n'] <= cfg.BIS]; r = random.Random(f'{cfg.LANG}{cfg.STUFE}')
    W, S, ks, ss = [], [], set(), set()
    for l in L:
        w = [x for x in M.words(l, wbase) if x[1] not in ks]; r.shuffle(w)
        for x in w[:4]: ks.add(x[1]); W.append(x)
        s = [x for x in M.sents(l) if x[0] not in ss]; r.shuffle(s)
        for x in s[:1]: ss.add(x[0]); S.append(x)
    r.shuffle(W); r.shuffle(S); ex = []
    for w, k in W[:10]:
        o = [y for _, y in W if y != k]; r.shuffle(o); o = o[:2] + [k]; r.shuffle(o); ex.append(dict(t='sel', q=w, o=o, a=o.index(k)))
    ex += [dict(t='match', pairs=[list(x) for x in W[10 + 5 * i:15 + 5 * i]]) for i in range(2)]
    ex += [dict(t='ord', tok=s[:-1].split() + [s[-1]], ku=k) for s, k in S[:8]]
    return ex + [dict(t='de', q=k, a=[w]) for w, k in W[20:30]]

TEST = _test() if T1 else []

def phrases(L):
    o = ''
    if T1:
        b = exs(TEST, 0, start=1).replace('پتر راهێنان <small>بەرسڤ ل دووماهیا پەرتووکێ نە</small>', 'خۆ تاقی بکە <small>٣٠ پرسیار · بەرسڤ ل دووماهیا کتێبێ نە</small>').replace('class="ex mo"', 'class="ex mo gt2"')
        b = re.sub(r'<b class="no">([٠-٩]+)</b>', lambda m: f'<b class="no">{kn(int(m[1].translate(str.maketrans("٠١٢٣٤٥٦٧٨٩", "0123456789"))) - 1)}</b>', b)
        o += f'<section class="fm" id="T1"><h2 class="big">تاقیکرنا مەزن <small>{RANGE}</small></h2><p>تە بیست وانە تەمام کرن! بێ سەحکرنا وانان بەرسڤ بدە، پاشی بەرسڤێن خۆ راست بکە و خالان بنڤیسە. هەر بەرسڤەکا دروست ئێک خالە.</p>{b}<table class="wk"><tr><th>٢٥–٣٠ خال</th><th>١٨–٢٤ خال</th><th>١–١٧ خال</th><th>خالێن من</th></tr><tr><td class="c2">نایاب! دەست ب کتێبا {g(OTHER)} بکە.</td><td class="c1">باشە! خەلەتیێن خۆ دووبارە بکە.</td><td class="a">وانێن پێداچوونێ جارەکا دی بخوینە.</td><td>…… / ٣٠</td></tr></table></section>'
    r = random.Random(7); P = []; seen = set()
    for l in L:
        c = [(s, k, 0 if b['k'] == 's' else 1) for b in l['blocks'] if b['k'] in ('s', 'd') for s, k in ([(x[0], x[1]) for x in b['items']] if b['k'] == 's' else [(x[1], x[2]) for x in b['lines']])]
        c = [x for x in c if 2 <= len(x[0].split()) <= 8 and len(x[0]) <= 44 and len(x[1]) <= 46 and x[0][-1] in '.?!' and not re.search(r'[/€$£…=(]|\*', x[0] + x[1].replace('(', '')) and x[0] not in seen]
        r.shuffle(c); c.sort(key=lambda x: x[2])
        for x in c[:3]: seen.add(x[0]); P.append((l['n'], x[0], x[1]))
    o += f'<section class="fm" id="S1"><h2 class="big">رستێن هەر رۆژ <small>{len(P)} {"sentences" if EN else "Sätze"}</small></h2><p>ئەڤ رستە ژ وانێن ڤێ کتێبێ نە. رۆژێ پێنج رستان ب دەنگێ بلند بێژە، پاشی لایێ کوردی ڤەشێرە و دووبارە بکە. ژمارە وانەیا وێ یە؛ دەنگێ وێ د ئەپی دایە.</p><div class="ph">' + ''.join(f'<div><i>{kn(n)}</i><p><b class="g" dir="ltr">{E(a)}</b><span>{mix(k)}</span></p></div>' for n, a, k in P) + '</div></section>'
    return o

def test_ans(ans):
    return '<h4>تاقیکرنا مەزن</h4>' + ''.join(f'<p><b>{kn(i)}</b>{ans(e)}</p>' for i, e in enumerate(sorted(TEST, key=lambda e: e['i']), 1)) if T1 else ''

def notes():
    """پەڕێن تێبینیان: دا ژمارا پەڕان ل سەر ٤ بهێتە پارڤەکرن (بۆ چاپێ)"""
    return ''.join(f'<section class="fm nts"><h2 class="big">تێبینیێن من <small>{"My notes" if EN else "Meine Notizen"}</small></h2>' + '<i></i>' * 21 + '</section>' for _ in range(PG.get('pad', 0)))

def done(): return f'ب سەرکەفتیانە وانێن {kn(cfg.VON)} هەتا {kn(cfg.BIS)} یێن کتێبا {g(cfg.TITLE + " " + cfg.STUFE)} تەمام کرن.'

def weiter(s): return f'تە نیڤا ئێکێ یا ئاستێ {g(cfg.LEVEL)} تەمام کر! کتێبا {g(OTHER)} ل هیڤیا تەیە: وانێن ٢١ هەتا ٤٠، ئیمەیل و ئەزموون.' if T1 else s

CSS = '''.own{text-align:center}.own .big2{background:linear-gradient(120deg,var(--a),var(--d) 78%);color:#fff;border-radius:6mm;padding:7mm 6mm 6mm;border-bottom:1.6mm solid #E9A21B}.big2 small{display:block;font:700 13pt Rb;color:#FFD97A}.big2 b{display:block;font:900 62pt/1.05 Rb}.big2 span{font:700 15pt Sa;color:#ffe9b8}.own>img{height:47mm;margin:4mm 0 -2mm}.nm{text-align:right}.nm p{display:flex;gap:4mm;align-items:end;font:700 11.5pt Sa;color:#0b2a5b;margin:5mm 0 0}.nm p i{flex:1;border-bottom:.35mm dashed #9fb0cf}.own h3{margin-top:5mm;text-align:right}
.two{display:grid;grid-template-columns:1fr 1fr;gap:5mm;margin:3mm 0}.two>div{border:.5mm solid #cfdaee;border-radius:4mm;padding:3mm;color:#7788a8;position:relative}.two b{font:900 21pt/1.2 Rb;margin-left:3mm}.two span{font:700 12pt Sa}.two small{display:block;font-size:8.8pt;line-height:1.6;margin-top:1mm}.two .on{border-color:#E9A21B;background:#FFF9E8;color:#13203a}.two em{display:inline-block;margin-top:1.4mm;font:700 9pt Sa;color:#fff;background:var(--a);border-radius:9mm;padding:.2mm 4mm}.imp a{color:var(--a);text-decoration:none;font:700 9.4pt Sa}.imp{font-size:8.4pt;color:#7788a8;margin-top:6mm;line-height:1.7}
.toc.t2 a{padding:1.05mm 0;line-height:1.25;font-size:10pt}.toc.t2 .x b{color:#9fb0cf}.toc.t2 .x{color:#33425f}.pkr{text-align:center;margin-top:5mm}.pkr img{height:36mm}
.ph{columns:2;column-gap:6mm;margin-top:3mm}.ph div{display:flex;gap:2.4mm;break-inside:avoid;border-bottom:.25mm dotted #c5d1e8;padding:1.05mm 0}.ph i{min-width:6.6mm;height:6.6mm;border-radius:2mm;background:#FFF1CF;color:#a3690a;font:700 8.6pt/6.8mm Sa;text-align:center}.ph p{margin:0;flex:1;line-height:1.42}.ph b{display:block;text-align:right;color:#0b3a86;font-size:10pt}.ph span{font-size:9.6pt;color:#33425f}
.nts i{display:block;height:9.6mm;border-bottom:.25mm solid #cdd8ec}.ex.gt2{break-inside:auto}'''
