import 'dart:math';

import 'package:flutter/material.dart';

import '../../services/progress_service.dart';
import '../../ui.dart';

/// 💬 پەنجەرەیا ئەنجامێ: ژ ژێری دهێتە سەرێ، رەنگ ل دویف بەرسڤێ (وانە + ئەزموون)
class FeedbackSheet extends StatelessWidget {
  final Color color;
  final bool ok, soft;
  final String title, buttonLabel;
  final Widget? body;
  final VoidCallback onContinue;
  const FeedbackSheet({
    super.key,
    required this.color,
    required this.ok,
    this.soft = false,
    required this.title,
    this.body,
    required this.buttonLabel,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final ink = AppColors.dark ? Color.lerp(color, Colors.white, 0.25)! : lipOf(color, 0.18);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => ClipRect(
        child: Align(alignment: Alignment.topCenter, heightFactor: v, child: child),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.56),
        padding: EdgeInsets.fromLTRB(20, 16, 20, 14 + bottom * 0.6),
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: AppColors.dark ? 0.17 : 0.16), AppColors.dark ? AppColors.cardAlt : Colors.white),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: color.withValues(alpha: 0.55), width: 2)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            _Badge(ok: ok, soft: soft, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: ink, height: 1.35))),
          ]),
          if (body != null) ...[
            const SizedBox(height: 10),
            Flexible(child: SingleChildScrollView(child: body!)),
          ],
          const SizedBox(height: 14),
          BigButton(label: buttonLabel, color: color, onPressed: onContinue),
        ]),
      ),
    );
  }
}

/// ✅ نیشان ب پرشنگان دەردکەڤیت
class _Badge extends StatefulWidget {
  final bool ok, soft;
  final Color color;
  const _Badge({required this.ok, required this.soft, required this.color});
  @override
  State<_Badge> createState() => _BadgeState();
}

class _BadgeState extends State<_Badge> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 40,
        height: 40,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) => CustomPaint(
            painter: widget.ok ? _BurstPainter(_c.value, widget.color) : null,
            child: Transform.scale(scale: Curves.elasticOut.transform(_c.value), child: child),
          ),
          child: Container(
            decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
            child: Icon(widget.soft ? Icons.lightbulb_rounded : (widget.ok ? Icons.check_rounded : Icons.close_rounded), color: Colors.white, size: 28),
          ),
        ),
      );
}

class _BurstPainter extends CustomPainter {
  final double t;
  final Color c;
  _BurstPainter(this.t, this.c);
  @override
  void paint(Canvas canvas, Size s) {
    final p = ((t - 0.12) / 0.7).clamp(0.0, 1.0);
    if (p <= 0 || p >= 1) return;
    final o = s.center(Offset.zero);
    final combo = ProgressService.instance.combo;
    final n = combo >= 10 ? 14 : 9;
    for (var i = 0; i < n; i++) {
      final a = 2 * pi * i / n + 0.3;
      final e = Curves.easeOutCubic.transform(p);
      final r0 = s.width * (0.5 + 0.35 * e), r1 = r0 + s.width * 0.22 * (1 - p);
      final d = Offset(cos(a), sin(a));
      canvas.drawLine(
          o + d * r0,
          o + d * r1,
          Paint()
            ..strokeWidth = 3.5
            ..strokeCap = StrokeCap.round
            ..color = (i.isEven ? c : AppColors.gold).withValues(alpha: 1 - p));
    }
  }

  @override
  bool shouldRepaint(_BurstPainter o) => o.t != t;
}

/// 🧩 پەیڤەکا لڤۆک (ئاڤاکرنا رستێ)
class WordChip extends StatelessWidget {
  final String word;
  final VoidCallback? onTap;
  final bool ghost;
  final Color? state;
  const WordChip(this.word, {super.key, this.onTap, this.ghost = false, this.state});

  @override
  Widget build(BuildContext context) {
    final label = Text(word,
        textDirection: RegExp(r'[؀-ۿ]').hasMatch(word) ? TextDirection.rtl : TextDirection.ltr,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: state == null ? AppColors.fg : (AppColors.dark ? Color.lerp(state, Colors.white, 0.3) : lipOf(state!))));
    if (ghost) {
      return Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: AppColors.cardAlt, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.fg10, width: 2)),
        child: Opacity(opacity: 0, child: label),
      );
    }
    return TweenAnimationBuilder<double>(
      key: ValueKey(word),
      tween: Tween(begin: 0.86, end: 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Pressable(
        onTap: onTap,
        sound: false,
        face: state == null ? AppColors.card : Color.alphaBlend(state!.withValues(alpha: 0.2), AppColors.card),
        lip: state == null ? AppColors.optionLip : lipOf(state!, 0.12),
        border: state ?? AppColors.fg12,
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: label,
      ),
    );
  }
}
