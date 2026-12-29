import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'
import re,html,random,os,sys,json,cv2,numpy as np
from PIL import Image
import parse,cfg; from cfg import EN; sys.path.insert(0,cfg.HERE)
from parse import laut
R=REPO; V=R+'assets/img/'; IM=HERE+'img/'; os.chdir(cfg.WORK or HERE)
L=parse.load(); GR=parse.gram(); GN={g['n']:g for g in GR}; E=html.escape
PGS={}   # لاپەڕێن دوماهیێ (make.py تژی دکەت)
def seq(A): return [x for l in A for x in [l]+[g for g in GR if g['after']==l['n']]]
KD=str.maketrans('0123456789','٠١٢٣٤٥٦٧٨٩'); kn=lambda n:str(n).translate(KD)
URL=cfg.URL
LAT=r"A-Za-zÀ-ÖØ-öø-ÿÄÖÜäöüßî"
run=re.compile(rf"(?:[\x01„“\"(]*[+\-–]?)(?:[{LAT}][{LAT}0-9 ,.'’:\-–/!?…&→➔„“\"+()=£€$%\x01]*[{LAT}\x01!?.…\-“)]|[{LAT}]\d(?!\d)|[{LAT}])")
from bidi import cuts
def mix(t):
    t=t.replace('...','…').replace('**','\x01'); ar=re.search('[\u0620-\u06d5]',t)
    def f(m):
        p=cuts(m.group(0)) if ar else [m.group(0)]
        return ''.join(E(x).replace('➔','←') if i%2 or not re.search(f'[{LAT}]',x) else f1(x) for i,x in enumerate(p))
    def f1(s):
        tail=''
        if s.count('\x01')%2:
            if s.endswith('\x01'): s=s[:-1]; tail='\x01'
            elif s.startswith('\x01'): return '\x01'+f2(s[1:],'')
            else: a,c=s.rsplit('\x01',1); return f2(a,'')+'\x01'+(f2(c,'') if re.search('[A-Za-z]',c) else E(c))
        return f2(s,tail)
    def f2(s,tail):
        # کەوانەیێن بێ جووت دەرێخە
        while s and ((s.endswith(')') and s.count(')')>s.count('(')) or s[-1] in ' '): tail=s[-1]+tail; s=s[:-1]
        if s.endswith('.') and not s.endswith('…') and not re.match(r'[A-ZÄÖÜ„][^.]* ',s): tail='.'+tail; s=s[:-1]
        head=''
        while s and s.startswith('(') and s.count('(')>s.count(')'): head+=s[0]; s=s[1:]
        return f'{E(head)}<bdi class="g{" nw" if len(s)<=22 else ""}" dir="ltr">{E(s)}</bdi>{E(tail)}' if s else E(head+tail)
    out='';i=0
    for m in run.finditer(t):
        out+=E(t[i:m.start()]).replace('➔','←')+f(m); i=m.end()
    out+=E(t[i:]).replace('➔','←')
    return re.sub('\x01(.+?)\x01',r'<b>\1</b>',out)
def de(t):
    t=E(t); return re.sub(r'\*\*(.+?)\*\*',r'<b>\1</b>',t)
def isde(t): return not re.search('[\u0620-\u06d5]',t) and re.search(f'[{LAT}0-9]',t)
def cell(t): return f'<span class="g" dir="ltr">{de(t)}</span>' if isde(t) else mix(t)
code=lambda n:'-'.join('%x'%ord(c) for c in n if ord(c)!=0xfe0f)
os.makedirs(IM+'j',exist_ok=True)
def pic(p,px=190):
    if not p or p=='-': return ''
    t,n=p.split(':',1); src=V+'vocab/'+n+'.webp' if t=='v' else V+'emoji/'+code(n)+'.webp'
    if not os.path.exists(src): src=IM+code(n)+'.png'
    o=IM+f'j/{t}{n if t=="v" else code(n)}.jpg'
    if not os.path.exists(o):
        a=Image.open(src).convert('RGBA'); a=a.crop(a.getbbox()); a.thumbnail((px,px),Image.LANCZOS); b=Image.new('RGB',(px,px),(255,255,255)); b.paste(a,((px-a.width)//2,(px-a.height)//2),a); b.save(o,quality=86)
    return f'<img src="{o}">'
def piko(n,h=520):
    o=IM+f'p_{n}_{h}.png'
    if not os.path.exists(o): a=Image.open(R+f'assets/piko/{n}.webp').convert('RGBA'); a=a.crop(a.getbbox()); a.thumbnail((h,h),Image.LANCZOS); a.quantize(200,method=Image.Quantize.FASTOCTREE).save(o)
    return o
def qr(u):
    m=cv2.QRCodeEncoder_create().encode(u); m=(m<128); h,w=m.shape; ys,xs=np.nonzero(m); y0,x0=ys.min(),xs.min(); n=ys.max()-y0+1
    d=''.join(f'M{x-x0} {y-y0}h1v1h-1z' for y,x in zip(ys,xs)); return f'<svg viewBox="-2 -2 {n+4} {n+4}" class="qr"><rect x="-2" y="-2" width="{n+4}" height="{n+4}" rx="2" fill="#fff"/><path d="{d}" fill="#061230"/></svg>'
def gen(w):
    a=None if EN else re.match(r'(der|die|das)\b',w); 
    return a.group(1) if a else ''
SHOW=lambda n:True
import more as _more
def word(w):
    if EN: return de(w)
    if ' / ' in w and re.search(r', (¨|-)',w): return ' / '.join(word(x) for x in w.split(' / '))
    m=re.split(r'(?<=\w), (?=¨|-)',w); base=m[0]; pl=m[1] if len(m)>1 else ''
    h=de(w if not pl else base); h=re.sub(r'\b(der|die|das)\b',lambda k:f'<i class="{k[1]}">{k[1]}</i>',h,count=2 if ' / ' in w else 1)
    return h+(f'<small>, {de(pl)}</small>' if pl else '')
wbase=(lambda w:w) if EN else lambda w:re.sub(r', (¨?-\S*|-)','',re.sub(r' \(Pl\.\)','',w))
for _g in GR: _g['more']=[]
for _l in L:  # ➕ پتر راهێنان؛ پێداچوون ژ هەمی وانێن پشکا خۆ
    _rv=[int(x[0]) for b in _l['blocks'] if b['k']=='rev' for x in b['items']]
    _l['more']=_more.more(_l,[x for x in L if x['n'] in _rv] if _rv else [_l],wbase,EN)
def clock(t):
    h,m=map(int,t.split(':')); a=(h%12+m/60)*30; b=m*6
    tick=''.join(f'<line x1="50" y1="{8 if k%3 else 7}" x2="50" y2="{12 if k%3 else 15}" transform="rotate({k*30} 50 50)" stroke="#0b2a5b" stroke-width="{2 if k%3 else 3.4}"/>' for k in range(12))
    return f'<svg viewBox="0 0 100 100"><circle cx="50" cy="50" r="46" fill="#fff" stroke="#E9A21B" stroke-width="5"/>{tick}<line x1="50" y1="50" x2="50" y2="28" transform="rotate({a} 50 50)" stroke="#061230" stroke-width="6" stroke-linecap="round"/><line x1="50" y1="50" x2="50" y2="16" transform="rotate({b} 50 50)" stroke="#D81B60" stroke-width="3.6" stroke-linecap="round"/><circle cx="50" cy="50" r="4" fill="#061230"/></svg>'
def block(b,n):
    k=b['k']; pr=lambda s:f'<div class="pr">{laut(s)}</div>'
    if k=='h': return f'<h3><span>{mix(b["ku"])}</span><em class="g" dir="ltr">{de(b["de"])}</em></h3>'
    if k=='p': return f'<p>{mix(b["text"])}</p>'
    if k=='r': return f'<div class="box tip"><b class="t">بیرانین</b>{mix(b["text"])}</div>'
    if k=='info': return f'<div class="box info"><b class="t">دزانی؟</b>{mix(b["text"])}</div>'
    if k=='warn': return f'<div class="box warn"><b class="t">هشیار بە</b>{mix(b["text"])}</div>'
    if k=='w':
        if all(x[2]=='-' for x in b['items']): return '<div class="wl">'+''.join(f'<div><b class="g" dir="ltr">{word(x[0])}</b><span class="pr">{laut(wbase(x[0]))}</span><span>{mix(x[1])}</span></div>' for x in b['items'])+'</div>'
        nn=len(b['items']); cc=3 if nn in(3,6,9) else min((4,5),key=lambda c:(-nn%c,c)); return f'<div class="cards k{cc}">'+''.join(f'<div class="c {gen(x[0])}">{pic(x[2])}<b class="g" dir="ltr">{word(x[0])}</b><span class="pr">{laut(wbase(x[0]))}</span><span class="m">{mix(x[1])}</span></div>' for x in b['items'])+'</div>'
    if k=='abc': return '<div class="abc">'+''.join(f'<div><b class="g">{x[0]} {x[0].lower()}</b><u>{x[1]}</u>{pic(x[4])}<span class="g" dir="ltr">{word(x[2])}</span><span class="m">{x[3]}</span></div>' for x in b['items'])+'</div>'
    if k=='n': return '<div class="nums">'+''.join(f'<div><b class="g">{x[0]}</b><span class="g" dir="ltr">{x[1]}</span><span class="pr">{laut(x[1])}</span><span class="m">{x[2]}</span></div>' for x in b['items'])+'</div>'
    if k=='col': return '<div class="cols">'+''.join(f'<div><i style="background:{x[2] if x[2]!="bunt" else "linear-gradient(90deg,#E53935,#FB8C00,#FBC02D,#2E9E44,#1E63D0,#8E44AD)"}"></i><b class="g">{x[0]}</b><span class="pr">{laut(x[0])}</span><span class="m">{x[1]}</span></div>' for x in b['items'])+'</div>'
    if k=='clk': return '<div class="clks">'+''.join(f'<div>{clock(x[0])}<b class="g" dir="ltr">{"It’s" if EN else "Es ist"} {x[1]}.</b><span class="pr">{laut(x[1])}</span><span class="m">{x[2]}</span></div>' for x in b['items'])+'</div>'
    if k=='art': return '<div class="art">'+''.join(f'<div class="{x[0]} {"pl" if x[1]=="کۆ" else ""}"><h4><b class="g">{x[0]}</b> {x[1]}</h4>'+''.join(f'<p><span class="g" dir="ltr">{de(y[0])}</span><span>{y[1]}</span></p>' for y in x[2])+'</div>' for x in b['items'])+'</div>'
    if k=='s': return '<div class="ss">'+''.join(f'<div><div class="g de" dir="ltr">{de(x[0])}</div>{pr(x[0]) if "€" not in x[0] else ""}<div class="m">{mix(x[1])}</div></div>' for x in b['items'])+'</div>'
    if k=='v7': return '<div class="v7"><b class="tt">ئێک رستە، چەند شێوە</b>'+''.join(f'<div><i>{x[0]}</i><span class="g" dir="ltr">{de(x[1])}</span><span class="m">{mix(x[2])}</span></div>' for x in b['items'])+'</div>'
    if k=='t':
        rows=''.join('<tr>'+''.join(f'<td>{cell(c)}</td>' for c in r)+'</tr>' for r in b['rows']); h='<tr>'+''.join(f'<th>{cell(c)}</th>' for c in b['head'])+'</tr>'; lg=n>=50 and len(b['rows'])>5; return f'<table class="n{len(b["head"])}{" lg" if lg else ""}">{f"<thead>{h}</thead><tbody>{rows}</tbody>" if lg else h+rows}</table>'
    if k=='b':
        o=''
        for x in b['parts']:
            v='*' in x; x=x.replace('*',''); m=re.match(r'^(\d) (.+)$',x) or (re.match(r'^(\d)$',x) and None); 
            m=re.match(r'^(\d+) (.+)$',x); num,txt=(m[1],m[2]) if m else ('',x)
            o+=f'<div class="{"v" if v else ""}"><small>{kn(num)+(" · کار" if v else "") if num else ("کار" if v and n!=5 else "&nbsp;")}</small><b class="g" dir="ltr">{de(txt)}</b></div>'
        return f'<div class="map"><div class="r" dir="ltr">{o}</div><span class="m">{mix(b["ku"])}</span></div>'
    if k=='d':
        who=list(dict.fromkeys(x[0] for x in b['lines'])); 
        return '<div class="dlg">'+''.join(f'<div class="s{who.index(x[0])%2}"><i class="g">{E(x[0])}</i><p><span class="g de" dir="ltr">{de(x[1])}</span><span class="m">{mix(x[2])}</span></p></div>' for x in b['lines'])+'</div>'
    if k=='z': return f'<div class="txt"><div class="g" dir="ltr">{de(b["de"])}</div>'+(f'<div class="m">{mix(b["ku"])}</div>' if b['ku'] else '')+'</div>'
    if k=='rev': return '<div class="rev">'+''.join(f'<div><b>{kn(x[0])}</b><span>{mix(x[1])}</span><i></i></div>' for x in b['items'])+'</div>'
    if k=='mail': return f'<div class="mail"><div class="hd g" dir="ltr"><i></i><i></i><i></i><span>{E(b["to"])}</span><span>{E(b["sub"])}</span></div><div class="g bd" dir="ltr">'+''.join(f'<p>{de(x)}</p>' for x in b['body'])+f'</div><div class="m">{mix(b["ku"])}</div></div>'
    if k=='sign': return '<div class="sign g" dir="ltr">'+''.join(f'<p>{E(x)}</p>' for x in b['lines'])+'</div>'
    if k=='listen': return f'<a class="lis" href="{URL}{n}"><b>گوهداری</b><span>QR ـا دەستپێکا ڤێ وانێ سکان بکە، پاشی د ئەپی دا دەنگێ ١ هەتا {kn(len(b["items"]))} لێبدە.</span></a>'
    if k=='ex': return exs([b['ex']],n,False)
    if k=='xg': return '<div class="xg">'+''.join(quest(e) for e in b['items'])+'</div>'
    if k=='tk': return task(b['text'])
    if k=='tot': return '<div class="tot"><h5>خالێن من</h5>'+''.join(f'<div><span>{x}</span><i></i><small>/ {y}</small></div>' for x,y in (('گوهداری','٢٥'),('خواندن','٢٥'),('نڤیسین','٢٥'),('ئاخفتن','٢٥'),('هەمی','١٠٠')))+'</div>'
    if k=='tea': return f'<div class="tea"><img src="{piko("coach",300)}"><p>{mix(b["text"])}</p></div>'
    if k=='st': return '<ol class="st">'+''.join(f'<li><b>{kn(i)}</b><span>{mix(x)}</span></li>' for i,x in enumerate(b['items'],1))+'</ol>'
    if k=='pm': return '<div class="pm">'+''.join(f'<div class="y"><i>+</i><p><b class="g" dir="ltr">{de(x[0])}</b><span class="m">{mix(x[1])}</span></p></div><div class="nn"><i>–</i><p><b class="g" dir="ltr">{de(x[2])}</b><span class="m">{mix(x[3])}</span></p></div>' for x in b['items'])+'</div>'
    if k=='cs': return '<div class="csx">'+''.join('<div class="cs"><div class="r" dir="ltr">'+''.join(f'<div class="{r}"><small>{ROLE[r]}</small><b class="g">{de(t)}</b></div>' for r,t in ps)+f'</div><span class="m">{mix(ku)}</span></div>' for ps,ku in b['items'])+'</div>'
    if k=='ref':
        g=GN[b['n']]; me=(g['after']<=20)==(cfg.TEIL==1)
        w=f'لاپەڕێ {kn(PGS.get(str(b["n"]),"٠٠"))}' if me else f'کتێبا {"١" if g["after"]<=20 else "٢"}، پشتی وانا {kn(g["after"])}'
        return f'<a class="ref" href="#L{b["n"]}"><b>شرۆڤەیا تەمام</b><span>رێزمان {kn(g["gram"])}: {mix(g["ku"])}</span><i>{w}</i></a>'
    raise SystemExit(k)
ROLE=dict(N='کی؟ چ؟',A='Akkusativ',D='Dativ',V='کار',X='&nbsp;') if not EN else dict(N='کی؟ چ؟',A='بەرکار',D='بۆ کێ؟',V='کار',X='&nbsp;')
RN=random.Random(5)
def shuf(x):
    y=x[:]
    for _ in range(20):
        RN.shuffle(y)
        if y!=x or len(x)<2: break
    return y
def one(e,i):
    t=e['t']; N=f'<b class="no">{kn(i)}</b>' if i else ''
    if t=='sel':
        q=e['q']; p=re.split(r'(\([^)]*[\u0620-\u06d5][^)]*\))',q)
        qq=f'<span class="g" dir="ltr">{E(p[0].strip())}</span> <span class="hint">{mix(p[1])}</span>' if len(p)==3 and not p[2].strip(' .') and not re.search('[\u0620-\u06d5]',p[0]) else cell(q)
        return f'<div class="x sel">{N}<div>{qq}<div class="op">'+''.join(f'<span><i class="g">{"abc"[j]}</i>{cell(o)}</span>' for j,o in enumerate(e['o']))+'</div></div></div>'
    if t=='gap':
        q=e['q']; m=re.search(r'\(([^)]*)\)',q); hint=''
        body=E(q).replace('___','<u class="gap"></u>')
        if re.search('[\u0620-\u06d5]',q):
            p=re.split(r'(\([^)]*[\u0620-\u06d5][^)]*\))',q)
            if len(p)>1 and not re.search('[\u0620-\u06d5]',p[0]): body=f'<span class="g" dir="ltr">{E(p[0]).replace("___","<u class=gap></u>")}</span> <span class="hint">{mix(p[1])}</span>'+(f' <span class="g" dir="ltr">{E(p[2])}</span>' if p[2].strip() else '')
            else: body=mix(q).replace('___','<u class="gap"></u>')
            return f'<div class="x">{N}<div>{body}</div></div>'
        return f'<div class="x l">{N}<div class="g" dir="ltr">{body}</div></div>'
    if t=='ord':
        tk=[x for x in e['tok'] if x not in '.?!']; end=e['tok'][-1] if e['tok'][-1] in '.?!' else '.'
        return f'<div class="x">{N}<div><div class="chips g" dir="ltr">'+''.join(f'<span>{E(x)}</span>' for x in shuf(tk))+f'<em>{end}</em></div><small class="m">{mix(e["ku"])}</small><div class="line"></div></div></div>'
    if t=='de': return f'<div class="x">{N}<div>{mix(e["q"])}<div class="line"></div></div></div>'
    if t=='match':
        a=[p[0] for p in e['pairs']]; b=shuf([p[1] for p in e['pairs']])
        return f'<div class="x">{N}<div class="mt">'+''.join(f'<span class="g" dir="ltr">{E(x)}</span><i></i><i></i><span>{mix(y)}</span>' for x,y in zip(a,b))+'</div></div>'
    if t=='wr': return f'<div class="x">{N}<div>{mix(e["q"])}'+'<div class="line"></div>'*(6 if i else 8)+'</div></div>'
T={'gap':'جهێ ڤالا تژی بکە','sel':'بەرسڤا دروست هەلبژێرە','ord':'رستێ رێز بکە','match':'ب هێلەکێ گرێدە','de':'ب ئینگلیزی بنڤیسە' if EN else 'ب ئەلمانی بنڤیسە','wr':'بنڤیسە'}
def exs(ex,n,head=True,start=0,cls=''):
    if not head: return ''.join(one(e,0) for e in ex)
    o='';i=start
    for t in('sel','gap','match','ord','de','wr'):
        g=[e for e in ex if e['t']==t]
        if not g: continue
        o+=f'<div class="grp"><h4>{T[t]}</h4>'
        for e in g: i+=1; e['i']=i; o+=one(e,i)
        o+='</div>'
    if start: return f'<section class="ex mo"><h2>پتر راهێنان <small>بەرسڤ ل دووماهیا پەرتووکێ نە</small></h2><div class="cx">{o}</div></section>'
    return f'<section class="ex"><h2 class="hq"><span>نۆرا تە یە <small>بەرسڤ ل دووماهیا پەرتووکێ نە</small></span><a href="{URL}{n}q"><i>سکان بکە: راهێنان<br>ب دەنگ و راستکرن</i>{qr(URL+str(n)+"q")}</a></h2><div class="cx">{o}</div></section>'
def ans(e):
    t=e['t']
    if t=='sel': return cell(e['o'][e['a']])
    if t=='gap': return cell(e['a'])
    if t=='de': return cell(' / '.join(e['a']))
    if t=='ord': return cell(re.sub(r' ([.?!])',r'\1',' '.join(e['tok'])))
    if t=='match': return '، '.join(f'{cell(a)} = {mix(b)}' for a,b in e['pairs'])
    return '<span class="g" dir="ltr">'+' '.join(E(x) for x in e['a'])+'</span>'
def test40(bl):
    """🏁 ئەزموونا دووماهیێ: پرسیار د کارتان دا، ئەرک ب پیت و خال، و ل دووماهیێ خشتا خالان"""
    o=[]
    for b in bl:
        if b['k']=='ex' and b['ex']['t']=='sel':
            if o and o[-1]['k']=='xg': o[-1]['items'].append(b['ex'])
            else: o.append(dict(k='xg',items=[b['ex']]))
        elif b['k']=='p' and (re.match(r'\*\*[ئبپت]ا?\) ',b['text']) or '١) ' in b['text']): o.append(dict(k='tk',text=b['text']))
        else: o.append(b)
    return o+[dict(k='tot')]
def task(t):
    m=re.match(r'\*\*(\S+)\) (.+?)\*\*\s*(.*)$',t); let,ti,r=m.groups() if m else ('','',t)
    pt=re.search(r'\(([^()]*خال)[^()]*\)',ti+' '+r); em=''
    if pt:
        em=f'<em>{mix(pt[1].strip("، "))}</em>'; g=pt[0]; ex=re.sub(r'^\([^،)]*خال،? ?|\)$','',g); ex=f'({ex})' if ex else ''
        ti=re.sub(r'\s+([.:])',r'\1',ti.replace(g,ex)).strip(); r=re.sub(r'\s+([.:])',r'\1',r.replace(g,ex)).strip()
    ti=ti.rstrip('.'); ch=''
    if ' · ' in r:
        i=r.index(' · '); a=max(r.rfind(x,0,i)+2 if x in r[:i] else 0 for x in (': ','؟ '))
        its=[x.strip() for x in r[a:].split(' · ')]; its[-1]=its[-1].rstrip('.') if not re.search('[a-z] [a-z]',its[-1]) else its[-1]
        ch='<div class="ch">'+''.join(f'<span>{cell(x)}</span>' for x in its)+'</div>'; r=r[:a].strip()
    if '١) ' in r:
        p=re.split(r'\s*[١٢٣٤]\) ',r); r=p[0]; ch+='<ol>'+''.join(f'<li><b>{kn(i)}</b><span>{mix(x.strip())}</span></li>' for i,x in enumerate(p[1:],1))+'</ol>'
    return f'<div class="tk">{f"<b class=bd>{let}</b>" if let else ""}<div>{f"<h5>{mix(ti)}{em}</h5>" if ti else ""}{f"<p>{mix(r)}</p>" if r else ""}{ch}</div></div>'
def quest(e):
    m=re.match(r'(\d+)\. (.*)',e['q']); return one({**e,'q':m[2]},int(m[1]))
def lesson(l):
    n=l['n']; gm=l.get('gram'); part=f'<bdi class="g" style="color:inherit">{cfg.LEVEL if (l["after"] if gm else n)<21 else cfg.LEVEL+".5"}</bdi>'; rv='gram' if gm else 'rv' if any(b['k']=='rev' for b in l['blocks']) else ''
    o=f'<article class="l{n} {rv}" id="L{n}"><header><div class="num">{"<small>رێزمان</small>" if gm else ""}{kn(gm or n)}</div><div class="ti"><small>{part} · {f"رێزمان {kn(gm)}: مامۆستا شرۆڤە دکەت" if gm else f"وانە {kn(n)}"}</small><h1>{mix(l["ku"])}</h1><div class="g gt" dir="ltr">{E(l["de"])}</div></div><img class="pk" src="{piko(l["pose"],420)}"><a class="q" href="{URL}{n}">{qr(URL+str(n))}<span><b>سکان بکە</b>هەمی وانە ب دەنگ</span></a></header>'
    o+=f'<div class="goal"><b>{"پشتی ڤان لاپەڕان تو دشێی:" if gm else "پشتی ڤێ وانێ تو دشێی:"}</b><ul>'+''.join(f'<li>{mix(g)}</li>' for g in l['goal'])+'</ul></div>'
    # سەردێڕ دگەل بلۆکا ئێکێ پێکڤە دمینیت
    bl=test40(l['blocks']) if n==40 else l['blocks']; i=0
    while i<len(bl):
        if bl[i]['k']=='h' and i+1<len(bl): o+=f'<div class="kp">{block(bl[i],n)}{block(bl[i+1],n)}</div>' if bl[i+1]['k'] in('p','b','r','t','v7','tk') and not (gm and bl[i+1]['k']=='t' and len(bl[i+1]['rows'])>5) else f'{block(bl[i],n)}{block(bl[i+1],n)}'; i+=2
        else: o+=block(bl[i],n); i+=1
    f=FIT.get(str(n),{})
    if f.get('pre'): o+=note('رستێن من: ب پەیڤێن ڤێ وانێ چەند رستەیان بنڤیسە',f['pre'])
    if l['ex']: o+=exs(l['ex'],n)
    if l['more']: o+=exs(l['more'],n,start=len(l['ex']))
    if f.get('end'): o+=note('تێبینیێن من',f['end'])
    return o.replace('<article class="',f'<article style="zoom:{f.get("z",1)}" class="{"br " if f.get("br") else ""}',1)+'</article>'
FIT=json.load(open('fit.json')) if os.path.exists('fit.json') else {}
def note(t,h): return f'<div class="note" style="height:{h:.1f}mm"><b>{t}</b>'+'<i></i>'*max(1,int((h-10)//9))+'</div>'
