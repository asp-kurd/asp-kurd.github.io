import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'
# وێنەیێن کێم ژ فۆنتێ Noto Color Emoji
import subprocess,parse,os
V=REPO+'assets/img/emoji/'
code=lambda n:'-'.join('%x'%ord(c) for c in n if ord(c)!=0xfe0f)
miss=set()
for l in parse.load():
    for b in l['blocks']:
        for p in ([x[2] for x in b['items']] if b['k']=='w' else [x[4] for x in b['items']] if b['k']=='abc' else []):
            if p.startswith('e:') and not os.path.exists(V+code(p[2:])+'.webp'): miss.add(p[2:])
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b=p.chromium.launch(channel='chrome',args=['--no-sandbox']); pg=b.new_page(viewport={'width':200,'height':200})
    for e in miss:
        pg.set_content(f'<body style="margin:0;background:transparent"><div style="font:150px Noto Color Emoji;width:200px;height:200px;line-height:200px;text-align:center">{e}</div>'); pg.screenshot(path=f'img/{code(e)}.png',omit_background=True)
    b.close()
print(len(miss),miss)
