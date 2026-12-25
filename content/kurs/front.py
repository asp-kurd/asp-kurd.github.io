import json,os,re
from PIL import Image
from build import *
def im(src,name,h):
    o=IM+name
    if not os.path.exists(o): a=Image.open(src).convert('RGBA'); a=a.crop(a.getbbox()); a.thumbnail((h,h),Image.LANCZOS); a.save(o)
    return o
def ring():
    import numpy as np
    o=IM+'ring.png'
    if os.path.exists(o): return o
    W,H,cx,cy,r=1200,1420,600,810,560; yy,xx=np.mgrid[0:H,0:W]; d=np.hypot(xx-cx,yy-cy); a=np.zeros((H,W,4),np.float32)
    t=np.clip((yy-cy+r)/(2*r),0,1)[...,None]; v=.5+.5*np.cos(2*(np.arctan2(yy-cy,xx-cx)+.9))
    a[...,:3]=np.array([42,98,189])*(1-t)+np.array([11,35,80])*t; a[...,3]=np.clip(r-d,0,1)*255
    g=np.clip(20-np.abs(d-r),0,1); gc=np.stack([180+75*v,110+130*v,40+110*v**2],-1); a[...,:3]=a[...,:3]*(1-g[...,None])+gc*g[...,None]; a[...,3]=np.maximum(a[...,3],g*255)
    b=Image.fromarray(a.clip(0,255).astype('uint8')); p=Image.open(R+'voice_lab/splash_src/poya.webp').convert('RGBA'); s=820/p.width; p=p.resize((820,int(p.height*s)),Image.LANCZOS); lay=Image.new('RGBA',(W,H)); lay.paste(p,(cx-410-30,60))
    L=np.array(lay).astype(np.float32); keep=np.where(yy<cy-120,1,np.clip(r-19-d,0,1)); L[...,3]*=keep; b.alpha_composite(Image.fromarray(L.astype('uint8'))); b.save(o); return o
# هەمان ژمارێن ئەپی: KursPlan.dayOf
dday=lambda n,d:1+(n-1)*d//40
d60=lambda n:dday(n,60)
d90=lambda n:dday(n,90)
d120=lambda n:dday(n,120)
PG=json.load(open('pages.json')) if os.path.exists('pages.json') else {}
def start(L):
    c=f'''<div class="full cover"><img class="logo" src="{im(V+'ui/hero.webp','hero.png',900)}"><h1>Deutsch <b>mit Poya</b></h1><div class="s">ئەلمانی ژ سفرێ هەتا ئەزموونێ، ب بادینی</div><img class="ring" src="{ring()}"><img class="pi" src="{piko('wave',620)}"><div class="bd"><span>٤٠ وانە</span><span>٤ پلان</span><span>دەنگ و راهێنان د ئەپی دا</span></div></div>'''
    c+=f'''<section class="fm"><h2 class="big">چاوا ڤێ پەرتووکێ ب کار بینی؟</h2><p>ئەڤ پەرتووکە و ئەپا <bdi class="g">ASP</bdi> پێکڤە کار دکەن: پەرتووک شرۆڤە دکەت، ئەپ دەنگ و راهێنانان ددەتە تە. هەر وانەیەک ب ڤی رەنگی بخوینە:</p>
<div class="how"><div><img src="{piko('coach',300)}"><b>١. بخوینە</b>شرۆڤەیێ ب هێمنی بخوینە و نموونەیان ب دەنگێ بلند بێژە.</div><div><img src="{piko('talk',300)}"><b>٢. گوهداری بکە</b>ASP ڤەکە و ل «سکان بکە» بدە. مامۆستا د ئەپی دا وانێ دگەل تە دخوینیت. ئەپ نینە؟ ب کامیرا مۆبایلێ سکان بکە.</div><div><img src="{piko('happy',300)}"><b>٣. تاقی بکە</b>«نۆرا تە یە» چارسەر بکە، پاشی بەرسڤێن خۆ ل دووماهیا پەرتووکێ ببینە.</div></div>
<h3><span>رەنگ و نیشان</span></h3><table><tr><th>نیشان</th><th>رامان</th></tr>
<tr><td><b><i class="der g">der</i> · <i class="die g">die</i> · <i class="das g">das</i></b></td><td>شین = نێر، سۆر = مێ، کەسک = بێلایەن. رەنگ دێ هاریکاریا تە کەت کو ئارتیکلی ژ بیر نەکەی.</td></tr>
<tr><td>{cell('der Tisch, -e')}</td><td>کۆ: <bdi class="g">die Tische</bdi></td></tr><tr><td>{cell('das Buch, ¨-er')}</td><td>کۆ ب Umlaut: <bdi class="g">die Bücher</bdi></td></tr>
<tr><td><span class="pr" style="font-size:10pt">گووتن مۆرگن</span></td><td>خواندن ب پیتێن کوردی. بتنێ هاریکارە؛ دەنگێ دروست ژ ئەپی بگرە.</td></tr></table>
<div class="box warn"><b class="t">هشیار بە</b>هندەک دەنگێن ئەلمانی د کوردی دا نینن: ö (وێ)، ü (وی) و ch ـا نەرم (ش). ئەم وان ب نێزیکترین پیت دنڤیسین، بەلێ گوهداری ژ نڤیسینێ گرنگترە.</div>
<div class="box tip"><b class="t">بیرانین</b>هەر رۆژ ٣٠ خولەک ژ حەفتیێ جارەکێ ٤ دەمژمێران باشترە. ئەگەر رۆژەکێ نەشیای، سوبەهی بەردەوام بە؛ پلان ناشکێت.</div></section>'''.replace('ö (وێ)','<bdi class="g">ö</bdi> (وێ)').replace('ü (وی)','<bdi class="g">ü</bdi> (وی)').replace('ch ـا','<bdi class="g">ch</bdi> ـا')
    c+='''<section class="fm"><h2 class="big">پلانا خۆ هەلبژێرە</h2><p>ناڤەرۆک بۆ هەمییان ئێکە: ٤٠ وانە. ئاستا A1 ب کێمی ٦٠ دەمژمێرێن خواندنێ دخوازیت؛ هەر پلانەک وان ل سەر رۆژێن جودا دابەش دکەت. تو دشێی هەر دەمەکێ پلانێ بگوهۆڕی.</p>
<div class="pl3 p4"><div class="p120"><h4>هێدی</h4><big>٤ هەیڤ</big><p>رۆژانە ٣٠ خولەک</p><p>هەر وانەیەک ب سێ رۆژان: خواندن، گوهداری، راهێنان.</p><p><b>بۆ:</b> یێ دەمێ وی کێمە</p></div><div class="p90"><h4>باش</h4><big>٣ هەیڤ</big><p>رۆژانە ٤٠ خولەک</p><p>هەر وانەیەک ب دو رۆژان. پشتی هەر چار وانان رۆژەکا پێداچوونێ.</p><p><b>بۆ:</b> یێ ژ سفرێ دەستپێدکەت</p></div><div class="p60"><h4>ناڤنجی</h4><big>٢ هەیڤ</big><p>رۆژانە دەمژمێرەک</p><p>رۆژێ وانەیەک، و پشتی هەر دو وانان رۆژەکا راهێنانێ د ئەپی دا.</p><p><b>بۆ:</b> یێ ب رێکوپێکی دخوینیت</p></div><div class="p40"><h4>بلەز</h4><big>٤٠ رۆژ</big><p>رۆژانە دەمژمێر و نیڤ</p><p>هەر رۆژ وانەیەکا تەمام. رۆژا ٤٠ێ ئەزموونا دووماهیێ.</p><p><b>بۆ:</b> یێ ئەزموونا وی نێزیکە</p></div></div>
<div class="box tip"><b class="t">بیرانین</b>دەم نێزیکییە، و هەر کەس ب لەزا خۆ فێر دبیت. ئەگەر وانەیەک یا زەحمەت بیت، دو جاران بخوینە و پاشی بچە یا دی.</div>
'''
    D=['رۆژا '+kn(i) for i in range(1,8)]
    cw=lambda t:f'<td class="{"c1" if "راهێنان" in t else "c2" if "پێداچوون" in t else "a"}">{t}</td>'
    rows=[('٤ هەیڤ',['وانە ١ خواندن','وانە ١ گوهداری','وانە ١ راهێنان','وانە ٢ خواندن','وانە ٢ گوهداری','وانە ٢ راهێنان','وانە ٣ خواندن']),('٣ هەیڤ',['وانە ١ خواندن','وانە ١ راهێنان','وانە ٢ خواندن','وانە ٢ راهێنان','وانە ٣ خواندن','وانە ٣ راهێنان','وانە ٤ خواندن']),('٢ هەیڤ',['وانە ١','وانە ٢','راهێنان','وانە ٣','وانە ٤','راهێنان','وانە ٥']),('٤٠ رۆژ',['وانە ١','وانە ٢','وانە ٣','وانە ٤','وانە ٥','وانە ٦','وانە ٧ پێداچوون'])]
    c+='<h3><span>نموونە: حەفتیا ئێکێ</span></h3><table class="wk"><tr><th>پلان</th>'+''.join(f'<th>{d}</th>' for d in D)+'</tr>'+''.join(f'<tr><td>{a}</td>'+''.join(cw(x) for x in r)+'</tr>' for a,r in rows)+f'</table><div style="text-align:center;margin-top:5mm"><img src="{piko("happy",420)}" style="height:44mm"></div></section>'
    c+='<section class="fm"><h2 class="big">هەر وانەیەک کەنگی دهێت؟</h2><p>ژمارە رۆژا دەستپێکا وانێ یە د هەر پلانەکێ دا. دەمێ وانەیەک تەمام بوو، چارگۆشەیێ نیشان بکە.</p><div class="trk">'
    for a,b in((0,20),(20,40)):
        c+='<table><tr><th>#</th><th>وانە</th><th>٤٠ر</th><th>٢هـ</th><th>٣هـ</th><th>٤هـ</th><th>✓</th></tr>'+''.join(f'<tr class="{"rv" if any(x["k"]=="rev" for x in l["blocks"]) else ""}"><td><b>{kn(l["n"])}</b></td><td>{mix(re.sub(r":.*","",l["ku"]))}</td><td>{kn(l["n"])}</td><td>{kn(d60(l["n"]))}</td><td>{kn(d90(l["n"]))}</td><td>{kn(d120(l["n"]))}</td><td><i></i></td></tr>' for l in L[a:b])+'</table>'
    c+='</div></section>'
    c+='<section class="fm"><h2 class="big">ناڤەرۆک</h2><div class="toc">'+''.join(f'<a href="#L{l["n"]}" class="{"rv" if any(x["k"]=="rev" for x in l["blocks"]) else ""}"><b>{kn(l["n"])}</b><span>{mix(l["ku"])}<small>{E(l["de"])}</small></span><i>{kn(PG.get(str(l["n"]),""))}</i></a>' for l in L)+''.join(f'<a href="#{k}"><b>+</b><span>{t}</span><i>{kn(PG.get(k,""))}</i></a>' for k,t in EXTRA)+'</div></section>'
    return c
EXTRA=[('A7', 'ئیمەیل بۆ ئەزموونێ'), ('A1','رێزمان ب ئێک نێرین'),('A2','٤٥ کارێن هەرە گرنگ'),('A3','دەه شاشیێن بەربەلاڤ'),('A4','بەرسڤێن راهێنانان'),('A5','فەرهەنگۆک'),('A6','باوەرنامە')]
VB='''arbeiten|کارکرن|arbeitet|hat gearbeitet;anrufen|تەلەفۆنکرن|ruft an|hat angerufen;aufstehen|رابوون|steht auf|ist aufgestanden;beginnen|دەستپێکرن|beginnt|hat begonnen;bekommen|وەرگرتن|bekommt|hat bekommen;besuchen|سەرەدان|besucht|hat besucht;bezahlen|پارەدان|bezahlt|hat bezahlt;bleiben|مان|bleibt|ist geblieben;brauchen|پێدڤیبوون|braucht|hat gebraucht;bringen|ئینان|bringt|hat gebracht;einkaufen|بازارکرن|kauft ein|hat eingekauft;essen|خوارن|isst|hat gegessen;fahren|چوون ب ترومبێلێ|fährt|ist gefahren;fernsehen|سەحکرنا TV|sieht fern|hat ferngesehen;finden|دیتن / هزرکرن|findet|hat gefunden;fliegen|فرین|fliegt|ist geflogen;fragen|پرسیارکرن|fragt|hat gefragt;geben|دان|gibt|hat gegeben;gehen|چوون|geht|ist gegangen;haben|هەبوون|hat|hatte;heißen|ناڤ بوون|heißt|hat geheißen;helfen|هاریکاری|hilft|hat geholfen;hören|گوهداریکرن|hört|hat gehört;kaufen|کڕین|kauft|hat gekauft;kochen|خوارن چێکرن|kocht|hat gekocht;kommen|هاتن|kommt|ist gekommen;kosten|بها بوون|kostet|hat gekostet;lernen|فێربوون|lernt|hat gelernt;lesen|خواندن|liest|hat gelesen;machen|کرن|macht|hat gemacht;nehmen|بردن / گرتن|nimmt|hat genommen;schlafen|نڤستن|schläft|hat geschlafen;schreiben|نڤیسین|schreibt|hat geschrieben;sehen|دیتن|sieht|hat gesehen;sein|بوون|ist|war;spielen|یاریکرن|spielt|hat gespielt;sprechen|ئاخفتن|spricht|hat gesprochen;suchen|گەڕیان ل|sucht|hat gesucht;tragen|لبەرکرن|trägt|hat getragen;treffen|دیتنا کەسەکی|trifft|hat getroffen;trinken|ڤەخوارن|trinkt|hat getrunken;verstehen|تێگەهشتن|versteht|hat verstanden;warten|چاڤەڕێبوون|wartet|hat gewartet;wissen|زانین|weiß|hat gewusst;wohnen|ئاکنجیبوون|wohnt|hat gewohnt'''
MIS=[('Ich bin Hunger.','Ich habe Hunger.','برسیبوون ب haben دهێت.'),('Ich bin ein Lehrer.','Ich bin Lehrer.','پیشە بێ ئارتیکل دهێت.'),('Heute ich lerne.','Heute lerne ich.','کار ل جهێ دووێ یە.'),('Ich kann sprechen Deutsch.','Ich kann Deutsch sprechen.','کارێ دووێ ل دووماهیێ.'),('Er kannt.','Er kann.','کارێ هاریکار بێ t دگەل er.'),('mit der Bus','mit dem Bus','پشتی mit هەردەم Dativ.'),('Ich habe gekommen.','Ich bin gekommen.','لڤین ب sein دهێت.'),('… weil ich habe keine Zeit.','… weil ich keine Zeit habe.','پشتی weil کار ل دووماهیێ.'),('Ich habe 25 Jahre.','Ich bin 25 Jahre alt.','ژی ب sein دهێت.'),('Ich habe nicht Auto.','Ich habe kein Auto.','ناڤ ب kein نەرێنی دبیت.')]
def tb(h,rows): return '<table class="n%d"><tr>'%len(h)+''.join(f'<th>{cell(x)}</th>' for x in h)+'</tr>'+''.join('<tr>'+''.join(f'<td>{cell(x)}</td>' for x in r)+'</tr>' for r in rows)+'</table>'
def end(L,ans):
    o='<section class="fm" id="A1"><h2 class="big">رێزمان ب ئێک نێرین</h2>'
    o+='<h3><span>ئارتیکل</span></h3>'+tb(['','نێر','مێ','بێلایەن','کۆ'],[['Nominativ','der · ein · mein','die · eine · meine','das · ein · mein','die · – · meine'],['Akkusativ','den · einen · meinen','die · eine · meine','das · ein · mein','die · – · meine'],['Dativ','dem · einem · meinem','der · einer · meiner','dem · einem · meinem','den · – · meinen (+n)']])
    o+='<h3><span>جێناڤ</span></h3>'+tb(['رامان','Nominativ','Akkusativ','Dativ','یێ …'],[['ئەز / من','ich','mich','mir','mein'],['تو / تە','du','dich','dir','dein'],['ئەو / وی','er','ihn','ihm','sein'],['ئەو / وێ','sie','sie','ihr','ihr'],['ئەو (بێلایەن)','es','es','ihm','sein'],['ئەم / مە','wir','uns','uns','unser'],['هوین / هەوە','ihr','euch','euch','euer'],['ئەو / وان','sie','sie','ihnen','ihr'],['هوین (ب رێز)','Sie','Sie','Ihnen','Ihr']])
    o+='<h3><span>جهێ کاری د رستێ دا</span></h3>'+tb(['جۆر','جهێ کاری','نموونە'],[['رستا ئاسایی','٢','Ich lerne heute Deutsch.'],['دەم ل پێشیێ','٢','Heute lerne ich Deutsch.'],['پرسیارا W','٢','Was lernst du heute?'],['بەلێ / نەخێر','١','Lernst du heute Deutsch?'],['فەرمان','١','Lern heute Deutsch!'],['کارێ هاریکار','٢ + دووماهی','Ich kann gut Deutsch sprechen.'],['بۆری','٢ + دووماهی','Ich habe gestern Deutsch gelernt.'],['weil','دووماهی','…, weil ich Deutsch lerne.']])
    o+='<h3><span>ئامراز</span></h3>'+tb(['حالەت','ئامراز'],[['هەردەم Akkusativ','für, durch, ohne, gegen, um, bis'],['هەردەم Dativ','aus, bei, mit, nach, seit, von, zu'],['Wohin? Akkusativ · Wo? Dativ','in, an, auf, unter, über, vor, hinter, neben, zwischen'],['دەم','um 8 Uhr · am Montag · am Abend · im Mai · in der Nacht']])+'</section>'
    v=[x.split('|') for x in VB.split(';')]
    o+=f'<section class="fm" id="A2"><h2 class="big">{kn(len(v))} کارێن هەرە گرنگ</h2>'+tb(['کار','رامان','er / sie / es','بۆری'],v).replace('<table','<table style="break-inside:auto"')+'</section>'
    o+='<section class="fm" id="A3"><h2 class="big">دەه شاشیێن بەربەلاڤ</h2><p>ئەم ب کوردی هزر دکەین، لەوما ئەڤ شاشییە گەلەک جاران دهێنە کرن. وان ب دەنگێ بلند بخوینە.</p><div class="mis">'+''.join(f'<div><s class="g">{E(a)}</s><b class="g">{E(b)}</b><span>{mix(c)}</span></div>' for a,b,c in MIS)+f'</div><div style="text-align:center;margin-top:8mm"><img src="{piko("think",420)}" style="height:62mm"></div></section>'
    o+='<section class="fm" id="A4"><h2 class="big">بەرسڤێن راهێنانان</h2><div class="ans">'
    for l in L:
        ex=sorted(l['ex']+l['more'],key=lambda e:e.get('i',0)) if l['ex'] else [b['ex'] for b in l['blocks'] if b['k']=='ex']
        o+=f'<h4>وانە {kn(l["n"])}</h4>'+''.join(f'<p><b>{kn(i+1)}</b>{ans(e)}</p>' for i,e in enumerate(ex))
        if l['n']==40:
            o+='<h4>وانە ٤٠: دەقێن گوهداریێ</h4>'+''.join(f'<p><b>{kn(i+1)}</b><span class="g" dir="ltr">{E(x)}</span></p>' for b in l['blocks'] if b['k']=='listen' for i,x in enumerate(b['items']))
    o+='</div></section>'
    W={}
    for l in L:
        for b in l['blocks']:
            if b['k']=='w':
                for x in b['items']:
                    if x[0][-1] in '.!?' : continue
                    k=re.sub(r'^(der|die|das|einen) ','',x[0]); W.setdefault(k.lower().translate(str.maketrans('äöü','aou')),(x[0],x[1],l['n']))
            if b['k']=='abc':
                for x in b['items']: W.setdefault(re.sub(r'^(der|die|das) ','',x[2]).lower().translate(str.maketrans('äöü','aou')),(x[2],x[3],l['n']))
    # بێ دووبارە: ئەگەر هەمان پەیڤ ب کۆ هەبیت، یا ب کۆ دمینیت
    keep={}
    for k,x in sorted(W.items()):
        b=re.sub(r', .*','',k)
        if b in keep and len(keep[b][0])>=len(x[0]): continue
        keep[b]=x
    o+=f'<section class="fm" id="A5"><h2 class="big">فەرهەنگۆک <small>{len(keep)} Wörter</small></h2><p>هەمی پەیڤێن سەرەکی ب رێزا ئەلفوبێیا ئەلمانی. ژمارە وانەیا وێ یە.</p><div class="wd">'
    cur=''
    for k,x in sorted(keep.items()):
        if k[0].upper()!=cur: cur=k[0].upper(); o+=f'<h5>{cur}</h5>'
        o+=f'<div><b>{word(x[0])} <small>{x[2]}</small></b><span>{E(x[1])}</span></div>'
    o+='</div></section>'
    o+=f'''<div class="full cert" id="A6"><div><img src="{im(V+'ui/hero.webp','hero_dark.png',900)}" style="width:70mm;background:#061230;border-radius:4mm;padding:3mm"><h1>باوەرنامە</h1><div class="g" style="font-size:15pt;color:#7788a8" dir="ltr">Zertifikat · Deutsch mit Poya</div><div class="ln"></div><p class="m">ناڤ</p><p style="font-size:14pt;margin-top:8mm">ب سەرکەفتیانە هەر ٤٠ وانێن پەرتووکا <bdi class="g">Deutsch mit Poya</bdi> تەمام کرن.</p><p style="font:700 16pt Sa;color:#E08E0B;margin-top:5mm">خال: ........ / ١٠٠</p><img src="{piko('fire',420)}" style="height:46mm;margin-top:4mm"><p class="m" style="margin-top:2mm">رۆژ: ........................</p><p class="m" style="font-size:8pt;margin-top:3mm">ئەڤە باوەرنامەیا خۆفێربوونێ یە، نە باوەرنامەیەکا فەرمی یا ئەزموونێ.</p></div></div>'''
    o+=f'''<div class="full back"><img src="{piko('jump',620)}" style="height:80mm"><h2>دەستخۆش!</h2><p style="font-size:13pt;line-height:2">تە بناغەیەکێ باش دانا. نوکە هەر رۆژ پیچەکێ بخوینە، گوهداری بکە و باخڤە. د ئەپی دا وانێن پتر ل هیڤیا تە نە.</p><div class="g" style="font-size:22pt;font-weight:900;margin:7mm 0" dir="ltr">Viel Erfolg!</div><div style="width:34mm;margin:0 auto">{qr("https://asp-poya.com")}</div><div class="g" style="font-weight:700;font-size:13pt;color:#FFD97A;margin-top:3mm">asp-poya.com</div></div>'''
    return o
