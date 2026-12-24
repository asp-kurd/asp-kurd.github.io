import 'dart:async';
import 'package:flutter/material.dart';

import '../models.dart';
import '../services/progress_service.dart';
import '../royal.dart';
import '../ui.dart';
import '../wide.dart';
import '../services/app_settings.dart';
import '../services/backend.dart';
import '../services/rewards_service.dart';
import 'account_screens.dart';
import 'book_screen.dart';
import 'character_screen.dart';
import 'course_screens.dart';
import 'streak_screen.dart';
import '../services/social_service.dart';
import 'friends_screen.dart';
import 'games/game_session.dart';
import 'games/games_hub.dart';
import 'jobs_screen.dart';
import 'kurs_screen.dart';
import 'lesson_screen.dart';
import 'path_view.dart';
import 'dart:math' show min;
import '../data/path.dart';
import 'profile_screen.dart';
import 'shop_screen.dart';
import 'teacher_tasks.dart';
import 'widgets/mascot.dart';
import 'widgets/reward_fx.dart';
import 'voice_studio_screen.dart';

/// شاشەیا سەرەکی: فێربوون + ستۆدیۆیا دەنگی + پرۆفایل
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int get tab => homeTab.value;
  final progress = ProgressService.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeAlive.value == 0) homeTab.value = 0;
      homeAlive.value++;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) => homeAlive.value--);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([progress, Backend.instance, RewardsService.instance, homeTab]),
      builder: (context, _) {
        final n = progress.nativeLang;
        // 🔒 هەژمارا ب ناڤ تنێ پشتی ٣ رۆژان: دڤێت بهێتە پاراستن (پێشکەفتن ناچیت)
        if (Backend.instance.isGuest && Backend.instance.guestDaysLeft <= 0) return const GuestLockScreen();
        // 🔥 ستریک زێدە بوو (بۆ نموونە ژ یاریێ) ➔ شاشا ئاهەنگێ
        // 🦸 بکارهێنەرێن کەڤن: جارەکێ کاراکتەرێ خۆ هەلبژێرن
        if (Backend.instance.registered && !Backend.instance.isAdmin && progress.mascotId == null && !Backend.instance.flag('asked_mascot')) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false) || Backend.instance.flag('asked_mascot')) return;
            Backend.instance.setFlag('asked_mascot');
            Navigator.push(context, MaterialPageRoute(builder: (_) => const CharacterPickerScreen()));
          });
        }
        // 🪙 دیاریێن ئەدمینی + خەلاتێن چاڤەڕێ (دیالۆگ و فڕینا دیناران)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
          applyAdminGifts();
          RewardsService.instance.ensureQuests(); // 🎯 رۆژا نوو ➔ ٣ ئەرکێن نوو
          if (RewardsService.instance.pending.isNotEmpty && progress.streakEvent == null) showPendingRewards(context);
        });
        if (progress.streakEvent != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) maybeShowStreak(context);
          });
        }
        return Directionality(
          textDirection: n.direction,
          child: Backdrop(
            gold: true,
            child: Scaffold(
            appBar: tab == 0 ? _statsBar(context) : null,
            body: IndexedStack(
              index: tab,
              // نە const: دا دەمێ XP/دل دگوهۆڕن ژ نوو بهێنە ئاڤاکرن
              // ignore: prefer_const_constructors
              children: [
                // ignore: prefer_const_constructors
                _LearnPath(),
                // ignore: prefer_const_constructors
                BookScreen(),
                // ignore: prefer_const_constructors
                GamesHubScreen(),
                VoiceStudioScreen(key: ValueKey('studio_$n')),
                // ignore: prefer_const_constructors
                ProfileScreen(),
              ],
            ),
            // 🖥️ ل شاشەیێن مەزن مینیو ل لایەکی یە
            bottomNavigationBar: WideInfo.sideOf(context) ? null : RoyalNavBar(index: tab, onTap: (i) => homeTab.value = i, items: homeTabs()),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _statsBar(BuildContext context) {
    void shop() => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen()));
    Widget stat(String e, String v, Color c, {Widget? icon}) => Row(mainAxisSize: MainAxisSize.min, children: [
          icon ?? EmojiPic(e, size: 23),
          const SizedBox(width: 5),
          Text(v, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: c)),
        ]);
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 14,
      title: Row(children: [
        // 🪙 دینار (گوهۆڕینا زمانی نوکە تنێ ل پرۆفایلێ یە)
        DinarChip(target: true, onTap: shop),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: shop,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: AppColors.royal ? const Color(0xCC081634) : AppColors.card,
                border: Border.all(color: AppColors.royal ? const Color(0xFF2E569F) : AppColors.fg12, width: 1.5),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  StreakFlame(streak: progress.streak),
                  const SizedBox(width: 18),
                  stat('⚡', '${progress.xp}', AppColors.goldText),
                  const SizedBox(width: 18),
                  stat('❤️', progress.heartsText, const Color(0xFFFF6B6B)),
                  if (progress.nextHeartIn != null) ...[
                    const SizedBox(width: 6),
                    Text(_mmss(progress.nextHeartIn!), style: const TextStyle(fontSize: 11, color: Color(0xFFFF6B6B))),
                  ],
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// رێکا وانەیان (Skill path) — asp 2.22: بەش ➔ قۆناغ ➔ وانە (شێوە) ➔ کۆرس
class _LearnPath extends StatefulWidget {
  const _LearnPath();

  @override
  State<_LearnPath> createState() => _LearnPathState();
}

class _LearnPathState extends State<_LearnPath> {
  final _scroll = ScrollController();
  final _curKey = GlobalKey();
  bool _showJump = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    SocialService.instance.addListener(_onSocial);
    _loadSocial();
  }

  void _onSocial() {
    if (mounted) setState(() {});
  }

  /// 👥 هەڤال + لینکێ ڤەخواندنێ (?f= / ?t=)
  Future<void> _loadSocial() async {
    unawaited(Pro.refresh()); // ⭐
    final so = SocialService.instance;
    if (!await so.load()) return;
    final msg = await so.useInvite();
    if (msg != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: AppColors.green,
          content: Text(msg, textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))));
    }
  }

  @override
  void dispose() {
    SocialService.instance.removeListener(_onSocial);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final ctx = _curKey.currentContext;
    var off = true;
    if (ctx != null) {
      final box = ctx.findRenderObject() as RenderBox?;
      if (box != null && box.attached) {
        final y = toApp(context, box.localToGlobal(Offset.zero)).dy;
        final h = MediaQuery.of(context).size.height;
        off = y < 60 || y > h - 120;
      }
    }
    if (off != _showJump) setState(() => _showJump = off);
  }

  /// 🎯 بچە سەر وانەیا نوکە (ListView تنێ یێن نێزیک ئاڤا دکەت ➔ گاڤ ب گاڤ)
  bool _seeking = false;

  /// تنێ ئێک گەڕیان د ئێک دەم دا (نە ئەو ژ ڤێ ڕێکێ دەرباز ببیت)
  void _toCurrent({bool animate = false}) {
    if (_seeking || !mounted || !_scroll.hasClients) return;
    _seeking = true;
    final ctx0 = _curKey.currentContext;
    // دووری ژ سەری ڤە: ئەگەر وانەیا نوکە یا ل خوارێ بیت، ژ سەری دەستپێبکە
    if (ctx0 == null && _scroll.position.pixels > 0) _scroll.jumpTo(0);
    void step(int tries) {
      if (!mounted || !_scroll.hasClients) {
        _seeking = false;
        return;
      }
      final ctx = _curKey.currentContext;
      if (ctx != null) {
        _seeking = false;
        Scrollable.ensureVisible(ctx, alignment: 0.45, duration: Duration(milliseconds: animate ? 450 : 1))
            .then((_) => Future.delayed(const Duration(milliseconds: 120), () {
                  if (mounted) _onScroll();
                }));
        return;
      }
      final pos = _scroll.position;
      final next = min(pos.pixels + pos.viewportDimension * 0.8, pos.maxScrollExtent);
      if (tries > 120 || next <= pos.pixels) {
        _seeking = false;
        return;
      }
      _scroll.jumpTo(next);
      WidgetsBinding.instance.addPostFrameCallback((_) => step(tries + 1));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => step(0));
  }

  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final weak = p.weakConcepts;
    // 🏅 ئاهەنگا زێڕ / قۆناغ تەمام (پشتی زڤڕینێ ژ وانێ)
    if (PathFx.pendingGold != null || PathFx.pendingStage != null || PathFx.goldFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) maybeCelebratePath(context);
      });
    }
    return Stack(children: [
      ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
      children: [
        const AspHero(),
        const SizedBox(height: 6),
        if (pikoOn)
          PikoGreeting(
            worried: p.streakAtRisk,
            text: p.streakAtRisk
                ? tr(n, 'ئاگرێ تە دێ ڤەمریت! 🔥 ئێک وانە بەسە.', 'Dein Feuer geht aus! 🔥 Eine Lektion genügt.', 'Your fire is going out! 🔥 One lesson is enough.')
                : p.todayXp > 0
                    ? tr(n, 'دەستخۆش! ئەڤرۆ تە خواند 🎉 وانەیەکا دی؟', 'Super! Heute schon gelernt 🎉 Noch eine?', 'Well done today! 🎉 One more?')
                    : '${tr(n, 'سلاڤ', 'Hallo', 'Hi')}${Backend.instance.registered ? ' ${aspHandle(Backend.instance.name)}' : ''}! 👋\n${tr(n, 'ئەڤرۆ دێ چ فێر بین؟', 'Was lernen wir heute?', 'What shall we learn today?')}',
          )
        else if (Backend.instance.registered)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text('${tr(n, 'سلاڤ', 'Hallo', 'Hi')} ${aspHandle(Backend.instance.name)} 👋',
                textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 23, fontWeight: FontWeight.bold)),
          ),
        // 🔒 هەژمارێن ب ناڤ تنێ: ٣ رۆژ — پاشان دڤێت Google / Facebook / ئیمەیل گرێبدەت
        if (Backend.instance.isGuest &&
            !Backend.instance.flag('nag_${DateTime.now().toIso8601String().substring(0, 10)}'))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GuestBanner(
              onClose: () => Backend.instance.setFlagNotify('nag_${DateTime.now().toIso8601String().substring(0, 10)}'),
            ),
          ),
        if (p.streakAtRisk)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFF4B4B), Color(0xFFFF9600)]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(children: [
              const EmojiPic('⏳', size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tr(n, 'دەمەکێ کێم ماوە! وانەیەکا کورت بکە دا Streak ـا تە (${p.streak} 🔥) نەچیت.',
                      'Nicht mehr viel Zeit! Mach eine kurze Lektion für deine Serie (${p.streak} 🔥).',
                      'Not much time left! Do a short lesson to keep your ${p.streak} 🔥 streak.'),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ]),
          ),
        if (Backend.instance.unread > 0)
          GlowCard(
            margin: const EdgeInsets.only(bottom: 12),
            color: goldDeep,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
            child: Row(children: [
              const EmojiPic('🎁', size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(children: [
                  Text(Backend.instance.messages.firstWhere((m) => !m.read).title,
                      maxLines: 2, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.fg)),
                  const SizedBox(height: 3),
                  Text(tr(n, 'نامەیەکا نوو ژ ASP', 'Neue Nachricht', 'New message'),
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: AppColors.goldText)),
                ]),
              ),
              const SizedBox(width: 12),
              const EmojiPic('💌', size: 40),
            ]),
          ),
        const TeacherTaskCards(),
        _continueCard(context, p),
        // 📗 پەرتووک و سکانەر: ل جهەکی کو ئێکسەر دیار بیت
        if (n == AppLanguage.badini && p.targetLang == AppLanguage.german) const Padding(padding: EdgeInsets.only(bottom: 12), child: KursBanner()),
        _quickRow(context, p, weak),
        if (SocialService.instance.available == true) const FriendsTile(),
        const SizedBox(height: 8),
        // 🇩🇪 تاقیکرنا ئاستی و ئەزموونا A1 یێن ئەلمانینە
        if (p.targetLang == AppLanguage.german) ...[
          _examCards(context, p),
          const SizedBox(height: 12),
        ],
        ...buildPathItems(context, currentKey: _curKey),
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Center(child: Text('asp 2.25', style: TextStyle(color: AppColors.fg30, fontSize: 12))),
        ),
      ],
    ),
      if (_showJump && p.currentLesson != null)
        Positioned(
          bottom: 16,
          left: n.direction == TextDirection.rtl ? 16 : null,
          right: n.direction == TextDirection.rtl ? null : 16,
          child: FloatingActionButton.small(
            heroTag: 'toCurrent',
            backgroundColor: p.currentLesson!.stage.color,
            foregroundColor: Colors.white,
            onPressed: () => _toCurrent(animate: true),
            child: const Icon(Icons.my_location_rounded),
          ),
        ),
    ]);
  }

  /// 🎯 تاقیکرنا ئاستی + 🏆 ئەزموونا A1
  Widget _examCards(BuildContext context, ProgressService p) {
    final n = p.nativeLang;
    final best = p.examBest('final');
    Widget card(String emoji, String title, String sub, Color c, Color c2, VoidCallback onTap) => Expanded(
          child: GlowCard(
            onTap: onTap,
            color: c,
            color2: c2,
            vivid: true,
            radius: 22,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: EmojiPic(emoji, size: 74)),
              const SizedBox(height: 8),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Colors.white)),
              const SizedBox(height: 2),
              Row(children: [
                Expanded(
                  child: Text(sub,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Color(0xDDFFFFFF), fontWeight: FontWeight.w700)),
                ),
                const RoundArrow(),
              ]),
            ]),
          ),
        );
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        card('🎯', tr(n, 'تاقیکرنا ئاستی', 'Einstufungstest', 'Placement test'),
            p.placementDone ? tr(n, 'جارەکا دی تاقی بکە', 'Nochmal', 'Try again') : tr(n, 'تو چەند دزانی؟', 'Was kannst du?', 'What do you know?'),
            const Color(0xFF1B8CFF), const Color(0xFF1149C9), () => openPlacement(context)),
        const SizedBox(width: 12),
        card('🏆', tr(n, 'ئەزموونا A1', 'Prüfung A1', 'A1 exam'),
            best == null ? tr(n, 'وەکی Goethe و ÖSD', 'wie Goethe & ÖSD', 'Goethe & ÖSD style') : '${tr(n, 'باشترین', 'Beste', 'Best')}: $best%',
            const Color(0xFFFFA51F), const Color(0xFFD96A00), () => openFinalExam(context)),
      ]),
    );
  }

  /// ▶️ ژ وێرێ یا تو لێ: وانەیا نوکە
  Widget _continueCard(BuildContext context, ProgressService p) {
    final l = p.currentLesson;
    if (l == null) return const SizedBox.shrink();
    final n = p.nativeLang;
    final done = p.coursesDone(l);
    return GlowCard(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF35B53C),
      color2: const Color(0xFF12873A),
      vivid: true,
      radius: 22,
      onTap: () => openLessonSheet(context, l),
      child: Row(children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 8, offset: const Offset(0, 3))]),
          child: const Icon(Icons.play_arrow_rounded, size: 40, color: Color(0xFF1E9A33)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(done == 0 && l.stage.gIndex == 0 && l.index == 0 ? tr(n, 'دەستپێبکە', 'Los geht’s', 'Start') : tr(n, 'بەردەوام بە', 'Weiterlernen', 'Continue'),
                style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13.5, fontWeight: FontWeight.w800)),
            Text(l.unit.title(n).replaceFirst(RegExp(r'^(قۆناغا [٠-٩]+: |Einheit \d+: |Unit \d+: )'), ''),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18.5, fontWeight: FontWeight.w900, height: 1.4)),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: l.courses == 0 ? 0 : done / l.courses, minHeight: 8, color: const Color(0xFFFFE066), backgroundColor: Colors.black.withValues(alpha: .28)),
            ),
          ]),
        ),
      ]),
    );
  }

  /// 🔁 دووبارەکرن · خەلەتی · ڕاهێنانا ئازاد · 💼 کار — کارتێن بچووک، دوو ل ڕەخ ئێک
  Widget _quickRow(BuildContext context, ProgressService p, List<WordConcept> weak) {
    final n = p.nativeLang;
    final tiles = <Widget>[
      if (p.dueConcepts.isNotEmpty)
        _mini('🔁', const Color(0xFF2FB344), tr(n, 'دووبارەکرن', 'Wiederholen', 'Review'),
            tr(n, '${p.dueConcepts.length} پەیڤ', '${p.dueConcepts.length} Wörter', '${p.dueConcepts.length} words'),
            () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => GameSessionScreen(kind: null, concepts: p.dueConcepts.take(10).toList()))),
            highlight: true),
      if (weak.isNotEmpty)
        _mini('🏅', const Color(0xFFE8891C), tr(n, 'خەلەتی', 'Fehler', 'Mistakes'),
            tr(n, '${weak.length} پەیڤ', '${weak.length} Wörter', '${weak.length} words'), () => _open(context, null, weak)),
      _mini('🏋️', const Color(0xFF1E90FF), tr(n, 'ڕاهێنانا ئازاد', 'Freies Training', 'Free practice'),
          tr(n, '٨ پەیڤ', '8 Wörter', '8 words'), () {
        final pool = [
          for (final l in pathLessons)
            if (p.lessonDone(l) || p.coursesDone(l) > 0) ...l.concepts,
        ]..shuffle();
        if (pool.length < 4) pool.addAll(pathLessons.take(3).expand((l) => l.concepts));
        _open(context, null, pool.take(8).toList());
      }),
      if (p.targetLang == AppLanguage.german)
        _mini('💼', const Color(0xFF9A4DFF), tr(n, 'پەیڤێن کاری', 'Beruf', 'Work words'),
            tr(n, '١٥ کار · A1', '15 Berufe · A1', '15 jobs · A1'),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const JobsScreen()))),
    ];
    return Column(children: [
      for (var i = 0; i < tiles.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: 12),
              Expanded(child: i + 1 < tiles.length ? tiles[i + 1] : const SizedBox()),
            ]),
          ),
        ),
    ]);
  }

  Widget _mini(String emoji, Color color, String title, String sub, VoidCallback onTap, {bool highlight = false}) => GlowCard(
        onTap: onTap,
        color: color,
        vivid: highlight,
        padding: const EdgeInsets.fromLTRB(10, 11, 10, 11),
        child: Row(children: [
          EmojiPic(emoji, size: 44),
          const SizedBox(width: 9),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: GlowCard.ink(highlight))),
              const SizedBox(height: 1),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: GlowCard.ink2(highlight), fontSize: 13, fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
      );

  void _open(BuildContext context, LessonUnit? unit, List<WordConcept> concepts) {
    final p = ProgressService.instance;
    if (p.hearts <= 0) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(tr(p.nativeLang, 'دلێن تە نەمان 💔', 'Keine Herzen mehr 💔', 'Out of hearts 💔')),
          content: Text(tr(p.nativeLang, '${heartEvery()} دلەک ب خۆ دزڤڕیت ❤️ دلێ بهێت پشتی: ${_mmss(p.nextHeartIn ?? Duration.zero)}',
              'Alle ${ProgressService.heartRegen.inMinutes} Min. kommt ein Herz zurück ❤️ Nächstes in ${_mmss(p.nextHeartIn ?? Duration.zero)}',
              'A heart comes back every ${ProgressService.heartRegen.inMinutes} min ❤️ Next in ${_mmss(p.nextHeartIn ?? Duration.zero)}')),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => unit != null && unit.isAlphabet && concepts.where((c) => c.letter != null).length >= 2
              ? LetterLessonScreen(unit: unit)
              : InteractiveLessonScreen(unit: unit, concepts: concepts)),
    );
  }
}

String _mmss(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
