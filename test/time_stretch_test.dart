import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zimanpro/services/time_stretch.dart';

/// بلندیا دەنگی (Hz) ب هەژمارتنا بڕینێن سفرێ
double _pitch(Float32List x, int sr) {
  var z = 0;
  final a = x.length ~/ 4, b = x.length * 3 ~/ 4;
  for (var i = a + 1; i < b; i++) {
    if (x[i - 1] < 0 && x[i] >= 0) z++;
  }
  return z * sr / (b - a);
}

void main() {
  test('هێدی: درێژتر دبیت، بەلێ بلندیا دەنگی ناگوهۆڕیت و دەنگ ناشکێت', () {
    const sr = 22050;
    final x = Float32List.fromList([for (var i = 0; i < sr * 2; i++) 0.5 * sin(2 * pi * 220 * i / sr)]);
    final y = stretchAudio(x, sr, 0.7);
    expect(y.length, closeTo(x.length / 0.7, 10));
    expect(_pitch(y, sr), closeTo(220, 4));
    var peak = 0.0;
    for (var i = sr ~/ 4; i < y.length - sr ~/ 2; i++) {
      peak = max(peak, y[i].abs());
    }
    expect(peak, inInclusiveRange(0.45, 0.6));
  });
}
