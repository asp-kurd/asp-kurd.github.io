import 'dart:math';

import 'package:flutter/material.dart';

/// 🎊 کۆنفێتی ب فیزیکا راست: دپەقن، دزڤڕن و ب هێدی دکەڤن (نە ئیمۆجی)
class Confetti extends StatefulWidget {
  final int count;
  final Duration duration;

  /// true ➔ ژ هەردوو لایان دپەقیت؛ false ➔ ژ ناڤەراستێ
  final bool sides;
  final double originY; // ٠..١
  const Confetti({super.key, this.count = 90, this.duration = const Duration(milliseconds: 3800), this.sides = true, this.originY = 0.45});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _Bit {
  final double x, vx, vy, w, h, spin, sway, delay;
  final Color color;
  final int shape;
  const _Bit(this.x, this.vx, this.vy, this.w, this.h, this.spin, this.sway, this.delay, this.color, this.shape);
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..forward();
  static const _colors = [
    Color(0xFFFFC800), Color(0xFF58CC02), Color(0xFF1CB0F6), Color(0xFFFF4B4B), Color(0xFFCE82FF), Color(0xFFFF9600), Color(0xFFFFFFFF),
  ];
  late final List<_Bit> _bits = () {
    final r = Random();
    return List.generate(widget.count, (i) {
      final left = i.isEven;
      final x = widget.sides ? (left ? -0.02 : 1.02) : 0.5;
      final sp = 0.55 + r.nextDouble() * 0.95;
      final vx = widget.sides ? (left ? 1 : -1) * sp * 0.75 : (r.nextDouble() * 2 - 1) * 0.85;
      return _Bit(x, vx, -(0.65 + r.nextDouble() * 0.85), 6 + r.nextDouble() * 6, 8 + r.nextDouble() * 8, (r.nextDouble() * 2 - 1) * 14,
          r.nextDouble() * 2 * pi, r.nextDouble() * 0.10, _colors[r.nextInt(_colors.length)], r.nextInt(3));
    });
  }();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_c, _bits, widget.duration, widget.originY))));
}

class _ConfettiPainter extends CustomPainter {
  final Animation<double> a;
  final List<_Bit> bits;
  final Duration dur;
  final double oy;
  _ConfettiPainter(this.a, this.bits, this.dur, this.oy) : super(repaint: a);

  @override
  void paint(Canvas canvas, Size s) {
    final secs = dur.inMilliseconds / 1000;
    final p = Paint();
    for (final b in bits) {
      final t = (a.value - b.delay) * secs;
      if (t <= 0) continue;
      // بەرگریا بای: لەز ب زوویی کێم دبیت، پاشان ب لەزەکا نەرم دکەڤیت
      final d = (1 - exp(-2.2 * t)) / 2.2;
      final x = (b.x + b.vx * d) * s.width + sin(t * 3 + b.sway) * 10 * min(1, t);
      final y = (oy + b.vy * d + 0.13 * t * t) * s.height;
      if (y > s.height + 20) continue;
      final fade = (1 - ((a.value - 0.8) / 0.2)).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(b.spin * t * 0.35);
      canvas.scale(1, cos(b.spin * t * 0.6 + b.sway)); // وەرگەڕیان (٣ دووری)
      p.color = b.color.withValues(alpha: fade);
      switch (b.shape) {
        case 0:
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: b.w, height: b.h), const Radius.circular(2)), p);
        case 1:
          canvas.drawCircle(Offset.zero, b.w * 0.45, p);
        default:
          canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: b.w * 0.5, height: b.h * 1.5), const Radius.circular(3)), p);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter o) => false;
}
