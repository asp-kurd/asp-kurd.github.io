"""📘 «English with Poya»: بەرگ، رێنمایی، پلان و ناڤەرۆک"""
import cfg
from build import *
from front import im, ring

UK = cfg.ED == 'uk'
FLAG = '🇬🇧' if UK else '🇺🇸'
EDK = 'ئینگلیزییا بریتانی' if UK else 'ئینگلیزییا ئەمریکی'
EDE = 'British English' if UK else 'American English'
PLANS = [(180, 30, 'هێدی', '٦ هەیڤ', 'هەر وانەیەک ب چار رۆژان: خواندن، گوهداری، راهێنان و دووبارە.', 'یێ دەمێ وی کێمە', 'p120'),
         (120, 45, 'باش', '٤ هەیڤ', 'هەر وانەیەک ب سێ رۆژان: خواندن، گوهداری، راهێنان.', 'یێ ژ سفرێ دەستپێدکەت', 'p90'),
         (90, 60, 'ناڤنجی', '٣ هەیڤ', 'هەر وانەیەک ب دو رۆژان، و پشتی هەر چار وانان پێداچوون.', 'یێ ب رێکوپێکی دخوینیت', 'p60'),
         (60, 90, 'بلەز', '٢ هەیڤ', 'رۆژێ وانەیەک، و پشتی هەر دو وانان رۆژەکا راهێنانێ.', 'یێ ئەزموونا وی نێزیکە', 'p40')]
# هەمی ٤٠ وانە (ناڤ دگەل src دهێنە بەراوردکرن)
TOC = '''ئەلفوبێ و دەنگ|The Alphabet and Sounds
سلاڤ و خاترخواستن|Hello and Goodbye
خۆناساندن|Introducing Yourself
ژمارە ٠ هەتا ٢٠|Numbers 0–20
ژمارە ٢١ هەتا ١٠٠|Numbers 21–100
جهێناڤ و am، is، are|Pronouns and "to be"
پێداچوونا ١: وانێن ١–٦|Review 1
هەبوون: have|Having Things
رۆژێن حەفتیێ|Days of the Week
هەیڤ و وەرز|Months and Seasons
a، an، the|Articles
کۆ: پتری ژ ئێکێ|Plurals
ئەڤە و ئەو: this، that، و رەنگ|This, That and Colours
پێداچوونا ٢: وانێن ٨–١٣|Review 2
دەمژمێر چەندە؟|Telling the Time
پرسیار: who، what، where …|Question Words
پرسیار ب do و does|Questions with do / does
خێزان، و یێ من: my، your|Family and Possession
خوارن و ڤەخوارن|Food and Drink
بازارکرن|Shopping
پێداچوونا ٣: وانێن ١٥–٢٠|Review 3
کارێن هەر رۆژ: Present Simple|Everyday Actions
هەردەم، گەلەک جار، قەت|How Often?
رۆژا من|My Day
خانی و کەلوپەل: there is|At Home
جلک، و نوکە: I'm wearing|Clothes and "now"
ل رێستۆرانێ|At the Restaurant
پێداچوونا ٤: وانێن ٢٢–٢٧|Review 4
ژڤان: in، on، at|Making Plans
رێک و هاتن و چوون|Directions and Transport
کەش و هەوا|The Weather
لەش و دکتۆر|Body and Doctor
دەمێ ڤالا، و شیان: can|Free Time and "can"
پیشە و کار|Jobs and Work
پێداچوونا ٥: وانێن ٢٩–٣٤|Review 5
ئیمەیل و نامە|E-mails and Messages
مەزنتر، باشترین|Comparing Things
بۆری: دوهی من چ کر؟|The Past
سوبەهی: going to|Plans for the Future
ئەزموونا دووماهیێ|Final Test'''.split('\n')
dday = lambda n, d: 1 + (n - 1) * d // 40


def start(L, draft=False):
    g = lambda s: f'<bdi class="g">{s}</bdi>'
    c = f'''<div class="full cover"><img class="logo" src="{im(V+'ui/hero.webp','hero.png',900)}"><h1 style="font-size:43pt">English <b>with Poya</b></h1><div class="s">ئینگلیزی ژ سفرێ هەتا ئەزموونێ، ب بادینی</div>
<div style="position:absolute;top:72mm;left:9mm;background:#E9A21B;color:#061230;border-radius:4mm;padding:1.4mm 4mm;font:900 21pt Rb;z-index:3">A1</div><img class="ring" src="{ring()}"><img class="pi" src="{piko('wave',620)}"><div class="bd"><span>{FLAG} {EDK}</span><span>٤٠ وانە</span><span>٤ پلان</span></div></div>'''
    c += f'''<section class="fm"><h2 class="big">چاوا ڤێ پەرتووکێ ب کار بینی؟</h2><p>ئەڤ پەرتووکە و ئەپا {g('ASP')} پێکڤە کار دکەن: پەرتووک شرۆڤە دکەت، ئەپ دەنگ و راهێنانان ددەتە تە. هەر وانەیەک ب ڤی رەنگی بخوینە:</p>
<div class="how"><div><img src="{piko('coach',300)}"><b>١. بخوینە</b>شرۆڤەیێ ب هێمنی بخوینە و نموونەیان ب دەنگێ بلند بێژە.</div><div><img src="{piko('talk',300)}"><b>٢. گوهداری بکە</b>ASP ڤەکە و ل «سکان بکە» بدە. مامۆستا د ئەپی دا وانێ دگەل تە دخوینیت. ئەپ نینە؟ ب کامیرا مۆبایلێ سکان بکە.</div><div><img src="{piko('happy',300)}"><b>٣. تاقی بکە</b>«نۆرا تە یە» چارسەر بکە، پاشی بەرسڤێن خۆ ل دووماهیا پەرتووکێ ببینە.</div></div>
<h3><span>ئەڤ چاپە: {EDK} {FLAG}</span><em class="g" dir="ltr">{EDE}</em></h3><p>ئینگلیزی ل بریتانیا و ل ئەمریکا ئێک زمانە. بتنێ هندەک پەیڤ، نڤیسین و دەنگ جودانە. ئەڤ پەرتووکە هەمی ب {EDK} هاتییە نڤیسین، دا تو تێکەل نەکەی.</p>
<table><tr><th>رامان</th><th>بریتانی</th><th>ئەمریکی</th></tr>''' + ''.join(f'<tr><td>{k}</td><td>{cell(a)}</td><td>{cell(b)}</td></tr>' for k, a, b in [('رەنگ', 'colour', 'color'), ('شوقە', 'flat', 'apartment'), ('پانتۆل', 'trousers', 'pants'), ('مۆبایل', 'mobile phone', 'cell phone'), ('پیتا Z', 'zed (زێد)', 'zee (زی)')]) + f'''</table>
<div class="box tip"><b class="t">بیرانین</b>خواندن ب پیتێن کوردی ({'<span class="pr" style="display:inline;font-size:10pt">گود ' + ('مۆنینگ' if UK else 'مۆرنینگ') + '</span>'}) بتنێ هاریکارە. دەنگێ دروست هەردەم ژ ئەپی بگرە. {'ل بریتانیا پیتا r ل دووماهیا پەیڤێ ناهێتە خواندن: ' + g('car') + ' = کا.' if UK else 'ل ئەمریکا پیتا r هەردەم دهێتە خواندن: ' + g('car') + ' = کار.'}</div>
<div class="box tip"><b class="t">بیرانین</b>هەر رۆژ ٣٠ خولەک ژ حەفتیێ جارەکێ ٤ دەمژمێران باشترە. ئەگەر رۆژەکێ نەشیای، سوبەهی بەردەوام بە؛ پلان ناشکێت.</div></section>'''.replace('ASP ڤەکە', g('ASP') + ' ڤەکە').replace('پیتا Z', 'پیتا ' + g('Z')).replace('پیتا r', 'پیتا ' + g('r'))
    c += '''<section class="fm"><h2 class="big">پلانا خۆ هەلبژێرە</h2><p>ناڤەرۆک بۆ هەمییان ئێکە: ٤٠ وانە. ئاستا A1 د ئینگلیزی دا نێزیکی ٩٠ دەمژمێرێن خواندنێ دخوازیت؛ هەر پلانەک وان ل سەر رۆژێن جودا دابەش دکەت. تو دشێی هەر دەمەکێ پلانێ بگوهۆڕی.</p><div class="pl3 p4">'''.replace('A1', g('A1')) + ''.join(
        f'<div class="{k}"><h4>{n}</h4><big>{t}</big><p>رۆژانە {"دەمژمێرەک" if m==60 else "دەمژمێر و نیڤ" if m==90 else kn(m)+" خولەک"}</p><p>{x}</p><p><b>بۆ:</b> {w}</p></div>' for d, m, n, t, x, w, k in PLANS) + '''</div><div class="box tip"><b class="t">بیرانین</b>دەم نێزیکییە، و هەر کەس ب لەزا خۆ فێر دبیت. ئەگەر وانەیەک یا زەحمەت بیت، دو جاران بخوینە و پاشی بچە یا دی.</div>'''
    c += '<h3><span>هەر وانەیەک کەنگی دهێت؟</span></h3><p>ژمارە رۆژا دەستپێکا وانێ یە د هەر پلانەکێ دا.</p><table class="wk"><tr><th>وانە</th>' + ''.join(f'<th>{t}</th>' for _, _, _, t, *_ in PLANS[::-1]) + '</tr>' + ''.join(
        f'<tr><td>{kn(n)}</td>' + ''.join(f'<td class="a">رۆژا {kn(dday(n, p[0]))}</td>' for p in PLANS[::-1]) + '</tr>' for n in (1, 5, 10, 15, 20, 25, 30, 35, 40)) + '</table></section>'
    have = {l['n'] for l in L}
    for l in L: assert TOC[l['n'] - 1].split('|')[0] == l['ku'], l['ku']
    c += '<section class="fm"><h2 class="big">ناڤەرۆک</h2><div class="toc">' + ''.join(
        f'<a {f"""href="#L{n}" """ if n in have else ""}class="{"rv" if "پێداچوون" in k or n == 40 else ""}"><b>{kn(n)}</b><span>{mix(k)}<small>{E(e)}</small></span></a>' for n, (k, e) in enumerate((x.split('|') for x in TOC), 1)) + '</div></section>'
    return c


def end_draft(L, ans):
    o = '<section class="fm"><h2 class="big">بەرسڤێن راهێنانان</h2>'
    for l in L:
        o += f'<h3><span>وانە {kn(l["n"])}</span></h3><p>' + ' &nbsp; '.join(f'<b>{kn(e["i"])}.</b> {ans(e)}' for e in sorted(l['ex'], key=lambda e: e['i'])) + '</p>'
    return o + '</section>'
