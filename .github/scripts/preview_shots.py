"""📸 وێنەیێن پشکنینێ بۆ branch یا dev: لیست ل .github/preview.json (بێ وەشاندنێ ل سەر سایتی).
هەر پەڕەک: [ناڤ, query, [پێنگاڤ…]] — پێنگاڤ: ["click",x,y] ["wait",s] ["shot",پاشگر] ["wheel",dy] ["type",دەق] ["key",Enter] ["burst",n,dt]"""
import json, os, time
from playwright.sync_api import sync_playwright

out = "/tmp/shots"
os.makedirs(out, exist_ok=True)
pages = json.load(open(".github/preview.json", encoding="utf-8"))
with sync_playwright() as p:
    A = ["--use-gl=swiftshader", "--enable-unsafe-swiftshader"]
    try: b = p.chromium.launch(channel="chrome", args=A)  # Chrome ـا ڕاستی: H.264 (پیکۆ)
    except Exception as e: print("no chrome", e); b = p.chromium.launch(args=A)
    for name, q, steps in pages:
        # 🖥️ w<پانی>… = شاشەیا کۆمپیوتەری
        big = {"w1366": (1366, 650), "w1920": (1920, 950), "w1920l": (1920, 950), "w2560": (2560, 1300), "w820": (820, 1100)}.get(name, (1920, 950) if name[0] == "w" else None)
        pg = b.new_page(viewport={"width": big[0], "height": big[1]}, device_scale_factor=1) if big else b.new_page(viewport={"width": 402, "height": 874}, device_scale_factor=1080 / 402 if name.startswith("hd_") else 1.5, **({"user_agent": "Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1"} if name.startswith("ip") else {}))
        logs = []
        pg.on("console", lambda m: logs.append(f"[{m.type}] {m.text}"))
        pg.on("request", lambda r: "/assets/tts/" in r.url and logs.append("[tts] " + r.url.split("/tts/")[1]))
        pg.on("pageerror", lambda e: logs.append(f"[pageerror] {e}"))
        try:
            pg.goto(f"http://127.0.0.1:8080/?{q}", wait_until="networkidle", timeout=60000)
            if name == "resultb":
                for i in range(6): pg.screenshot(path=f"{out}/{name}_b{i}.png"); time.sleep(0.25)
            time.sleep(5)
            pg.screenshot(path=f"{out}/{name}.png")
            for s in steps:
                k = s[0]
                if k == "click": pg.mouse.click(s[1], s[2])
                elif k == "drag":
                    pg.mouse.move(s[1], s[2]); pg.mouse.down(); pg.mouse.move(s[3], s[4], steps=12); pg.mouse.up()
                elif k == "wait": time.sleep(s[1])
                elif k == "shot": pg.screenshot(path=f"{out}/{name}_{s[1]}.png")
                elif k == "wheel":
                    pg.mouse.move(200, 450); pg.mouse.wheel(0, s[1]); time.sleep(0.7)
                elif k == "type": pg.keyboard.type(s[1], delay=35)
                elif k == "key": pg.keyboard.press(s[1])
                elif k == "burst":
                    for i in range(s[1]):
                        pg.screenshot(path=f"{out}/{name}_b{i}.png"); time.sleep(s[2])
        except Exception as e:
            logs.append(f"[fail] {e}")
        open(f"{out}/{name}.log", "w").write("\n".join(l for l in logs if "GL Driver" not in l)[:6000])
        pg.close()
    # ⏱️ دەمێ دەستپێکێ ب ئینتەرنێتەکا ٤G یا هێدی (٥ Mbps، ٧٠ms) — ٢ جاران
    res = []
    for k in range(2):
        cx = b.new_context(viewport={"width": 402, "height": 874})
        pg = cx.new_page()
        cd = cx.new_cdp_session(pg)
        cd.send("Network.enable")
        cd.send("Network.emulateNetworkConditions", {"offline": False, "latency": 70, "downloadThroughput": 5e6 / 8, "uploadThroughput": 2e6 / 8})
        size = [0]
        urls, log = {}, []
        cd.on("Network.responseReceived", lambda e: urls.__setitem__(e["requestId"], e["response"]["url"]))
        def fin(e):
            size[0] += e.get("encodedDataLength", 0)
            log.append((int(e.get("encodedDataLength", 0)), urls.get(e["requestId"], "?").split("?")[0][-70:]))
        cd.on("Network.loadingFinished", fin)
        pg.add_init_script("window.__t0=performance.now();window.addEventListener('flutter-first-frame',function(){window.__ff=performance.now()-window.__t0;});")
        pg.goto("http://127.0.0.1:8080/?demo=home&quiet=1", wait_until="domcontentloaded", timeout=90000)
        for _ in range(400):
            if pg.evaluate("window.__ff||0"): break
            time.sleep(0.2)
        res.append(f"first-frame={pg.evaluate('Math.round(window.__ff||-1)')}ms bytes-until-then={size[0]/1e6:.2f}MB")
        if k == 1: res += [f"{b/1000:8.0f}K {u}" for b, u in sorted(log, reverse=True)[:22]]
        cx.close()
    open(f"{out}/timing.txt", "w").write("\n".join(res))
    b.close()
print("preview shots ok")
