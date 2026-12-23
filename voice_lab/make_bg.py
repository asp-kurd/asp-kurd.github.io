"""🌌 پاشبنەما: شینێ تاری + هێلێن زێڕی — assets/img/ui/{bg_gold,bg_navy}.webp + hero.webp (ژ دیزاینا Poya)
python3 voice_lab/make_bg.py [mockup.png]"""
import sys, cv2, numpy as np, cairocffi as C
from pathlib import Path
UI = Path(__file__).resolve().parent.parent / "assets/img/ui"
W, H = 804, 1748

def base(gold):
    y, x = np.mgrid[0:H, 0:W].astype(np.float32); x /= W; y /= H
    top, bot = np.array([2, 7, 24], np.float32), np.array([1, 4, 14], np.float32)
    im = top + (bot - top) * y[..., None]
    def glow(cx, cy, rx, ry, col, a):
        d = np.exp(-(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2)); return d[..., None] * np.array(col, np.float32) * a
    im += glow(.15, .06, .55, .16, (14, 46, 108), .52) + glow(1.0, .30, .5, .22, (12, 40, 100), .36) + glow(.0, .62, .5, .25, (10, 36, 92), .36) + glow(.6, 1.0, .8, .14, (12, 42, 104), .45)
    return im

def ribbon(a, b, w0, w1):
    """پارچەکا هێلا زێڕی: دوو کەوانە پێکڤە (ناڤەڕاست ستوور، سەر و دوماهی زراڤ)"""
    s = C.ImageSurface(C.FORMAT_ARGB32, W, H); c = C.Context(s)
    (x0, y0), (cx1, cy1), (cx2, cy2), (x1, y1) = a
    c.move_to(x0, y0); c.curve_to(cx1, cy1, cx2, cy2, x1, y1)
    (dx1, dy1), (dx2, dy2) = b
    c.curve_to(cx2 + dx2, cy2 + dy2, cx1 + dx1, cy1 + dy1, x0 + w0, y0 + w1); c.close_path()
    g = C.LinearGradient(x0, y0, x1, y1)
    for o, col in [(0, (1, .80, .30)), (.35, (1, .72, .18)), (.6, (.80, .48, .08)), (1, (.45, .24, .02))]: g.add_color_stop_rgba(o, *col, 1 if o < .9 else .0)
    c.set_source(g); c.fill_preserve()
    # ل ناڤەڕاستێ تاریتر (وەکی زێڕێ چەمای) و لێڤا سەری گەش
    d = C.LinearGradient(x0, y0, x0 + w0 * .2, y0 + max(w1, 1))
    for o, al in [(0, 0), (.45, .10), (1, .62)]: d.add_color_stop_rgba(o, .25, .11, 0, al)
    c.save(); c.clip()
    for k in range(1, 40):
        t = k / 40; c.move_to(x0 + w0 * t, y0 + w1 * t); c.curve_to(cx1 + dx1 * t, cy1 + dy1 * t, cx2 + dx2 * t, cy2 + dy2 * t, x1, y1)
        c.set_line_width(max(w1, w0) / 6); c.set_source_rgba(.30, .14, .0, .18 * t); c.stroke()
    c.restore()
    c.move_to(x0, y0); c.curve_to(cx1, cy1, cx2, cy2, x1, y1); hl = C.LinearGradient(x0, y0, x1, y1)
    for o, al in [(0, .95), (.5, .9), (1, 0)]: hl.add_color_stop_rgba(o, 1, .93, .62, al)
    c.set_source(hl); c.set_line_width(2.6); c.stroke()
    return np.frombuffer(s.get_data(), np.uint8).reshape(H, W, 4)[..., [2, 1, 0, 3]].astype(np.float32)

def put(im, r, a=1., glow=1.):
    al = r[..., 3:] / 255
    q = cv2.resize(r[..., :3], (W // 4, H // 4), interpolation=cv2.INTER_AREA)
    for s, k in ((5, .55), (18, .55)): im += cv2.resize(cv2.GaussianBlur(q, (0, 0), s), (W, H), interpolation=cv2.INTER_CUBIC) * k * glow * a
    return im * (1 - al * a) + r[..., :3] * a

def save(im, n, q=90):
    rng = np.random.default_rng(1); im = np.clip(im + rng.normal(0, 1.3, im.shape[:2] + (1,)), 0, 255).astype(np.uint8)
    cv2.imwrite(str(UI / n), im[..., ::-1], [cv2.IMWRITE_WEBP_QUALITY, q]); print(n, (UI / n).stat().st_size)

g = base(True)
g = put(g, ribbon([(W, -30), (W * .74, 60), (W * .50, 150), (W * .10, 178)], [(0, 22), (-6, 14)], 0, 38), .85, .7)
g = put(g, ribbon([(0, 118), (W * .10, 176), (W * .24, 206), (W * .40, 210)], [(0, 18), (0, 5)], 0, 32), .75, .8)
g = put(g, ribbon([(0, H - 262), (W * .06, H - 224), (W * .16, H - 204), (W * .30, H - 200)], [(0, 14), (0, 4)], 0, 26), .8, .6)
g = put(g, ribbon([(W, H - 262), (W * .94, H - 224), (W * .84, H - 204), (W * .70, H - 200)], [(0, 14), (0, 4)], 0, 26), .8, .6)
save(g, "bg_gold.webp")
n = base(False)
n = put(n, ribbon([(W, 150), (W * .90, 196), (W * .74, 222), (W * .52, 228)], [(0, 12), (0, 3)], 0, 20), .40, .5)
save(n, "bg_navy.webp")
if len(sys.argv) > 1:  # لۆگۆ: پشتا تاری ➔ بێ پشت (رۆناهی = دیاربوون)
    m = cv2.imread(sys.argv[1])[..., ::-1].astype(np.float32)[162:421, 0:852]
    a = np.clip((m.max(2) - 34) / 86, 0, 1)
    h, w = a.shape; yy, xx = np.mgrid[0:h, 0:w]
    a *= np.clip(xx / 70, 0, 1) * np.clip((w - 1 - xx) / 70, 0, 1) * np.clip((h - 1 - yy) / 34, 0, 1)
    out = np.dstack([m[..., ::-1], a * 255]).clip(0, 255).astype(np.uint8)
    cv2.imwrite(str(UI / "hero.webp"), out, [cv2.IMWRITE_WEBP_QUALITY, 90]); print("hero", (UI / "hero.webp").stat().st_size)
