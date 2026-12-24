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
EXTRA = [('A7', 'ئیمەیل بۆ ئەزموونێ'), ('A1', 'رێزمان ب ئێک نێرین'), ('A2', 'کارێن هەرە گرنگ'), ('A3', 'دوازدە شاشیێن بەربەلاڤ'), ('A4', 'بەرسڤێن راهێنانان'), ('A5', 'فەرهەنگۆک'), ('A6', 'باوەرنامە')]
PG = json.load(open('pages.json')) if os.path.exists('pages.json') else {}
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
        f'<a {f"""href="#L{n}" """ if n in have else ""}class="{"rv" if "پێداچوون" in k or n == 40 else ""}"><b>{kn(n)}</b><span>{mix(k)}<small>{E(e)}</small></span><i>{kn(PG.get(str(n), ""))}</i></a>' for n, (k, e) in enumerate((x.split('|') for x in TOC), 1)) + ''.join(f'<a href="#{k}"><b>+</b><span>{t}</span><i>{kn(PG.get(k, ""))}</i></a>' for k, t in EXTRA) + '</div></section>'
    return c


VB = """be|بوون|is|was / were;become|بوون ب|becomes|became;begin|دەستپێکرن|begins|began;break|شکاندن|breaks|broke;bring|ئینان|brings|brought;buy|کڕین|buys|bought;call|تەلەفۆنکرن|calls|called;can|شیان|can|could;close|گرتن|closes|closed;come|هاتن|comes|came;cook|خوارن چێکرن|cooks|cooked;cost|بها بوون|costs|cost;do|کرن|does|did;drink|ڤەخوارن|drinks|drank;drive|هاژۆتن|drives|drove;eat|خوارن|eats|ate;feel|هەست کرن|feels|felt;find|دیتن|finds|found;finish|خلاسکرن|finishes|finished;fly|فڕین|flies|flew;forget|ژبیرکرن|forgets|forgot;get|وەرگرتن|gets|got;give|دان|gives|gave;go|چوون|goes|went;have|هەبوون|has|had;hear|بهیستن|hears|heard;help|هاریکاری|helps|helped;know|زانین، نیاسین|knows|knew;learn|فێربوون|learns|learned;leave|ژێ چوون|leaves|left;like|حەز ژێ کرن|likes|liked;listen|گوهداریکرن|listens|listened;live|ژیان|lives|lived;look|نێڕین|looks|looked;lose|بەرزەکرن|loses|lost;love|ڤیان|loves|loved;make|چێکرن|makes|made;meet|دیتنا کەسەکی|meets|met;need|پێدڤیبوون|needs|needed;open|ڤەکرن|opens|opened;pay|پارەدان|pays|paid;play|یاریکرن|plays|played;put|دانان|puts|put;read|خواندن|reads|read;run|بەزین|runs|ran;say|گۆتن|says|said;see|دیتن|sees|saw;sell|فرۆتن|sells|sold;send|هنارتن|sends|sent;sit|روونشتن|sits|sat;sleep|نڤستن|sleeps|slept;speak|ئاخفتن|speaks|spoke;start|دەستپێکرن|starts|started;stay|مان|stays|stayed;study|خواندن (ل زانکۆیێ)|studies|studied;swim|مەلەڤانی|swims|swam;take|بردن / گرتن|takes|took;talk|ئاخفتن|talks|talked;tell|گۆتن بۆ کەسەکی|tells|told;think|هزرکرن|thinks|thought;travel|گەشتکرن|travels|{travelled~traveled};try|تاقیکرن|tries|tried;understand|تێگەهشتن|understands|understood;wait|ل هیڤیێ مان|waits|waited;walk|ب پێیان چوون|walks|walked;want|ڤیان|wants|wanted;watch|سەحکرن|watches|watched;wear|لبەرکرن|wears|wore;work|کارکرن|works|worked;write|نڤیسین|writes|wrote"""
MIS = [('I tired.', "I'm tired.", 'am، is، are نابیت بهێنە ژبیرکرن.'), ('He work in a bank.', 'He works in a bank.', 'دگەل he، she، it پیتا s.'), ("She doesn't likes tea.", "She doesn't like tea.", "پشتی doesn't بێ s."), ('I have 25 years.', "I'm 25.", 'ژی ب to be دهێت.'), ("I'm teacher.", "I'm a teacher.", 'پیشە هەردەم a / an.'), ('Is cold today.', "It's cold today.", 'کەش هەردەم It.'), ('two childs', 'two children', 'کۆیەکا تایبەتە.'), ('a car red', 'a red car', 'رەوش بەری ناڤی دهێت.'), ('He can to swim.', 'He can swim.', 'پشتی can بێ to.'), ("I didn't went.", "I didn't go.", "پشتی didn't شێوازێ نوکە."), ('more bigger', 'bigger', 'er یان more، نە هەردوو.'), ('I go to home.', 'I go home.', 'بەری home پەیڤا to ناهێت.')]


def end(L, ans):
    from front import tb
    o = '<section class="fm" id="A1"><h2 class="big">رێزمان ب ئێک نێرین</h2>'
    o += '<h3><span>جهێناڤ</span></h3>' + tb(['رامان', 'بکەر', 'بەرکار', 'یێ …', 'to be'], [['ئەز / من', 'I', 'me', 'my', 'am'], ['تو، هوین / تە', 'you', 'you', 'your', 'are'], ['ئەو / وی', 'he', 'him', 'his', 'is'], ['ئەو / وێ', 'she', 'her', 'her', 'is'], ['ئەو (تشت)', 'it', 'it', 'its', 'is'], ['ئەم / مە', 'we', 'us', 'our', 'are'], ['ئەو / وان', 'they', 'them', 'their', 'are']])
    o += '<h3><span>دەمێن کاری</span></h3>' + tb(['دەم', 'بەلێ', 'نە', 'پرسیار'], [['هەر رۆژ', 'He works.', "He doesn't work.", 'Does he work?'], ['نوکە', "He's working.", "He isn't working.", 'Is he working?'], ['دوهی', 'He worked.', "He didn't work.", 'Did he work?'], ['پلان', "He's going to work.", "He isn't going to work.", 'Is he going to work?'], ['بڕیار، سۆز', "I'll help.", "I won't help.", 'Will you help?']])
    o += '<h3><span>رێزا رستێ</span></h3>' + tb(['جۆر', 'نموونە'], [['رستا ئاسایی: کەس + کار + یا مایی', 'I drink tea in the morning.'], ['دەم ل پێشیێ ژی دبیت', 'In the morning I drink tea.'], ['پرسیار: do + کەس + کار', 'Do you drink tea?'], ['پەیڤا پرسیارێ ل پێشیێ', 'When do you drink tea?'], ['always، often، never بەری کاری', 'I never drink coffee.'], ['فەرمان: بێ you', 'Sit down, please.']])
    o += '<h3><span>in، on، at و پەیڤێن بچووک</span></h3>' + tb(['پەیڤ', 'دەم', 'جهـ'], [['at', 'at 8 o\'clock, at night', 'at home, at work, at school'], ['on', 'on Monday, on my birthday', 'on the table, on the left'], ['in', 'in May, in winter, in the morning', 'in the room, in Duhok'], ['from … to', 'from 9 to 5', 'from Duhok to Zakho']]) + '</section>'
    v = [cfg.pick(x).split('|') for x in VB.split(';')]
    o += f'<section class="fm" id="A2"><h2 class="big">{kn(len(v))} کارێن هەرە گرنگ</h2>' + tb(['کار', 'رامان', 'he / she / it', 'بۆری'], v).replace('<table', '<table style="break-inside:auto"') + '</section>'
    o += '<section class="fm" id="A3"><h2 class="big">دوازدە شاشیێن بەربەلاڤ</h2><p>ئەم ب کوردی هزر دکەین، لەوما ئەڤ شاشییە گەلەک جاران دهێنە کرن. یێن دروست ب دەنگێ بلند بخوینە.</p><div class="mis">' + ''.join(f'<div><s class="g">{E(a)}</s><b class="g">{E(b)}</b><span>{mix(c)}</span></div>' for a, b, c in MIS) + f'</div><div style="text-align:center;margin-top:6mm"><img src="{piko("think",420)}" style="height:48mm"></div></section>'
    o += '<section class="fm" id="A4"><h2 class="big">بەرسڤێن راهێنانان</h2><div class="ans">'
    for l in L:
        ex = sorted(l['ex'] + l['more'], key=lambda e: e.get('i', 0)) if l['ex'] else [b['ex'] for b in l['blocks'] if b['k'] == 'ex']
        o += f'<h4>وانە {kn(l["n"])}</h4>' + ''.join(f'<p><b>{kn(i+1)}</b>{ans(e)}</p>' for i, e in enumerate(ex))
    o += '</div></section>'
    W = {}
    for l in L:
        for b in l['blocks']:
            for w, k in ([(x[0], x[1]) for x in b['items']] if b['k'] in ('w', 'col') else [(x[2], x[3]) for x in b['items']] if b['k'] == 'abc' else [(x[1], x[2]) for x in b['items']] if b['k'] == 'n' else []):
                if re.search(r'[.?!]$', w): continue
                key = re.sub(r'^(the|a|an) ', '', w).lower()
                W.setdefault(key, (re.sub(r'^(the|a|an) ', '', w), k, l['n']))
    o += f'<section class="fm" id="A5"><h2 class="big">فەرهەنگۆک <small>{len(W)} words</small></h2><p>هەمی پەیڤێن سەرەکی ب رێزا ئەلفوبێیا ئینگلیزی. ژمارە وانەیا وێ یە.</p><div class="wd">'
    cur = ''
    for k, x in sorted(W.items()):
        if k[0].upper() != cur: cur = k[0].upper(); o += f'<h5>{cur}</h5>'
        o += f'<div><b>{E(x[0])} <small>{x[2]}</small></b><span>{E(x[1])}</span></div>'
    o += '</div></section>'
    o += f'''<div class="full cert" id="A6"><div><img src="{im(V+'ui/hero.webp','hero_dark.png',900)}" style="width:70mm;background:#061230;border-radius:4mm;padding:3mm"><h1>باوەرنامە</h1><div class="g" style="font-size:15pt;color:#7788a8" dir="ltr">Certificate · English with Poya · A1</div><div class="ln"></div><p class="m">ناڤ</p><p style="font-size:14pt;margin-top:8mm">ب سەرکەفتیانە هەر ٤٠ وانێن پەرتووکا <bdi class="g">English with Poya A1</bdi> تەمام کرن.</p><p style="font:700 16pt Sa;color:#E08E0B;margin-top:5mm">خال: ........ / ١٠٠</p><img src="{piko('fire',420)}" style="height:46mm;margin-top:4mm"><p class="m" style="margin-top:2mm">رۆژ: ........................</p><p class="m" style="font-size:8pt;margin-top:3mm">ئەڤە باوەرنامەیا خۆفێربوونێ یە، نە باوەرنامەیەکا فەرمی یا ئەزموونێ.</p></div></div>'''
    o += f'''<div class="full back"><img src="{piko('jump',620)}" style="height:80mm"><h2>دەستخۆش!</h2><p style="font-size:13pt;line-height:2">تە بناغەیەکێ باش دانا. نوکە هەر رۆژ پیچەکێ بخوینە، گوهداری بکە و باخڤە. ئاستا A2 ل هیڤیا تە یە.</p><div class="g" style="font-size:22pt;font-weight:900;margin:7mm 0" dir="ltr">Well done!</div><div style="width:34mm;margin:0 auto">{qr("https://asp-poya.com")}</div><div class="g" style="font-weight:700;font-size:13pt;color:#FFD97A;margin-top:3mm">asp-poya.com</div></div>'''
    return o
