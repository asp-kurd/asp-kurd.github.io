import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'

import json,os,io,subprocess,sys
import cfg
TMP=f'/tmp/fit_{cfg.LANG}{getattr(cfg,"LEVEL","")}{cfg.ED}.pdf'
ONLY=set(os.environ.get('ONLY','').split(','))-{''}   # بتنێ ڤان وانان
if os.path.exists(cfg.WORK+'fit.json') and len(sys.argv)<2 and not ONLY: os.remove(cfg.WORK+'fit.json')
import numpy as np, build as B; from css import css
from PIL import Image; from playwright.sync_api import sync_playwright
st=css(); F=json.load(open(cfg.WORK+'fit.json')) if ONLY else {}
def free(pdf,p):
    d=subprocess.run(['pdftoppm','-r','50','-gray','-f',str(p),'-l',str(p),pdf],capture_output=True).stdout
    a=np.array(Image.open(io.BytesIO(d))); k=50/25.4; e=int(235*k); r=np.nonzero((a[:e]<250).any(1))[0]; return float(235-(r.max()+1)/k)
with sync_playwright() as p:
    b=p.chromium.launch(channel='chrome',args=['--no-sandbox','--allow-file-access-from-files']); pg=b.new_page()
    def run(l):
        B.FIT=F; open('fit.html','w').write(f'<!doctype html><html lang="ckb"><meta charset="utf-8"><style>{st}</style><body>{B.lesson(l)}</body></html>')
        pg.goto('file://'+os.getcwd()+'/fit.html'); pg.evaluate('()=>document.fonts.ready.then(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))))'); pg.pdf(path=TMP,prefer_css_page_size=True,print_background=True)
        n=int(subprocess.run("pdfinfo "+TMP+" | awk '/Pages/{print $2}'",shell=True,capture_output=True,text=True).stdout); return n
    for l in B.L+B.GR:
        k=str(l['n'])
        if ONLY and k not in ONLY and not ('G' in ONLY and l.get('gram')): continue
        F[k]={'z':1}; n0=run(l); best=(n0,1)
        for z in((.97,.94) if l.get('gram') else (.97,.94,.91,.89,.87)):   # شرۆڤە: نڤیسین بچووک نەبیت
            F[k]={'z':z}; n=run(l)
            if n<best[0]: best=(n,z); break
        n,z=best; F[k]={'z':1,'br':1}; nb=run(l)   # br: چوارچووڤەیێ راهێنانان دشێت بهێتە پارڤەکرن
        F[k]={'z':1,'br':1} if nb<n else {'z':z}; n=run(l); z=F[k]['z']
        meas=lambda:[free(TMP,i) for i in range(1,n+1)]
        fr=meas()
        if l['ex'] and n>1 and not l.get('gram'):
            for j in sorted([x for x in (-3,-2) if n+x>=0],key=lambda x:-fr[x]):
                if fr[j]<=42: continue
                F[k]['pre']=round((min(fr[j],90)-9)/z,1)
                if run(l)==n and max(meas()[:-1])<fr[j]-15: break
                F[k].pop('pre'); 
        run(l); fr=meas()
        if fr[-1]>32:
            F[k]['end']=round((min(fr[-1],135)-13)/z,1)
            if run(l)!=n: F[k].pop('end')
        n2=run(l)
        for x in ('end','pre'):
            if n2>n: F[k].pop(x,0); n2=run(l)
        F[k]['n']=n2
        print(k,n0,'->',n2,z,[round(x) for x in fr],F[k],flush=True)
json.dump(F,open('fit.json','w'))
