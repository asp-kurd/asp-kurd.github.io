"""📖 چێکرنا کتێبەکێ: TEIL=1|2 KURS=… LEVEL=… python3 make.py all ➔ buch1.pdf / buch2.pdf  (roh = بێ سەر و بنێ لاپەڕی، بۆ export.py)
python3 make.py 3,4 ➔ probe.pdf ب وان وانان"""
import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'
import sys,subprocess,json
from build import *; from css import css
import teil as T
from playwright.sync_api import sync_playwright
which=sys.argv[1] if len(sys.argv)>1 else 'all'
A=[l for l in L if cfg.VON<=l['n']<=cfg.BIS]
A2=seq(A); sel=A2 if which=='all' else [l for l in L+GR if str(l['n']) in which.split(',')]
def html(body,extra=''): return f'<!doctype html><html lang="ckb"><meta charset="utf-8"><title>{cfg.TITLE} · {cfg.STUFE}</title><style>{css()}{extra}</style><body>{body}</body></html>'
def pdf(h,out,outline=False):
    f=f'{out}.html'; open(f,'w').write(h)
    with sync_playwright() as p:
        b=p.chromium.launch(channel='chrome',args=['--no-sandbox','--allow-file-access-from-files']); pg=b.new_page(); pg.goto('file://'+os.getcwd()+'/'+f); pg.evaluate('document.fonts.ready'); pg.wait_for_timeout(800)
        pg.pdf(path=out,prefer_css_page_size=True,print_background=True,outline=outline,tagged=outline); b.close()
    os.remove(f)
if which!='all': pdf(html(''.join(lesson(l) for l in sel)),'probe.pdf'); sys.exit()
import mails; ML=mails.html(E,mix,kn,qr) if cfg.TEIL==2 else ''
if cfg.LEVEL!='A1': import stufe as F
elif EN: import en_front as F
else: import front as F
from pypdf import PdfReader,PdfWriter
roh,out=f'roh{cfg.TEIL}.pdf',f'buch{cfg.TEIL}.pdf'
fitf=json.load(open('fit.json')); import build as BB; BB.FIT.clear(); BB.FIT.update(fitf)
for k in range(9):
    body=''.join(lesson(l) for l in sel)
    T.PG.setdefault('pad',0); TT=T._test() if T.T1 else []
    T.TEST[:]=TT; pdf(html(F.start(A)+body+ML+F.end(A,ans)),roh,True)
    r=PdfReader(roh); n=len(r.pages); P={}
    for d,v in r.named_destinations.items():
        if re.match(r'/?[LAFTS]\d+$',d): P[d.strip('/').lstrip('L')]=r.get_destination_page_number(v)+1
    nx=dict(zip([l['n'] for l in A2],[P[str(m['n'])] for m in A2[1:]]+[P['T1' if T.T1 else 'A7']])); zu=[l['n'] for l in A2 if nx[l['n']]-P[str(l['n'])]>fitf[str(l['n'])]['n']]
    for m in zu:   # تێبینی ل پەڕەکێ جودا نەمینن
        d=fitf[str(m)]; kk='end' if 'end' in d else 'pre'
        if kk in d: d[kk]-=9; d[kk]<16 and d.pop(kk)
    BB.FIT.update(fitf)
    P['pad']=(T.PG['pad']-n)%4; ok=P==T.PG and not zu; T.PG.clear(); T.PG.update(P); PGS.clear(); PGS.update(P)
    print(roh,n,'pages','stable' if ok else 'changed',zu,flush=True)
    if ok: break
assert ok and n%4==0
json.dump(P,open(T.PF,'w'))
# ── سەر و بنێ لاپەڕی: لایێ راستێ کوردی، لایێ چەپێ زمانێ کتێبێ ──
SEC=dict(F0=('ئەڤ کتێبە یا …','',''),F1=('چاوا ب کار بینی؟','So lernst du mit dem Buch','How to use this book'),F2=('پلانا خۆ هەلبژێرە','Dein Lernplan','Your study plan'),F3=('ناڤەرۆک','Inhalt','Contents'),T1=('تاقیکرنا مەزن','Der große Test','The big test'),S1=('رستێن هەر رۆژ','Sätze für jeden Tag','Everyday sentences'),A7=('ئیمەیل بۆ ئەزموونێ','E-Mails schreiben','Writing e-mails'),A1=('رێزمان ب ئێک نێرین','Grammatik im Überblick','Grammar at a glance'),A2=('کارێن هەرە گرنگ','Wichtige Verben','Important verbs'),A3=('شاشیێن بەربەلاڤ','Typische Fehler','Common mistakes'),A4=('بەرسڤ','Lösungen','Answers'),A5=('فەرهەنگۆک','Wörterliste','Word list'))
where=sorted((v,k) for k,v in P.items() if k!='pad'); LN={str(l['n']):l for l in L+GR}
full={1,P['A6'],n}; nts=set(range(P['A6']-P['pad'],P['A6']))
def bar(i):
    if i in full: return '<div class="pg"></div>'
    k=[b for a,b in where if a<=i][-1]
    if i in nts: ku,fr=('تێبینیێن من','My notes' if EN else 'Meine Notizen')
    elif k in LN and LN[k].get('gram'): g=LN[k]; ku,fr=f'<b>رێزمان {kn(g["gram"])}</b> · {mix(g["ku"])}',f'<b>{"Grammar" if EN else "Grammatik"} {g["gram"]}</b> · {E(g["de"])}'
    elif k in LN: ku,fr=f'<b>وانە {kn(k)}</b> · {mix(re.sub(r"^پێداچوونا (.): .*",r"پێداچوونا \1",LN[k]["ku"]))}',f'<b>{"Lesson" if EN else "Lektion"} {k}</b> · {E(LN[k]["de"])}'
    else: ku,fr=SEC[k][0],SEC[k][2 if EN else 1]
    cu=(LN[k].get('after') or int(k)) if k in LN else 0
    dots=''.join(f'<i class="{"on" if m<cu else "now" if m==cu else ""}"></i>' for m in range(cfg.VON,cfg.BIS+1)) if k in LN else ''
    return f'<div class="pg {"o" if i%2 else "e"}"><div class="hd"><span class="g" dir="ltr">{cfg.TITLE} <b>{cfg.STUFE}</b></span><div class="dt" dir="rtl">{dots}</div></div><div class="ft"><div class="ku"><u>{kn(i)}</u><span>{ku}</span></div><div class="fr" dir="ltr"><u>{i}</u><span>{fr}</span></div></div></div>'
BAR='''@page{margin:0!important}.pg{position:relative;width:176mm;height:249.9mm;break-after:page;overflow:hidden}.o{--l:11mm;--r:15mm}.e{--l:15mm;--r:11mm}
.hd{position:absolute;top:6.6mm;left:var(--l);right:var(--r);display:flex;justify-content:space-between;align-items:center;flex-direction:row-reverse}.hd .g{font:500 7.6pt Rb;color:#8a97b1}.hd b{color:#fff;background:var(--a);border-radius:9mm;padding:.1mm 2mm;margin-left:.8mm;font-weight:900}
.dt{display:flex;gap:1mm}.dt i{width:1.9mm;height:1.9mm;border-radius:50%;background:#e1e8f5}.dt .on{background:#E9A21B}.dt .now{background:var(--a);outline:.4mm solid #E9A21B;outline-offset:.3mm;margin:0 .5mm}
.ft{position:absolute;bottom:4.6mm;left:var(--l);right:var(--r);height:7mm;display:flex;justify-content:space-between;align-items:center}.ft:before{content:"";position:absolute;top:-1.5mm;left:0;right:0;height:.45mm;border-radius:1mm;background:linear-gradient(90deg,#E9A21B,#dfe7f5 38%,#dfe7f5 62%,var(--a))}
.ft>div{display:flex;align-items:center;gap:2.2mm;max-width:50%}.ft u{text-decoration:none;min-width:10.5mm;height:6.4mm;border-radius:3.2mm;text-align:center;padding:0 2mm;flex:none}.ku u{background:var(--a);color:#fff;font:700 11.5pt/6.7mm Sa}.fr u{background:#E9A21B;color:#fff;font:900 10pt/6.5mm Rb}
.ft span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis;font-size:8pt;color:#33425f;line-height:6mm}.ku span{font-family:Rb,Sh;font-size:8.8pt}.ku b{font:700 10pt Sa;color:var(--a)}.fr span{font-family:Rb}.fr b{color:#a3690a}.ku bdi.g{color:inherit;font-weight:400}'''
pdf(html(''.join(bar(i) for i in range(1,n+1)),BAR),'bar.pdf')
w=PdfWriter(clone_from=roh); b=PdfReader('bar.pdf'); assert len(b.pages)==n,len(b.pages)
for i,p in enumerate(w.pages,1):
    if i not in full: p.merge_page(b.pages[i-1])
w.compress_identical_objects(remove_duplicates=True,remove_unreferenced=True); w.write('t.pdf'); os.remove('bar.pdf')
subprocess.run(['qpdf','--object-streams=generate','--compress-streams=y','--recompress-flate','--compression-level=9','t.pdf',out]); os.remove('t.pdf')
print(out,os.path.getsize(out)//1024,'KB',n,'pages',P)
