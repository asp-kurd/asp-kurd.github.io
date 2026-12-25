import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../services/progress_service.dart';
import 'piko_wear.dart';
import '../../services/piko_stream_stub.dart' if (dart.library.js_interop) '../../services/piko_stream_web.dart';

/// 🦜 لڤینێن پیکۆی (ژ ڤیدیۆیێن Poya)
enum PikoClip { idle, wave, talk, happy, jump, sad, dizzy, think, sleep, fly, land, coach, fire, gift }

/// 🦜 پیکۆ — بغبغایێ ASP.
/// لڤینەک دهێتە لێدان و پاشی ب نەرمی دزڤڕیتە سەر [then] (بێ وێ: ل هیڤیێ). گوهۆڕینا [clip] یان [seq] ➔ لڤینا نوو.
/// [size] = بلندیا لەشێ وی؛ باسک دشێن ژ چارچۆڤەی دەرکەڤن.
class Piko extends StatefulWidget {
  final PikoClip clip;
  final PikoClip then;
  final double size;
  final int seq;
  final bool shadow;

  /// بۆ تاقیکرنا جلکان: ئەگەر null بیت، یێ هەلبژارتی
  final PikoWear? wear;
  const Piko({super.key, required this.clip, this.then = PikoClip.idle, this.size = 130, this.seq = 0, this.shadow = true, this.wear});

  static final Map<PikoClip, Future<Uint8List>> _data = {};
  static Future<Uint8List> _load(PikoClip c) => _data[c] ??= rootBundle.load('assets/piko/${c.name}.bin').then(
        (b) => b.buffer.asUint8List(b.offsetInBytes, b.lengthInBytes),
        onError: (Object e) {
          _data.remove(c);
          throw e;
        },
      );

  /// پێشوەخت بار بکە دا لڤین ئێکسەر دەستپێبکەت
  static Future<void> warm(List<PikoClip> cs) async {
    if (!PikoStream.supported) return;
    for (final c in cs) {
      try {
        await _load(c);
      } catch (_) {}
    }
  }

  @override
  State<Piko> createState() => _PikoState();
}

class _Layer {
  final PikoClip clip;
  final PikoStream s;
  double pos = 0;
  double fade = 0; // ٠ ➔ ١
  _Layer(this.clip, this.s);
}

class _PikoState extends State<Piko> with SingleTickerProviderStateMixin {
  static const _fps = 48.0, _fadeS = .17;
  late final Ticker _tick = createTicker(_onTick);
  final _paint = ValueNotifier<int>(0);
  final List<_Layer> _layers = []; // یێ دویماهیێ = یێ نوکە
  Duration _prev = Duration.zero;
  double _t = 0;
  bool _static = !PikoStream.supported, _loading = false;
  int _tok = 0;

  @override
  void initState() {
    super.initState();
    _wearOn();
    ProgressService.instance.addListener(_wearOn);
    _tick.start();
    _play(widget.clip);
  }

  PikoWear? _w;
  void _wearOn() {
    final w = widget.wear ?? PikoWear.current;
    if (w?.id == _w?.id) return;
    _w = w;
    PikoWear.load(w).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(Piko old) {
    super.didUpdateWidget(old);
    _wearOn();
    if (old.clip != widget.clip || old.seq != widget.seq) _play(widget.clip);
  }

  @override
  void dispose() {
    _tok++;
    ProgressService.instance.removeListener(_wearOn);
    _tick.dispose();
    for (final l in _layers) {
      l.s.dispose();
    }
    _paint.dispose();
    super.dispose();
  }

  Future<void> _play(PikoClip c) async {
    if (_static) {
      if (mounted) setState(() {});
      return;
    }
    final k = ++_tok;
    _loading = true;
    try {
      final d = await Piko._load(c);
      if (!mounted || k != _tok) return;
      _next?.s.dispose();
      _next = _Layer(c, PikoStream(d));
    } catch (_) {
      // ئینتەرنێت نینە ➔ ئەوا نوکە بەردەوام دبیت
    }
    if (k == _tok) _loading = false;
  }

  _Layer? _next; // ل هیڤیا وێنەیێ ئێکێ

  void _onTick(Duration now) {
    final dt = min(.05, (now - _prev).inMicroseconds / 1e6);
    _prev = now;
    _t += dt;
    if (_static) {
      _paint.value++;
      return;
    }
    final nx = _next;
    if (nx != null) {
      if (nx.s.failed) {
        _toStatic();
        return;
      }
      if (nx.s.ready) {
        _next = null;
        if (_layers.isEmpty) nx.fade = 1;
        _layers.add(nx);
        while (_layers.length > 2) {
          _layers.removeAt(0).s.dispose();
        }
        if (_layers.length == 1) setState(() {}); // وێنەیێ ڕاوەستیای دچیت
      }
    }
    if (_layers.isEmpty) {
      _paint.value++;
      return;
    }
    final cur = _layers.last;
    if (cur.s.failed) {
      _toStatic();
      return;
    }
    if (cur.fade < 1) {
      cur.fade = min(1, cur.fade + dt / _fadeS);
      if (cur.fade >= 1) {
        while (_layers.length > 1) {
          _layers.removeAt(0).s.dispose();
        }
      }
    }
    for (final l in _layers) {
      // چ جاران ژ وێنەیێن ئامادە دەرباز نابیت ➔ ل مۆبایلێن هێدی هێدیتر، بەلێ بێ بازدان
      l.pos = min(l.pos + dt * _fps, min(l.s.last + .99, l.s.count - 1.0));
    }
    // نێزیکی دویماهیێ ➔ لڤینا پاشتر (idle دووبارە دبیت)
    if (cur.pos >= cur.s.count - 1 - _fps * _fadeS && _next == null && !_loading) _play(widget.then);
    _paint.value++;
  }

  void _toStatic() {
    _static = true;
    for (final l in _layers) {
      l.s.dispose();
    }
    _layers.clear();
    _next?.s.dispose();
    _next = null;
    if (mounted) setState(() {});
  }

  /// جهێ جلکی: د گوهۆڕینا لڤینان دا ب نەرمی ژ یا کەڤن بۆ یا نوو
  (double, double, double, double)? _wearAt() {
    if (_w == null || _layers.isEmpty) return null;
    final a = _layers.last, p = PikoWear.at(a.clip.index, a.pos.floor());
    if (p == null || _layers.length < 2) return p;
    final b = _layers[_layers.length - 2], q = PikoWear.at(b.clip.index, b.pos.floor()), u = a.fade;
    if (q == null) return p;
    double m(double x, double y) => x + (y - x) * u;
    return (m(q.$1, p.$1), m(q.$2, p.$2), m(q.$3, p.$3), m(q.$4, p.$4));
  }

  @override
  Widget build(BuildContext context) {
    // کانڤاسێ وێنەیان: 608×576؛ لەش 400 بلند، پێ ل 547، ناڤەند 302
    final k = widget.size / 400, w = 608 * k, h = 576 * k;
    final still = _layers.isEmpty;
    return Semantics(
      label: 'پیکۆ',
      image: true,
      child: SizedBox(
        width: widget.size * .74,
        height: widget.size,
        child: RepaintBoundary(
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: widget.size * .37 - 302 * k,
              top: widget.size - 547 * k,
              width: w,
              height: h,
              child: AnimatedBuilder(
                animation: _paint,
                child: still ? Image.asset('assets/piko/${widget.clip.name}.webp', width: w, height: h, fit: BoxFit.fill, filterQuality: FilterQuality.medium, gaplessPlayback: true) : null,
                builder: (_, img) => still
                    ? CustomPaint(
                        painter: widget.shadow ? _Shadow(k) : null,
                        child: Transform(
                          alignment: const Alignment(0, .9),
                          transform: Matrix4.diagonal3Values(1, _static ? 1 + .010 * sin(_t * 2.6) : 1, 1),
                          child: () {
                            final w = _w, p = w == null ? null : PikoWear.at(widget.clip.index, null);
                            return w == null || p == null ? img : CustomPaint(foregroundPainter: PikoWearPainter(w, k, p), child: img);
                          }(),
                        ),
                      )
                    : CustomPaint(size: Size(w, h), painter: _PikoPainter([for (final l in _layers) (l.s.at(l.pos.floor()), l.fade)], k, widget.shadow, _w, _wearAt())),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

void _shadow(Canvas c, double k) => c.drawOval(
      Rect.fromCenter(center: Offset(302 * k, 549 * k), width: 200 * k, height: 26 * k),
      Paint()
        ..color = const Color(0x59000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 7 * k),
    );

class _Shadow extends CustomPainter {
  final double k;
  _Shadow(this.k);
  @override
  void paint(Canvas c, Size s) => _shadow(c, k);
  @override
  bool shouldRepaint(_Shadow o) => o.k != k;
}

/// هەر وێنەیەک: چەپ = ڕەنگ، ڕاست = ئەلفا (سپی = دیار)
class _PikoPainter extends CustomPainter {
  final List<(ui.Image?, double)> layers;
  final double k;
  final bool shadow;
  final PikoWear? wear;
  final (double, double, double, double)? wearAt;
  _PikoPainter(this.layers, this.k, this.shadow, this.wear, this.wearAt);

  // کەمەک کۆنتراست: ڕەشێ ڤیدیۆیێ (١-٢ ژ ٢٥٥) نەبیتە چارگۆشەکا کال
  static const _luma = ColorFilter.matrix([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1.07, 0, 0, 0, -9]);

  @override
  void paint(Canvas canvas, Size size) {
    if (shadow) _shadow(canvas, k);
    final dst = Offset.zero & size;
    final many = layers.length > 1;
    if (many) canvas.saveLayer(dst, Paint());
    for (var i = 0; i < layers.length; i++) {
      final im = layers[i].$1;
      if (im == null) continue;
      // گوهۆڕینا نەرم: یێ کەڤن (١−u) + یێ نوو u
      final u = !many ? 1.0 : (i == layers.length - 1 ? layers.last.$2 : 1 - layers.last.$2);
      final hw = im.width / 2, hh = im.height.toDouble();
      canvas.saveLayer(
          dst,
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, u)
            ..blendMode = i == 0 ? BlendMode.srcOver : BlendMode.plus);
      // ڕەنگ ٣px بچویکترە ژ ئەلفایێ ➔ ل لێڤێن چارگۆشەی چ هێل نامینن
      final kx = dst.width / hw, ky = dst.height / hh;
      canvas.drawImageRect(im, Rect.fromLTWH(3, 3, hw - 6, hh - 6), Rect.fromLTWH(3 * kx, 3 * ky, dst.width - 6 * kx, dst.height - 6 * ky), Paint()..filterQuality = FilterQuality.medium);
      canvas.drawImageRect(
          im,
          Rect.fromLTWH(hw, 0, hw, hh),
          dst,
          Paint()
            ..filterQuality = FilterQuality.medium
            ..colorFilter = _luma
            ..blendMode = BlendMode.dstIn);
      canvas.restore();
    }
    if (many) canvas.restore();
    if (wear != null && wearAt != null) wear!.paint(canvas, k, wearAt!);
  }

  @override
  bool shouldRepaint(_PikoPainter o) => true;
}
