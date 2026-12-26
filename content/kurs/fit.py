import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'

import json,os,io,subprocess,sys
import cfg
TMP=f'/tmp/fit_{cfg.LANG}{getattr(cfg,"LEVEL","")}{cfg.ED}.pdf'
if os.path.exists(cfg.WORK+'fit.json') and len(sys.argv)<2: os.remove(cfg.WORK+'fit.json')
import numpy as np, build as B; from css import css
from PIL import Image; from playwright.sync_api import sync_playwright
st=css([(l['n'],'x') for l in B.L]); F={}
def free(pdf,p):
    d=subprocess.run(['pdftoppm','-r','50','-gray','-f',str(p),'-l',str(p),pdf],capture_output=True).stdout
    a=np.array(Image.open(io.BytesIO(d))); k=50/25.4; e=int(236*k); r=np.nonzero((a[:e]<250).any(1))[0]; return float(236-(r.max()+1)/k)
with sync_playwright() as p:
    b=p.chromium.launch(channel='chrome',args=['--no-sandbox','--allow-file-access-from-files']); pg=b.new_page()
    def run(l):
        B.FIT=F; open('fit.html','w').write(f'<!doctype html><html lang="ckb"><meta charset="utf-8"><style>{st}</style><body>{B.lesson(l)}</body></html>')
        pg.goto('file://'+os.getcwd()+'/fit.html'); pg.evaluate('document.fonts.ready'); pg.pdf(path=TMP,prefer_css_page_size=True,print_background=True)
        n=int(subprocess.run("pdfinfo "+TMP+" | awk '/Pages/{print $2}'",shell=True,capture_output=True,text=True).stdout); return n
    for l in B.L:
        k=str(l['n']); F[k]={'z':1}; n0=run(l); best=(n0,1)
        for z in(.97,.94,.91,.89,.87):
            F[k]={'z':z}; n=run(l)
            if n<best[0]: best=(n,z); break
        n,z=best; F[k]={'z':z}; run(l); fr=[free(TMP,i) for i in range(1,n+1)]
        if l['ex'] and n>1 and fr[-2]>42: F[k]['pre']=round((min(fr[-2],90)-9)/z,1)
        if fr[-1]>32: F[k]['end']=round((min(fr[-1],135)-13)/z,1)
        n2=run(l)
        if n2!=n: F[k].pop('pre',0); n2=run(l)
        if n2!=n: F[k].pop('end',0); n2=run(l)
        print(k,n0,'->',n2,z,[round(x) for x in fr],F[k],flush=True)
json.dump(F,open('fit.json','w'))
