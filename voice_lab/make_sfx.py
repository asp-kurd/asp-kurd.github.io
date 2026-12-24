"""🎵 دەنگێن یاریێ یێن ASP — هەمی ب کۆدی دهێنە چێکرن (بێ فایلێن کەسێ دی).
python3 voice_lab/make_sfx.py ➔ assets/sfx/v3_*.wav
هەر ئامیرەک ب مۆدێلا فیزیکی: لێدانا نەرم + هارمۆنیێن ڕاستی + ژوورەکا بچویک (reverb) + ئاستێ دەنگی یێ ئێکسان.
ناڤ نوو نە (v3 ➔ v4) چونکی فایلێن کەڤن ل سەر مۆبایلێن خەلکی پاراستینە (service worker)."""
import wave
from pathlib import Path
import numpy as np
from scipy.signal import butter, fftconvolve, lfilter, sosfilt

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "assets/sfx"
rng = np.random.default_rng(11)
F = lambda m: 440 * 2 ** ((m - 69) / 12)
T = lambda d: np.arange(int(SR * d)) / SR
sos = lambda k, f, x, o=2: sosfilt(butter(o, f, k, fs=SR, output="sos"), x)
att = lambda t, a: .5 - .5 * np.cos(np.pi * np.clip(t / a, 0, 1))


def modal(f, d, parts, a=.0012, vel=1.):
    """parts: (ڕێژە، هێز، دەمێ مرنێ T60)"""
    t = T(d); o = np.zeros(len(t))
    for r, g, t60 in parts:
        fr = f * r
        if fr < SR * .45: o += g * np.sin(2 * np.pi * fr * t + rng.uniform(-.3, .3)) * np.exp(-6.91 * t / t60)
    return vel * o * att(t, a)


def strike(d, lo, hi, ms, g):
    """کلیکا لێدانێ (نەرم)"""
    t = T(d); return g * sos("bandpass", [lo, hi], rng.standard_normal(len(t))) * np.exp(-t * 1000 / ms)


def marimba(m, d=.7, v=1.):
    f = F(m); k = (60 / m) ** 1.5
    return modal(f, d, [(1, 1, .75 * k), (2.0, .06, .3 * k), (3.93, .30, .22 * k), (9.6, .09, .08)], .0015, v) + strike(d, 900, 4200, 4, .10 * v)


def kalimba(m, d=.8, v=1.):
    f = F(m)
    return modal(f, d, [(1, 1, .80), (1.003, .35, .9), (2.0, .16, .4), (5.42, .13, .16), (8.9, .05, .07)], .0010, v) + strike(d, 1800, 7000, 2.5, .10 * v)


def glass(m, d=1.2, v=1.):
    f = F(m)
    return modal(f, d, [(1, 1, 1.1), (1.0025, .5, 1.2), (2.756, .28, .55), (5.404, .12, .28), (8.93, .05, .14)], .0018, v)


def coinhit(m, d=.7, v=1.):
    f = F(m)
    return modal(f, d, [(1, 1, .5), (1.504, .45, .42), (2.32, .32, .33), (3.61, .22, .22), (5.1, .10, .14)], .0006, v) + strike(d, 4000, 12000, 3, .16 * v)


def strings(ms, d, v=.3, a=.12, r=.45, cut=2600):
    """پشتەکا نەرم وەکی ئۆرکێستراێ"""
    t = T(d); o = np.zeros(len(t))
    for m in ms:
        for c in (-7, -2, 3, 8):
            ph = 2 * np.pi * F(m) * 2 ** (c / 1200) * t + .05 * np.sin(2 * np.pi * 5.1 * t + c) + rng.uniform(0, 6)
            o += sum(np.sin(ph * h) / h ** 1.35 for h in range(1, 9))
    e = att(t, a) * np.clip((d - t) / r, 0, 1) ** 1.4
    return v * sos("lowpass", cut, o * e) / (len(ms) * 4)


def brass(ms, d, v=.3):
    t = T(d); o = np.zeros(len(t)); br = np.clip(t / .06, 0, 1) * np.exp(-t * 1.2)
    for m in ms:
        ph = 2 * np.pi * F(m) * t * (1 + 0 * t) + .03 * np.sin(2 * np.pi * 5.5 * t) * np.clip(t - .25, 0, 1)
        o += sum(np.sin(ph * h) * np.exp(-(h - 1) * (.42 + .8 * (1 - br))) for h in range(1, 12))
    return v * o / len(ms) * att(t, .022) * np.clip((d - t) / .35, 0, 1) ** 1.6


def kick(d=.35, v=1., f0=120, f1=52):
    t = T(d); f = f1 + (f0 - f1) * np.exp(-t * 38); return v * np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 13) * att(t, .002)


def air(d, f0, f1, v=1., q=.55, shape=lambda u: np.sin(np.pi * u) ** 1.6):
    """بایەک نەرم: دەنگێ بێ ئاواز ب فلتەرەکێ لڤۆک"""
    n = int(SR * d); x = rng.standard_normal(n); o = np.zeros(n); lo = bp = 0.
    u = np.arange(n) / n; fc = f0 * (f1 / f0) ** u; g = 2 * np.sin(np.pi * np.minimum(fc, SR / 6.5) / SR)
    for i in range(n):
        lo += g[i] * bp; hi = x[i] - lo - q * bp; bp += g[i] * hi; o[i] = bp
    return v * o * shape(u) / (o.std() + 1e-9) * .25


def mix(parts, d):
    """(دەم، دەنگ، چەپ/ڕاست -1..1)"""
    o = np.zeros((int(SR * d), 2))
    for p in parts:
        at, s = p[0], p[1]; pan = p[2] if len(p) > 2 else 0
        i = int(SR * at); n = min(len(s), len(o) - i)
        if n > 0:
            th = (pan + 1) * np.pi / 4; o[i:i + n, 0] += s[:n] * np.cos(th) * 1.414; o[i:i + n, 1] += s[:n] * np.sin(th) * 1.414
    return o


def room(o, wet=.16, t60=.5, pre=.010, bright=5200):
    n = int(SR * t60 * 1.1); t = np.arange(n) / SR; ir = rng.standard_normal((n, 2)) * np.exp(-6.91 * t / t60)[:, None] * att(t, .012)[:, None]
    ir = np.stack([sos("lowpass", bright, sos("highpass", 260, ir[:, c])) for c in (0, 1)], 1)
    for dl, g in ((.007, .5), (.013, .42), (.019, .33), (.029, .26)): ir[int(SR * dl), 0] += g * 6; ir[int(SR * (dl + .0017)), 1] += g * 6
    ir /= np.sqrt((ir ** 2).sum(0)); w = np.stack([fftconvolve(o[:, c], ir[:, c])[: len(o)] for c in (0, 1)], 1); k = int(SR * pre); w = np.vstack([np.zeros((k, 2)), w])[: len(o)]
    return o + wet * w


def loud(o):
    """نێزیکی گوهێ مرۆڤی: ئاستێ بلندترین ١٠٠ms پشتی فلتەرەکێ"""
    m = o.mean(1) if o.ndim > 1 else o; m = sos("highpass", 180, m); m = m + .6 * sos("bandpass", [1500, 6000], m, 1)
    w = min(len(m), int(SR * .1)); e = np.convolve(m ** 2, np.ones(w) / w, "valid") if len(m) > w else np.array([(m ** 2).mean()]); return np.sqrt(e.max())


def save(name, o, lvl, stereo=False, pk=.89):
    if o.ndim == 1: o = np.stack([o, o], 1)
    o = np.stack([sos("highpass", 45, o[:, c]) for c in (0, 1)], 1); o = o / (loud(o) + 1e-9) * lvl
    top = np.abs(o).max()
    if top > pk: o = np.tanh(o / pk * .9) * pk / np.tanh(.9 * top / pk) if top < pk * 1.6 else o / top * pk
    n = min(len(o), int(SR * .03)); o[-n:] *= np.linspace(1, 0, n)[:, None] ** 2
    if not stereo: o = o.mean(1, keepdims=True)
    q = np.clip(o * 32767 + rng.uniform(-.5, .5, o.shape), -32767, 32767).astype("<i2")
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(o.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes(q.tobytes())
    if stereo:  # درێژ ➔ mp3 (سڤک)
        import subprocess
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(OUT / f"{name}.wav"), "-c:a", "libmp3lame", "-b:a", "128k", str(OUT / f"{name}.mp3")], check=True); (OUT / f"{name}.wav").unlink()
    print(f"{name:12} {len(o)/SR:.2f}s peak={np.abs(o).max():.2f} loud={loud(o):.3f} {q.nbytes//1024}KB")


if __name__ == "__main__":
    # 👆 دوگمە: کلیکەکا نەرم و ڕاستی
    # v4: هێمن‌تر و نزم‌تر (Poya: «تەبا دوگمەیان زۆر بلندە») — وەکی تلەکا نەرم ل سەر دارێ
    t = T(.09); body = np.sin(2 * np.pi * np.cumsum(210 + 130 * np.exp(-t * 90)) / SR) * np.exp(-t * 62) * att(t, .004)
    save("v4_tap", body + strike(.09, 500, 1800, 3.5, .10), .030)
    # 🔘 هەلبژارتن: «پۆپ»ـەکا بچویک
    t = T(.11); f = 430 + 520 * (1 - np.exp(-t * 55)); pop = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 42) * att(t, .005)
    save("v4_pick", sos("lowpass", 1900, pop), .048)
    # 🔗 جووت
    save("v3_pair", room(mix([(0, kalimba(79, .4, .8), -.2), (.065, kalimba(86, .5), .2)], .55), .14, .4), .17)
    # ✅ دروست: سێ نۆتێن زیز بەرەڤ سەر + دەنگەکێ گەرم ل بنی + چریسکەک
    save("v3_correct", room(mix([(0, marimba(64, .4, .45)), (0, kalimba(76, .5, .75), -.15), (.07, kalimba(80, .5, .85)), (.14, kalimba(83, .75, 1.), .15), (.14, marimba(71, .5, .4)),
                                 (.145, glass(95, .7, .13), .3), (.19, glass(100, .6, .07), -.3)], .95), .18, .55), .23)
    # ❌ خەلەت: دو نۆتێن نزم و نەرم، نە ترسین
    def soft(m, d, v):
        t = T(d); bend = 2 ** (-(1 - np.exp(-t * 9)) * 1.2 / 12); ph = 2 * np.pi * np.cumsum(F(m) * bend) / SR
        return v * sos("lowpass", 1500, (np.sin(ph) + .34 * np.sin(2 * ph) + .16 * np.sin(3 * ph)) * np.exp(-t * 9.5) * att(t, .004)) + strike(d, 300, 1100, 7, .16 * v)
    save("v3_wrong", room(mix([(0, soft(63, .35, .9)), (.135, soft(58, .5, 1.)), (.135, kick(.25, .25, 95, 60))], .68), .10, .35, bright=2600), .20)
    # ⭐ ستێر
    save("v3_star", room(mix([(k * .042, glass(m, .8, .55 + .08 * k), -.5 + .2 * k) for k, m in enumerate([84, 86, 88, 91, 96, 100])] + [(.02, air(.5, 3000, 9000, .10), 0)], 1.15), .22, .8), .19, True)
    # 🪙 پارە
    save("v3_coin", room(mix([(0, coinhit(83, .3, .7), -.15), (.075, coinhit(88, .75, 1.), .15), (.078, glass(100, .5, .12), .3)], .8), .13, .45), .18)
    # 🌬️
    save("v3_whoosh", mix([(0, air(.32, 450, 3200, 1.), -.3), (.02, air(.30, 600, 4200, .8), .3)], .36), .075, True)
    # 🏁 وانە تەمام
    save("v3_done", room(mix([(k * .105, kalimba(m, .7, .75), -.3 + .3 * k) for k, m in enumerate([72, 76, 79])] + [(k * .105, marimba(m - 12, .5, .4)) for k, m in enumerate([72, 76, 79])] +
        [(.33, kick(.4, .6))] + [(.33, kalimba(m, 1.3, .55), p) for m, p in ((72, -.4), (76, -.1), (79, .1), (84, .4))] + [(.33, brass([60, 64, 67], 1.0, .30)), (.28, strings([60, 67, 72, 76], 1.5, .55)),
        (.36, glass(96, 1.2, .16), .4), (.42, glass(100, 1.1, .11), -.4)], 1.95), .24, 1.0), .20, True)
    # 🏆 بێ خەلەتی
    ch = [(.36, [65, 69, 72]), (.66, [67, 71, 74]), (.98, [72, 76, 79])]
    save("v3_perfect", room(mix([(k * .085, kalimba(m, .6, .75), -.4 + .25 * k) for k, m in enumerate([72, 76, 79, 84])] + [(a, brass([x - 12 for x in c] + c, .42 if a < .9 else 1.3, .42), 0) for a, c in ch] +
        [(a, kick(.4, .6)) for a, _ in ch] + [(a, kalimba(x + 12, .9, .35), -.3 + .3 * i) for a, c in ch for i, x in enumerate(c)] + [(.30, strings([53, 60, 65, 69], .5, .5)), (.62, strings([55, 62, 67, 71], .5, .5)), (.94, strings([48, 60, 64, 67, 72], 1.7, .75))] +
        [(1.05 + k * .05, glass(m, 1.0, .16), -.6 + .2 * k) for k, m in enumerate([88, 91, 96, 100, 103, 108])] + [(.72, air(.32, 2000, 9000, .16, shape=lambda u: u ** 2.5))], 2.7), .26, 1.2), .25, True)
    # 🔥 ئاگرێ ڕۆژان
    save("v3_streak", room(mix([(0, air(.55, 220, 1500, 1.1, .8, lambda u: np.minimum(1, u * 9) * (1 - u) ** 1.5), 0), (.02, kick(.45, .9, 140, 48))] + [(.30 + k * .08, kalimba(m, .9, .7), -.3 + .2 * k) for k, m in enumerate([74, 78, 81, 86])] +
        [(.52, strings([62, 69, 74, 78], 1.3, .5)), (.56, glass(98, 1., .12), .3)], 1.9), .22, .9), .22, True)
    # 🎁 دیاری
    save("v3_gift", room(mix([(0, marimba(67, .3, .6), -.2), (.09, marimba(71, .3, .7), .2), (.18, marimba(74, .3, .8), -.1), (.30, air(.4, 1500, 8000, .22), 0)] + [(.32 + k * .035, glass(m, .9, .4), -.6 + .2 * k) for k, m in enumerate([79, 83, 86, 91, 95, 98])], 1.5), .22, .8), .20, True)
    # 😅 خۆش: دەنگەکێ کارتۆنی یێ کورت
    t = T(.5); f = F(67) * 2 ** ((-5 * np.clip(t / .42, 0, 1) + .55 * np.sin(2 * np.pi * 9 * t)) / 12); ph = 2 * np.pi * np.cumsum(f) / SR
    save("v3_funny", room(mix([(0, sos("lowpass", 1900, (np.sin(ph) + .5 * np.sin(2 * ph) + .3 * np.sin(3 * ph)) * att(t, .015) * np.clip((.5 - t) / .15, 0, 1)))], .62), .10, .35), .15)
    # 🔔 ئاگەهداری: ئاوازا ASP (سێ نۆت)
    save("v3_notify", room(mix([(0, kalimba(76, .8, .8), -.2), (.15, kalimba(83, .8, .9), .1), (.30, kalimba(88, 1., 1.), .2), (.30, glass(100, .9, .12), -.3), (.30, marimba(64, .6, .4))], 1.35), .20, .8), .20)
