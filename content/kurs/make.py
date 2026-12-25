import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'
import sys,subprocess
from build import *; from css import css
which=sys.argv[1] if len(sys.argv)>1 else 'all'
names=[(l['n'],f"وانە {kn(l['n'])} · {re.sub('[“„\"]','',l['ku'])}") for l in L]
sel=L if which=='all' else [l for l in L if str(l['n']) in which.split(',')]
body=''.join(lesson(l) for l in sel)
if which=='all':
    import mails; ML=mails.html(E,mix,kn,qr)
    if cfg.LEVEL!='A1':
        import stufe; body=stufe.start(L)+body+ML+stufe.end(L,ans)
    elif EN:
        import en_front as F; body=F.start(L)+body+ML+F.end(L,ans)
    else:
        import front; body=front.start(L)+body+ML+front.end(L,ans)
open('buch.html','w').write(f'<!doctype html><html lang="ckb"><meta charset="utf-8"><title>{cfg.TITLE}</title><style>{css(names)}</style><body>{body}</body></html>')
from playwright.sync_api import sync_playwright
out='buch.pdf' if which=='all' else 'probe.pdf'
with sync_playwright() as p:
    b=p.chromium.launch(channel='chrome',args=['--no-sandbox','--allow-file-access-from-files']); pg=b.new_page(); pg.goto('file://'+os.getcwd()+'/buch.html'); pg.evaluate('document.fonts.ready'); pg.wait_for_timeout(800)
    pg.pdf(path=out,prefer_css_page_size=True,print_background=True,outline=True,tagged=True); b.close()
print(out,os.path.getsize(out)//1024,'KB',subprocess.run(f'pdfinfo {out} | grep Pages',shell=True,capture_output=True,text=True).stdout.strip())
if which=='all':
    import json; from pypdf import PdfReader
    r=PdfReader(out); D=r.named_destinations; P={}
    for k,v in D.items():
        if re.match(r'/?[LA]\d+$',k): P[k.strip('/').lstrip('L')]=r.get_destination_page_number(v)+1
    old=json.load(open('pages.json')) if os.path.exists('pages.json') else None
    json.dump(P,open('pages.json','w')); print(len(P),'pages changed' if P!=old else 'pages stable', P.get('1'),P.get('40'),P.get('A6'))
