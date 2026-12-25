import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/emoji_index.dart';
import 'models.dart';
import 'services/sfx.dart';

/// رەنگێن ئەپی — 🌙 تاری / ☀️ رۆهن
/// [dark] ژ لایێ ThemeController ڤە دهێتە گوهۆڕین.
class AppColors {
  /// ڕووکار: dark · light · red (ل سەر سۆری) · pink (ل سەر سپی)
  static String mode = 'dark';
  static bool get dark => mode == 'dark' || mode == 'red';
  static set dark(bool d) => mode = d ? 'dark' : 'light';
  static bool get isRed => mode == 'red';
  static bool get isPink => mode == 'pink';

  /// 👑 ڕووکارێ سەرەکی: شینێ تاری + زێڕ
  static bool get royal => mode == 'dark';

  static T _m<T>(T d, T l, T r, T p) => switch (mode) { 'light' => l, 'red' => r, 'pink' => p, _ => d };

  static Color get _ink => isPink ? const Color(0xFF3A1F2B) : const Color(0xFF1E2B32); // نڤیسین ل سەر رۆهنی

  /// رەنگێ بن (پشتا هەمی تشتان)
  static Color get base => bg;
  static Color get bg => _m(const Color(0xFF040C20), const Color(0xFFF4F7F8), const Color(0xFF1C080C), const Color(0xFFFFF6F9));
  static Color get card => _m(const Color(0xFF0D1E42), Colors.white, const Color(0xFF2E1016), Colors.white);
  static Color get cardAlt => _m(const Color(0xFF091633), const Color(0xFFF0F4F6), const Color(0xFF260C11), const Color(0xFFFFEDF3));
  static Color get chip => _m(const Color(0xFF152C5C), const Color(0xFFE7EDF0), const Color(0xFF42161F), const Color(0xFFFFDFEA));
  static Color get tint => _m(const Color(0xFF12336B), const Color(0xFFE2F3FC), const Color(0xFF4A1420), const Color(0xFFFFE4EE));
  static Color get germanText => _m(const Color(0xFFBEE9FF), const Color(0xFF0B6E99), const Color(0xFFFFD3D8), const Color(0xFFB81862));

  /// 🎨 رەنگێ سەرەکی یێ ڕووکاری (دوگمەیێن دەنگی، هەلبژارتن، لینک …)
  static Color get accent => _m(blue, blue, const Color(0xFFFF7088), const Color(0xFFEC4899));

  /// شێوەیێن گرتی ل رێکێ (ڕوو / لێڤ) و هێلا دناڤبەرا وان
  static Color get lockFace => _m(const Color(0xFF233561), const Color(0xFFE5E8EA), const Color(0xFF4A2129), const Color(0xFFF6DDE6));
  static Color get lockLip => _m(const Color(0xFF142145), const Color(0xFFC9CED1), const Color(0xFF34141A), const Color(0xFFE6BFCD));
  /// لێڤا ژێر یا کارتێن هەلبژارتنێ
  static Color get optionLip => _m(const Color(0xFF1C3368), const Color(0xFFD5DDE1), const Color(0xFF45161F), const Color(0xFFF3C6D7));
  static Color get lockIcon => _m(const Color(0xFF5B70A3), const Color(0xFFAFB6BA), const Color(0xFF7A4650), const Color(0xFFD59BB1));

  /// رەنگێ نڤیسینێ (سپی ل تاری، رەش ل رۆهنی) و ئاستێن وێ
  static Color get fg => dark ? Colors.white : _ink;
  static Color _a(Color d, double a) => dark ? d : _ink.withValues(alpha: a);
  static Color get fg70 => _a(Colors.white70, 0.72);
  static Color get fg60 => _a(Colors.white60, 0.62);
  static Color get fg54 => _a(Colors.white54, 0.56);
  static Color get fg38 => _a(Colors.white38, 0.42);
  static Color get fg30 => _a(Colors.white30, 0.30);
  static Color get fg24 => _a(Colors.white24, 0.20);
  static Color get fg12 => royal ? const Color(0xFF26427F) : _a(Colors.white12, 0.10);
  static Color get fg10 => _a(Colors.white10, 0.08);

  /// زێڕی بۆ نڤیسینێ (ل رۆهنی تاریتر دا بهێتە خواندن)
  static Color get goldText => dark ? gold : const Color(0xFFB86E00);

  static const green = Color(0xFF58CC02);
  static const blue = Color(0xFF1CB0F6);
  static const red = Color(0xFFFF4B4B);
  static const gold = Color(0xFFFFC800);
  static const orange = Color(0xFFFF9600);
}

/// وەرگێڕانا دەقێن ڕووکارێ ئەپی ب هەرسێ زمانان
String tr(AppLanguage l, String ku, String de, String en) => switch (l) {
      AppLanguage.badini => ku,
      AppLanguage.german => de,
      AppLanguage.english => en,
    };

/// رەنگێ «لێڤا» ژێرێ یێ دوگمەیان (قەبارە / 3D)
Color lipOf(Color c, [double t = 0.26]) => Color.lerp(c, Colors.black, t)!;

/// رەنگێ ئارتیکلی: der شین · die سۆر · das کەسک (ل هەمی جهێن ئەپی ئێکە)
Color? articleTint(String de) => de.startsWith('der ')
    ? const Color(0xFF1CB0F6)
    : (de.startsWith('die ') ? const Color(0xFFFF5C7A) : (de.startsWith('das ') ? const Color(0xFF58CC02) : null));

/// 🔘 تشتەکێ پەستاندنێ یێ 3D: ب تلێ دچیتە خوارێ و دزڤڕیت — بنەڕەتێ هەمی دوگمە و هەلبژارتنان
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color face, lip;
  final Color? border;
  final double radius, depth, borderWidth;
  final EdgeInsetsGeometry padding;
  final AlignmentGeometry? alignment;
  final bool sound, gloss;
  final Gradient? gradient;
  final BoxConstraints? constraints;
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    required this.face,
    required this.lip,
    this.border,
    this.radius = 16,
    this.depth = 4,
    this.borderWidth = 2,
    this.padding = const EdgeInsets.all(14),
    this.alignment,
    this.sound = true,
    this.gloss = false,
    this.gradient,
    this.constraints,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    final down = _down && on;
    final d = widget.depth;
    final r = BorderRadius.circular(widget.radius);
    return Semantics(
      button: true,
      enabled: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: on ? (_) => _set(true) : null,
        onTapCancel: on ? () => _set(false) : null,
        onTapUp: on ? (_) => _set(false) : null,
        onTap: on
            ? () {
                HapticFeedback.selectionClick();
                if (widget.sound) Sfx.tap();
                widget.onTap!();
              }
            : null,
        child: AnimatedContainer(
          duration: Duration(milliseconds: down ? 40 : 130),
          curve: Curves.easeOut,
          constraints: widget.constraints,
          margin: EdgeInsets.only(top: down ? d : 0, bottom: down ? 0 : d),
          padding: widget.padding,
          alignment: widget.alignment,
          foregroundDecoration: widget.gloss
              ? BoxDecoration(
                  borderRadius: r,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.center,
                    colors: [Colors.white.withValues(alpha: 0.16), Colors.white.withValues(alpha: 0)],
                  ),
                )
              : null,
          decoration: BoxDecoration(
            color: widget.gradient == null ? widget.face : null,
            gradient: widget.gradient,
            borderRadius: r,
            border: widget.border == null ? null : Border.all(color: widget.border!, width: widget.borderWidth),
            boxShadow: [BoxShadow(color: widget.lip, offset: Offset(0, down ? 0 : d))],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// دوگمەیا مەزن یا 3D
class BigButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onPressed;
  final IconData? icon;
  const BigButton({super.key, required this.label, required this.onPressed, this.color = AppColors.green, this.icon});

  @override
  Widget build(BuildContext context) {
    final on = onPressed != null;
    // رەنگێن گەلەک رۆهن (زەرد) ➔ نڤیسینا تاری دا بهێتە خواندن
    final ink = color.computeLuminance() > 0.58 ? const Color(0xFF3A2A00) : Colors.white;
    final fg = on ? ink : AppColors.fg38;
    return Pressable(
      onTap: onPressed,
      face: on ? color : AppColors.lockFace,
      lip: on ? lipOf(color) : AppColors.lockLip,
      gloss: on,
      depth: 5,
      radius: 18,
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
      child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
        if (icon != null) ...[Icon(icon, color: fg), const SizedBox(width: 10)],
        Flexible(
          child: Text(label,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.w900, color: fg, height: 1.3)),
        ),
      ]),
    );
  }
}

/// 🔊 دوگمەیا دەنگی یا 3D (بازنە)
class SoundButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;
  final IconData icon;
  final Color? color;
  const SoundButton({super.key, required this.onTap, this.size = 46, this.icon = Icons.volume_up_rounded, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    return SizedBox(
      width: size,
      height: size + 4,
      child: Pressable(
        onTap: onTap,
        sound: false,
        face: c,
        lip: lipOf(c),
        gloss: true,
        radius: size * 0.36,
        padding: EdgeInsets.zero,
        alignment: Alignment.center,
        child: Icon(icon, color: Colors.white, size: size * 0.56),
      ),
    );
  }
}

/// سێبەرا نەرم ل بن تشتەکێ (هێلکەیی)
class SoftShadow extends StatelessWidget {
  final double width, height, alpha;
  const SoftShadow({super.key, required this.width, this.height = 10, this.alpha = 0.32});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(width, height), painter: _ShadowPainter(alpha));
}

class _ShadowPainter extends CustomPainter {
  final double a;
  _ShadowPainter(this.a);
  @override
  void paint(Canvas canvas, Size s) => canvas.drawOval(
      Offset.zero & s,
      Paint()
        ..color = Colors.black.withValues(alpha: a)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.height * 0.32));
  @override
  bool shouldRepaint(_ShadowPainter o) => o.a != a;
}

/// ✨ هاتنا نەرم: بلند دبیت و دیار دبیت — ب [index] ئێک ل دویف ئێکێ دهێن
class Appear extends StatefulWidget {
  final int index;
  final Widget child;
  final Offset from;
  const Appear({super.key, this.index = 0, required this.child, this.from = const Offset(0, 18)});

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Duration(milliseconds: 280 + 45 * min(widget.index, 8)))..forward();
  late final Animation<double> _a = CurvedAnimation(
      parent: _c, curve: Interval(45 * min(widget.index, 8) / (280 + 45 * min(widget.index, 8)), 1, curve: Curves.easeOutCubic));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        child: widget.child,
        builder: (_, child) => Opacity(
          opacity: _a.value.clamp(0.0, 1.0),
          child: Transform.translate(offset: widget.from * (1 - _a.value), child: child),
        ),
      );
}

/// ✅ پۆپ (دروست) · ❌ لەرزین (خەلەت) — دەمێ [state] دگوهۆڕیت
class StateFx extends StatefulWidget {
  final int state; // 0 چ · 1 دروست · 2 خەلەت
  final Widget child;
  const StateFx({super.key, required this.state, required this.child});

  @override
  State<StateFx> createState() => _StateFxState();
}

class _StateFxState extends State<StateFx> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(StateFx old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state && widget.state != 0) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final t = _c.value;
          if (!_c.isAnimating) return child!;
          return widget.state == 2
              ? Transform.translate(offset: Offset(sin(t * pi * 5) * 9 * (1 - t), 0), child: child)
              : Transform.scale(scale: 1 + 0.045 * sin(t * pi), child: child);
        },
      );
}

/// کارتا هەلبژارتنێ (3D)
class OptionTile extends StatelessWidget {
  final String text;
  final bool selected;
  final Color? stateColor; // سەوز/سۆر پشتی پشکنینێ
  final VoidCallback? onTap;
  final TextDirection? textDirection;
  final String? subtitle; // 💬 رامان ل بن هەلبژارتنێ (هاریکاری)
  final bool dim; // جووتێ تەمامبووی
  final double minHeight;
  const OptionTile(
      {super.key,
      required this.text,
      required this.selected,
      this.stateColor,
      this.onTap,
      this.textDirection,
      this.subtitle,
      this.dim = false,
      this.minHeight = 0});

  @override
  Widget build(BuildContext context) {
    final active = selected || stateColor != null;
    final c = stateColor ?? (selected ? AppColors.accent : AppColors.fg12);
    final face = active ? Color.alphaBlend(c.withValues(alpha: AppColors.dark ? 0.22 : 0.14), AppColors.card) : AppColors.card;
    final mark = stateColor == AppColors.green
        ? Icons.check_circle_rounded
        : (stateColor == AppColors.red ? Icons.cancel_rounded : (stateColor == AppColors.orange ? Icons.lightbulb_rounded : null));
    final ink = active ? (AppColors.dark ? Color.lerp(c, Colors.white, 0.35)! : lipOf(c, 0.22)) : AppColors.fg;
    // 🔲 دوگمەیا بچویک (٢×٢ / ٣ د ڕێزەکێ دا): نیشان ل کوژی، و پەیڤ قەت ناهێتە پارچەکرن
    final small = minHeight > 0, one = !text.trim().contains(' ');
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: dim ? 0.28 : 1,
      child: StateFx(
        state: stateColor == AppColors.green ? 1 : (stateColor == AppColors.red ? 2 : 0),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Pressable(
            onTap: onTap,
            face: face,
            lip: active ? lipOf(c, 0.12) : AppColors.optionLip,
            border: c,
            radius: 16,
            constraints: BoxConstraints(minHeight: minHeight),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: subtitle == null ? 14 : 10),
            child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: mark == null || small ? 0 : 26),
                    child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (small && one)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(text, maxLines: 1, textDirection: textDirection, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink, height: 1.35)),
                        )
                      else
                      Text(
                        text,
                        textAlign: TextAlign.center,
                        textDirection: textDirection,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: ink, height: 1.35),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(subtitle!,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontSize: 14.5, color: AppColors.fg60, fontWeight: FontWeight.w600, height: 1.4)),
                      ],
                    ]),
                  ),
                ),
              ]),
              if (mark != null)
                PositionedDirectional(
                  start: small ? -9 : 0,
                  top: small ? -13 : 0,
                  bottom: small ? null : 0,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) => Transform.scale(scale: v, child: child),
                    child: Icon(mark, color: stateColor, size: 24),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 🖼️ ئیمۆجیەک وەکی وێنەیەکێ 3D (ئەگەر هەبیت)، یان وەکی نڤیسین
class EmojiPic extends StatelessWidget {
  final String emoji;
  final double size;
  const EmojiPic(this.emoji, {super.key, this.size = 48});

  static final _cache = <String, String?>{};
  static String? assetOf(String e) => _cache.putIfAbsent(e, () {
        final k = [for (final r in e.trim().runes) if (r != 0xFE0F) r.toRadixString(16)].join('-');
        if (k == '1f5e3') return 'assets/img/emoji/1f3a4.webp'; // 🗣️ (سێبەرا رەش) ➔ 🎤
        return emoji3d.contains(k) ? 'assets/img/emoji/$k.webp' : null;
      });

  @override
  Widget build(BuildContext context) {
    final a = assetOf(emoji);
    if (a == null) {
      // چەند ئیمۆجی ل دویف ئێک («👨 👩») ➔ هەر ئێک وێنەیێ خۆ
      final parts = emoji.trim().split(RegExp(r'\s+'));
      if (parts.length > 1 && parts.every((p) => assetOf(p) != null)) {
        return Row(mainAxisSize: MainAxisSize.min, children: [for (final p in parts) EmojiPic(p, size: size * 0.8)]);
      }
      return Text(emoji, textDirection: TextDirection.ltr, style: TextStyle(fontSize: size * 0.82, height: 1.2));
    }
    return Image.asset(a,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        cacheWidth: size < 90 ? 192 : null,
        errorBuilder: (_, __, ___) => Text(emoji, style: TextStyle(fontSize: size * 0.82)));
  }
}
