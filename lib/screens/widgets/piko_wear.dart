import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../services/app_settings.dart';
import '../../services/progress_service.dart';

/// 👑 جلکێن پیکۆی (Super ASP): ل سەر هەمی لڤینان، دگەل سەرێ وی دچن.
/// جهێ سەری د هەر وێنەیەکی دا: assets/piko/wear/track.bin (x، y، گۆشە، قەبارە)
class PikoWear {
  final String id, ku, de, en;
  final Rect box; // جه ل سەر وێنەیێ 608×576 یێ راوەستیای
  const PikoWear(this.id, this.ku, this.de, this.en, this.box);

  static const all = [
    PikoWear('crown', 'تاج', 'Krone', 'Crown', Rect.fromLTRB(232.5, 112.5, 419.4, 238.1)),
    PikoWear('turban', 'جەمەدانی', 'Turban', 'Turban', Rect.fromLTRB(232.5, 123.8, 438.8, 277.5)),
    PikoWear('glasses', 'چاڤک', 'Brille', 'Shades', Rect.fromLTRB(223.1, 233.1, 416.2, 309.4)),
    PikoWear('phones', 'هێدفۆن', 'Kopfhörer', 'Headphones', Rect.fromLTRB(209.4, 141.2, 440, 306.2)),
    PikoWear('cap', 'کولاڤێ دەرچوونێ', 'Doktorhut', 'Graduation cap', Rect.fromLTRB(219.4, 113.1, 430, 242.5)),
    PikoWear('winter', 'کولاڤێ زڤستانێ', 'Wintermütze', 'Winter hat', Rect.fromLTRB(235, 96.2, 414.4, 240.6)),
  ];

  /// بێ جلک (بۆ شاشا هەلبژارتنێ)
  static const none = PikoWear('', '', '', '', Rect.zero);

  static PikoWear? of(String? id) {
    for (final w in all) {
      if (w.id == id) return w;
    }
    return null;
  }

  /// یێ هەلبژارتی (تنێ دەمێ Super ڤەکری بیت)
  static PikoWear? get current => Pro.open ? of(ProgressService.instance.pikoWear) : null;

  static Int16List? _track;
  static final List<(int off, int n, int still)> _clips = [];
  static final Map<String, ui.Image> _img = {};
  static final Set<String> _busy = {};

  ui.Image? get image => _img[id];
  static bool get ready => _track != null;

  static Future<void> load(PikoWear? w) async {
    if (w == null || w.id.isEmpty) return;
    if (_track == null && _busy.add('track')) {
      try {
        final b = await rootBundle.load('assets/piko/wear/track.bin');
        final d = Uint8List.fromList(b.buffer.asUint8List(b.offsetInBytes + 4, b.lengthInBytes - 4));
        final v = ByteData.sublistView(d), t = Int16List(d.length ~/ 2);
        for (var i = 0; i < t.length; i++) {
          t[i] = v.getInt16(i * 2, Endian.little);
        }
        var o = 0;
        while (o < t.length) {
          _clips.add((o + 2, t[o], t[o + 1]));
          o += 2 + 4 * t[o];
        }
        _track = t;
      } catch (_) {
        _busy.remove('track');
      }
    }
    if (!_img.containsKey(w.id) && _busy.add(w.id)) {
      try {
        final b = await rootBundle.load('assets/piko/wear/${w.id}.webp');
        final c = await ui.instantiateImageCodec(b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes));
        _img[w.id] = (await c.getNextFrame()).image;
      } catch (_) {
        _busy.remove(w.id);
      }
    }
  }

  /// جهێ سەری: (x، y، گۆشە ب رادیان، قەبارە) د پیکسلێن 608×576 دا. [frame] null = وێنەیێ راوەستیای
  static (double, double, double, double)? at(int clip, int? frame) {
    final t = _track;
    if (t == null || clip >= _clips.length) return null;
    final (o, n, still) = _clips[clip];
    final i = o + 4 * (frame ?? still).clamp(0, n - 1);
    return (t[i] / 10, t[i + 1] / 10, t[i + 2] / 10 * pi / 180, t[i + 3] / 1000);
  }

  /// [k] = پیکسلێ شاشێ بۆ هەر پیکسلەکێ وێنەی
  void paint(Canvas c, double k, (double, double, double, double) p, {double opacity = 1}) {
    final im = image;
    if (im == null) return;
    c.save();
    c.clipRect(Rect.fromLTWH(0, 0, 608 * k, 576 * k));
    c.scale(k);
    c.translate(p.$1, p.$2);
    c.rotate(p.$3);
    c.scale(p.$4);
    c.translate(-302, -248);
    c.drawImageRect(im, Rect.fromLTWH(0, 0, im.width.toDouble(), im.height.toDouble()), box, Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, opacity));
    c.restore();
  }
}

class PikoWearPainter extends CustomPainter {
  final PikoWear w;
  final double k;
  final (double, double, double, double) p;
  PikoWearPainter(this.w, this.k, this.p);
  @override
  void paint(Canvas c, Size s) => w.paint(c, k, p);
  @override
  bool shouldRepaint(PikoWearPainter o) => o.w != w || o.k != k || o.p != p;
}
