import 'dart:math';
import 'dart:typed_data';

/// 🐢 گوهۆڕینا لەزا دەنگی بێ گوهۆڕینا بلندیا وی (WSOLA)
/// [rate] ٠.٧ ➔ ٣٠٪ هێدیتر. پارچەیێن ٤٠ms ب شێوەیەکێ نەرم ل سەر ئێک دهێنە دانان.
Float32List stretchAudio(Float32List x, int sampleRate, double rate) {
  final n = (sampleRate * 0.04).round() & ~1; // پەنجەرە
  final hs = n ~/ 2; // پێنگاڤا دەرکەفتنێ
  final seek = (sampleRate * 0.010).round(); // لێگەڕیان ±
  if (x.length < n * 3 || rate <= 0) return x;
  final outLen = (x.length / rate).floor();
  final out = Float32List(outLen + n);
  final win = Float32List(n);
  for (var i = 0; i < n; i++) {
    win[i] = 0.5 - 0.5 * cos(2 * pi * i / n);
  }
  // پارچا ئێکێ
  for (var i = 0; i < n; i++) {
    out[i] = i < hs ? x[i] : x[i] * win[i];
  }
  var prev = 0;
  for (var pos = hs; pos + n < outLen; pos += hs) {
    final want = (pos * rate).round();
    final natural = prev + hs; // بەردەوامیا سروشتی یا پارچا بەرێ
    if (natural + hs >= x.length) break;
    var best = want, bestScore = double.negativeInfinity;
    final lo = max(0, want - seek), hi = min(x.length - n - 1, want + seek);
    if (hi <= lo) break;
    for (var c = lo; c <= hi; c += 2) {
      var dot = 0.0, en = 1e-6;
      for (var i = 0; i < hs; i += 4) {
        final v = x[c + i];
        dot += v * x[natural + i];
        en += v * v;
      }
      final sc = dot / sqrt(en);
      if (sc > bestScore) {
        bestScore = sc;
        best = c;
      }
    }
    for (var i = 0; i < n; i++) {
      out[pos + i] += x[best + i] * win[i];
    }
    prev = best;
  }
  return Float32List.sublistView(out, 0, outLen);
}
