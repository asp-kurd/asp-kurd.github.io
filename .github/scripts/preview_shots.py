"""📸 وێنەیێن پشکنینێ بۆ branch یا dev: لیست ل .github/preview.json (بێ وەشاندنێ ل سەر سایتی).
هەر پەڕەک: [ناڤ, query, [پێنگاڤ…]] — پێنگاڤ: ["click",x,y] ["wait",s] ["shot",پاشگر] ["wheel",dy] ["type",دەق] ["key",Enter] ["burst",n,dt]"""
import json, os, time
from playwright.sync_api import sync_playwright

out = "/tmp/shots"
os.makedirs(out, exist_ok=True)
pages = json.load(open(".github/preview.json", encoding="utf-8"))
with sync_playwright() as p:
    b = p.chromium.launch(args=["--use-gl=swiftshader", "--enable-unsafe-swiftshader"])
    for name, q, steps in pages:
        pg = b.new_page(viewport={"width": 402, "height": 874}, device_scale_factor=1.5)
        logs = []
        pg.on("console", lambda m: logs.append(f"[{m.type}] {m.text}"))
        pg.on("pageerror", lambda e: logs.append(f"[pageerror] {e}"))
        try:
            pg.goto(f"http://127.0.0.1:8080/?{q}", wait_until="networkidle", timeout=60000)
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
    b.close()
print("preview shots ok")
