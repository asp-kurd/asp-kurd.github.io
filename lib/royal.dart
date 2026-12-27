import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/widgets/piko.dart';
import 'services/sfx.dart';
import 'ui.dart';

/// 👑 شێوازێ «شاهانە» (دیزاینا Poya): شینێ تاری، زێڕێ گەش، کارتێن رەنگین ب لێڤێن رۆناهی.

const goldGrad = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFFE89A), Color(0xFFFFC531), Color(0xFFE08E0B)]);
const goldDeep = Color(0xFFE9A21B);

/// پاشبنەمایا هەمی لاپەڕان. رووکارێن دی (رۆهن/سۆر/پەمبەیی): رەنگەکێ سادە
class Backdrop extends StatelessWidget {
  final Widget child;
  final bool gold;
  const Backdrop({super.key, required this.child, this.gold = false});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.base,
          image: AppColors.royal
              ? DecorationImage(image: AssetImage('assets/img/ui/${gold ? 'bg_gold' : 'bg_navy'}.webp'), fit: BoxFit.cover, alignment: Alignment.topCenter)
              : null,
        ),
        child: child,
      );
}

/// هەر لاپەڕەکا نوو پاشبنەمایا خۆ دگەل خۆ دئینیت (Scaffold بێ رەنگە)
class RoyalTransitions extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;
  const RoyalTransitions(this.inner);

  static const theme = PageTransitionsTheme(builders: {
    TargetPlatform.android: RoyalTransitions(FadeForwardsPageTransitionsBuilder(backgroundColor: Color(0xFF030A1C))),
    TargetPlatform.iOS: RoyalTransitions(CupertinoPageTransitionsBuilder()),
    TargetPlatform.macOS: RoyalTransitions(CupertinoPageTransitionsBuilder()),
    TargetPlatform.windows: RoyalTransitions(FadeUpwardsPageTransitionsBuilder()),
    TargetPlatform.linux: RoyalTransitions(FadeUpwardsPageTransitionsBuilder()),
  });

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) =>
      inner.buildTransitions<T>(route, context, animation, secondaryAnimation, Backdrop(child: child));
}

/// ✨ کارتا رۆناهی: پشتا رەنگین یا کویر + لێڤا گەش + رۆناهیا دەرڤە.
/// [vivid]: رەنگێ تەمام (بۆ کارتێن سەرەکی)؛ ئەگەر نە: رەنگێ تاری
class GlowCard extends StatefulWidget {
  final Widget child;
  final Color color;
  final Color? color2; // رەنگێ دووێ یێ گرادیێنتی
  final VoidCallback? onTap;
  final bool vivid;
  final double radius, glow;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  const GlowCard({
    super.key,
    required this.child,
    this.color = const Color(0xFF2E6BE6),
    this.color2,
    this.onTap,
    this.vivid = false,
    this.radius = 20,
    this.glow = 1,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
  });

  /// رەنگێ نڤیسینێ د کارتێ دا
  static Color ink(bool vivid) => vivid ? Colors.white : AppColors.fg;
  static Color ink2(bool vivid) => vivid ? Colors.white.withValues(alpha: 0.82) : AppColors.fg70;

  @override
  State<GlowCard> createState() => _GlowCardState();
}

class _GlowCardState extends State<GlowCard> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final on = w.onTap != null;
    final dark = AppColors.dark;
    final card = AnimatedScale(
      scale: _down && on ? 0.965 : 1,
      duration: Duration(milliseconds: _down ? 60 : 170),
      curve: Curves.easeOut,
      child: Container(
        margin: w.margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(w.radius),
          boxShadow: [
            BoxShadow(color: w.color.withValues(alpha: (dark ? 0.30 : 0.18) * w.glow), blurRadius: 14, spreadRadius: -2),
            BoxShadow(color: Colors.black.withValues(alpha: dark ? 0.45 : 0.10), blurRadius: 10, offset: const Offset(0, 6), spreadRadius: -3),
          ],
        ),
        child: CustomPaint(
          painter: _GlowPainter(w.color, w.color2 ?? w.color, w.vivid, w.radius, dark, AppColors.card),
          child: Padding(padding: w.padding, child: w.child),
        ),
      ),
    );
    if (!on) return card;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: () {
          HapticFeedback.selectionClick();
          Sfx.tap();
          w.onTap!();
        },
        child: card,
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  final Color a, b, base;
  final bool vivid, dark;
  final double radius;
  const _GlowPainter(this.a, this.b, this.vivid, this.radius, this.dark, this.base);

  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
    Color mix(Color c, Color d, double t) => Color.lerp(c, d, t)!;
    const navy = Color(0xFF030A1E);
    // رەنگێ کویر: هەمان رەنگ، تاری (زێڕ ➔ قاوەیێ گەرم، نە خۆلەمێشی)
    Color deep(Color c, double l) {
      final h = HSLColor.fromColor(c);
      return h.withLightness(l).withSaturation((h.saturation * .92).clamp(0, 1)).toColor();
    }

    final fill = vivid
        ? [mix(a, Colors.white, 0.10), a, mix(b, navy, 0.42)]
        : dark
            ? [deep(a, .185), deep(a, .085), deep(b, .15)]
            : [Color.alphaBlend(a.withValues(alpha: 0.10), base), base, Color.alphaBlend(b.withValues(alpha: 0.14), base)];
    canvas.drawRRect(rr, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: fill, stops: const [0, .5, 1]).createShader(r));
    canvas.save();
    canvas.clipRRect(rr);
    // رۆناهیا ژ خوارێ و ژ سەری
    final lo = Rect.fromCenter(center: Offset(s.width / 2, s.height), width: s.width * 1.1, height: s.height * 1.1);
    canvas.drawOval(lo, Paint()..shader = RadialGradient(colors: [mix(b, Colors.white, .15).withValues(alpha: vivid ? .30 : (dark ? .26 : .10)), b.withValues(alpha: 0)]).createShader(lo));
    if (vivid || dark) {
      final hi = Rect.fromLTWH(0, 0, s.width, s.height * .5);
      canvas.drawRect(hi, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white.withValues(alpha: vivid ? .16 : .06), Colors.white.withValues(alpha: 0)]).createShader(hi));
    }
    canvas.restore();
    // لێڤا گەش
    final rim = RRect.fromRectAndRadius(r.deflate(.9), Radius.circular(radius - .9));
    final edge = mix(a, Colors.white, .38);
    canvas.drawRRect(
        rim,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
            edge,
            a.withValues(alpha: .75),
            a.withValues(alpha: .45),
            mix(b, Colors.white, .30),
          ], stops: const [0, .32, .68, 1]).createShader(r));
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.a != a || o.b != b || o.vivid != vivid || o.radius != radius || o.dark != dark || o.base != base;
}

/// ➜ تیرا بچووک یا گرۆڤر ب لێڤا زێڕی
class RoundArrow extends StatelessWidget {
  final double size;
  final Color color;
  const RoundArrow({super.key, this.size = 24, this.color = AppColors.gold});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xCC060B18), border: Border.all(color: color, width: 1.6)),
        child: Icon(Icons.chevron_right_rounded, size: size * .72, color: color),
      );
}

/// ناڤونیشانەک ب هێلا زێڕی یا گەش
class GoldHeading extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;
  const GoldHeading(this.text, {super.key, this.padding = const EdgeInsets.fromLTRB(2, 20, 2, 12)});
  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(children: [
          Flexible(flex: 0, child: Text(text, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.goldText))),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  goldDeep.withValues(alpha: .15),
                  AppColors.dark ? const Color(0xFFFFF1B8) : goldDeep,
                  goldDeep.withValues(alpha: 0),
                ]),
              ),
            ),
          ),
        ]),
      );
}

/// ◯ وێنەیەک د بازنەکێ گەش دا
class GlowOrb extends StatelessWidget {
  final Widget child;
  final Color color;
  final double size;
  const GlowOrb({super.key, required this.child, required this.color, this.size = 52});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(center: const Alignment(-.3, -.5), colors: [Color.lerp(color, Colors.white, .30)!, color, Color.lerp(color, Colors.black, .35)!], stops: const [0, .5, 1]),
          border: Border.all(color: Color.lerp(color, Colors.white, .45)!, width: 1.6),
          boxShadow: [BoxShadow(color: color.withValues(alpha: .45), blurRadius: 12, spreadRadius: -2)],
        ),
        child: child,
      );
}

/// مێنیویا خوارێ: یا هەلبژارتی د چارچۆڤەیەکێ زێڕی یێ گەش دا
class RoyalNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  final List<(IconData, String)> items;
  const RoyalNavBar({super.key, required this.index, required this.onTap, required this.items});

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.dark, royal = AppColors.royal;
    final sel = royal ? AppColors.gold : AppColors.accent;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom * .55),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        gradient: royal
            ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B1F4A), Color(0xFF040C22)])
            : LinearGradient(colors: [AppColors.card, AppColors.card]),
        border: Border(top: BorderSide(color: royal ? const Color(0xFF3B6FD6) : AppColors.fg12, width: 1.4)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .5 : .08), blurRadius: 18, offset: const Offset(0, -4))],
      ),
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              label: items[i].$2,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  if (i != index) Sfx.tap();
                  onTap(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: i == index ? sel.withValues(alpha: .13) : sel.withValues(alpha: 0),
                    border: Border.all(color: i == index ? sel : sel.withValues(alpha: 0), width: 1.8),
                    boxShadow: [if (i == index && royal) BoxShadow(color: goldDeep.withValues(alpha: .38), blurRadius: 14, spreadRadius: -3, blurStyle: BlurStyle.outer)],
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    AnimatedScale(
                      scale: i == index ? 1.1 : 1,
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      child: i == index && royal
                          ? ShaderMask(shaderCallback: (r) => goldGrad.createShader(r), blendMode: BlendMode.srcIn, child: Icon(items[i].$1, size: 27, color: Colors.white))
                          : Icon(items[i].$1, size: 27, color: i == index ? sel : (dark ? const Color(0xFFC9D6F2) : AppColors.fg54)),
                    ),
                    const SizedBox(height: 3),
                    Text(items[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12, fontWeight: i == index ? FontWeight.w900 : FontWeight.w600, color: i == index ? sel : (dark ? const Color(0xFFC9D6F2) : AppColors.fg60))),
                  ]),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// 🏛️ لۆگۆیا ASP یا زێڕی (ژ دیزاینا Poya) — ل رووکارێن رۆهن د چارچۆڤەیەکێ شین دا
class AspHero extends StatelessWidget {
  final double? height;
  const AspHero({super.key, this.height});
  @override
  Widget build(BuildContext context) {
    final img = Image.asset('assets/img/ui/hero.webp', height: height, fit: BoxFit.contain, semanticLabel: 'ASP');
    if (AppColors.dark) return img;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0E2A63), Color(0xFF040C22)]),
      ),
      child: img,
    );
  }
}

/// ⚙️ دوگمەیا رێکخستنان (زێڕی)
class SettingsOrb extends StatelessWidget {
  final VoidCallback onTap;
  const SettingsOrb({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Settings',
        child: GestureDetector(
          onTap: () {
            Sfx.tap();
            onTap();
          },
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.dark ? const Color(0xE60A1430) : AppColors.card,
              border: Border.all(color: AppColors.royal ? const Color(0xFF8A733C) : AppColors.fg24, width: 1.6),
            ),
            child: ShaderMask(
              shaderCallback: (r) => goldGrad.createShader(r),
              blendMode: BlendMode.srcIn,
              child: const Icon(Icons.settings_rounded, size: 27, color: Colors.white),
            ),
          ),
        ),
      );
}

/// رێزەکا کارتێ: وێنە · ناڤونیشان · رۆهنکرن · تیر
class RowCard extends StatelessWidget {
  final Widget leading;
  final String title, subtitle;
  final VoidCallback? onTap;
  final Color color;
  final Widget? trailing;
  const RowCard({super.key, required this.leading, required this.title, this.subtitle = '', this.onTap, this.color = const Color(0xFF2B66D9), this.trailing});
  @override
  Widget build(BuildContext context) => GlowCard(
        onTap: onTap,
        color: color,
        glow: .7,
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
        child: Row(children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 17, height: 1.4, fontWeight: FontWeight.w900, color: AppColors.fg)),
              if (subtitle.isNotEmpty) Text(subtitle, style: TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w600, color: AppColors.fg70)),
            ]),
          ),
          const SizedBox(width: 8),
          trailing ?? Icon(Icons.chevron_right_rounded, size: 30, color: AppColors.fg70),
        ]),
      );
}

/// 🦜 ئەدمینێ ASP = پیکۆ: بازنەکێ زێڕی، لۆگۆ ل پشتێ. یێ مەزن: پیکۆ ژ بازنەی دەردکەڤیت و سلاڤێ دکەت.
class AdminAvatar extends StatelessWidget {
  final double size;
  const AdminAvatar({super.key, this.size = 56});
  @override
  Widget build(BuildContext context) {
    final big = size >= 120, edge = (size * .04).clamp(1.8, 5.0);
    final inside = DecoratedBox(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2B63C9), Color(0xFF0A1E4A)])),
      child: Stack(clipBehavior: Clip.none, children: [
        if (size >= 60)
          Positioned(top: size * .07, left: size * .08, right: size * .08, child: Image.asset('assets/img/ui/hero.webp', filterQuality: FilterQuality.medium)),
        if (!big)
          // سەر و سینگێ پیکۆی، نێزیک
          Positioned(
            left: (size - edge * 2) / 2 - size * 1.25 * .37,
            top: size >= 60 ? size * .22 : size * .06,
            child: SizedBox(width: size * 1.25 * .74, height: size * 1.25, child: _PikoStill(size: size * 1.25)),
          ),
      ]),
    );
    final ring = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(edge),
      decoration: const BoxDecoration(shape: BoxShape.circle, gradient: goldGrad),
      child: ClipOval(child: SizedBox.expand(child: inside)),
    );
    return Semantics(
      label: 'ئەدمینێ ASP',
      image: true,
      child: !big
          ? ring
          : SizedBox(
              width: size,
              height: size,
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
                ring,
                Positioned(bottom: size * .07, child: Piko(clip: PikoClip.wave, size: size * .66)),
              ]),
            ),
    );
  }
}

/// وێنەیەکێ راوەستیای یێ پیکۆی (بۆ جهێن بچووک)
class _PikoStill extends StatelessWidget {
  final double size;
  const _PikoStill({required this.size});
  @override
  Widget build(BuildContext context) {
    final k = size / 400;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned(
        left: size * .37 - 302 * k,
        top: size - 547 * k,
        width: 608 * k,
        height: 576 * k,
        child: Image.asset('assets/piko/idle.webp', fit: BoxFit.fill, filterQuality: FilterQuality.medium),
      ),
    ]);
  }
}

/// 🦜 پیکۆ ل سەرەکی: دفڕیت و دهێت، سلاڤێ دکەت و ل دویف حالێ فێرخوازی دئاخڤیت. دەستلێدان ➔ یارییەکێ دکەت.
class PikoGreeting extends StatefulWidget {
  final String text;
  final bool worried;
  const PikoGreeting({super.key, required this.text, this.worried = false});
  @override
  State<PikoGreeting> createState() => _PikoGreetingState();
}

class _PikoGreetingState extends State<PikoGreeting> {
  static bool _came = false; // ئێک جار د هەر ڤەکرنەکێ دا دفڕیت
  static const _fun = [PikoClip.happy, PikoClip.jump, PikoClip.coach, PikoClip.dizzy, PikoClip.talk, PikoClip.fly];
  late PikoClip clip = widget.worried ? PikoClip.sad : (_came ? PikoClip.wave : PikoClip.land);
  late PikoClip then = _came || widget.worried ? PikoClip.idle : PikoClip.wave;
  int seq = 0, _k = 0;

  @override
  void initState() {
    super.initState();
    _came = true;
  }

  void _tap() {
    Sfx.pick();
    setState(() {
      clip = _fun[_k++ % _fun.length];
      then = PikoClip.idle;
      seq++;
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 18, 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, textDirection: TextDirection.rtl, children: [
          GestureDetector(onTap: _tap, behavior: HitTestBehavior.opaque, child: Piko(clip: clip, then: then, seq: seq, size: 118)),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 34),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border.all(color: widget.worried ? AppColors.orange : AppColors.gold, width: 1.6),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(4)),
              ),
              child: Text(widget.text, textAlign: TextAlign.center, style: TextStyle(fontSize: 17.5, height: 1.45, fontWeight: FontWeight.w800, color: AppColors.fg)),
            ),
          ),
        ]),
      );
}
