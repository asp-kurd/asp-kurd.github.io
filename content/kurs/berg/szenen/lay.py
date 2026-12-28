"""نڤیسینێن بەرگی وەکی ماسک: gold.png / white.png / flat.png (361×250 mm @300dpi)"""
import sys,os,base64,io
sys.path.insert(0,'/home/claude/asp-kurd.github.io/content/kurs'); 
import cover as C
from playwright.sync_api import sync_playwright
import json
A=dict(a=('Deutsch','mit ASP'),lv='A1',rng='وانە ١–٢٠',ku='ب کوردییا بادینی',slog='دەستپێکا تە: ژ پیتان هەتا رستان',sp=9,fs=27.4,sub='ئەلمانی ب کوردییا بادینی: وانە و راهێنان',h='ئەلمانی ب زمانێ خۆ فێر ببە',p='ئەڤ کتێبە بۆ وانایە یێن ژ سفرێ دەستپێدکەن. هەر تشت ب کوردییا بادینی هاتییە شرۆڤەکرن، پێنگاڤ ب پێنگاڤ.',
 li=['٢٠ وانێن کورت: ژ ئەلفوبێیێ هەتا رستێن هەر رۆژ','هەر وانە <b>QR</b> هەیە: سکان بکە و گوهداری بکە','مامۆستایێ د ئەپی دا هەر پەیڤێ ب کوردی شرۆڤە دکەت','راهێنان ب بەرسڤ، و تاقیکرنەکا مەزن','چار پلانێن خواندنێ: رۆژێ ٣٠ خولەک بەسە'],ink='#0b2a5b',o='')
if len(sys.argv)>1: A.update(json.load(open(sys.argv[1])))
B='/home/claude/work/b3/'; FW,SPW=176,A['sp']; W=2*FW+SPW
try:
    import segno; qr=segno.make('https://asp-poya.com',error='m').svg_inline(border=0,dark='#0b2a5b',omitsize=True)
except Exception: 
    import qrcode,qrcode.image.svg as s; q=qrcode.QRCode(border=0); q.add_data('https://asp-poya.com'); q.make(); m=q.get_matrix(); n=len(m); qr=f'<svg viewBox="0 0 {n} {n}">'+''.join(f'<rect x="{x}" y="{y}" width="1.02" height="1.02" fill="#0b2a5b"/>' for y,r in enumerate(m) for x,v in enumerate(r) if v)+'</svg>'
def corner(x,y,sx,sy):   # گۆشە: نەخشێ کوردی
    d='M0 0L0 26M0 0L26 0M3.2 3.2L3.2 22M3.2 3.2L22 3.2'; k=''.join(f'<path d="M{a} {b-2.1}l2.1 2.1l-2.1 2.1l-2.1-2.1z"/>' for a,b in((7.6,7.6),(12.4,7.6),(7.6,12.4))); k+='<path d="M17 7.6l-1.4-1.4l-1.4 1.4l1.4 1.4z M7.6 17l-1.4-1.4l1.4-1.4l1.4 1.4z"/>'
    return f'<g transform="translate({x} {y}) scale({sx} {sy})">{k}</g>'
def frame(x,w): 
    m=6.5; a,b,c,d=x+m,m,x+w-m,250-m; q=3.4
    return f'<path fill="none" stroke-width=".55" d="M{a} {b}H{c}V{d}H{a}Z"/><path fill="none" stroke-width=".28" d="M{a+9} {b+1.7}H{c-9}M{a+9} {d-1.7}H{c-9}M{a+1.7} {b+9}V{d-9}M{c-1.7} {b+9}V{d-9}"/>'+''.join(corner(X-0,Y,sx*.72,sy*.72) for X,Y,sx,sy in((a-1.6,b-1.6,1,1),(c+1.6,b-1.6,-1,1),(a-1.6,d+1.6,1,-1),(c+1.6,d+1.6,-1,-1)))
ZS=min(6.6,SPW*.74); ZL=min(6,SPW-1.1)
cx=FW/2; bx=FW+SPW+FW/2; sx=FW+SPW/2
T=lambda x,y,s,fs,fam,ex='':f'<text x="{x}" y="{y}" text-anchor="middle" font-family="{fam}" font-size="{fs}" {ex}>{s}</text>'
gold=f'<g stroke="#fff">{frame(0,FW)}</g><g stroke="#fff">{frame(FW+SPW,FW)}</g>'
TL=lambda x,y,t,fs,fam,anc='start',ex='':f'<text x="{x}" y="{y}" text-anchor="{anc}" font-family="{fam}" font-size="{fs}" {ex}>{t}</text>'
LN='style="font-variant-numeric:lining-nums"'; big=len(A['lv'])<3; x0,x1=17.5,A.get('x1',118); rx0,rx1,rb=129.5,161.5,79
gold+=TL(x0-.6,A.get('y2',61),A['a'][1],A.get('fs2',21.8),'PF')
gold+=f'<path stroke="#fff" stroke-width=".55" d="M{x0} 69H{x1}"/><path d="M{x1} 67.2l1.8 1.8l-1.8 1.8l-1.8-1.8z"/>'
# ئالایێ ئاستی: ژ سەری دهێتە خوار
rc=(rx0+rx1)/2
gold+=f'<path fill="#000" stroke="#000" stroke-width="3" d="M{rx0} -3V{rb}L{rc} {rb-9}L{rx1} {rb}V-3z"/><path fill="#000" d="M{rx1} 7.2H168.9V26H{rx1}z"/><path stroke="#fff" stroke-width=".28" d="M167.8 15.5V27"/>'
gold+=f'<path fill="none" stroke="#fff" stroke-width="1.3" stroke-linejoin="miter" d="M{rx0} -3V{rb}L{rc} {rb-9}L{rx1} {rb}V-3"/><path fill="none" stroke="#fff" stroke-width=".4" d="M{rx0+2.4} -3V{rb-4.6}L{rc} {rb-12.6}L{rx1-2.4} {rb-4.6}V-3"/>'
gold+=T(rc,59,A['lv'],12.9,'PF',LN)+f'<path stroke="#fff" stroke-width=".45" d="M{rc-10.5} 44H{rc-2.4}M{rc+2.4} 44H{rc+10.5}"/><path d="M{rc} 42.6l1.4 1.4l-1.4 1.4l-1.4-1.4z"/>'
BN='١' if big else '٢'; r0,r1=('١','٢٠') if big else ('٢١','٤٠')
gold+=T(rc,38,BN,24,'MK')
WR=T(rc,18.6,'کتێبا',9.6,'MK','direction="rtl"')+TL(135.5,223,'٢٠ وانە',9.6,'MK','start','direction="rtl"')+TL(135.5,232,f'ژ وانا {r0} هەتا {r1}',6.2,'MK','start','direction="rtl"')
gold+='<path stroke="#fff" stroke-width=".55" d="M138.3 215.4V233.6"/>'
gold+=f'<g transform="translate({sx} 98) rotate(90)">'+T(0,ZS*.32,' '.join(A['a']),ZS,'PF','letter-spacing=".25"')+'</g>'+f'<g transform="translate({sx} 178) rotate(90)">'+T(0,ZS*.32,A['lv'],ZS,'PF','style="font-variant-numeric:lining-nums"')+'</g>'+f'<path d="M{sx} 18l1.8 1.8l-1.8 1.8l-1.8-1.8zM{sx} 24l1.2 1.2l-1.2 1.2l-1.2-1.2zM{sx} 160l1.2 1.2l-1.2 1.2l-1.2-1.2z"/>'
white=TL(x0-1.2,A.get('y1',37.5),A['a'][0],A['fs'],'PF')
navy=TL(x1,79.5,A['slog'],9.4,'MK','start','direction="rtl"')+TL(x1,88.3,A['sub'],A.get('fss',6.1),'MK','start','direction="rtl"')
flat=''
CSS=f'''@font-face{{font-family:PF;src:url(file://{B}playfair-display-latin-700-normal.woff2)}}@font-face{{font-family:CZ;src:url(file://{B}cinzel-latin-700-normal.woff2)}}@font-face{{font-family:MK;src:url(file://{B}makka.ttf)}}@font-face{{font-family:Sa;src:url(file:///home/claude/asp-kurd.github.io/assets/fonts/Sarchia.ttf)}}@font-face{{font-family:Sh;src:url(file:///home/claude/asp-kurd.github.io/assets/fonts/Shasenem.ttf)}}@font-face{{font-family:Rb;src:url(file:///home/claude/asp-kurd.github.io/assets/fonts/Roboto-Medium.ttf)}}
body{{margin:0;background:transparent}}svg.m{{position:absolute;left:0;top:0;width:{W}mm;height:250mm}}
.bk{{position:absolute;left:{FW+SPW+20}mm;width:{FW-40}mm;top:24mm;height:122mm;box-sizing:border-box;padding:9mm 10mm 0;direction:rtl;color:#0b2a5b;text-align:center}}
.bk h1{{font:400 22pt/1.45 MK;margin:0 0 3mm}}.bk p{{font:400 14pt/1.75 Sh;margin:0 0 4mm;color:#22395f}}.bk ul{{list-style:none;margin:0;padding:0;text-align:right}}.bk li{{font:400 14pt/1.5 Sh;color:#1c3357;display:flex;gap:3.4mm;align-items:center;padding:2.5mm 0;border-bottom:.25mm solid #0b2a5b22}}.bk li:last-child{{border:0}}.bk li i{{width:2.6mm;height:2.6mm;background:#c8922a;transform:rotate(45deg);flex:none;margin:0 1mm}}.bk li b{{font-family:Rb;font-weight:500}}
.ft{{position:absolute;left:{FW+SPW+20}mm;width:{FW-40}mm;top:191mm;height:40mm;direction:rtl;display:flex;align-items:center;justify-content:space-between;padding:0 7mm;box-sizing:border-box;color:#0b2a5b}}.ft .q{{width:27mm;height:27mm}}.ft .q svg{{width:100%;height:100%}}.ft .l{{width:25mm;height:25mm}}.ft .l svg{{width:100%;height:100%}}.ft p{{margin:0;text-align:center;font:400 12.5pt/1.6 Sa}}.ft p b{{font:500 12pt Rb;color:#a36f12;direction:ltr;display:block}}'''
LI=A['li']
flat=f'''<div class="bk"><h1>{A['h']}</h1><p>{A['p']}</p><ul>{"".join(f"<li><i></i><span>{x}</span></li>" for x in LI)}</ul></div>
<div class="ft"><div class="q">{qr}</div><p>دەنگ و راهێنان د ئەپی دا<b>asp-poya.com</b></p><div class="l">@@LOGO@@</div></div>'''
defs='<defs>'+C.lin('rim','#fff0b0','#f2b12c','#b8730d','#ffe08a',x2=1)+C.lin('ic','#1a3748','#0e1c26')+C.lin('gold2','#ffe37a','#ffc02a')+C.lin('gold','#ffe58c','#ffc72e','#d8930c')+C.lin('lit','#fff6c9','#ffd24a','#f5a30c')+'<radialGradient id="sung" gradientUnits="userSpaceOnUse" cx="256" cy="282" r="110"><stop offset=".55" stop-color="#ea9200"/><stop offset=".72" stop-color="#fdb515"/><stop offset="1" stop-color="#ffe27c"/></radialGradient></defs>'
import re
src=open('/home/claude/asp-kurd.github.io/content/kurs/cover.py').read(); allg=re.findall(r"'(<[a-zA-Z]+Gradient id=\"[^\"]+\".*?</[a-zA-Z]+Gradient>)",src)
flat=flat.replace('@@LOGO@@',f'<svg viewBox="-4 -4 208 208">{defs}{C.logo(0,0,200)}</svg>')
flat+=f'<svg class="m" viewBox="0 0 {W} 250"><g transform="translate(141 215)"><svg width="19" height="19" viewBox="-4 -4 208 208">{C.logo(0,0,200)}</svg></g></svg>'
flat+=f'<svg class="m" viewBox="0 0 {W} 250"><g transform="translate({sx-ZL/2} {229-ZL/2})"><svg width="{ZL}" height="{ZL}" viewBox="-4 -4 208 208">{C.logo(0,0,200)}</svg></g></svg>'
def page(b): return f'<!doctype html><meta charset="utf-8"><style>{CSS}</style>{b}'
S=lambda b:f'<svg class="m" viewBox="0 0 {W} 250" fill="#fff">{b}</svg>'
with sync_playwright() as p:
    pxw,pxh=round(W*96/25.4),round(250*96/25.4)
    b=p.chromium.launch(channel='chrome',args=['--no-sandbox','--allow-file-access-from-files']); g=b.new_page(viewport=dict(width=pxw+2,height=pxh+2))
    for n,x in(('gold',S(gold)),('white',S(white)),('navy',S(navy)),('row',S(WR)),('flat',flat)):
        open(B+'l.html','w').write(page(x).replace('background:transparent','background:'+('#000' if n!='flat' else '#fff'))); g.goto('file://'+B+'l.html'); g.evaluate('document.fonts.ready'); g.wait_for_timeout(300)
        g.pdf(path=B+n+'.pdf',width=f'{W}mm',height='250mm',print_background=True,margin=dict(top='0',bottom='0',left='0',right='0'))
    b.close()
import subprocess
for n in('gold','white','navy','row','flat'): subprocess.run(['pdftoppm','-r','300','-l','1','-png','-singlefile',B+n+'.pdf',B+n])
