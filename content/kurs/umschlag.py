"""🖨️ بەرگ بۆ چاپخانێ ب ٣ mm زێدەهی ل هەر لایەکی (182×256 mm): KURS=… ED=… LEVEL=… TEIL=… python3 umschlag.py <out.pdf> ➔ پەڕێ ١ پێش، پەڕێ ٢ پاش"""
import os, re, sys
import cfg
from build import *
from css import css
from playwright.sync_api import sync_playwright
if cfg.LEVEL != 'A1': import stufe as F
elif EN: import en_front as F
else: import front as F
A = [l for l in L if cfg.VON <= l['n'] <= cfg.BIS]
s, e = F.start(A), F.end(A, ans)
v = s[:s.index('<section')].replace('<svg xmlns', '<svg preserveAspectRatio="xMidYMid slice" xmlns', 1); h = e[e.index('<div class="full back"'):]
X = '.full{width:182mm!important;height:255.9mm!important}'
open('u.html', 'w').write(f'<meta charset="utf-8"><style>{re.sub(r'@page[^{]*{[^}]*}', '', css()).replace('page:full;', '')}{X}</style><body>{v}{h}</body>')
with sync_playwright() as p:
    b = p.chromium.launch(channel='chrome', args=['--no-sandbox', '--allow-file-access-from-files']); g = b.new_page(); g.goto('file://' + os.getcwd() + '/u.html'); g.evaluate('document.fonts.ready'); g.wait_for_timeout(500)
    g.pdf(path=sys.argv[1], width='182mm', height='256mm', margin=dict(top='0', bottom='0', left='0', right='0'), print_background=True); b.close()
os.remove('u.html')
