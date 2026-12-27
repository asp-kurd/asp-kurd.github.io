"""📚 بەرگ، پلان، رێزمان، بەرسڤ و فەرهەنگۆک بۆ ئاستێن A2 و B1 (ئەلمانی و ئینگلیزی). داتا: daten/<زمان>_<ئاست>.py"""
import importlib.util
import cfg
import cover as C
from build import *
from front import im, tb

EN = cfg.EN
LV = cfg.LEVEL
_s = importlib.util.spec_from_file_location('d', cfg.HERE + f'daten/{cfg.LANG}_{LV.lower()}.py')
D = importlib.util.module_from_spec(_s); _s.loader.exec_module(D)
UK = cfg.ED == 'uk'
NAME = 'English with ASP' if EN else 'Deutsch mit ASP'
ZIMAN = 'ئینگلیزی' if EN else 'ئەلمانی'
EDK = ('🇬🇧 ئینگلیزییا بریتانی' if UK else '🇺🇸 ئینگلیزییا ئەمریکی') if EN else '٤٠ وانە'
NEXT = {'A2': 'B1', 'B1': 'B2'}[LV]
g = lambda s: f'<bdi class="g">{s}</bdi>'
dday = lambda n, d: 1 + (n - 1) * d // 40
import teil as T
EXTRA = T.extra('دوازدە')
pick = cfg.pick


def dur(m): return {30: '٣٠ خولەک', 45: '٤٥ خولەک', 60: 'دەمژمێرەک', 90: 'دەمژمێر و نیڤ'}[m]


def start(L):
    rv = lambda l: any(x['k'] == 'rev' for x in l['blocks']) or l['n'] == 40
    c = C.cover(cfg.LANG, cfg.STUFE, cfg.ED if EN else 'de', T.slogan(D.SLOGAN), [f'ئینگلیزییا {"بریتانی" if UK else "ئەمریکی"}' if EN else 'ئەلمانی', T.RANGE, 'دەنگ و راهێنان د ئەپی دا']) + T.owner()
    c += f'''<section class="fm" id="F1"><h2 class="big">ب خێر بێی بۆ ئاستێ {g(cfg.STUFE)}</h2><p>{mix(D.WILLKOMMEN if cfg.TEIL == 1 else T.WB)}</p>
<h3><span>پشتی هەردوو کتێبێن ڤی ئاستی تو دێ شێی …</span></h3><div class="pl3" style="grid-template-columns:1fr 1fr;gap:1.4mm;margin:1.4mm 0">''' + ''.join(f'<div style="background:#F6F9FF;color:#13203a;text-align:right;padding:1mm 4mm;border-right:1.4mm solid #E9A21B"><h4 style="font-size:12.5pt;color:#0b2a5b">{t}</h4><p style="font-size:10.2pt;margin:.2mm 0;line-height:1.5">{mix(x)}</p></div>' for t, x in D.KANN) + f'''</div>
<h3><span>هەر وانەیەک چاوا بخوینی؟</span></h3><div class="how eng"><div><img src="{piko('coach',300)}"><b>١. بخوینە</b>شرۆڤەیێ ب هێمنی بخوینە و نموونەیان ب دەنگێ بلند بێژە.</div><div><img src="{piko('talk',300)}"><b>٢. گوهداری بکە</b>{g('QR')} ـا وانێ سکان بکە و ل «هەمی وانێ بۆ من بخوینە» بدە. مامۆستا هەر پەیڤ و هەر رستەکێ بۆ تە دخوینیت.</div><div><img src="{piko('happy',300)}"><b>٣. تاقی بکە</b>«نۆرا تە یە» و «پتر راهێنان» چارسەر بکە. پاشی {g('QR')} ـا وێرێ سکان بکە: ئەپ بەرسڤێن تە راست دکەت.</div></div>
{C.OEFFNEN}
<div class="box tip"><b class="t">بیرانین</b>{mix(D.TIPP)}</div></section>'''
    cl = ['p120', 'p90', 'p60', 'p40']
    c += f'''<section class="fm" id="F2"><h2 class="big">پلانا خۆ هەلبژێرە</h2><p>ناڤەرۆک بۆ هەمییان ئێکە: ٤٠ وانە. ئاستێ {g(LV)} د {ZIMAN} دا نێزیکی {kn(D.STD)} دەمژمێرێن خواندنێ دخوازیت. ئەگەر تو رۆژانە پتر بخوینی، زووتر تەمام دبیت. تو دشێی هەر دەمەکێ پلانێ بگوهۆڕی.</p>{T.both()}<div class="pl3 p4">''' + ''.join(
        f'<div class="{k}"><h4>{n}</h4><big>{kn(d)} رۆژ</big><p>رۆژانە {dur(m)}</p><p>{x}</p><p><b>بۆ:</b> {w}</p></div>' for (d, m, n, x, w), k in zip(D.PLANS, cl)) + '''</div><div class="box tip"><b class="t">بیرانین</b>دەم نێزیکییە، و هەر کەس ب لەزا خۆ فێر دبیت. ئەگەر وانەیەک یا زەحمەت بیت، دوو جاران بخوینە و پاشی بچە یا دی.</div>'''
    c += '<h3><span>هەر وانەیەک کەنگی دهێت؟</span></h3><p>ژمارە رۆژا دەستپێکا وانێ یە د هەر پلانەکێ دا.</p><table class="wk"><tr><th>وانە</th>' + ''.join(f'<th>{kn(p[0])} رۆژ</th>' for p in D.PLANS[::-1]) + '</tr>' + ''.join(
        f'<tr><td>{kn(n)}</td>' + ''.join(f'<td class="a">رۆژا {kn(dday(n, p[0]))}</td>' for p in D.PLANS[::-1]) + '</tr>' for n in T.DAYS) + '</table></section>'
    c += T.toc(L, EXTRA)
    return c


def key(w):
    w = re.sub(r'^(the|a|an) ' if EN else r'^(der|die|das|einen|sich) ', '', w)
    return re.sub(r', .*', '', w).lower().translate(str.maketrans('äöü', 'aou'))


def end(L, ans):
    o = T.phrases(L) + '<section class="fm" id="A1"><h2 class="big">رێزمان ب ئێک نێرین</h2>'
    for t, h, rows in D.GRAMMATIK: o += f'<h3><span>{mix(t)}</span></h3>' + tb([pick(x) for x in h], [[pick(x) for x in r] for r in rows])
    o += '</section>'
    v = [pick(x).split('|') for x in D.VERBEN.replace('\n', '').split(';')]
    for x in v: assert len(x) == 4, x
    o += f'<section class="fm" id="A2"><h2 class="big">{kn(len(v))} کارێن هەرە گرنگ</h2>' + tb(D.VKOPF, v).replace('<table', '<table data-vt style="break-inside:auto"') + '</section>'
    if cfg.TEIL == 2: o += '<section class="fm" id="A3"><h2 class="big">دوازدە شاشیێن بەربەلاڤ</h2><p>ئەم ب کوردی هزر دکەین، لەوما ئەڤ شاشییە گەلەک جاران دهێنە کرن. یێن دروست ب دەنگێ بلند بخوینە.</p><div class="mis">' + ''.join(f'<div><s class="g">{E(pick(a))}</s><b class="g">{E(pick(b))}</b><span>{mix(c)}</span></div>' for a, b, c in D.FEHLER) + f'</div><div style="text-align:center;margin-top:3mm"><img src="{piko("think",420)}" style="height:25mm"></div></section>'
    assert len(D.FEHLER) == 12
    o += '<section class="fm" id="A4"><h2 class="big">بەرسڤێن راهێنانان</h2><div class="ans">'
    for l in L:
        ex = sorted(l['ex'] + l['more'], key=lambda e: e.get('i', 0)) if l['ex'] else [b['ex'] for b in l['blocks'] if b['k'] == 'ex']
        o += f'<h4>وانە {kn(l["n"])}</h4>' + ''.join(f'<p><b>{kn(i+1)}</b>{ans(e)}</p>' for i, e in enumerate(ex))
        if l['n'] == 40:
            o += '<h4>وانە ٤٠: دەقێن گوهداریێ</h4>' + ''.join(f'<p><b>{kn(i+1)}</b><span class="g" dir="ltr">{E(x)}</span></p>' for b in l['blocks'] if b['k'] == 'listen' for i, x in enumerate(b['items']))
    o += T.test_ans(ans) + '</div></section>'
    W = {}
    for l in L:
        for b in l['blocks']:
            if b['k'] != 'w': continue
            for x in b['items']:
                if x[0][-1] in '.!?': continue
                W.setdefault(key(x[0]), (x[0], x[1], l['n']))
    o += f'<section class="fm" id="A5"><h2 class="big">فەرهەنگۆک <small>{len(W)} {"words" if EN else "Wörter"}</small></h2><p>هەمی پەیڤێن سەرەکی یێن ڤێ پەرتووکێ ب رێزا ئەلفوبێیا {ZIMAN}. ژمارە وانەیا وێ یە.</p><div class="wd">'
    cur = ''
    for k, x in sorted(W.items()):
        if k[0].upper() != cur: cur = k[0].upper(); o += f'<h5>{cur}</h5>'
        o += f'<div><b>{E(re.sub(r"^(the|a|an) ", "", x[0])) if EN else word(x[0])} <small>{x[2]}</small></b><span>{E(x[1])}</span></div>'
    o += '</div></section>' + T.notes()
    o += f'''<div class="full cert" id="A6"><div><img src="{im(V+'ui/hero.webp','hero_dark.png',900)}" style="width:70mm;background:#061230;border-radius:4mm;padding:3mm"><h1>باوەرنامە</h1><div class="g" style="font-size:15pt;color:#7788a8" dir="ltr">{'Certificate' if EN else 'Zertifikat'} · {NAME} · {cfg.STUFE}</div><div class="ln"></div><p class="m">ناڤ</p><p style="font-size:14pt;margin-top:8mm">{T.done()}</p><p style="font:700 16pt Sa;color:#E08E0B;margin-top:5mm">خال: ........ / ١٠٠</p><img src="{piko('fire',420)}" style="height:46mm;margin-top:4mm"><p class="m" style="margin-top:2mm">رۆژ: ........................</p><p class="m" style="font-size:8pt;margin-top:3mm">ئەڤە باوەرنامەیا خۆفێربوونێ یە، نە باوەرنامەیەکا فەرمی یا ئەزموونێ.</p></div></div>'''
    o += f'''{C.back(cfg.STUFE)}<img src="{piko('jump',620)}" style="height:80mm"><h2>دەستخۆش!</h2><p style="font-size:13pt;line-height:2">{T.weiter(mix(D.SCHLUSS))}</p><div class="g" style="font-size:22pt;font-weight:900;margin:7mm 0" dir="ltr">{'Well done!' if EN else 'Herzlichen Glückwunsch!'}</div><div style="width:34mm;margin:0 auto">{qr("https://asp-poya.com")}</div><div class="g" style="font-weight:700;font-size:13pt;color:#FFD97A;margin-top:3mm">asp-poya.com</div></div>'''
    return o
