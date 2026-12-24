"""✨ شاشا دەستپێکێ: ئێک وێنەیێ ئامادە (لۆگۆ + بازنێ زێڕی + Poya & Avîn) ➔ intro.webp (د HTML دا) + وێنەیێن دەستپێکێ یێن iPhone
python3 voice_lab/make_splash.py"""
import cv2, io, re, numpy as np
from pathlib import Path
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont
R = Path(__file__).resolve().parent.parent; SP = R / "branding/web/splash"; SRC = R / "voice_lab/splash_src"
W, H = 1000, 1240
rd = lambda p: cv2.imread(str(p), cv2.IMREAD_UNCHANGED).astype(np.float32)
def over(d, s, x, y):
    h, w = s.shape[:2]; a = s[..., 3:] / 255; t = d[y:y+h, x:x+w]; ta = t[..., 3:] / 255; oa = a + ta * (1 - a)
    t[..., :3] = (s[..., :3] * a + t[..., :3] * ta * (1 - a)) / np.maximum(oa, 1e-4); t[..., 3:] = oa * 255
def rs(i, w): return cv2.resize(i, (w, int(i.shape[0] * w / i.shape[1])), interpolation=cv2.INTER_AREA if w < i.shape[1] else cv2.INTER_CUBIC)
c = np.zeros((H, W, 4), np.float32)
D = 760; x0, y0 = (W - D) // 2, 330
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); cx, cy = W / 2, y0 + D / 2; r = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2); R0 = D * .425
# رۆناهیا زێڕی ل دۆر بازنەی
g = np.exp(-(np.abs(r - R0) / 26) ** 1.3) * .55; gl = np.zeros_like(c); gl[..., :3] = (30, 150, 255); gl[..., 3] = g * 255 * (r > 0); over(c, gl, 0, 0)
# ناڤا بازنەی
al = np.clip(R0 - r, 0, 1); t = np.clip(r / R0, 0, 1)[..., None]; ins = np.dstack([np.array([132, 66, 20]) * (1 - t) + np.array([44, 18, 6]) * t, al * 255]).astype(np.float32); over(c, ins, 0, 0)
duo = rs(rd(SRC / "duo.webp"), D); h, w = duo.shape[:2]; m = np.zeros((H, W, 4), np.float32); m[y0:y0+h, x0:x0+w] = duo; m[..., 3] *= np.clip(R0 - 2 - r, 0, 1); over(c, m, 0, 0)
# بازنێ زێڕی یێ کانزایی
th = np.arctan2(yy - cy, xx - cx); k = .5 + .5 * np.cos(2 * (th + .9)); b = np.clip(1 - np.abs(r - R0) / 15, 0, 1); v = np.clip(.35 + .65 * k, 0, 1) * (.72 + .28 * np.clip(b * 1.6, 0, 1))
gold = np.dstack([40 + 140 * v ** 2, 95 + 140 * v, 180 + 75 * v, np.clip((15 - np.abs(r - R0)) / 1.5, 0, 1) * 255]).astype(np.float32); over(c, gold, 0, 0)
# لۆگۆ
hero = rs(rd(R / "assets/img/ui/hero.webp"), 980); over(c, hero, 10, 40)
# ASP-POYA
f = TTFont(SP / "aspfont.woff"); f.flavor = None; bio = io.BytesIO(); f.save(bio); bio.seek(0)
ft = ImageFont.truetype(bio, 92); tx = "ASP-POYA"; im = Image.new("L", (W, 130), 0); dr = ImageDraw.Draw(im); bb = dr.textbbox((0, 0), tx, font=ft); dr.text(((W - bb[2] + bb[0]) / 2 - bb[0], 12 - bb[1]), tx, 255, font=ft)
tm = np.array(im, np.float32); gy = np.linspace(0, 1, 130)[:, None]; G = lambda a, b: (a * (1 - gy) + b * gy) * np.ones((1, W))
over(c, np.dstack([np.zeros((130, W, 3)), cv2.GaussianBlur(tm, (0, 0), 7) * .8]).astype(np.float32), 0, 1104)
over(c, np.dstack([G(190, 20), G(238, 150), G(255, 235), tm]).astype(np.float32), 0, 1100)
out = c.clip(0, 255).astype(np.uint8); cv2.imwrite(str(SP / "intro.webp"), cv2.resize(out, (700, int(H * .70)), interpolation=cv2.INTER_AREA), [cv2.IMWRITE_WEBP_QUALITY, 76]); print("intro", (SP / "intro.webp").stat().st_size)
def bg(w, h):  # هەمان radial-gradient یا splash.html
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); d = np.sqrt(((x - w / 2) / (w * .95)) ** 2 + ((y - h * .46) / (h * .62)) ** 2); s = [0, .55, 1.]; C = [(0x5E, 0x2D, 0x0D), (0x30, 0x12, 0x06), (0x17, 0x07, 0x02)]
    return np.dstack([np.interp(d, s, [q[i] for q in C]) for i in range(3)]).astype(np.float32)
for p in sorted(SP.glob("startup_*.png")):
    lw, lh, sc = map(int, re.match(r"startup_(\d+)x(\d+)@(\d)", p.name).groups()); w, h = lw * sc, lh * sc; b = np.dstack([bg(w, h), np.full((h, w), 255, np.float32)])
    iw = int(min(w * .86, h * .62 * W / H)); i = rs(out.astype(np.float32), iw); over(b, i, (w - i.shape[1]) // 2, (h - i.shape[0]) // 2)
    o = b[..., :3].clip(0, 255).astype(np.uint8)
    Image.fromarray(o[..., ::-1]).quantize(160, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG).save(p, optimize=False); 
    if lw == 428: cv2.imwrite("/tmp/startup.png", cv2.resize(o, (428, 926), interpolation=cv2.INTER_AREA))
print("startup", sum(p.stat().st_size for p in SP.glob("startup_*.png")) // 1000, "KB")
