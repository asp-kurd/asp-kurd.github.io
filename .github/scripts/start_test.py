"""⏱️ دەستپێکا ئەپی ل iPhone (WebKit)، Android و کۆمپیوتەری: جارا ئێکێ، جارا دووێ (ژ کاشێ)، بێ ئینتەرنێت، و وەشانەکا نوو"""
import os, subprocess, time
from pathlib import Path
from playwright.sync_api import sync_playwright

out = "/tmp/shots"; os.makedirs(out, exist_ok=True)
U = "http://localhost:8080/"
INIT = """window.__ev=[];var T=function(){return Math.round(performance.now())};
window.addEventListener('flutter-first-frame',function(){__ev.push('frame='+T())});
new MutationObserver(function(){var e=document.getElementById('asp-splash');
 if(e&&!window.__s){window.__s=1;__ev.push('splash='+T());var w=0;setInterval(function(){var c=document.querySelector('#asp-splash .c');if(c){var r=c.getBoundingClientRect(),p=Math.round(1000*r.width/innerWidth);if(p!==w){w=p;__ev.push('w='+p+'@'+T())}}},30)}
 if(!e&&window.__s&&!window.__g){window.__g=1;__ev.push('gone='+T())}}).observe(document,{childList:true,subtree:true});"""
log = []
def run(cx, tag, url=U, shots=False, offline=False):
    pg = cx.new_page(); errs = []; nav = []
    pg.on("framenavigated", lambda f: nav.append(round(time.time() - t0[0], 2))); t0 = [time.time()]
    pg.on("pageerror", lambda e: errs.append(str(e)[:160])); pg.add_init_script(INIT)
    if offline: cx.set_offline(True)
    t = time.time()
    try:
        pg.goto(url, wait_until="commit", timeout=60000)
        if shots:
            for i in range(6):
                try: pg.screenshot(path=f"{out}/start_{tag}_{i}.png", timeout=4000)
                except Exception: pass
                time.sleep(.12)
        for _ in range(300):
            try:
                if pg.evaluate("!!window.__g"): break
            except Exception: pass
            time.sleep(.1)
        time.sleep(3); ev = pg.evaluate("window.__ev.join(' ')")
        try: pg.screenshot(path=f"{out}/start_{tag}_end.png", timeout=8000)
        except Exception: pass
        ev += " loads=" + str(nav) + " cached=" + str(pg.evaluate("caches.open('asp-shell-v2').then(c=>c.keys()).then(k=>k.length)"))
        log.append(f"{tag:22} {ev} sw={pg.evaluate('!!(navigator.serviceWorker&&navigator.serviceWorker.controller)')} url={pg.url[-40:]} err={errs[:3]}")
    except Exception as e: log.append(f"{tag:22} FAIL {str(e)[:200]} err={errs[:3]}")
    if offline: cx.set_offline(False)
    pg.close()
with sync_playwright() as p:
    for eng, dev, name in ((p.webkit, "iPhone 13 Pro Max", "iphone"), (p.chromium, "Pixel 7", "android"), (p.chromium, None, "computer")):
        args = {} if eng is p.webkit else {"args": ["--use-gl=swiftshader", "--enable-unsafe-swiftshader"]}
        b = eng.launch(**args)
        cx = b.new_context(**(p.devices[dev] if dev else {"viewport": {"width": 1366, "height": 768}}))
        bid = Path("build/web/build_id.txt"); old = bid.read_text()
        run(cx, name + "_1", shots=True); run(cx, name + "_2"); run(cx, name + "_3")
        run(cx, name + "_offline", offline=True)
        bid.write_text("newbuild123"); run(cx, name + "_newver"); run(cx, name + "_after"); bid.write_text(old)
        # 🦜 پیکۆ د ڤی براوزەری دا دلڤیت؟
        pg = cx.new_page(); lg = []; pg.on("console", lambda m: lg.append(m.text[:120]))
        try:
            pg.goto(U + "?demo=piko&clip=jump&theme=dark", timeout=60000); time.sleep(6)
            for i in range(3): pg.screenshot(path=f"{out}/piko_{name}_{i}.png", timeout=8000); time.sleep(.5)
            log.append(f"{name}_piko VideoDecoder={pg.evaluate('typeof VideoDecoder')} log={[x for x in lg if 'piko' in x][:2]}")
        except Exception as e: log.append(f"{name}_piko FAIL {str(e)[:120]}")
        # 📥 وانەیا کتێبێ: دەنگێن وێ و یا بهێت ب خۆ دهێنە داگرتن، جارا دووێ و بێ ئینتەرنێت ژی ل سەر مۆبایلێ نە
        N = "caches.keys().then(async ks=>{const k=ks.find(x=>x.startsWith('asp-media'));if(!k)return [];const c=await caches.open(k);return (await c.keys()).map(r=>r.url).filter(u=>u.includes('/tts/'))})"
        try:
            got = []
            for q in ("?b=1", "?b=1"):
                pg = cx.new_page(); pg.goto(U + q, timeout=60000); time.sleep(22); got.append(pg.evaluate(N)); pg.screenshot(path=f"{out}/lesson_{name}_{len(got)}.png", timeout=8000)
                if len(got) == 2:
                    cx.set_offline(True)
                    ok = pg.evaluate("(async us=>{let n=0;for(const u of us){try{const r=await fetch(u);const b=await r.arrayBuffer();if(r.ok&&b.byteLength>500)n++}catch(e){}}return n})", got[1]) if got[1] else 0
                    cx.set_offline(False)
                pg.close()
            log.append(f"{name}_lesson sounds first={len(got[0])} second={len(got[1])} offline_ok={ok} ku={sum('/ku_t/' in u for u in got[1])}")
        except Exception as e: log.append(f"{name}_lesson FAIL {str(e)[:200]}")
        b.close()
Path(out, "start.txt").write_text("\n".join(log)); print("\n".join(log))
