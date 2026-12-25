import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/app_settings.dart';
import '../../services/progress_service.dart';
import '../../services/rewards_service.dart';
import '../../services/sfx.dart';
import '../../ui.dart';
import '../../wide.dart';
import '../pro_screen.dart';
import 'combo.dart';
import 'mascot.dart';
import 'piko.dart';

const _heart = Color(0xFFFF4B5C);

String _hm(Duration d) => '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')}';

/// ❤️ جهێ دلان ل سەری (بۆ فڕینا دلان)
final GlobalKey heartTargetKey = GlobalKey(debugLabel: 'hearts');

/// ❤️ دلێن مای؟ ئەگەر نە: پەنجەرەیا «دلێن ئەڤرۆ خلاص بوون» و false
bool heartGate(BuildContext context) {
  final p = ProgressService.instance;
  p.checkDay();
  if (Cfg.freeHearts || p.hearts > 0) return true;
  showNoHearts(context);
  return false;
}

/// 💔 دلێن ئەڤرۆ خلاص بوون: پیکۆ + دەم هەتا دلێن نوو + رێکێن دی
Future<void> showNoHearts(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _NoHearts(),
    );

class _NoHearts extends StatefulWidget {
  const _NoHearts();
  @override
  State<_NoHearts> createState() => _NoHeartsState();
}

class _NoHeartsState extends State<_NoHearts> {
  Timer? t;
  @override
  void initState() {
    super.initState();
    t = Timer.periodic(const Duration(seconds: 20), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance, n = p.nativeLang;
    final day = Cfg.i('hearts_day'), ku = n == AppLanguage.badini;
    return Directionality(
      textDirection: n.direction,
      child: Container(
        padding: EdgeInsets.fromLTRB(22, 12, 22, 18 + MediaQuery.paddingOf(context).bottom),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(32))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.fg12, borderRadius: BorderRadius.circular(3))),
          const SizedBox(height: 14),
          if (pikoOn) const Piko(clip: PikoClip.sleep, then: PikoClip.sleep, size: 140) else const Icon(Icons.favorite_border_rounded, size: 90, color: _heart),
          const SizedBox(height: 12),
          Text(tr(n, 'دلێن ئەڤرۆ خلاص بوون', 'Keine Herzen mehr für heute', 'No hearts left today'),
              textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Sarchia', fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.fg)),
          const SizedBox(height: 6),
          Text(
              tr(n, 'سوبەهی ${kuNum(day)} دلێن نوو دهێن. تو یێ باش بووی، نوکە بێهنا خۆ ڤەدە!', 'Morgen bekommst du $day neue. Gut gemacht, ruh dich aus!',
                  'Tomorrow you get $day new ones. Well done, take a break!'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15.5, height: 1.7, color: AppColors.fg70)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(color: _heart.withValues(alpha: .12), borderRadius: BorderRadius.circular(18)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.favorite_rounded, color: _heart, size: 25),
              const SizedBox(width: 9),
              Text(tr(n, 'دلێن نوو پشتی', 'Neue Herzen in', 'New hearts in'), style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.fg)),
              const SizedBox(width: 9),
              Text(ku ? _hm(p.heartsIn).split(':').map((x) => kuNum(int.parse(x)).padLeft(2, '٠')).join(':') : _hm(p.heartsIn),
                  textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: _heart)),
            ]),
          ),
          const SizedBox(height: 16),
          if (Pro.shown || Pro.test != null) ...[
            SizedBox(
              width: double.infinity,
              child: BigButton(
                  label: tr(n, 'Super ASP: دل بێ سنۆر', 'Super ASP: Herzen ohne Ende', 'Super ASP: endless hearts'),
                  color: AppColors.gold,
                  onPressed: () {
                    final nav = Navigator.of(context);
                    nav.pop();
                    nav.push(MaterialPageRoute(builder: (_) => const ProScreen()));
                  }),
            ),
            const SizedBox(height: 10),
          ],
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr(n, 'باشە. یاری و پەرتووک هێشتا ڤەکرینە', 'Okay. Spiele und Buch bleiben offen', 'Okay. Games and the book stay open'),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.accent))),
        ]),
      ),
    );
  }
}

// ───────────────────────── 🎁 پیکۆ دیاریێ ددەت ─────────────────────────

/// ٣ / ٥ / ١٠ / ٢٠ / ٢٥ دروست ل دویڤ ئێک ➔ پیکۆ دهێت و دلان ددەت (Super: XP)
void showHeartGift(BuildContext context, int run, int hearts, {int xp = 0}) {
  final o = Overlay.maybeOf(context);
  if (o == null || (hearts <= 0 && xp <= 0)) return;
  Sfx.gift();
  late OverlayEntry e;
  e = OverlayEntry(builder: (_) => _HeartGift(run: run, hearts: hearts, xp: xp, onDone: () => e.remove()));
  o.insert(e);
}

class _HeartGift extends StatefulWidget {
  final int run, hearts, xp;
  final VoidCallback onDone;
  const _HeartGift({required this.run, required this.hearts, required this.xp, required this.onDone});
  @override
  State<_HeartGift> createState() => _HeartGiftState();
}

class _HeartGiftState extends State<_HeartGift> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..forward().whenComplete(widget.onDone);
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  double _s(double a, double b, [Curve k = Curves.easeOut]) => k.transform(((c.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang, ku = n == AppLanguage.badini, size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    var target = Offset(n.direction == TextDirection.rtl ? 40 : size.width - 40, top + 28);
    final box = heartTargetKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize && box.attached) target = toApp(context, box.localToGlobal(box.size.center(Offset.zero)));
    final xp = widget.xp > 0, k = xp ? 0 : min(widget.hearts, 6);
    final num = xp ? widget.xp : widget.hearts;
    const col = _heart;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: c,
        builder: (_, __) {
          final inn = _s(0, .16, Curves.easeOutBack), out = _s(.86, 1, Curves.easeIn);
          final cy = size.height * .36;
          return Stack(children: [
            Positioned.fill(child: Opacity(opacity: (.45 * _s(0, .1) * (1 - out)).clamp(0.0, 1.0), child: const ColoredBox(color: Color(0xFF050B18)))),
            Positioned(
              left: 0,
              right: 0,
              top: cy - 150 - 60 * out,
              child: Opacity(
                opacity: (1 - out).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: .6 + .4 * inn,
                  child: Column(children: [
                    if (pikoOn) const Piko(clip: PikoClip.gift, size: 170, shadow: false) else const Icon(Icons.card_giftcard_rounded, size: 110, color: Color(0xFFFFC21A)),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.fromLTRB(26, 13, 26, 15),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: xp ? const [Color(0xFF6A4A00), Color(0xFF2B1D00)] : const [Color(0xFF7A1630), Color(0xFF2E0815)]),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: xp ? const Color(0xFFFFC21A) : col, width: 2.5),
                        boxShadow: [BoxShadow(color: (xp ? const Color(0xFFFFC21A) : col).withValues(alpha: .5), blurRadius: 30)],
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(tr(n, '${kuNum(widget.run)} دروست ل دویڤ ئێک!', '${widget.run} richtige am Stück!', '${widget.run} right in a row!'),
                            textDirection: n.direction, style: const TextStyle(decoration: TextDecoration.none, fontFamily: ku ? 'Sarchia' : 'Roboto', fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
                        const SizedBox(height: 5),
                        Row(mainAxisSize: MainAxisSize.min, textDirection: TextDirection.ltr, children: [
                          Text('+${ku ? kuNum(num) : num}', style: const TextStyle(decoration: TextDecoration.none, fontFamily: 'Roboto', fontSize: 34, height: 1.2, fontWeight: FontWeight.w900, color: Colors.white)),
                          const SizedBox(width: 8),
                          if (xp)
                            const Text('XP', style: TextStyle(decoration: TextDecoration.none, fontFamily: 'Roboto', fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFFFFD54F)))
                          else
                            const Icon(Icons.favorite_rounded, color: col, size: 36),
                        ]),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
            for (var i = 0; i < k; i++)
              () {
                final t = _s(.42 + i * .05, .72 + i * .05, Curves.easeInOut);
                if (t <= 0 || t >= 1) return const SizedBox();
                final a = Offset(size.width / 2 + (i - k / 2) * 18, cy + 90), ctl = Offset((a.dx + target.dx) / 2 + (i.isEven ? 60 : -60), min(a.dy, target.dy) - 30);
                final q = a * (1 - t) * (1 - t) + ctl * 2 * t * (1 - t) + target * t * t;
                return Positioned(left: q.dx - 16, top: q.dy - 16, child: Transform.scale(scale: 1.1 - .4 * t, child: const Icon(Icons.favorite_rounded, color: col, size: 32, shadows: [Shadow(color: Color(0x88000000), blurRadius: 6)])));
              }(),
          ]);
        },
      ),
    );
  }
}

/// ❤️ ژمارا دلان د وانێ دا
class HeartCount extends StatelessWidget {
  final String n;
  const HeartCount(this.n, {super.key});
  @override
  Widget build(BuildContext context) => Row(key: heartTargetKey, mainAxisSize: MainAxisSize.min, children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(n),
          tween: Tween(begin: 1.35, end: 1),
          duration: const Duration(milliseconds: 520),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: const Icon(Icons.favorite_rounded, color: _heart, size: 26),
        ),
        const SizedBox(width: 5),
        Text(n, style: TextStyle(color: _heart, fontWeight: FontWeight.w900, fontSize: n == '∞' ? 24 : 18, height: 1)),
      ]);
}

/// 🪙 دینارێن وانێ: هەر پرسیارەکا دروست (جارا ئێکێ) ٢ دینار؛ دووبارەکرن نیڤ
int lessonDinars(int correct, {bool redo = false}) {
  final d = Cfg.i('lesson_dinar') * correct;
  return redo ? (d / 2).ceil() : d;
}

Future<void> payLesson(int d) async {
  if (d > 0) await RewardsService.instance.grant([Reward.dinar(d)], '📚 وانە');
}
