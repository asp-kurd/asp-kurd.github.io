"""🎵 دەنگێن یاریێ یێن ASP — هەمی ب کۆدی دهێنە چێکرن (بێ فایلێن کەسێ دی).
python3 voice_lab/make_sfx.py ➔ assets/sfx/v2_*.wav
ناڤ نوو نە چونکی فایلێن کەڤن ل سەر مۆبایلێن خەلکی پاراستینە (service worker)."""
import wave
import numpy as np
from pathlib import Path

SR = 32000
OUT = Path(__file__).resolve().parent.parent / "assets/sfx"
rng = np.random.default_rng(7)
F = lambda midi: 440 * 2 ** ((midi - 69) / 12)


def t_(d): return np.arange(int(SR * d)) / SR


def marimba(midi, d=0.5, v=1.0):
    """دەنگەکێ نەرم وەکی ماریمبا: بنەڕەت + هارمۆنیێن ٤ و ١٠"""
    t = t_(d); f = F(midi)
    s = np.sin(2 * np.pi * f * t) * np.exp(-t * 7.5)
    s += 0.32 * np.sin(2 * np.pi * f * 3.98 * t) * np.exp(-t * 20)
    s += 0.10 * np.sin(2 * np.pi * f * 9.9 * t) * np.exp(-t * 45)
    return v * s * np.minimum(1, t / 0.003)


def bell(midi, d=0.9, v=1.0):
    t = t_(d); f = F(midi)
    s = sum(a * np.sin(2 * np.pi * f * h * t) * np.exp(-t * k) for h, a, k in [(1, 1, 4.5), (2.0, .45, 6.5), (3.01, .22, 9), (5.4, .10, 16)])
    return v * s * np.minimum(1, t / 0.002)


def pad(midi, d, v=0.3):
    t = t_(d); f = F(midi)
    s = np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * f * 1.004 * t) + 0.25 * np.sin(2 * np.pi * f * 2 * t)
    return v * s * np.sin(np.pi * np.clip(t / d, 0, 1)) ** 0.7


def mix(parts, d):
    o = np.zeros(int(SR * d))
    for at, s in parts:
        i = int(SR * at); n = min(len(s), len(o) - i)
        if n > 0: o[i:i + n] += s[:n]
    return o


def room(s, amt=0.18):
    """کەمەک دەنگڤەدان دا وشک نەبیت"""
    o = np.concatenate([s, np.zeros(int(SR * 0.12))])
    for dl, g in [(0.023, .5), (0.037, .38), (0.053, .28), (0.079, .2)]:
        n = int(SR * dl); o[n:n + len(s)] += amt * g * s[: len(o) - n]
    return o


def save(name, s, peak):
    s = s / (np.abs(s).max() + 1e-9) * peak
    n = int(SR * 0.012); s[-n:] *= np.linspace(1, 0, n)
    with wave.open(str(OUT / f"v2_{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((s * 32767).astype("<i2").tobytes())
    print(name, round(len(s) / SR, 2), "s")


t = t_(0.045)
save("tap", np.sin(2 * np.pi * (900 - 7000 * t) * t) * np.exp(-t * 95), 0.22)
t = t_(0.09)
save("pick", np.sin(2 * np.pi * (520 * t + 1900 * t * t)) * np.exp(-t * 38) * np.minimum(1, t / .003), 0.30)
save("pair", room(mix([(0, marimba(79, .3)), (0.06, marimba(83, .35))], .45)), 0.42)
save("correct", room(mix([(0, marimba(76, .4, .9)), (0.085, marimba(83, .55)), (0.085, bell(95, .4, .12))], .7)), 0.55)
save("wrong", room(mix([(0, marimba(58, .3, 1)), (0.11, marimba(53, .4, 1))], .5), .1), 0.45)
save("star", room(mix([(k * .045, bell(m, .5, .6)) for k, m in enumerate([84, 88, 91, 96])], .8)), 0.42)
save("coin", room(mix([(0, bell(88, .2, .8)), (0.07, bell(93, .55, 1))], .65)), 0.40)
save("done", room(mix(
    [(k * .11, marimba(m, .6, .9)) for k, m in enumerate([72, 76, 79])] +
    [(0.36, marimba(m, 1.0, .75)) for m in (72, 79, 84, 88)] + [(0.36, bell(96, .9, .15)), (0.30, pad(60, 1.1, .22)), (0.30, pad(67, 1.1, .16))], 1.5), .22), 0.60)
save("perfect", room(mix(
    [(k * .09, marimba(m, .5, .9)) for k, m in enumerate([72, 76, 79, 84])] +
    [(0.42, marimba(m, 1.1, .7)) for m in (77, 81, 84)] + [(0.72, marimba(m, 1.4, .8)) for m in (79, 84, 88, 91)] +
    [(0.9 + k * .055, bell(m, .7, .22)) for k, m in enumerate([96, 100, 103, 108])] + [(0.4, pad(65, .5, .2)), (0.7, pad(60, 1.3, .25)), (0.7, pad(67, 1.3, .2))], 2.2), .25), 0.62)
n = int(SR * .26); w = rng.standard_normal(n); k = np.ones(18) / 18
w = np.convolve(w, k, "same") * np.sin(np.pi * np.linspace(0, 1, n)) ** 2
save("whoosh", w, 0.10)
