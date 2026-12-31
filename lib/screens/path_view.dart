import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/course_plan.dart';
import '../data/curriculum.dart';
import '../data/lesson_resume.dart';
import '../data/path.dart';
import '../data/pics.dart';
import '../models.dart';
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/rewards_service.dart';
import '../royal.dart';
import '../ui.dart';
import '../data/pronouns.dart';
import 'course_screens.dart';
import 'exam_coin.dart';
import 'grammar_screen.dart';
import 'lesson_screen.dart';
import 'plan_screen.dart';
import 'pro_screen.dart';
import 'widgets/combo.dart' show kuNum;
import 'widgets/hearts_ui.dart';
import 'widgets/lesson_note.dart';
import 'widgets/living.dart';
import 'widgets/mascot.dart' show MascotChar;

/// 🛤️ رێکا فێربوونێ یا نوو (asp 2.22): شێوە ب ژمارا کۆرسان (٣ ➔ سێگۆشە … ٦ ➔ شەشگۆشە)،
/// هەر کۆرسەک لایەکێ شێوەی پڕ دکەت، ئەلقەیا پێشکەفتنێ ل دۆر وانەیا نوکە، و زێڕ پشتی دووبارەکرنێ.

// ═══════════════════════ رەنگ ═══════════════════════
Color _darken(Color c, double t) => Color.lerp(c, Colors.black, t)!;
Color _lighten(Color c, double t) => Color.lerp(c, Colors.white, t)!;

const _maroon = Color(0xFF9E1F36);
const _maroonDark = Color(0xFF4E0A16);
const _goldLip = Color(0xFF8C5E07);

enum NodeState { locked, open, done, gold }

/// چێکرنا شێوەیێ (ب کونجێن نەرم)
Path polyPath(int n, Offset c, double r, {double round = 0.2}) {
  if (n < 3) return Path()..addOval(Rect.fromCircle(center: c, radius: r)); // ⭕ بازنە
  final pts = polyPoints(n, c, r);
  final p = Path();
  for (var i = 0; i < n; i++) {
    final v = pts[i], prev = pts[(i - 1 + n) % n], next = pts[(i + 1) % n];
    final a = Offset.lerp(v, prev, round)!, b = Offset.lerp(v, next, round)!;
    if (i == 0) {
      p.moveTo(a.dx, a.dy);
    } else {
      p.lineTo(a.dx, a.dy);
    }
    p.quadraticBezierTo(v.dx, v.dy, b.dx, b.dy);
  }
  p.close();
  return p;
}

List<Offset> polyPoints(int n, Offset c, double r) {
  // ژمارا جووت ➔ سەرێ راست (چارگۆشە/شەشگۆشە)؛ تاک ➔ سەرێ تیژ (سێگۆشە/پێنجگۆشە)
  final start = -pi / 2 + (n.isEven ? pi / n : 0);
  return [for (var i = 0; i < n; i++) c + Offset(cos(start + 2 * pi * i / n), sin(start + 2 * pi * i / n)) * r];
}

/// سێگۆشە ب چاڤ بچووکترە ➔ کەمەکێ مەزنتر و نزمتر
(Offset, double) _fit(int n, Offset c, double r) => switch (n) {
      3 => (c + Offset(0, r * 0.16), r * 1.2),
      4 => (c, r * 1.04),
      _ => (c, r),
    };

/// ئەلقەیا پێشکەفتنێ ب شێوێ وانێ — ژ سەری دەستپێدکەت و ب ئاراستەیا دەمژمێرێ دچیت
Path ringPath(int n, Offset c, double r) {
  if (n < 3) return Path()..addArc(Rect.fromCircle(center: c, radius: r), -pi / 2, 2 * pi - 0.001);
  final pts = polyPoints(n, c, r);
  const round = 0.2;
  Offset a(int i) => Offset.lerp(pts[i % n], pts[(i - 1 + n) % n], round)!;
  Offset b(int i) => Offset.lerp(pts[i % n], pts[(i + 1) % n], round)!;
  final p = Path();
  if (n.isEven) {
    final mid = Offset.lerp(pts[n - 1], pts[0], 0.5)!;
    p.moveTo(mid.dx, mid.dy);
    for (var i = 0; i < n; i++) {
      p.lineTo(a(i).dx, a(i).dy);
      p.quadraticBezierTo(pts[i].dx, pts[i].dy, b(i).dx, b(i).dy);
    }
    p.lineTo(mid.dx, mid.dy);
  } else {
    final st = b(0);
    p.moveTo(st.dx, st.dy);
    for (var i = 1; i <= n; i++) {
      final k = i % n;
      p.lineTo(a(k).dx, a(k).dy);
      p.quadraticBezierTo(pts[k].dx, pts[k].dy, b(k).dx, b(k).dy);
    }
  }
  return p;
}

// ═══════════════════════ وێنەکێشانا شێوەیی ═══════════════════════
class ShapePainter extends CustomPainter {
  final int sides, filled;
  final NodeState state;
  final Color color;
  final bool boost, current, pressed;
  final double t; // ٠..١ ئەنیمەیشن
  final double ring; // ٠..١ پێشکەفتن (تنێ بۆ وانەیا نوکە) یان -1
  final double outline; // ٠..١ هێلا گرێدای ل دەرڤە (وانەیا تەمام)
  ShapePainter({
    required this.sides,
    required this.filled,
    required this.state,
    required this.color,
    this.boost = false,
    this.current = false,
    this.pressed = false,
    this.t = 0,
    this.ring = -1,
    this.outline = 0,
    super.repaint,
  });

  static const lipH = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final c0 = Offset(size.width / 2, size.height / 2 - lipH / 2);
    final r0 = size.width * 0.30;
    final (c, r) = _fit(sides, c0, r0);
    final dy = pressed ? lipH - 2 : 0.0;

    // ── ئەلقەیا پێشکەفتنێ ──
    if (ring >= 0) {
      final rp = ringPath(sides, c + const Offset(0, lipH / 2), r * 1.42);
      final track = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.lockFace;
      canvas.drawPath(rp, track);
      if (ring > 0) {
        final prog = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = boost ? const Color(0xFFE0405E) : (state == NodeState.gold ? const Color(0xFFFFC93C) : _lighten(color, 0.08));
        for (final m in rp.computeMetrics()) {
          canvas.drawPath(m.extractPath(0, m.length * ring.clamp(0, 1)), prog);
        }
      }
    }

    // ── هالەیا بووستێ (سۆرێ مەیی) ──
    if (boost && state != NodeState.locked) {
      final glow = Paint()
        ..shader = ui.Gradient.radial(c, r * 2.1, [const Color(0xFFE0405E).withValues(alpha: current ? 0.55 : 0.28), const Color(0x00E0405E)]);
      canvas.drawCircle(c, r * 2.1, glow);
    }
    if (state == NodeState.gold) {
      final glow = Paint()..shader = ui.Gradient.radial(c, r * 1.9, const [Color(0x59FFD54F), Color(0x00FFD54F)]);
      canvas.drawCircle(c, r * 1.9, glow);
    }

    final face = polyPath(sides, c + Offset(0, dy), r);
    final lip = polyPath(sides, c + const Offset(0, lipH), r);

    // ── رەنگ ──
    late Color lipC;
    late Paint faceP;
    final rect = Rect.fromCircle(center: c + Offset(0, dy), radius: r);
    switch (state) {
      case NodeState.locked:
        lipC = AppColors.lockLip;
        faceP = Paint()..color = AppColors.lockFace;
      case NodeState.gold:
        lipC = _goldLip;
        faceP = Paint()
          ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, const [
            Color(0xFFFFF6C8),
            Color(0xFFFFD84D),
            Color(0xFFE9A920),
            Color(0xFFFFE27A),
            Color(0xFFC88A12),
          ], const [0, 0.28, 0.55, 0.75, 1]);
      case NodeState.open || NodeState.done:
        if (boost) {
          lipC = _maroonDark;
          faceP = Paint()..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, const [Color(0xFFD23A57), _maroon, Color(0xFF7A1528)], const [0, 0.5, 1]);
        } else {
          lipC = _darken(color, 0.32);
          faceP = Paint()..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [_lighten(color, 0.12), color, _darken(color, 0.06)], const [0, 0.55, 1]);
        }
    }
    canvas.drawPath(lip, Paint()..color = lipC);
    canvas.drawPath(face, faceP);

    // 🏅 زێڕ: چارچۆڤەیێ زێڕی ل دۆر مینایا شین (وەکی ئایکۆنا ASP)
    if (state == NodeState.gold) {
      final cc = c + Offset(0, dy), inner = polyPath(sides, cc, r * 0.80);
      canvas.drawPath(polyPath(sides, cc, r * 0.845), Paint()..color = const Color(0xFF9A6408));
      canvas.drawPath(
          inner,
          Paint()..shader = ui.Gradient.radial(cc - Offset(0, r * .25), r * 1.05, const [Color(0xFF1D4FB8), Color(0xFF0C2560), Color(0xFF061230)], const [0, .6, 1]));
      canvas.drawPath(
          inner,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.035
            ..color = const Color(0xFFFFE9A0));
    }

    // ── لایێن شێوەی: هەر کۆرسەکا تەمامکری لایەکێ رۆهن دکەت ──
    // ✅ وانە تەمام بوو ➔ هێلێن جودا دبنە ئێک هێلا گرێدای ل دەرڤەیێ شێوەی (شێوە د ناڤ دا)
    if (outline > 0 && state != NodeState.locked) {
      final op = ringPath(sides, c + const Offset(0, lipH / 2), r * 1.24);
      final oc = state == NodeState.gold
          ? const Color(0xFFFFD84D)
          : (boost ? const Color(0xFFFF7A93) : _lighten(color, 0.30));
      final glow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = oc.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = oc;
      for (final m in op.computeMetrics()) {
        final part = m.extractPath(0, m.length * outline.clamp(0.0, 1.0));
        canvas.drawPath(part, glow);
        canvas.drawPath(part, line);
      }
    }
    if (state != NodeState.locked && sides < 3 && outline <= 0) {
      // ⭕ بازنە: ئەلقەیەکا ناڤخۆیی (تەمام ➔ سپی)
      canvas.drawCircle(
          c + Offset(0, dy),
          r * 0.80,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = filled > 0 ? Colors.white.withValues(alpha: 0.95) : Colors.black.withValues(alpha: 0.18));
    }
    if (state != NodeState.locked && sides >= 3 && outline <= 0) {
      final inner = polyPoints(sides, c + Offset(0, dy), r * 0.80);
      final on = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = state == NodeState.gold ? const Color(0xFFFFFBEA) : Colors.white;
      final off = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = Colors.black.withValues(alpha: 0.20);
      // دەستپێک: لایێ سەری، ب ئاراستەیا دەمژمێرێ
      final first = sides.isEven ? sides - 1 : 0;
      for (var k = 0; k < sides; k++) {
        final i = (first + k) % sides;
        final a = inner[i], b = inner[(i + 1) % sides];
        final a2 = Offset.lerp(a, b, 0.16)!, b2 = Offset.lerp(a, b, 0.84)!;
        canvas.drawLine(a2, b2, k < filled ? on : off);
      }
    }

    // ── رۆهناهیا سەری (glossy) ──
    if (state != NodeState.locked) {
      canvas.save();
      canvas.clipPath(face);
      final hl = Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.center, [Colors.white.withValues(alpha: 0.30), Colors.white.withValues(alpha: 0)]);
      canvas.drawRect(Rect.fromLTRB(rect.left, rect.top, rect.right, rect.center.dy), hl);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ShapePainter o) =>
      o.sides != sides ||
      o.filled != filled ||
      o.state != state ||
      o.color != color ||
      o.boost != boost ||
      o.pressed != pressed ||
      o.ring != ring ||
      o.outline != outline ||
      o.t != t ||
      o.current != current;
}

/// ✨ زێڕ: تیشکا رۆهناهیێ + ستێرکێن بچووک — ⚡ بووست: برووسکێن ل دۆر وانەیا نوکە
class FxPainter extends CustomPainter {
  final int sides;
  final bool gold, lightning, pressed;
  final Animation<double> anim;
  FxPainter({required this.sides, required this.gold, required this.lightning, required this.anim, this.pressed = false})
      : super(repaint: anim);

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final c0 = Offset(size.width / 2, size.height / 2 - ShapePainter.lipH / 2);
    final (c, r) = _fit(sides, c0, size.width * 0.30);
    final dy = pressed ? ShapePainter.lipH - 2 : 0.0;
    if (gold) {
      // تیشکا رۆهناهیێ (هەر ٢.٤ چرکە)
      final face = polyPath(sides, c + Offset(0, dy), r);
      final k = (t * 1.6).clamp(0.0, 1.0);
      if (k < 1) {
        canvas.save();
        canvas.clipPath(face);
        final x = c.dx - r * 1.6 + k * r * 3.2;
        final band = Paint()
          ..shader = ui.Gradient.linear(Offset(x - r * 0.45, c.dy - r), Offset(x + r * 0.45, c.dy + r), [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0),
          ], const [0.2, 0.5, 0.8]);
        canvas.drawRect(Rect.fromCircle(center: c, radius: r * 1.3), band);
        canvas.restore();
      }
      // ستێرکێن ب چار سەری
      const spots = [Offset(-1.05, -0.85), Offset(1.12, -0.35), Offset(0.85, 0.95), Offset(-1.2, 0.55)];
      for (var i = 0; i < spots.length; i++) {
        final ph = (t + i * 0.27) % 1.0;
        final s = sin(ph * pi);
        if (s <= 0.02) continue;
        _star(canvas, c + spots[i] * r, r * 0.22 * s, Colors.white.withValues(alpha: 0.95 * s));
      }
    }
    if (lightning) {
      final frame = (t * 14).floor();
      final rng = Random(frame * 7919 + sides);
      for (var b = 0; b < 3; b++) {
        if (rng.nextDouble() < 0.25) continue;
        final ang = rng.nextDouble() * 2 * pi;
        final dir = Offset(cos(ang), sin(ang));
        final norm = Offset(-dir.dy, dir.dx);
        final start = c + dir * r * 1.62;
        final pts = <Offset>[start];
        for (var s = 1; s <= 4; s++) {
          pts.add(start + dir * (r * 0.16 * s) + norm * ((rng.nextDouble() - 0.5) * r * 0.32));
        }
        final path = Path()..addPolygon(pts, false);
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = const Color(0xFFFF5A7A).withValues(alpha: 0.45)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2
              ..strokeJoin = StrokeJoin.miter
              ..color = const Color(0xFFFFF0F4));
      }
      // پرشنگ
      for (var s = 0; s < 5; s++) {
        final a = rng.nextDouble() * 2 * pi, d = r * (1.5 + rng.nextDouble() * 0.6);
        canvas.drawCircle(c + Offset(cos(a), sin(a)) * d, 1.6 + rng.nextDouble() * 1.6,
            Paint()..color = const Color(0xFFFFC2D0).withValues(alpha: 0.9));
      }
    }
  }

  void _star(Canvas canvas, Offset p, double s, Color col) {
    final path = Path()
      ..moveTo(p.dx, p.dy - s)
      ..quadraticBezierTo(p.dx, p.dy, p.dx + s, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + s)
      ..quadraticBezierTo(p.dx, p.dy, p.dx - s, p.dy)
      ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - s)
      ..close();
    canvas.drawPath(path, Paint()..color = col);
  }

  @override
  bool shouldRepaint(FxPainter o) => true;
}

// ═══════════════════════ گرێ (Node) ═══════════════════════
class PathNodeView extends StatefulWidget {
  final int sides, filled;
  final NodeState state;
  final Color color;
  final bool current, boost;
  final double size;
  final IconData icon;
  final VoidCallback? onTap;

  /// ✨ هێلا دەرڤە ب ئەنیمەیشن دهێتە کێشان (جارا ئێکێ پشتی تەمامبوونێ)
  final bool drawIn;
  const PathNodeView({
    super.key,
    required this.sides,
    required this.filled,
    required this.state,
    required this.color,
    this.current = false,
    this.boost = false,
    this.size = 112,
    this.icon = Icons.star_rounded,
    this.onTap,
    this.drawIn = false,
  });

  @override
  State<PathNodeView> createState() => _PathNodeViewState();
}

class _PathNodeViewState extends State<PathNodeView> with SingleTickerProviderStateMixin {
  AnimationController? _c;
  bool _down = false;

  bool get _animated => widget.state == NodeState.gold || widget.current;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(PathNodeView old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (_animated && _c == null) {
      _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
    } else if (!_animated && _c != null) {
      _c!.dispose();
      _c = null;
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final s = w.size;
    Widget body(double t) {
      final pulse = w.current ? 1 + 0.035 * sin(t * 2 * pi * 2) : 1.0;
      final iconColor = switch (w.state) {
        NodeState.locked => AppColors.lockIcon,
        _ => Colors.white,
      };
      final (cc, rr) = _fit(w.sides, Offset(s / 2, s / 2 - ShapePainter.lipH / 2), s * 0.30);
      final dy = _down ? ShapePainter.lipH - 2 : 0.0;
      Widget center;
      if (w.state == NodeState.gold) {
        // 🏅 لۆگۆیێ ASP ب رەنگێن خۆ، د ناڤ چارچۆڤەیێ زێڕی دا
        final k = switch (w.sides) { 3 => 0.62, 4 => 1.02, 5 => 0.94, _ => 1.04 };
        center = Transform.translate(
          offset: Offset(0, w.sides == 3 ? rr * 0.09 : 0),
          child: Image.asset('assets/brand/logo_emblem.webp', width: rr * k, height: rr * k, filterQuality: FilterQuality.medium),
        );
      } else {
        center = Icon(
          w.state == NodeState.locked ? Icons.lock_rounded : (w.state == NodeState.done ? Icons.check_rounded : w.icon),
          size: rr * 0.95,
          color: iconColor,
          shadows: w.state == NodeState.locked ? null : [Shadow(color: Colors.black.withValues(alpha: 0.25), offset: const Offset(0, 2), blurRadius: 2)],
        );
      }
      return Transform.scale(
        scale: pulse,
        child: SizedBox(
          width: s,
          height: s,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: w.drawIn ? 0 : 1, end: 1),
                duration: Duration(milliseconds: w.drawIn ? 1100 : 1),
                curve: Curves.easeInOutCubic,
                builder: (_, o, __) => CustomPaint(
                  painter: ShapePainter(
                    sides: w.sides,
                    filled: w.filled,
                    state: w.state,
                    color: w.color,
                    boost: w.boost,
                    current: w.current,
                    pressed: _down,
                    ring: w.current && w.sides > 0 ? w.filled / w.sides : -1,
                    outline: (w.state == NodeState.done || w.state == NodeState.gold) ? o : 0,
                  ),
                ),
              ),
            ),
            Positioned(left: cc.dx - rr, top: cc.dy - rr + dy, width: rr * 2, height: rr * 2, child: Center(child: center)),
            if (_c != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: FxPainter(
                      sides: w.sides,
                      gold: w.state == NodeState.gold,
                      lightning: w.boost && w.current,
                      anim: _c!,
                      pressed: _down,
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) {
        setState(() => _down = false);
        w.onTap?.call();
      },
      child: _c == null ? body(0) : AnimatedBuilder(animation: _c!, builder: (_, __) => body(_c!.value)),
    );
  }
}

// ═══════════════════════ دەستپێکرنا کۆرسێ ═══════════════════════
class PathFx {
  static String? justDone; // ✨ هێلا دەرڤە ب ئەنیمەیشن
  static String? pendingGold;
  static String? pendingStage;
  static bool goldFailed = false;
  static (String, int)? pendingJump; // ⤴️ ئەنجامێ تاقیکرنا بازدانێ
  static bool goCurrent = false; // رێک بچیتە سەر وانا نوکە
}

/// ⭐ قۆناغ بۆ کەسێ بێ Pro ڤەکرییە؟ (ئەلفوبێ هەردەم)
bool stageFree(PathStage s) => Pro.free('free_path', stageNumber(s));

void openLessonSheet(BuildContext context, PathLesson l) {
  if (!proGate(context, stageFree(l.stage))) return;
  final p = ProgressService.instance;
  final n = p.nativeLang;
  final done = p.lessonDone(l), gold = p.lessonGold(l);
  final c = p.coursesDone(l);
  final color = gold ? const Color(0xFFE0A21B) : l.stage.color;
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Directionality(
      textDirection: n.direction,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 18),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withValues(alpha: 0.7), width: 2),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            SizedBox(
              width: 64,
              height: 64,
              child: PathNodeView(
                sides: l.courses,
                filled: c,
                state: gold ? NodeState.gold : (done ? NodeState.done : NodeState.open),
                color: l.stage.color,
                size: 64,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr(n, 'وانە ${kuNum(l.index + 1)} · قۆناغا ${kuNum(l.stage.no)}', 'Lektion ${l.index + 1} · Stufe ${l.stage.no}',
                    'Lesson ${l.index + 1} · Stage ${l.stage.no}'),
                    style: TextStyle(color: AppColors.fg60, fontSize: 13)),
                Text(l.unit.title(n).replaceFirst(RegExp(r'^(قۆناغا [٠-٩]+: |Einheit \d+: |Unit \d+: )'), ''), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(
                  gold
                      ? tr(n, '🏅 زێڕ — دووبارەکرن: XP ١ بۆ هەر بەرسڤەکێ', '🏅 Gold – Wiederholen: 1 XP pro Antwort', '🏅 Gold – replay: 1 XP per answer')
                      : done
                          ? tr(n, '✅ تەمام — دووبارە بکە دا ببیتە زێڕ 🏅', '✅ Fertig – wiederhole für Gold 🏅', '✅ Done – replay for gold 🏅')
                          : p.lessonSkipped(l)
                          ? tr(n, '⏩ هێشتا نەخواندییە · ${kuNum(c)} ژ ${kuNum(l.courses)} کۆرسان', '⏩ Noch nicht gelernt · $c von ${l.courses} Kursen', '⏩ Not learned yet · $c of ${l.courses} courses')
                          : tr(n, 'کۆرس ${kuNum(c + 1)} ژ ${kuNum(l.courses)}${l.isAlphabet ? '' : ' · ${focusOf(l, c).title(n)}'}',
                              'Kurs ${c + 1} von ${l.courses}${l.isAlphabet ? '' : ' · ${focusOf(l, c).title(n)}'}',
                              'Course ${c + 1} of ${l.courses}${l.isAlphabet ? '' : ' · ${focusOf(l, c).title(n)}'}'),
                  style: TextStyle(color: gold || done ? AppColors.goldText : AppColors.fg70, fontWeight: FontWeight.bold),
                ),
              ]),
            ),
          ]),
          if (!l.isAlphabet && !gold) ...[
            const SizedBox(height: 14),
            _CourseSteps(l, done ? l.courses : c),
          ],
          const SizedBox(height: 14),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final w in l.concepts.take(5))
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(14)),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (w.emoji.isNotEmpty || hasPic(w)) ...[ConceptPic(w, size: 24), const SizedBox(width: 6)],
                    Flexible(child: Text(w.text(p.targetLang), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                  ]),
                ),
              ),
          ]),
          if (done) ...[
            const SizedBox(height: 10),
            Text(
              tr(n, 'دووبارەکرن: پرسیارێن ب زەحمەتتر و تێکەل ژ هەمی کۆرسێن ڤێ وانێ. بۆ زێڕێ ٧٠٪+ پێدڤییە. XP ١ بۆ هەر بەرسڤەکا دروست.',
                  'Wiederholung: schwierigere, gemischte Fragen. Für Gold brauchst du 70 %+. 1 XP pro richtige Antwort.',
                  'Replay: harder mixed questions. 70%+ for gold. 1 XP per correct answer.'),
              style: TextStyle(color: AppColors.fg60, fontSize: 13),
            ),
          ],
          const SizedBox(height: 14),
          BigButton(
            color: color,
            icon: done ? (gold ? Icons.replay_rounded : Icons.workspace_premium_rounded) : Icons.play_arrow_rounded,
            onPressed: () {
              Navigator.pop(ctx);
              startPathLesson(context, l);
            },
            label: done
                ? (gold ? tr(n, 'دووبارەکرن', 'Wiederholen', 'Replay') : tr(n, 'بۆ زێڕێ', 'Für Gold', 'Go for gold'))
                : (c == 0 ? tr(n, 'دەستپێبکە', 'Start', 'Start') : tr(n, 'بەردەوام بە', 'Weiter', 'Continue')),
          ),
        ]),
      ),
    ),
  );
}

/// 🗺️ پێنگاڤێن وانێ: پەیڤ ➔ گوهداری ➔ رستە ➔ ئاخفتن ➔ نڤیسین ➔ تێکەل
class _CourseSteps extends StatelessWidget {
  final PathLesson l;
  final int done;
  const _CourseSteps(this.l, this.done);
  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    final plan = focusPlan(l);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < plan.length; i++)
        Expanded(
          child: Column(children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == done ? l.stage.color.withValues(alpha: 0.22) : AppColors.cardAlt,
                  shape: BoxShape.circle,
                  border: Border.all(color: i < done ? AppColors.green : (i == done ? l.stage.color : AppColors.fg12), width: i == done ? 3 : 2),
                ),
                child: Opacity(opacity: i > done ? 0.45 : 1, child: EmojiPic(plan[i].emoji, size: 25)),
              ),
              if (i < done)
                const PositionedDirectional(end: -4, bottom: -3, child: CircleAvatar(radius: 9, backgroundColor: AppColors.green, child: Icon(Icons.check_rounded, size: 13, color: Colors.white))),
            ]),
            const SizedBox(height: 5),
            Text(plan[i].title(n),
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                    fontSize: 11, height: 1.35, fontWeight: i == done ? FontWeight.w900 : FontWeight.w600, color: i == done ? AppColors.fg : AppColors.fg60)),
          ]),
        ),
    ]);
  }
}

void startPathLesson(BuildContext context, PathLesson l) {
  final p = ProgressService.instance;
  final n = p.nativeLang;
  if (!heartGate(context)) return;
  final done = p.lessonDone(l);
  final c = p.coursesDone(l);
  Future<void> after(int pct) async {
    final wasStageDone = p.stageDone(l.stage);
    final wasDone = p.lessonDone(l);
    final gold = await p.pathCourseDone(l, hard: done, percent: pct);
    if ((!wasDone && p.lessonDone(l)) || gold) {
      PathFx.justDone = l.id;
      Future.delayed(const Duration(seconds: 8), () => PathFx.justDone = null);
    }
    if (gold) {
      PathFx.pendingGold = l.id;
    } else if (done && !p.lessonGold(l)) {
      PathFx.goldFailed = true;
    }
    if (!wasStageDone && p.stageDone(l.stage)) PathFx.pendingStage = l.stage.id;
  }

  final rkey = '${p.targetLang.code}_${l.id}#$c${done ? 'g' : ''}';
  Widget screen;
  if (l.isAlphabet && !done && c == 0) {
    screen = LetterLessonScreen(unit: l.unit, countUnit: false, onDone: after);
  } else {
    final pron = !done && isPronounCourse(l, c);
    final cs = courseConcepts(l, c, hard: done);
    screen = InteractiveLessonScreen(
      unit: l.unit,
      concepts: pron ? cs.take(3).toList() : cs,
      countUnit: false,
      hard: done,
      redo: done,
      onDone: after,
      // 👤 جهێناڤ د هەمی کۆرسان دا؛ کۆرسا جهێناڤان پتر
      pronounTier: l.isAlphabet ? -1 : pronounTier(max(1, stageNumber(l.stage))),
      pronounCount: pron ? 5 : (done ? 3 : 2),
      maxQuestions: done ? goldQuestionCount(l) : 0,
      resumeKey: rkey,
      resume: true,
      focus: l.isAlphabet || done ? CourseFocus.mix : focusOf(l, c),
    );
  }
  // 📖 کۆرسا ئێکێ: پێشی لاپەڕێ تێبینیان، پاشی پرسیار
  final note = c == 0 && !done ? LessonNote.of(l.unit) : null;
  void push() => Navigator.push(context, MaterialPageRoute(builder: (_) => note == null ? screen : LessonNoteScreen(note: note, words: l.concepts, lesson: screen)));
  // ⏯️ وانا نیڤەکری ➔ بەردەوام بکە یان ژ نوو
  Future<void> go() async {
    final saved = screen is InteractiveLessonScreen ? await LessonResume.load(rkey) : null;
    if (saved == null || !context.mounted) {
      LessonResume.pending = null;
      return push();
    }
    final i = (saved['i'] as num).toInt(), total = (saved['q'] as List).length;
    final pick = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Directionality(
        textDirection: n.direction,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(tr(n, 'تە ئەڤ وانە ب دووماهی نەئینایە', 'Du hast diese Lektion nicht beendet', 'You didn’t finish this lesson'),
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: i / total, minHeight: 12, color: AppColors.green, backgroundColor: AppColors.chip),
            ),
            const SizedBox(height: 6),
            Text(tr(n, '${kuNum(i)} ژ ${kuNum(total)} پرسیاران', '$i von $total Fragen', '$i of $total questions'),
                style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.green, padding: const EdgeInsets.all(15)),
                onPressed: () => Navigator.pop(ctx, true),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(tr(n, 'بەردەوام بکە ژ پرسیارا ${kuNum(i + 1)}', 'Weiter ab Frage ${i + 1}', 'Continue from question ${i + 1}'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
                onPressed: () => Navigator.pop(ctx, false),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(tr(n, 'ژ نوو دەستپێبکە', 'Neu beginnen', 'Start over'), style: const TextStyle(fontSize: 15)),
              ),
            ),
          ]),
        ),
      ),
    );
    if (pick == null || !context.mounted) return;
    if (pick) {
      LessonResume.pending = saved;
    } else {
      LessonResume.pending = null;
      await LessonResume.clear(rkey);
    }
    push();
  }
  final firstOfUnit = pathLessons.firstWhere((x) => x.unit.id == l.unit.id) == l;
  if (!done && c == 0 && firstOfUnit && l.isAlphabet && !p.grammarSeen('${l.unit.id}_letters')) {
    LetterCardsScreen.open(context, l.unit, onStart: go);
  } else if (!done && c == 0 && firstOfUnit && l.unit.grammar != null && !p.grammarSeen(l.unit.id)) {
    showGrammarCard(context, l.unit, onStart: go);
  } else {
    go();
  }
}

// ═══════════════════════ رێک ═══════════════════════
/// هەمی رێک وەکی لیستا ویجێتان (د ناڤ ListView ـا سەرەکی دا)
/// [heads] = جهێ سەرێ هەر قۆناغەکێ (بۆ شریتا سەری) · [only] = تنێ ئەڤ بەشە (بۆ بەشێن تەمامکری د پرۆفایلێ دا)؛ null = بەشێ نوکە
List<Widget> buildPathItems(BuildContext context, {required GlobalKey currentKey, List<PathSection>? only, Map<String, GlobalKey>? heads}) {
  final p = ProgressService.instance;
  final boost = RewardsService.instance.boostActive && RewardsService.instance.xpMultiplier >= 2;
  final german = p.targetLang == AppLanguage.german;
  final out = <Widget>[];
  if (boost) out.add(const _BoostBanner());
  final finished = only == null ? p.finishedSections : const <PathSection>[];
  if (finished.isNotEmpty) out.add(_FinishedChip(finished));
  for (final sec in only ?? p.visibleSections) {
    out.add(_SectionHeader(sec));
    if (sec.comingSoon) {
      out.add(const _SoonTeaser());
      continue;
    }
    for (var si = 0; si < sec.stages.length; si++) {
      final st = sec.stages[si];
      final lek = st.lektion > 0 ? appLektionen.where((x) => x.n == st.lektion).firstOrNull : null;
      final firstOfLek = si == 0 || sec.stages[si - 1].lektion != st.lektion;
      final lastOfLek = si == sec.stages.length - 1 || sec.stages[si + 1].lektion != st.lektion;
      if (german && lek != null && firstOfLek) out.add(_LektionHeader(lek));
      out.add(heads == null ? _StageHeader(st) : KeyedSubtree(key: heads.putIfAbsent(st.id, GlobalKey.new), child: _StageHeader(st)));
      out.add(_StageGrid(st: st, currentKey: currentKey, boost: boost, lekTest: german && lastOfLek ? lek : null));
      // 🪙 پشتی ئەزموونا وانێ: پرسیارا دیاریێ
      if (german && lek != null && lastOfLek) out.add(ExamCoinNode(examId: 'lek_${lek.n}', section: lek.section));
      out.add(const SizedBox(height: 12));
    }
  }
  // 🔒 بەشێ داهاتی: دیار نابیت هەتا بەشێ نوکە ب دووماهی بهێت — تنێ ئەڤ کارتە
  if (only == null) {
    final a = p.activeSection, nx = p.nextSection;
    if (a != null && nx != null) out.add(_NextSectionCard(a, nx));
  }
  return out;
}

/// ✅ «بەشێن تەمامکری د پرۆفایلێ دا نە»
class _FinishedChip extends StatelessWidget {
  final List<PathSection> secs;
  const _FinishedChip(this.secs);
  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FinishedSectionScreen(secs.last))),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.green.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.green.withValues(alpha: 0.5)),
          ),
          child: Row(children: [
            const Text('✅', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tr(n, '«${secs.last.title(n)}» تەمام بوو 🎉 — نوکە د پرۆفایلا تە دایە', '„${secs.last.title(n)}“ geschafft 🎉 — jetzt in deinem Profil',
                    '“${secs.last.title(n)}” done 🎉 — now in your profile'),
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.fg, fontSize: 14),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.fg54),
          ]),
        ),
      ),
    );
  }
}

/// 🔒 کارتا بەشێ داهاتی ل دووماهیا بەشێ نوکە
class _NextSectionCard extends StatelessWidget {
  final PathSection cur, next;
  const _NextSectionCard(this.cur, this.next);
  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final total = cur.stages.length;
    final done = cur.stages.where(p.stagePassed).length;
    final left = total - done;
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.7), width: 2),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(switch (cur.n) { 1 => '🌱', 2 => '🌿', _ => '🌳' }, style: const TextStyle(fontSize: 34)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(n.direction == TextDirection.rtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, color: AppColors.goldText, size: 28),
          ),
          Stack(alignment: Alignment.bottomRight, children: [
            Opacity(opacity: 0.55, child: Text(switch (next.n) { 2 => '🌿', _ => '🌳' }, style: const TextStyle(fontSize: 34))),
            const Text('🔒', style: TextStyle(fontSize: 16)),
          ]),
        ]),
        const SizedBox(height: 10),
        Text(next.title(n), textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
        const SizedBox(height: 6),
        Text(
          next.comingSoon
              ? tr(n, '🔒 زوو دێ هێت', '🔒 Bald verfügbar', '🔒 Coming soon')
              : tr(
                  n,
                  'دەمێ تو هەمی قۆناغێن «${cur.title(n)}» ب دووماهی بینی، «${next.title(n)}» بۆ تە ڤەدبیت و «${cur.title(n)}» دچیتە د پرۆفایلا تە دا.',
                  'Wenn du alle Stufen von „${cur.title(n)}“ geschafft hast, öffnet sich „${next.title(n)}“ und „${cur.title(n)}“ wandert in dein Profil.',
                  'Finish every stage of “${cur.title(n)}” to open “${next.title(n)}”. “${cur.title(n)}” then moves to your profile.'),
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.fg70, height: 1.6, fontSize: 14),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 10,
            color: AppColors.gold,
            backgroundColor: AppColors.chip,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          left <= 0
              ? tr(n, 'تەمام! 🎉', 'Geschafft! 🎉', 'Done! 🎉')
              : tr(n, '${kuNum(left)} قۆناغ ماینە', 'Noch $left Stufen', '$left stages to go'),
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.goldText),
        ),
      ]),
    );
  }
}

/// 📚 بەشەکێ تەمامکری (ژ پرۆفایلێ): هەمی وانە بۆ دووبارەکرن و زێڕکرنێ
class FinishedSectionScreen extends StatefulWidget {
  final PathSection sec;
  const FinishedSectionScreen(this.sec, {super.key});
  @override
  State<FinishedSectionScreen> createState() => _FinishedSectionScreenState();
}

class _FinishedSectionScreenState extends State<FinishedSectionScreen> {
  final _key = GlobalKey();
  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final first = pathSections.where((s) => s.n > 0).firstOrNull;
    final secs = [
      if (widget.sec == first) ...pathSections.where((s) => s.n == 0),
      widget.sec,
    ];
    return Directionality(
      textDirection: n.direction,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.sec.title(n))),
        body: ListenableBuilder(
          listenable: p,
          builder: (ctx, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: buildPathItems(ctx, currentKey: _key, only: secs),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════ قۆناغ: دوو ستوون (وەکی خشتێن دیواری) ═══════════════════════
enum _Kind { lesson, review, exam }

class _Item {
  final _Kind kind;
  final PathLesson? lesson;
  const _Item(this.kind, [this.lesson]);
}

/// پەیڤێن قۆناغێن بەری ڤێ (بۆ بازنێ دووبارەکرنێ)
List<WordConcept> reviewConcepts(PathStage st) {
  final prev = pathStages.where((x) => x.gIndex < st.gIndex && x.section > 0).toList();
  if (prev.isEmpty) return const [];
  final rnd = Random();
  final recent = [for (final x in prev.reversed.take(2)) for (final l in x.lessons) ...l.concepts]..shuffle(rnd);
  final older = [for (final x in prev.reversed.skip(2)) for (final l in x.lessons) ...l.concepts]..shuffle(rnd);
  final out = <WordConcept>[...recent.take(older.isEmpty ? 9 : 6), ...older.take(3)];
  return out..shuffle(rnd);
}

/// 🧍 کاراکتەرێ فێرخوازی ل تەنشت وانەیا نوکە: بێهنێ ددەت و جار جار کەیفا خۆ دیار دکەت
class _PathBuddy extends StatefulWidget {
  const _PathBuddy();
  @override
  State<_PathBuddy> createState() => _PathBuddyState();
}

class _PathBuddyState extends State<_PathBuddy> {
  bool joy = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  /// هەر ٤ چرکەیان کەیفەک (١٫٦ چ)
  void _arm() => _t = Timer(Duration(milliseconds: joy ? 1600 : 4000), () {
        if (!mounted) return;
        setState(() => joy = !joy);
        _arm();
      });

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: LiveChar(char: MascotChar.forUser(), pose: joy ? 'happy_full' : 'full', shadow: true),
      );
}

class _StageGrid extends StatelessWidget {
  final PathStage st;
  final GlobalKey currentKey;
  final bool boost;
  final LektionInfo? lekTest;
  const _StageGrid({required this.st, required this.currentKey, required this.boost, this.lekTest});

  List<_Item> _items() {
    final items = [for (final l in st.lessons) _Item(_Kind.lesson, l)];
    // 🔁 بازنا دووبارەکرنێ: د ناڤەڕاستا قۆناغێ دا (ژ قۆناغا دووێ ڤە)
    if (st.section > 0 && pathStages.any((x) => x.gIndex < st.gIndex && x.section > 0)) {
      items.insert((st.lessons.length / 2).ceil(), const _Item(_Kind.review));
    }
    // 🏁 بازنا ئەزموونێ: دووماهیا قۆناغێ
    if (st.section > 0) items.add(const _Item(_Kind.exam));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final cur = p.currentLesson;
    final items = _items();
    final unlocked = p.stageUnlocked(st);
    final stageDone = p.stagePassed(st);
    final rtl = n.direction == TextDirection.rtl;
    return LayoutBuilder(builder: (ctx, cons) {
      final w = cons.maxWidth;
      final size = min(w * 0.40, 150.0);
      final step = size * 0.66;
      // جهێ بالۆنا «دەستپێبکە» تنێ ئەگەر وانەیا ئێکێ یا نوکە بیت
      final firstCur = items.isNotEmpty && items.first.kind == _Kind.lesson && items.first.lesson == cur;
      final top = firstCur ? 46.0 : 8.0;
      double cx(int i) => w * ((i.isEven == rtl) ? 0.72 : 0.28);
      double cy(int i) => top + i * step + size / 2 - ShapePainter.lipH / 2;
      final h = top + (items.length - 1) * step + size + 8;
      // چەند ژ سەری تەمام بوون (بۆ رەنگێ هێلێ)
      var doneUpTo = -1;
      for (var i = 0; i < items.length; i++) {
        if (_done(items[i], p)) {
          doneUpTo = i;
        } else {
          break;
        }
      }
      // هەر پارچەیەک: ٠ نە · ١ تەمام (وانا بەری وێ تەمام بوو) · ٢ زێڕ (هەردوو لایان زێڕ)
      final seg = [
        for (var i = 0; i < items.length - 1; i++)
          i > doneUpTo ? 0 : (_gold(items[i], p) && _gold(items[i + 1], p) ? 2 : 1),
      ];
      // ✨ وانە نوکە تەمام بوو ➔ هێلا وێ بەرەڤ وانا داهاتی درێژ دبیت
      final jd = PathFx.justDone;
      final drawSeg = jd == null ? -1 : items.indexWhere((x) => x.kind == _Kind.lesson && x.lesson!.id == jd);
      final children = <Widget>[
        Positioned.fill(
          child: _PathLinks(
            points: [for (var i = 0; i < items.length; i++) Offset(cx(i), cy(i))],
            seg: seg,
            color: boost && unlocked ? const Color(0xFFE0405E) : st.color,
            faded: !unlocked,
            boost: boost && unlocked,
            drawSeg: drawSeg >= 0 && drawSeg < items.length - 1 ? drawSeg : -1,
            drawKey: jd == null ? '' : 'd_$jd',
          ),
        ),
      ];
      // 🖼️ خەملاندن: وێنەیێن بابەتی ل لایێ ڤالا یێ رێکێ + کاراکتەر ل تەنشت وانەیا نوکە
      final curIdx = items.indexWhere((x) => x.kind == _Kind.lesson && x.lesson == cur);
      final pics = _stagePics(st).skip(1).toList();
      var pk = 0;
      for (var i = 0; i < items.length; i++) {
        final ox = i.isEven == rtl ? 0.17 : 0.83; // لایێ دی
        final y = cy(i);
        if (i == curIdx && unlocked) {
          // وانەیا ئێکێ: جه مەزنە ➔ کاراکتەرێ مەزن؛ یان د ناڤبەرا دوو گرێیان دا یێ بچووکتر
          final hh = size * (i == 0 ? 0.98 : 0.66);
          final x = i == 0 ? w * ox : (ox < 0.5 ? hh * 0.34 : w - hh * 0.34);
          children.add(Positioned(
            left: x - hh * 0.5,
            width: hh,
            top: y - hh * (i == 0 ? 0.62 : 0.55),
            height: hh,
            child: const IgnorePointer(child: _PathBuddy()),
          ));
        } else if (i > 0 && i < items.length - 1 && (i - 1) % 2 == 0 && pk < pics.length && (curIdx < 0 || (i - curIdx).abs() > 1)) {
          final ps = size * 0.46;
          children.add(Positioned(
            left: w * ox - ps / 2,
            top: y - ps / 2,
            width: ps,
            height: ps,
            child: IgnorePointer(
              child: Opacity(
                opacity: unlocked ? 0.95 : 0.45,
                child: Transform.rotate(angle: i % 4 == 1 ? -0.10 : 0.10, child: ConceptPic(pics[pk++], size: ps)),
              ),
            ),
          ));
        }
      }
      for (var i = 0; i < items.length; i++) {
        final it = items[i];
        final left = cx(i) - size / 2, topY = top + i * step;
        Widget node;
        var isCur = false;
        String? bubble;
        switch (it.kind) {
          case _Kind.lesson:
            final l = it.lesson!;
            final lu = p.lessonUnlocked(l);
            final done = p.lessonDone(l);
            final gold = p.lessonGold(l);
            isCur = cur == l;
            final skipped = p.lessonSkipped(l) && !isCur;
            if (skipped) bubble = '\u2066${kuNum(p.coursesDone(l))}/${kuNum(l.courses)}\u2069'; // هێشتا نەخواندی
            if (isCur) bubble = p.coursesDone(l) == 0 ? tr(n, 'دەستپێبکە', 'START', 'START') : '${kuNum(p.coursesDone(l))}/${kuNum(l.courses)}';
            node = PathNodeView(
              sides: l.courses,
              filled: p.coursesDone(l),
              state: gold ? NodeState.gold : (done ? NodeState.done : (lu ? NodeState.open : NodeState.locked)),
              color: st.color,
              current: isCur,
              boost: boost && lu && !gold,
              size: size,
              drawIn: PathFx.justDone == l.id,
              icon: skipped ? Icons.fast_forward_rounded : (l.isAlphabet ? Icons.abc_rounded : Icons.star_rounded),
              onTap: () => _tapLesson(context, l),
            );
          case _Kind.review:
            final open = unlocked && p.lessonPassed(st.lessons[(st.lessons.length / 2).ceil() - 1]);
            final done = p.reviewDone(st);
            node = PathNodeView(
              sides: 0,
              filled: done ? 1 : 0,
              state: done ? NodeState.done : (open ? NodeState.open : NodeState.locked),
              color: _darken(st.color, 0.12),
              size: size * 0.86,
              icon: Icons.replay_rounded,
              onTap: () => !proGate(context, stageFree(st)) ? null : (open ? _openReview(context, st) : _lockedTip(context, n)),
            );
          case _Kind.exam:
            final id = lekTest != null ? 'lek_${lekTest!.n}' : 'st_${st.id}';
            final best = p.examBest(id);
            final state = !stageDone
                ? NodeState.locked
                : (best != null && best >= 90 ? NodeState.gold : (best != null && best >= 60 ? NodeState.done : NodeState.open));
            node = PathNodeView(
              sides: 0,
              filled: best == null ? 0 : 1,
              state: state,
              color: _darken(st.color, 0.22),
              size: size * 0.92,
              icon: Icons.flag_rounded,
              onTap: () => !proGate(context, stageFree(st)) ? null : (stageDone ? _openExam(context, st, lekTest) : _lockedTip(context, n, exam: true)),
            );
            if (best != null) bubble = '$best%';
        }
        final ns = it.kind == _Kind.lesson ? size : size * (it.kind == _Kind.exam ? 0.92 : 0.86);
        children.add(Positioned(
          left: cx(i) - ns / 2,
          top: topY + (size - ns) / 2,
          width: ns,
          height: ns,
          child: isCur ? KeyedSubtree(key: currentKey, child: node) : node,
        ));
        if (bubble != null) {
          children.add(Positioned(
            left: left - 30,
            width: size + 60,
            top: it.kind == _Kind.lesson && !isCur ? topY : topY - (isCur ? 44 : 30) + (size - ns) / 2,
            child: Center(
              child: isCur
                  ? _StartBubble(color: boost ? _maroon : st.color, label: bubble)
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(11), border: Border.all(color: st.color.withValues(alpha: .8), width: 1.3)),
                      child: Text(bubble, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.fg)),
                    ),
            ),
          ));
        }
      }
      // 🎨 رۆناهیێن نەرم ب رەنگێ قۆناغێ ل پشت رێکێ (بێ لێڤ)
      final glows = max(1, (h / w).round());
      return SizedBox(
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var k = 0; k < glows; k++)
            Positioned(
              left: -w * .1,
              width: w * 1.2,
              top: h * (k + .5) / glows - w * .6,
              height: w * 1.2,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      st.color.withValues(alpha: unlocked ? (AppColors.dark ? 0.24 : 0.18) : 0.09),
                      st.color.withValues(alpha: unlocked ? (AppColors.dark ? 0.09 : 0.07) : 0.03),
                      st.color.withValues(alpha: 0),
                    ], stops: const [0, .55, 1]),
                  ),
                ),
              ),
            ),
          ...children,
        ]),
      );
    });
  }

  bool _gold(_Item it, ProgressService p) => switch (it.kind) {
        _Kind.lesson => p.lessonGold(it.lesson!),
        _Kind.review => p.reviewDone(st) && p.stageGold(st),
        _Kind.exam => (p.examBest(lekTest != null ? 'lek_${lekTest!.n}' : 'st_${st.id}') ?? 0) >= 90,
      };

  bool _done(_Item it, ProgressService p) => switch (it.kind) {
        _Kind.lesson => p.lessonPassed(it.lesson!),
        _Kind.review => p.reviewDone(st),
        _Kind.exam => (p.examBest(lekTest != null ? 'lek_${lekTest!.n}' : 'st_${st.id}') ?? 0) >= 60,
      };
}

/// 🛤️ هێلێن دناڤبەرا وانەیان:
/// - تەمامکری ➔ لوولەکا رەنگین ب رۆناهی و خالێن بچووک
/// - زێڕ ➔ زێڕ ب بریسکەکا کو ب سەر دا دچیت
/// - هێشتا نە ➔ خالێن کال
/// - وانە تەمام بوو ➔ هێل ب ئەنیمەیشن درێژ دبیت بۆ وانا داهاتی
/// - ×٢/×٣/×٤ ➔ گەب و بریسی ب ناڤ هێلێ دا دچن ⚡
class _PathLinks extends StatefulWidget {
  final List<Offset> points;
  final List<int> seg; // بۆ هەر پارچەیەکێ: ٠ نە · ١ تەمام · ٢ زێڕ
  final Color color;
  final bool faded, boost;
  final int drawSeg; // پارچا کو نوکە درێژ دبیت (-1 = چ)
  final String drawKey;
  const _PathLinks({
    required this.points,
    required this.seg,
    required this.color,
    required this.faded,
    required this.boost,
    this.drawSeg = -1,
    this.drawKey = '',
  });

  @override
  State<_PathLinks> createState() => _PathLinksState();
}

class _PathLinksState extends State<_PathLinks> with TickerProviderStateMixin {
  static final Set<String> _drawn = {};
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300), value: 1);

  bool get _animated => widget.boost || widget.seg.contains(2);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _PathLinks old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (_animated && !_loop.isAnimating) _loop.repeat();
    if (!_animated && _loop.isAnimating) _loop.stop();
    if (widget.drawSeg >= 0 && widget.drawKey.isNotEmpty && _drawn.add(widget.drawKey)) {
      _draw.value = 0;
      // پشتی ئەنیمەیشنا شێوەی (ئەلقە) هێل درێژ دبیت
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) _draw.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          painter: _LinkPainter(
            points: widget.points,
            seg: widget.seg,
            color: widget.color,
            faded: widget.faded,
            boost: widget.boost,
            drawSeg: widget.drawSeg,
            loop: _loop,
            draw: _draw,
          ),
        ),
      );
}

class _LinkPainter extends CustomPainter {
  final List<Offset> points;
  final List<int> seg;
  final Color color;
  final bool faded, boost;
  final int drawSeg;
  final Animation<double> loop, draw;
  _LinkPainter({
    required this.points,
    required this.seg,
    required this.color,
    required this.faded,
    required this.boost,
    required this.drawSeg,
    required this.loop,
    required this.draw,
  }) : super(repaint: Listenable.merge([loop, draw]));

  static const _goldA = Color(0xFFFFE9A3), _goldB = Color(0xFFF2B630), _goldC = Color(0xFFB9800E);

  Path _segPath(int i) {
    final p0 = points[i], p1 = points[i + 1];
    final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
    return Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p0.dx, mid.dy, mid.dx, mid.dy)
      ..quadraticBezierTo(p1.dx, mid.dy, p1.dx, p1.dy);
  }

  /// پارچەیەک ژ هێلێ [a..b] (0..1)
  Path _sub(Path p, double a, double b) {
    final out = Path();
    for (final m in p.computeMetrics()) {
      out.addPath(m.extractPath(m.length * a.clamp(0, 1), m.length * b.clamp(0, 1)), Offset.zero);
    }
    return out;
  }

  void _tube(Canvas canvas, Path path, List<Color> grad, Color glow, Rect bounds) {
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round
          ..color = glow.withValues(alpha: AppColors.dark ? 0.28 : 0.20)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
    // لێڤا تاری (کویراتی)
    canvas.drawPath(
        path.shift(const Offset(0, 2.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..color = _darken(grad.last, 0.25));
    canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: grad).createShader(bounds));
    // رۆناهیا ناڤەڕاستێ
    canvas.drawPath(
        path.shift(const Offset(0, -1.6)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.42));
  }

  /// خالێن بچووک ل سەر هێلێ (وەکی موورکان)
  void _beads(Canvas canvas, Path path, Color c, double gap, double r) {
    final pt = Paint()..color = c;
    for (final m in path.computeMetrics()) {
      for (var d = gap / 2; d < m.length; d += gap) {
        final t = m.getTangentForOffset(d);
        if (t != null) canvas.drawCircle(t.position, r, pt);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final bounds = Offset.zero & size;
    final lit = color;
    for (var i = 0; i < points.length - 1; i++) {
      final path = _segPath(i);
      final state = i < seg.length ? seg[i] : 0;
      // ١) بنەڕەت: خالێن کال (هەمی پارچە)
      _beads(canvas, path, (AppColors.dark ? Colors.white : Colors.black).withValues(alpha: faded ? 0.10 : 0.17), 16, 3.2);
      if (state == 0) continue;
      final shown = i == drawSeg ? Curves.easeInOutCubic.transform(draw.value) : 1.0;
      if (shown <= 0) continue;
      final part = shown >= 1 ? path : _sub(path, 0, shown);
      if (state == 2) {
        _tube(canvas, part, const [_goldA, _goldB, _goldC], const Color(0xFFFFC23D), bounds);
        _beads(canvas, part, Colors.white.withValues(alpha: 0.55), 22, 1.6);
        // ✨ بریسکا زێڕی کو ب سەر هێلێ دا دچیت
        final t = (loop.value + i * 0.23) % 1.0;
        final shine = _sub(path, t - 0.12, t);
        canvas.drawPath(
            shine,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..strokeCap = StrokeCap.round
              ..color = Colors.white.withValues(alpha: 0.75)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5));
      } else {
        _tube(canvas, part, [Color.lerp(lit, Colors.white, 0.25)!, lit, _darken(lit, 0.12)], lit, bounds);
        _beads(canvas, part, Colors.white.withValues(alpha: 0.38), 22, 1.6);
      }
      // 🔵 سەرێ هێلێ دەمێ درێژ دبیت (گۆگەکا رۆهن)
      if (i == drawSeg && shown < 1) {
        for (final m in part.computeMetrics()) {
          final t = m.getTangentForOffset(m.length);
          if (t == null) continue;
          canvas.drawCircle(t.position, 11, Paint()..color = (state == 2 ? _goldB : lit).withValues(alpha: 0.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
          canvas.drawCircle(t.position, 5.5, Paint()..color = Colors.white);
        }
      }
    }
    if (boost && !faded) _lightning(canvas);
  }

  /// ⚡ گەب و بریسی: دوو برووسک ب ناڤ هێلێ دا دچن
  void _lightning(Canvas canvas) {
    final full = Path();
    var last = 0;
    for (var i = 0; i < seg.length; i++) {
      if (seg[i] > 0) last = i;
    }
    for (var i = 0; i <= last && i < points.length - 1; i++) {
      full.addPath(_segPath(i), Offset.zero);
    }
    final metrics = full.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final total = metrics.fold<double>(0, (a, m) => a + m.length);
    if (total <= 0) return;
    ui.Tangent? at(double d) {
      for (final m in metrics) {
        if (d <= m.length) return m.getTangentForOffset(d);
        d -= m.length;
      }
      return metrics.last.getTangentForOffset(metrics.last.length);
    }

    for (var b = 0; b < 2; b++) {
      final head = ((loop.value + b * 0.5) % 1.0) * total;
      const len = 70.0;
      final pts = <Offset>[];
      final seed = (loop.value * 40).floor() + b * 7; // شکلێ برووسکێ هەر چەند فرەیمان دگوهۆڕیت
      for (var k = 0; k <= 8; k++) {
        final d = (head - len + len * k / 8).clamp(0.0, total);
        final t = at(d);
        if (t == null) continue;
        final nrm = Offset(-t.vector.dy, t.vector.dx);
        final j = (k == 0 || k == 8) ? 0.0 : (((seed * 31 + k * 17) % 13) - 6.0);
        pts.add(t.position + nrm * j);
      }
      if (pts.length < 2) continue;
      final bolt = Path()..addPolygon(pts, false);
      canvas.drawPath(
          bolt,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 9
            ..strokeJoin = StrokeJoin.round
            ..color = const Color(0xFFFFE066).withValues(alpha: 0.55)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawPath(
          bolt,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeJoin = StrokeJoin.round
            ..color = const Color(0xFFFFF7C2));
      canvas.drawPath(
          bolt,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = Colors.white);
      // چرووسک ل سەرێ برووسکێ
      final tip = pts.last;
      canvas.drawCircle(tip, 7, Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      for (var k = 0; k < 3; k++) {
        final ang = (seed + k * 2.1) % (2 * pi);
        canvas.drawLine(tip, tip + Offset(cos(ang), sin(ang)) * 9,
            Paint()..color = Colors.white.withValues(alpha: 0.8)..strokeWidth = 1.4..strokeCap = StrokeCap.round);
      }
    }
  }

  @override
  bool shouldRepaint(_LinkPainter o) =>
      o.color != color || o.faded != faded || o.boost != boost || o.drawSeg != drawSeg || o.points.length != points.length || o.seg.join() != seg.join();
}

void _lockedTip(BuildContext context, AppLanguage n, {bool exam = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(exam
          ? tr(n, 'پێشی هەمی وانەیێن ڤێ قۆناغێ تەمام بکە، پاشی ئەزموون ڤەدبیت 🔒', 'Erst alle Lektionen dieser Stufe 🔒',
              'Finish all lessons of this stage first 🔒')
          : tr(n, 'پێشی وانەیێن بەری ڤێ تەمام بکە 🔒', 'Erst die Lektionen davor 🔒', 'Finish the lessons before first 🔒'))));
}

/// 🔁 دووبارەکرنا قۆناغێن بەری
void _openReview(BuildContext context, PathStage st) {
  final p = ProgressService.instance;
  final cs = reviewConcepts(st);
  if (cs.isEmpty || !heartGate(context)) return;
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => InteractiveLessonScreen(
        unit: null,
        concepts: cs,
        countUnit: false,
        redo: p.reviewDone(st),
        onDone: (_) => p.markReview(st),
        pronounTier: pronounTier(max(1, stageNumber(st))),
        pronounCount: 3,
      ),
    ),
  );
}

/// 🏁 ئەزموونا قۆناغێ (یان ئەزموونا وانێ ل دووماهیا وانەکا پەرتووکێ)
void _openExam(BuildContext context, PathStage st, LektionInfo? lek) {
  final p = ProgressService.instance;
  if (lek != null) {
    openLektionTest(context, lek);
    return;
  }
  if (!heartGate(context)) return;
  final all = [for (final l in st.lessons) ...l.concepts]..shuffle();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => InteractiveLessonScreen(
        unit: st.lessons.first.unit,
        concepts: all.take(8).toList(),
        countUnit: false,
        hard: true,
        redo: p.examBest('st_${st.id}') != null,
        onDone: (pct) => p.saveExam('st_${st.id}', pct),
        pronounTier: pronounTier(max(1, stageNumber(st))),
        pronounCount: 3,
      ),
    ),
  );
}

void _tapLesson(BuildContext context, PathLesson l) {
  if (!proGate(context, stageFree(l.stage))) return;
  final p = ProgressService.instance;
  final st = l.stage;
  if (!p.stageUnlocked(st) || !p.lessonUnlocked(l)) {
    openJump(context, l);
    return;
  }
  openLessonSheet(context, l);
}

/// ⤴️ بازدان: پێشی تاقیکرنەکا زەحمەت و جوراوجور؛ ٨٠٪+ ➔ وانەیێن د ناڤبەرێ دا ڤەدبن (ب نیشانا «نەخواندی») و ژ [to] بەردەوام دبیت.
/// ئەگەر بتنێ کۆرسەک مابیت ➔ بازدان پێدڤی نینە.
void openJump(BuildContext context, PathLesson to) {
  if (!proGate(context, stageFree(to.stage))) return;
  final p = ProgressService.instance;
  final n = p.nativeLang;
  final skip = p.jumpLessons(to);
  if (skip.isEmpty) return openLessonSheet(context, to);
  final left = skip.fold<int>(0, (a, l) => a + l.courses - p.coursesDone(l));
  void info(String emoji, String title, String body, {required String go, required VoidCallback onGo}) => showDialog(
        context: context,
        builder: (ctx) => Directionality(
          textDirection: n.direction,
          child: Dialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: BorderSide(color: to.stage.color.withValues(alpha: .7), width: 2)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(child: EmojiPic(emoji, size: 72)),
                const SizedBox(height: 12),
                Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.fg, height: 1.4)),
                const SizedBox(height: 8),
                Text(body, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.7, color: AppColors.fg70)),
                const SizedBox(height: 18),
                BigButton(
                    label: go,
                    color: AppColors.green,
                    onPressed: () {
                      Navigator.pop(ctx);
                      onGo();
                    }),
                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr(n, 'پاشی', 'Später', 'Later'), style: TextStyle(color: AppColors.fg54, fontSize: 15.5))),
              ]),
            ),
          ),
        ),
      );
  if (left <= 1) {
    info(
        '💪',
        tr(n, 'بتنێ کۆرسەک ماینە!', 'Nur noch ein Kurs!', 'Only one course left!'),
        tr(n, 'بازدان پێدڤی نینە. ڤێ کۆرسێ تەمام بکە، پاشی ئەڤ وانە ب خۆ ڤەدبیت.', 'Kein Sprung nötig: Beende diesen Kurs, dann öffnet sich die Lektion von selbst.',
            'No need to jump. Finish this course and the lesson opens by itself.'),
        go: tr(n, 'تەمام بکە', 'Beenden', 'Finish it'),
        onGo: () => openLessonSheet(context, skip.first));
    return;
  }
  // پەیڤێن هەمی وانەیێن بازدای: ژ هەر وانەیەکێ ب رێز، دا هەمی بابەت بهێنە پرسیارکرن
  final lists = [for (final l in skip) [...l.concepts]..shuffle()];
  final pool = <WordConcept>[];
  for (var k = 0; pool.length < 24 && lists.any((x) => x.length > k); k++) {
    for (final x in lists) {
      if (k < x.length && pool.length < 24 && !pool.any((c) => c.id == x[k].id)) pool.add(x[k]);
    }
  }
  final count = (12 + skip.length).clamp(15, 24);
  info(
      '🚀',
      tr(n, 'بازدان بۆ قۆناغا ${kuNum(to.stage.no)}', 'Zu Stufe ${to.stage.no} springen', 'Jump to stage ${to.stage.no}'),
      tr(
          n,
          'پێشی تاقیکرنەکا زەحمەت: نێزیکی ${kuNum(count)} پرسیارێن جوراوجور ژ وان ${kuNum(skip.length)} وانەیێن تو دێ ب سەر دا بازدەی.\n\nئەگەر تە ٨٠٪ یان پتر ئینا، ئەو وانە هەمی ڤەدبن و تو ژ ڤێرێ بەردەوام دبی. دل ناچن. ❤️',
          'Zuerst ein schwerer Test: etwa $count gemischte Fragen aus den ${skip.length} Lektionen, die du überspringst.\n\nMit 80 % oder mehr öffnen sich alle, und du machst hier weiter. Es kostet keine Herzen. ❤️',
          'First a hard test: about $count mixed questions from the ${skip.length} lessons you skip.\n\nWith 80% or more they all open and you continue from here. It costs no hearts. ❤️'),
      go: tr(n, 'دەست ب تاقیکرنێ بکە', 'Test starten', 'Start the test'),
      onGo: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InteractiveLessonScreen(
                unit: null,
                concepts: pool.take(count).toList(),
                countUnit: false,
                hard: true,
                redo: true,
                jumpTest: true,
                maxQuestions: count,
                onDone: (pct) {
                  if (pct >= 80) p.jumpPass(to);
                  PathFx.pendingJump = (to.id, pct);
                },
              ),
            ),
          ));
}

String _secName(int s, AppLanguage n) => tr(n, 'بەشا ${kuNum(s)}', 'Teil $s', 'Section $s');

class _StartBubble extends StatefulWidget {
  final Color color;
  final String label;
  const _StartBubble({required this.color, required this.label});
  @override
  State<_StartBubble> createState() => _StartBubbleState();
}

class _StartBubbleState extends State<_StartBubble> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, child) => Transform.translate(offset: Offset(0, -4 * Curves.easeInOut.transform(c.value)), child: child),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.dark ? AppColors.chip : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.fg12, width: 2),
          ),
          child: Text(widget.label, style: TextStyle(color: widget.color, fontWeight: FontWeight.w900, fontSize: 14)),
        ),
        CustomPaint(size: const Size(14, 7), painter: _Tri(AppColors.dark ? AppColors.chip : Colors.white)),
      ]),
    );
  }
}

class _Tri extends CustomPainter {
  final Color c;
  _Tri(this.c);
  @override
  void paint(Canvas canvas, Size s) =>
      canvas.drawPath(Path()..addPolygon([Offset.zero, Offset(s.width, 0), Offset(s.width / 2, s.height)], true), Paint()..color = c);
  @override
  bool shouldRepaint(_Tri o) => o.c != c;
}

class _SectionHeader extends StatelessWidget {
  final PathSection sec;
  const _SectionHeader(this.sec);
  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final total = sec.stages.length;
    final done = sec.stages.where(p.stageDone).length;
    final gold = total > 0 && sec.stages.every(p.stageGold);
    final color = switch (sec.n) { 0 => const Color(0xFFE9A21B), 1 => const Color(0xFF2FA84A), 2 => const Color(0xFF2B74F0), _ => const Color(0xFF9345E8) };
    final card = GlowCard(
      margin: const EdgeInsets.only(top: 18, bottom: 16),
      padding: const EdgeInsets.all(16),
      radius: 22,
      vivid: !AppColors.dark || gold,
      color: sec.comingSoon ? const Color(0xFF5B6B8C) : (gold ? const Color(0xFFF0B02A) : color),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${sec.title(n)}${gold ? '  👑' : ''}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            if (sec.comingSoon)
              Text(tr(n, '🔒 زوو دێ هێت', '🔒 Bald verfügbar', '🔒 Coming soon'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : done / total,
                  minHeight: 11,
                  color: const Color(0xFFFFC72E),
                  backgroundColor: Colors.black.withValues(alpha: .38),
                ),
              ),
              const SizedBox(height: 6),
              Text(tr(n, '${kuNum(done)} / ${kuNum(total)} قۆناغ', '$done / $total Stufen', '$done / $total stages'),
                  style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ]),
        ),
        const SizedBox(width: 10),
        Column(children: [
          EmojiPic(switch (sec.n) { 0 => '🔤', 1 => '🌱', 2 => '🌿', _ => '🌳' }, size: 50),
          const SizedBox(height: 6),
          Material(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanScreen())),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Text(tr(n, 'پلان', 'Plan', 'Plan'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
              ),
            ),
          ),
        ]),
      ]),
    );
    return gold ? _GoldShine(radius: 22, margin: const EdgeInsets.only(top: 18, bottom: 16), child: card) : card;
  }
}

class _SoonTeaser extends StatelessWidget {
  const _SoonTeaser();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Opacity(
        opacity: 0.55,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final k in [3, 4, 5, 6])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: IgnorePointer(child: PathNodeView(sides: k, filled: 0, state: NodeState.locked, color: Colors.grey, size: 64)),
            ),
        ]),
      ),
    );
  }
}

/// 🖼️ وێنەیێن ڤێ قۆناغێ (3D) — بۆ سەرێ قۆناغێ و خەملاندنا رێکێ (بێ دووبارە)
List<WordConcept> _stagePics(PathStage st) {
  final seen = <String>{};
  final out = <WordConcept>[];
  for (final strict in [true, false]) {
    for (final l in st.lessons) {
      for (final c in l.concepts) {
        final k = picName(c) ?? EmojiPic.assetOf(c.emoji);
        if (k == null || (strict && !hasPic(c) && !picturable(c)) || !seen.add(k)) continue;
        out.add(c);
      }
    }
  }
  return out;
}

class _StageHeader extends StatelessWidget {
  final PathStage st;
  const _StageHeader(this.st);
  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final gold = p.stageGold(st);
    final unlocked = p.stageUnlocked(st);
    final done = p.stageDone(st);
    final g = st.grammarUnit;
    final pic = _stagePics(st).firstOrNull;
    final nDone = st.lessons.where(p.lessonDone).length, nAll = st.lessons.length;
    final titles = st.title(n).split(' · ');
    final box = GlowCard(
        margin: const EdgeInsets.only(top: 10, bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        radius: 22,
        vivid: true,
        glow: unlocked ? 1.3 : .5,
        color: gold ? const Color(0xFFF2B630) : HSLColor.fromColor(st.color).withSaturation((HSLColor.fromColor(st.color).saturation * 1.35).clamp(0, 1)).toColor(),
        child: Row(children: [
          if (pic != null) ...[ConceptPic(pic, size: 62), const SizedBox(width: 12)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                st.section == 0
                    ? tr(n, 'ئەلفوبێ · ${kuNum(st.no)}', 'Alphabet · ${st.no}', 'Alphabet · ${st.no}')
                    : '${_secName(st.section, n)} · ${tr(n, 'قۆناغا ${kuNum(st.no)}', 'Stufe ${st.no}', 'Stage ${st.no}')}${gold ? '  🏅' : (done ? '  ✅' : '')}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.82), fontSize: 12.5, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              for (final t in titles.take(2))
                Text(t, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, height: 1.4)),
              if (unlocked) ...[
                const SizedBox(height: 7),
                Row(children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: nAll == 0 ? 0 : nDone / nAll),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) =>
                            LinearProgressIndicator(value: v, minHeight: 9, color: Colors.white, backgroundColor: Colors.black.withValues(alpha: 0.22)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('\u2066${kuNum(nDone)}/${kuNum(nAll)}\u2069',
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900)),
                ]),
              ],
            ]),
          ),
          const SizedBox(width: 10),
          if (!stageFree(st))
            const ProBadge(size: 15)
          else if (!unlocked && st.section > 0)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => openJump(context, st.lessons.first),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Text(tr(n, '⤴️ بازدان', '⤴️ Springen', '⤴️ Jump'), style: TextStyle(color: _darken(st.color, .35), fontSize: 14, fontWeight: FontWeight.w900)),
              ),
            )
          else if (g != null)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showGrammarCard(context, g),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
                child: const EmojiPic('📘', size: 28),
              ),
            )
          else if (st.lessons.first.isAlphabet)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => LetterCardsScreen.open(context, st.lessons.first.unit),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(12)),
                child: const EmojiPic('🔤', size: 28),
              ),
            ),
        ]),
      );
    return Opacity(
      opacity: unlocked ? 1 : 0.78,
      // 🏅 قۆناغا زێڕ: بریسکەک ب سەر دا دچیت و چرووسک
      child: gold ? _GoldShine(radius: 22, margin: const EdgeInsets.only(top: 10, bottom: 10), child: box) : box,
    );
  }
}

/// ✨ بریسکا زێڕی (بۆ قۆناغ و بەشێن زێڕ)
class _GoldShine extends StatefulWidget {
  final Widget child;
  final double radius;
  final EdgeInsets margin;
  const _GoldShine({required this.child, this.radius = 18, this.margin = EdgeInsets.zero});
  @override
  State<_GoldShine> createState() => _GoldShineState();
}

class _GoldShineState extends State<_GoldShine> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: Padding(
              padding: widget.margin,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: AnimatedBuilder(animation: _c, builder: (_, __) => CustomPaint(painter: _ShinePainter(_c.value))),
              ),
            ),
          ),
        ),
      ]);
}

class _ShinePainter extends CustomPainter {
  final double t;
  _ShinePainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    // تیشکا خوار ب سەر دا دچیت (ل ٤٥٪ ێ دەمی، پاشی بێهنڤەدان)
    final k = (t / 0.45).clamp(0.0, 1.0);
    if (k < 1) {
      final x = -size.width * 0.4 + k * size.width * 1.8;
      final r = Rect.fromLTWH(x - 60, 0, 120, size.height);
      canvas.save();
      canvas.translate(r.center.dx, r.center.dy);
      canvas.skew(-0.5, 0);
      canvas.translate(-r.center.dx, -r.center.dy);
      canvas.drawRect(
          r,
          Paint()
            ..shader = LinearGradient(colors: [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.55),
              Colors.white.withValues(alpha: 0),
            ]).createShader(r));
      canvas.restore();
    }
    // ✦ چرووسک
    for (var i = 0; i < 4; i++) {
      final ph = (t * 2 + i * 0.27) % 1.0;
      final a = sin(ph * pi);
      final c = Offset(size.width * (0.12 + 0.25 * i), size.height * (i.isEven ? 0.25 : 0.72));
      final r = 2 + 4 * a;
      final pnt = Paint()..color = Colors.white.withValues(alpha: 0.85 * a);
      final star = Path()
        ..moveTo(c.dx, c.dy - r * 1.8)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r * 1.8, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r * 1.8)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r * 1.8, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r * 1.8);
      canvas.drawPath(star, pnt);
    }
  }

  @override
  bool shouldRepaint(_ShinePainter o) => o.t != t;
}

class _LektionHeader extends StatelessWidget {
  final LektionInfo lek;
  const _LektionHeader(this.lek);
  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    final title = switch (n) { AppLanguage.badini => lek.titleKu, AppLanguage.german => lek.titleDe, AppLanguage.english => lek.titleEn };
    return Container(
      margin: const EdgeInsets.only(top: 10, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.fg12, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const EmojiPic('📖', size: 26),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title, style: TextStyle(fontFamily: 'Sarchia', fontSize: 16, color: AppColors.fg, fontWeight: FontWeight.bold)),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _lekBtn('💬', tr(n, 'دیالۆگ', 'Dialog', 'Dialogue'), () => proGate(context, pathStages.where((s) => s.lektion == lek.n).every(stageFree)) ? Navigator.push(context, MaterialPageRoute(builder: (_) => DialogScreen(lektion: lek))) : null)),
          const SizedBox(width: 10),
          Expanded(child: _lekBtn('📘', tr(n, 'رێزمان', 'Grammatik', 'Grammar'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => GrammarLektionScreen(n: lek.n))))),
        ]),
      ]),
    );
  }

  Widget _lekBtn(String emoji, String label, VoidCallback onTap) => Pressable(
        onTap: onTap,
        face: AppColors.cardAlt,
        lip: AppColors.optionLip,
        border: AppColors.fg12,
        radius: 14,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          EmojiPic(emoji, size: 24),
          const SizedBox(width: 8),
          Flexible(child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.fg))),
        ]),
      );
}

/// ⚡ بووست چالاکە ➔ بانەرا سۆرێ مەیی ب دەمژمێرێ
class _BoostBanner extends StatefulWidget {
  const _BoostBanner();
  @override
  State<_BoostBanner> createState() => _BoostBannerState();
}

class _BoostBannerState extends State<_BoostBanner> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = RewardsService.instance;
    final n = ProgressService.instance.nativeLang;
    final left = r.boostLeft;
    return GlowCard(
      margin: const EdgeInsets.only(bottom: 10, top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      color: const Color(0xFFE01E2B),
      color2: const Color(0xFF9E0B16),
      vivid: true,
      glow: 1.5,
      child: Row(children: [
        const EmojiPic('⚡', size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Text(tr(n, 'XP ×${kuNum(r.xpMultiplier)} چالاکە!', 'XP ×${r.xpMultiplier} aktiv!', 'XP ×${r.xpMultiplier} active!'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        ),
        Text('${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}',
            textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(width: 10),
        const EmojiPic('⏱️', size: 36),
      ]),
    );
  }
}

// ═══════════════════════ ئاهەنگ: زێڕ / قۆناغ تەمام ═══════════════════════
Future<void> maybeCelebratePath(BuildContext context) async {
  final p = ProgressService.instance;
  final n = p.nativeLang;
  if (PathFx.goldFailed) {
    PathFx.goldFailed = false;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr(n, 'بۆ زێڕێ ٧٠٪+ پێدڤییە — جارەکا دی تاقی بکە 💪', 'Für Gold brauchst du 70 %+ – nochmal! 💪', 'You need 70%+ for gold – try again! 💪'))));
  }
  final jp = PathFx.pendingJump;
  if (jp != null) {
    PathFx.pendingJump = null;
    final to = pathLessonById(jp.$1);
    if (to != null) await _jumpResult(context, to, jp.$2);
    return;
  }
  final gid = PathFx.pendingGold;
  final sid = PathFx.pendingStage;
  PathFx.pendingGold = null;
  PathFx.pendingStage = null;
  final l = gid == null ? null : pathLessonById(gid);
  final st = sid == null ? null : pathStages.where((s) => s.id == sid).firstOrNull;
  if (l == null && st == null) return;
  final stageGold = st != null && p.stageGold(st);
  await showDialog(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: n.direction,
      child: Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 130,
              height: 130,
              child: IgnorePointer(
                child: PathNodeView(
                  sides: (l ?? st!.lessons.first).courses,
                  filled: (l ?? st!.lessons.first).courses,
                  state: l != null || stageGold ? NodeState.gold : NodeState.done,
                  color: (l?.stage ?? st!).color,
                  size: 130,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l != null
                  ? tr(n, '🏅 بوو زێڕ!', '🏅 Gold!', '🏅 Gold!')
                  : (stageGold ? tr(n, '👑 قۆناغا زێڕین!', '👑 Goldene Stufe!', '👑 Golden stage!') : tr(n, '🎉 قۆناغ تەمام بوو!', '🎉 Stufe geschafft!', '🎉 Stage complete!')),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              l != null
                  ? tr(n, 'تە ئەڤ وانە ب پرسیارێن ب زەحمەت تەمام کر. هەمی وانەیێن قۆناغێ زێڕ بکە دا قۆناغ ببیتە زێڕ 👑',
                      'Alle Lektionen in Gold = goldene Stufe 👑', 'Make every lesson gold for a golden stage 👑')
                  : tr(n, 'تو دشێی وانەیان دووبارە بکەی دا ببنە زێڕ 🏅', 'Wiederhole Lektionen für Gold 🏅', 'Replay lessons to make them gold 🏅'),
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.fg70),
            ),
            const SizedBox(height: 14),
            FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(tr(n, 'باشە', 'Weiter', 'Continue'))),
          ]),
        ),
      ),
    ),
  );
}

/// ⤴️ ئەنجامێ تاقیکرنا بازدانێ
Future<void> _jumpResult(BuildContext context, PathLesson to, int pct) async {
  final n = ProgressService.instance.nativeLang;
  final ok = pct >= 80;
  if (ok) PathFx.goCurrent = true;
  final again = await showDialog<bool>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: n.direction,
      child: Dialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26), side: BorderSide(color: ok ? AppColors.green : AppColors.orange, width: 2)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: EmojiPic(ok ? '🎉' : '💪', size: 78)),
            const SizedBox(height: 10),
            Text('\u2066${kuNum(pct)}٪\u2069', textAlign: TextAlign.center, style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: ok ? AppColors.green : AppColors.orange)),
            const SizedBox(height: 6),
            Text(
              ok
                  ? tr(n, 'دەستخۆش! قۆناغا ${kuNum(to.stage.no)} بۆ تە ڤەبوو', 'Super! Stufe ${to.stage.no} ist offen', 'Well done! Stage ${to.stage.no} is open')
                  : tr(n, 'هێشتا نە! ٨٠٪ پێدڤییە', 'Noch nicht! Du brauchst 80 %', 'Not yet! You need 80%'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.fg, height: 1.4),
            ),
            const SizedBox(height: 8),
            Text(
              ok
                  ? tr(n, 'وانەیێن تو ب سەر دا بازدای ب نیشانا ⏩ ڤەکرینە. هەر دەمێ تە بڤێت، دشێی وان ژی بخوینی.',
                      'Die übersprungenen Lektionen sind offen und mit ⏩ markiert. Du kannst sie jederzeit nachholen.',
                      'The skipped lessons are open and marked ⏩. You can do them any time.')
                  : tr(n, 'خەم نینە. چەند وانەیەکان بخوینە و دیسا تاقی بکە. چ ژ پێشکەفتنا تە نەچوویە.',
                      'Kein Problem. Lerne ein paar Lektionen und versuch es noch einmal. Du hast nichts verloren.',
                      'No problem. Do a few lessons and try again. You lost nothing.'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, height: 1.7, color: AppColors.fg70),
            ),
            const SizedBox(height: 16),
            BigButton(
                label: ok ? tr(n, 'بەردەوام بە', 'Weiter', 'Continue') : tr(n, 'باشە', 'OK', 'OK'),
                color: ok ? AppColors.green : AppColors.accent,
                onPressed: () => Navigator.pop(ctx, false)),
            if (!ok)
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(tr(n, 'دیسا تاقی بکە', 'Nochmal versuchen', 'Try again'), style: const TextStyle(fontSize: 15.5))),
          ]),
        ),
      ),
    ),
  );
  if (again == true && context.mounted) openJump(context, to);
}

/// 📌 شریتا سەری: دەمێ سەرێ قۆناغێ ژ شاشێ دەردکەڤیت، ناڤ و پێشکەفتنا وێ دیار دمینیت
class StageStrip extends StatelessWidget {
  final PathStage? st;
  const StageStrip(this.st, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final s = st;
    final nDone = s == null ? 0 : s.lessons.where(p.lessonDone).length;
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, -.5), end: Offset.zero).animate(a), child: c)),
        child: s == null
            ? const SizedBox.shrink()
            : Container(
                key: ValueKey(s.id),
                margin: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_lighten(s.color, .06), _darken(s.color, .22)]),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withValues(alpha: .28), width: 1.3),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .35), blurRadius: 14, offset: const Offset(0, 5))],
                ),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      '${s.section == 0 ? tr(n, 'ئەلفوبێ', 'Alphabet', 'Alphabet') : tr(n, 'قۆناغا ${kuNum(s.no)}', 'Stufe ${s.no}', 'Stage ${s.no}')}  ·  ${s.title(n).split(' · ').first}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, height: 1.4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('\u2066${kuNum(nDone)}/${kuNum(s.lessons.length)}\u2069', style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900)),
                ]),
              ),
      ),
    );
  }
}
