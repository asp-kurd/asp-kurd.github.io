"""✉️ ئیمەیلێن ئەزموونێ: mail/<زمان>_<ئاست>.txt ➔ پەرتووک (stufe/front) و ئەپ (export.py)"""
import re
import cfg


def load():
    out = []
    for b in open(cfg.HERE + f'mail/{cfg.LANG}_{cfg.LEVEL.lower()}.txt', encoding='utf-8').read().strip().split('\n\n'):
        m, body = None, False
        for l in cfg.pick(b).split('\n'):
            t, v = l[0], l[2:].strip()
            if t == '#': a, k, e = [x.strip() for x in v.split('|')]; m = dict(t=a, ku=k, e=e, pts=[], body=[])
            elif t == 'a': m['task'], m['taskKu'] = [x.strip() for x in v.split(' | ')]
            elif t == 'm': m['hi'] = v; body = True
            elif t == 'e': g, n = v.split('|') if not v.startswith('|') else ('', v[1:]); m['bye'], m['name'] = g.strip(), n.strip()
            elif t == 'k': m['tr'] = v
            elif t in '0123' and not body: m['pts'].append([x.strip() for x in v.split(' | ')])
            elif t in '0123': m['body'].append([int(t), v])
        assert len(m['pts']) == 3 and {x[0] for x in m['body']} >= {1, 2, 3} and m['tr'] and all(len(x) == 2 for x in m['pts']), m['t']
        out.append(m)
    return out


# رستێن ئامادە: (بۆ چ؟، هەڤال، فەرمی)
PH = dict(de=[('دەستپێک', 'Liebe Dilin, (مێ) · Lieber Zana, (نێر)', 'Sehr geehrte Frau Klein, · Sehr geehrter Herr Weber, · Sehr geehrte Damen und Herren,'),
              ('سوپاسی', 'Danke für deine E-Mail!', 'Vielen Dank für Ihre Nachricht.'), ('ببوورە', 'Es tut mir leid, aber …', 'Leider kann ich nicht …'),
              ('داخواز', 'Kannst du bitte …?', 'Könnten Sie bitte …?'), ('پرسیار', 'Wann beginnt …? Was kostet …?', 'Ich möchte gern wissen, …'),
              ('ل هیڤیا بەرسڤێ', 'Schreib mir bald!', 'Ich freue mich auf Ihre Antwort.'), ('دووماهی', 'Viele Grüße · Liebe Grüße · Bis bald!', 'Mit freundlichen Grüßen')],
          en=[('دەستپێک', 'Hi Zana, · Dear Dilin,', 'Dear Ms Klein, · Dear Mr Hill, · Dear Sir or Madam,'), ('سوپاسی', 'Thanks for your message!', 'Thank you for your e-mail.'),
              ('ببوورە', "I'm sorry, but …", 'I am sorry, but I am unable to …'), ('داخواز', 'Can you …, please?', 'Could you please …?'),
              ('پرسیار', 'When does … start? How much is …?', 'I would like to know …'), ('ل هیڤیا بەرسڤێ', 'Write soon!', 'I look forward to hearing from you.'),
              ('دووماهی', 'Love, · See you soon,', 'Kind regards, · {Yours sincerely,~Sincerely,}')])
ZEIT = dict(A1='١٥ خولەک · نێزیکی ٣٠ پەیڤ', A2='١٥ خولەک · ٣٠ هەتا ٤٠ پەیڤ', B1='٢٠ هەتا ٢٥ خولەک · نێزیکی ٨٠ هەتا ١٠٠ پەیڤ')
RULE = dict(de=['پشتی سلاڤێ فاریزە (,) دهێت و رستا ئێکێ ب پیتا بچویک دەست پێ دکەت.', 'هەر سێ خالان بەرسڤ بدە! خالەکا ژ بیرکری = خالێن بەرزە.', 'هەڤال: du, dir, dein. فەرمی: Sie, Ihnen, Ihr.', 'کار ل جهێ دووێ یە: Am Samstag komme ich.'],
            en=['پشتی سلاڤێ فاریزە (,) دهێت، پاشی رێزەکا نوو.', 'هەر سێ خالان بەرسڤ بدە! خالەکا ژ بیرکری = خالێن بەرزە.', "هەڤال: I'm, can't. فەرمی: I am, cannot.", 'I هەردەم ب پیتا مەزن دهێتە نڤیسین.'])


def html(E, mix, kn, qr):
    L = 'de' if not cfg.EN else 'en'
    TASK, MODEL = ('Aufgabe', 'Musterlösung') if L == 'de' else ('Task', 'Model answer')
    ms = load()

    def ph(t):
        out = []
        for x in t.split(' · '):
            k = re.search(r' \(([^)]*[\u0620-\u06d5][^)]*)\)$', x)
            out.append(f'<span class="g" dir="ltr">{E(x[:k.start()] if k else x)}</span>' + (f' <small>({k[1]})</small>' if k else ''))
        return '<br>'.join(out)
    o = f'''<section class="fm" id="A7"><h2 class="big">ئیمەیل بۆ ئەزموونێ <small>{"E-Mails schreiben" if L == "de" else "Writing e-mails"}</small></h2>
<div style="display:flex;gap:6mm;align-items:flex-start"><div style="flex:1"><p>د ئەزموونێ دا ئەرکەک دهێتە دان ب <b>سێ خالان</b>. ل ڤێرێ هەر خالەک ب رەنگەکیە، و د نموونەیێ دا هەر رستە ب رەنگێ خالا خۆیە: <b class="m1">خالا ١</b> · <b class="m2">خالا ٢</b> · <b class="m3">خالا ٣</b>. ب ڤی رەنگی دبینی کیژ رستە بەرسڤا کیژ خالێیە.</p>
<p><b>چاوا راهێنانێ بکەی؟</b> ١) ئەرکێ بخوینە و نموونەیێ ڤەشێرە. ٢) ئیمەیلا خۆ ل سەر کاغەزێ یان د ئەپی دا بنڤیسە. ٣) پاشی هەڤبەر بکە. دەم: {ZEIT[cfg.LEVEL]}.</p></div><div style="width:25mm;text-align:center;font-size:7.6pt">{qr(cfg.URL + "41")}<br>د ئەپی دا بنڤیسە</div></div>
<h3><span>رستێن ئامادە</span></h3><table class="n3"><tr><th>بۆ چ؟</th><th>بۆ هەڤالان</th><th>فەرمی</th></tr>''' + ''.join(f'<tr><td>{a}</td><td>{ph(b)}</td><td>{ph(cfg.pick(c))}</td></tr>' for a, b, c in PH[L]) + '</table>'
    o += '<div class="box tip"><b class="t">بیرانین</b>' + '<br>'.join('✓ ' + mix(x) for x in RULE[L]) + '</div></section><section class="fm mls">'
    for i, m in enumerate(ms, 1):
        o += f'<div class="ml"><h4><b>{kn(i)}</b><span class="g" dir="ltr">{E(m["t"])}</span><em>{E(m["ku"])}</em></h4><div class="mt2"><div class="tk"><i>{TASK}</i><p class="g" dir="ltr">{E(m["task"])}</p><p class="k">{mix(m["taskKu"])}</p>' + ''.join(f'<p class="g pt m{j}" dir="ltr"><b>{j}</b> {E(a)}<small>{mix(k)}</small></p>' for j, (a, k) in enumerate(m['pts'], 1)) + '</div>'
        o += f'<div class="ms g" dir="ltr"><i>{MODEL}</i><p><b>{E(m["hi"])}</b></p><p>' + ' '.join(f'<span class="m{c}">{E(t)}</span>' for c, t in m['body']) + f'</p><p><b>{E(m["bye"])}</b>{"<br>" if m["bye"] else ""}{E(m["name"])}</p></div></div><p class="tr">{mix(m["tr"])}</p></div>' + ('<div class="note" style="margin:-3mm 0 6mm"><b>نۆرا تە یە: بنڤیسە</b>' + '<i></i>' * 5 + '</div>' if sum(len(t.split()) for _, t in m['body']) > 70 else '')
    return o + '</section>'


CSS = '''.m1{color:#0E7C9C}.m2{color:#7A3CC8}.m3{color:#D9560B}.m0{color:#13203a}.mls{break-before:page}.ml{break-inside:avoid;border:.4mm solid #c5d1e8;border-radius:4mm;margin-bottom:7mm;overflow:hidden}.ml h4{display:flex;gap:3mm;align-items:center;background:#0b2a5b;color:#fff;padding:1mm 4mm;font:700 11.5pt Sa}.ml h4 b{color:#FFC531}.ml h4 span{font:700 11.5pt Rb;color:#fff}.ml h4 em{margin-right:auto;font:500 9.4pt Sh;color:#FFD97A}
.mt2{display:grid;grid-template-columns:1fr 1.22fr;direction:ltr}.tk{padding:2.4mm 4mm;background:#F6F9FF;font-size:10pt;line-height:1.52}.tk .k{direction:rtl;text-align:right;color:#5b6b88;font-size:8.6pt;margin:0 0 1.4mm}.tk p{margin:0}.tk .pt{font-weight:700;margin:1mm 0 0}.tk .pt small{display:block;direction:rtl;text-align:right;font:8.6pt Sh;color:#5b6b88}.ml i{font:700 8pt Rb;color:#E08E0B;font-style:normal;letter-spacing:.3mm;text-transform:uppercase}.ms{padding:2.4mm 4mm;font-size:10.6pt;line-height:1.66}.ms p{margin:0 0 1mm}.ms span{font-weight:500}.ml .tr{margin:0;padding:1.6mm 4mm;border-top:.3mm dashed #c5d1e8;font-size:9.4pt;color:#5b6b88;line-height:1.65}
'''
