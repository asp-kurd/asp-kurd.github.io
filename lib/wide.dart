import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'royal.dart';
import 'services/progress_service.dart';
import 'services/rewards_service.dart';
import 'services/sfx.dart';
import 'services/theme_service.dart';
import 'ui.dart';

/// 🖥️ شاشەیێن مەزن (لاپتۆپ، کۆمپیوتەر، iPad ب پانی):
/// ئەپ د ستوونەکا رێک دا ل ناڤەڕاستێ دمینیت (نە درێژکری)، مێنیو ل لایەکی و پێشکەفتن ل لایێ دی.
/// ل سەر مۆبایلێ چ تشت ناگوهۆڕیت.
const _wideFrom = 700.0; // ژ ڤێ پانیێ پێدا
const _colW = 540.0; // پانیا ئەپێ (یەکەیێن لۆجیکی)
const _sideW = 270.0;

/// تابا نوکە یا سەرەکی (مێنیویا خوارێ و مێنیویا لایەکی هەمان ژمارێ ب کار دئینن)
final ValueNotifier<int> homeTab = ValueNotifier(0);

/// ئایا شاشا سەرەکی یا ڤەکرییە؟
final ValueNotifier<int> homeAlive = ValueNotifier(0);

/// هەژمارا پەڕێن ڤەکری — پتر ژ ١: وانەیەک یان دیالۆگەک ڤەکرییە ➔ مێنیویا لایەکی دهێتە گرتن
final ValueNotifier<int> _routes = ValueNotifier(0);

void _later(VoidCallback f) => SchedulerBinding.instance.addPostFrameCallback((_) => f());

class RouteCounter extends NavigatorObserver {
  RouteCounter._();
  static final instance = RouteCounter._();
  void _add(int d) {
    _later(() => _routes.value += d);
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _add(1);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _add(-1);
  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _add(-1);
}

/// ل کۆمپیوتەری لیستێن لایەکی ب ماوسی ژی دهێنە راکێشان
class AspScroll extends MaterialScrollBehavior {
  const AspScroll();
  @override
  Set<PointerDeviceKind> get dragDevices => PointerDeviceKind.values.toSet();
}

/// ئایا مێنیویا لایەکی دیارە؟ (هنگێ یا خوارێ ناهێتە نیشاندان)
class WideInfo extends InheritedWidget {
  final bool side;
  const WideInfo({super.key, required this.side, required super.child});
  static bool sideOf(BuildContext c) => c.dependOnInheritedWidgetOfExactType<WideInfo>()?.side ?? false;
  @override
  bool updateShouldNotify(WideInfo old) => old.side != side;
}

/// جهەک ل سەر شاشێ ➔ جهێ وی د ناڤ ئەپێ دا (ئەپ ل شاشەیێن مەزن نە ل گۆشەیێ شاشێ یە)
Offset toApp(BuildContext context, Offset global) {
  final box = Overlay.maybeOf(context, rootOverlay: true)?.context.findRenderObject();
  return box is RenderBox && box.hasSize ? box.globalToLocal(global) : global;
}

class WideShell extends StatelessWidget {
  final Widget child;
  const WideShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width, h = mq.size.height;
    // هەمان دارا ویجێتان ل هەمی پانیان: دەمێ پەنجەرە دهێتە گوهۆڕین، وانە ژ نوو دەستپێناکەت
    final wide = w >= _wideFrom;
    final s = wide ? (h / 860).clamp(1.0, 1.6).toDouble() : 1.0;
    final side = wide && w >= (_colW + 2 * _sideW + 60) * s;
    final cw = wide ? (_colW * s).clamp(0.0, w - 40).toDouble() : w;
    final logical = Size(cw / s, h / s);
    final dir = ProgressService.instance.nativeLang.direction;
    return WideInfo(
      side: side,
      child: Material(
        color: AppColors.dark ? const Color(0xFF040C20) : const Color(0xFFDCE6F7),
        child: Stack(children: [
          if (wide) Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _DeskPaint(AppColors.dark)))),
          if (side) ...[
            _Side(rtl: dir == TextDirection.rtl, start: true, top: 0, bottom: 0, gap: (w - cw) / 2, child: _Scaled(s: s, child: const _SideNav())),
            _Side(rtl: dir == TextDirection.rtl, start: false, top: 0, bottom: 0, gap: (w - cw) / 2, child: _Scaled(s: s, child: const _SideStats())),
          ],
          Positioned(
            left: (w - cw) / 2,
            top: 0,
            width: cw,
            height: h,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: wide ? Border.symmetric(vertical: BorderSide(color: goldDeep.withValues(alpha: AppColors.dark ? .55 : .45), width: 1.2)) : null,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(boxShadow: [if (wide) BoxShadow(color: Colors.black.withValues(alpha: AppColors.dark ? .55 : .16), blurRadius: 40)]),
                child: ClipRect(
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: SizedBox.fromSize(
                      size: logical,
                      child: MediaQuery(
                        data: wide ? mq.copyWith(size: logical, devicePixelRatio: mq.devicePixelRatio * s, viewInsets: mq.viewInsets / s, padding: mq.padding / s, viewPadding: mq.viewPadding / s) : mq,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// لایێ دەستپێکێ / دووماهیێ ل دویف ئاراستەیا زمانی، نێزیکی ستوونێ
class _Side extends StatelessWidget {
  final bool rtl, start;
  final double top, bottom, gap;
  final Widget child;
  const _Side({super.key, required this.rtl, required this.start, required this.top, required this.bottom, required this.gap, required this.child});
  @override
  Widget build(BuildContext context) {
    final right = rtl == start;
    return Positioned(
      top: top,
      bottom: bottom,
      width: gap,
      left: right ? null : 0,
      right: right ? 0 : null,
      child: Align(alignment: right ? Alignment.topLeft : Alignment.topRight, child: child),
    );
  }
}

class _Scaled extends StatelessWidget {
  final double s;
  final Widget child;
  const _Scaled({required this.s, required this.child});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, box) => SizedBox(
          width: _sideW * s,
          height: box.maxHeight,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: _sideW,
              height: box.maxHeight / s,
              child: Directionality(textDirection: ProgressService.instance.nativeLang.direction, child: child),
            ),
          ),
        ),
      );
}

/// تابێن سەرەکی — ئێک جه بۆ مێنیویا خوارێ و یا لایەکی
List<(IconData, String)> homeTabs() {
  final n = ProgressService.instance.nativeLang;
  return [
    (Icons.home_rounded, tr(n, 'فێربوون', 'Lernen', 'Learn')),
    (Icons.menu_book_rounded, tr(n, 'رێزمان', 'Grammatik', 'Grammar')),
    (Icons.sports_esports_rounded, tr(n, 'یاری', 'Spiele', 'Games')),
    (Icons.mic_rounded, tr(n, 'دەنگێ من', 'Meine Stimme', 'My Voice')),
    (Icons.person_rounded, tr(n, 'پرۆفایل', 'Profil', 'Profile')),
  ];
}

class _SideNav extends StatelessWidget {
  const _SideNav();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([homeTab, homeAlive, _routes, ProgressService.instance, ThemeController.instance]),
        builder: (context, _) {
          final free = _routes.value <= 1;
          final items = homeTabs();
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const AspHero(),
              const SizedBox(height: 22),
              if (homeAlive.value > 0)
                IgnorePointer(
                  ignoring: !free,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: free ? 1 : .35,
                    child: Column(children: [
                      for (var i = 0; i < items.length; i++) _NavItem(icon: items[i].$1, label: items[i].$2, on: homeTab.value == i, onTap: () => homeTab.value = i),
                    ]),
                  ),
                ),
            ]),
          );
        },
      );
}

class _NavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.on, required this.onTap});
  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool hover = false;
  @override
  Widget build(BuildContext context) {
    final sel = AppColors.royal ? AppColors.gold : AppColors.accent;
    final c = widget.on ? sel : (AppColors.dark ? const Color(0xFFC9D6F2) : AppColors.fg60);
    return Semantics(
      button: true,
      selected: widget.on,
      label: widget.label,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => hover = true),
        onExit: (_) => setState(() => hover = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!widget.on) Sfx.tap();
            widget.onTap();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: sel.withValues(alpha: widget.on ? .14 : (hover ? .07 : 0)),
              border: Border.all(color: sel.withValues(alpha: widget.on ? 1 : 0), width: 1.8),
            ),
            child: Row(children: [
              Icon(widget.icon, size: 28, color: c),
              const SizedBox(width: 14),
              Text(widget.label, style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: widget.on ? FontWeight.w900 : FontWeight.w600, color: c)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _SideStats extends StatelessWidget {
  const _SideStats();
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([ProgressService.instance, RewardsService.instance, homeAlive, ThemeController.instance]),
        builder: (context, _) {
          if (homeAlive.value == 0) return const SizedBox.shrink();
          final p = ProgressService.instance, r = RewardsService.instance, n = p.nativeLang;
          final box = BoxDecoration(
            color: AppColors.dark ? const Color(0xCC0A1B40) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.dark ? const Color(0xFF24478C) : AppColors.fg12, width: 1.4),
          );
          Widget stat(String e, String v, String l) => Expanded(
                child: Column(children: [
                  EmojiPic(e, size: 30),
                  const SizedBox(height: 4),
                  Text(v, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                  Text(l, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.fg60)),
                ]),
              );
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                decoration: box,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  stat('🔥', '${p.streak}', tr(n, 'رۆژێن ل دویف ئێک', 'Tage in Folge', 'day streak')),
                  stat('⚡', '${p.todayXp}', tr(n, 'XP یێن ئەڤرۆ', 'XP heute', 'XP today')),
                  stat('⭐', '${p.xp}', tr(n, 'هەمی XP', 'XP gesamt', 'total XP')),
                ]),
              ),
              if (r.quests.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: box,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(tr(n, 'ئەرکێن ئەڤرۆ', 'Heutige Aufgaben', "Today's tasks"),
                        style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.fg)),
                    for (final q in r.quests)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(children: [
                          EmojiPic(q.done ? '✅' : q.emoji, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(q.title(n), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.fg, height: 1.35)),
                              const SizedBox(height: 5),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  minHeight: 7,
                                  value: q.done || q.target <= 0 ? 1 : (r.questValue(q.kind) / q.target).clamp(0.0, 1.0),
                                  color: q.done ? AppColors.green : AppColors.gold,
                                  backgroundColor: AppColors.fg12,
                                ),
                              ),
                            ]),
                          ),
                        ]),
                      ),
                  ]),
                ),
              ],
            ]),
          );
        },
      );
}

/// پاشبنەما: شین و زێڕی یێ هێمن
class _DeskPaint extends CustomPainter {
  final bool dark;
  const _DeskPaint(this.dark);
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
        r,
        Paint()
          ..shader = RadialGradient(
                  center: const Alignment(0, -.35),
                  radius: 1.1,
                  colors: dark ? const [Color(0xFF12397C), Color(0xFF07163A), Color(0xFF030A1C)] : const [Color(0xFFF7FAFF), Color(0xFFE3ECFB), Color(0xFFD2DFF5)],
                  stops: const [0, .55, 1])
              .createShader(r));
    for (var i = 0; i < 3; i++) {
      final y = size.height * (.62 + .13 * i);
      final p = Path()
        ..moveTo(0, y)
        ..cubicTo(size.width * .28, y - size.height * .22, size.width * .64, y + size.height * .20, size.width, y - size.height * .12);
      canvas.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6 - i * .3
            ..shader = LinearGradient(colors: [
              const Color(0x00E9A21B),
              Color.fromRGBO(233, 162, 27, dark ? .42 - i * .1 : .34 - i * .08),
              const Color(0x00E9A21B),
            ]).createShader(r));
    }
  }

  @override
  bool shouldRepaint(_DeskPaint old) => old.dark != dark;
}
