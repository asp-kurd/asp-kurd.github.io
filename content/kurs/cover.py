"""📕 بەرگ: وێنەیێن بەرهەڤ ل berg/ (de|uk|us)_(A1…B1.5)_(v|h).jpg — v = پێش، h = پاش. چێکرنا وان: berg/szenen/README.md"""
import math, os
import cfg
H = os.path.dirname(os.path.abspath(__file__)) + '/art/'
B = os.path.dirname(os.path.abspath(__file__)) + '/berg/'


def lin(i, *st, x2=0, y2=1):
    n = len(st) - 1
    return f'<linearGradient id="{i}" x1="0" y1="0" x2="{x2}" y2="{y2}">' + ''.join(f'<stop offset="{k/n:.3f}" stop-color="{c}"/>' for k, c in enumerate(st)) + '</linearGradient>'


def rc(x, y, w, h, f, o=''): return f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{f}" {o}/>'


def logo(x, y, s, rim='#ffd25c'):
    """لۆگویێ ئەپی (ASP، رۆژ و پەرتووکا ئالایێ) ب ڤێکتەر: x,y = گۆشە، s = مەزناهی"""
    d = open(H + 'asp.path').read(); k = s / 512; r_ = 114
    pts = []
    for i in range(21):
        a = -math.pi/2 + (i-10) * 2*math.pi/21; b = math.pi/21
        pts += [(256+110*math.cos(a), 282+110*math.sin(a)), (256+66*math.cos(a+b), 282+66*math.sin(a+b))]
    sun = 'M' + 'L'.join(f'{u:.1f} {v:.1f}' for u, v in pts) + 'Z'
    top = 'M95 272Q175 248 256 280Q337 248 417 272'
    bk = lambda y0, y1, f: f'<path fill="{f}" d="M95 {y0}{"Q175 "+str(y0-24)+" 256 "+str(y0+8)+"Q337 "+str(y0-24)+" 417 "+str(y0) if y0==272 else "H417"}V{y1}H95Z"/>'
    return f'''<g transform="translate({x} {y}) scale({k:.4f})"><rect x="-9" y="-9" width="530" height="530" rx="{r_+9}" fill="url(#rim)"/><rect width="512" height="512" rx="{r_}" fill="url(#ic)"/><rect x="5" y="5" width="502" height="502" rx="{r_-5}" fill="none" stroke="#fff" stroke-opacity=".12" stroke-width="3"/>
<g transform="translate(116.5 45) scale(.704)"><path d="{d}" transform="translate(0 5)" fill="#000" opacity=".35"/><path d="{d}" fill="url(#gold)" stroke="#8a4d06" stroke-width="2.2"/></g>
<path d="{sun}" fill="url(#sung)"/><circle cx="256" cy="282" r="50" fill="#14242e"/><circle cx="256" cy="282" r="47" fill="url(#gold2)"/>
<g><path d="M95 400Q175 378 256 410Q337 378 417 400V411Q337 390 256 421Q175 390 95 411Z" fill="#f4ead2"/><clipPath id="bkc"><path d="{top}V400Q337 379 256 410Q175 379 95 400Z"/></clipPath><g clip-path="url(#bkc)">{rc(90,240,332,66,'#ee2324')}{rc(90,305,332,45,'#fff')}{rc(90,349,332,70,'#278e43')}<path d="M256 270h26v150h-26z" fill="#000" opacity=".07"/></g><path d="M256 280V420" stroke="#000" stroke-opacity=".35" stroke-width="2.4"/></g></g>'''


def bild(s): return f'<div class="full cover"><img src="{B}{cfg.ED if cfg.EN else "de"}_{cfg.STUFE}_{s}.jpg"></div>'


OEFFNEN = '''<div class="box info oeff"><b class="t">کتێبا خۆ د ئەپی دا ڤەکە</b><b>١.</b> ب کامیرا مۆبایلێ <bdi class="g">QR</bdi> ـا هەر وانەیەکێ سکان بکە. <b>٢.</b> ل «کتێبا من ڤەکە» بدە و ئەو ئیمەیل و پاسۆرد بنڤیسە یێن دەمێ کڕینێ بۆ تە هاتینە دان. <b>٣.</b> ناڤ و دەنگێ خۆ هەلبژێرە، و دەستپێبکە! ئەگەر تە بڤێت، ئەپی دانە سەر شاشا مۆبایلا خۆ، دێ ساناهیتر بیت.</div>'''
CSS = '''.how.eng{margin:1.4mm 0}.how.eng div{padding:2mm 3mm;line-height:1.5}.how.eng img{height:12.5mm}.oeff b:not(.t){color:#1E63D0;font-family:Sa;margin-right:1mm}.cover{background:#111}.cover img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;display:block}.nx{position:absolute;bottom:17mm;left:24mm;right:24mm;font-size:11.5pt;color:#0b3a86;line-height:1.7}.nx b{font:700 13pt Sa;color:#E08E0B;margin-left:2mm}'''
