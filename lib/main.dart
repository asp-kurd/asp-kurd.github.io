import 'dart:async';
import 'package:flutter/material.dart';

import 'config.dart';
import 'data/book.dart';
import 'data/cloze_bank.dart';
import 'data/curriculum.dart';
import 'data/tr_fixes.dart';
import 'data/tree.dart';
import 'services/rewards_service.dart';
import 'royal.dart';
import 'data/examples.dart';
import 'data/replies.dart';
import 'data/course_plan.dart';
import 'data/exams.dart';
import 'screens/widgets/lesson_note.dart';
import 'screens/account_screens.dart';
import 'screens/pro_screen.dart';
import 'screens/admin_settings.dart';
import 'screens/profile_screen.dart';
import 'screens/admin_cast.dart';
import 'screens/admin_screens.dart';
import 'screens/admin_translations.dart';
import 'services/app_settings.dart';
import 'services/backend.dart';
import 'services/push_stub.dart' if (dart.library.js_interop) 'services/push_web.dart';
import 'services/updater_stub.dart' if (dart.library.js_interop) 'services/updater_web.dart';
import 'screens/character_screen.dart';
import 'screens/book_screen.dart';
import 'screens/games/extra_games.dart';
import 'screens/games/games_hub.dart';
import 'screens/games/goethe_mock.dart';
import 'screens/friends_screen.dart';
import 'screens/grammar_screen.dart';
import 'screens/voice_backup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/league_preview.dart';
import 'screens/mascot_demo.dart';
import 'screens/admin_tools.dart' show TreeEditor;
import 'screens/install_gate.dart';
import 'screens/chat_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/widgets/reward_fx.dart';
import 'data/pics.dart';
import 'data/path.dart';
import 'screens/path_view.dart' show PathFx, openJump;
import 'screens/onboarding_screen.dart';
import 'services/clone_service.dart';
import 'services/progress_service.dart';
import 'services/sfx.dart';
import 'services/social_service.dart';
import 'data/cast.dart';
import 'data/glossary.dart';
import 'data/links.dart';
import 'services/theme_service.dart';
import 'services/voice_service.dart';
import 'screens/lesson_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/widgets/mascot.dart' show MascotChar;
import 'screens/widgets/piko.dart';
import 'screens/piko_wear_screen.dart';
import 'screens/widgets/daily_tasks.dart';
import 'screens/widgets/hearts_ui.dart';
import 'screens/games/game_session.dart';
import 'screens/games/game_kind.dart';
import 'screens/book_screen.dart' show ChapterScreen;
import 'screens/kurs_screen.dart';
import 'data/book.dart';
import 'data/book_practice.dart';
import 'data/kurs.dart';
import 'screens/settings_screen.dart';
import 'screens/social_links.dart';
import 'screens/widgets/tap_words.dart';
import 'screens/summary_screen.dart';
import 'screens/streak_screen.dart';
import 'screens/widgets/combo.dart' show ToastDemo;
import 'models.dart';
import 'ui.dart';
import 'wide.dart';

/// ئیمەیلا هەژمارێ ژ لینکێ ئەپا سەر شاشێ (پاسۆرد پێدڤییە)
String? handoffEmail;

/// 🛡️ پەڕێ ئەدمینی تنێ ب ڤی لینکی ڤەدبیت: https://asp-poya.com/?admin=asp-d7k2
const _adminKey = 'asp-d7k2';
/// یان پەڕێ جودا: https://asp-poya.com/asp-d7k2/ (بۆ Home Screen)
final bool adminMode = Uri.base.queryParameters['admin'] == _adminKey || isAdminPage;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 🔐 iPhone: Google/Facebook ل پەنجەرەکا جودا تەمام بوو ➔ تنێ «Done» (ئەپا سەر شاشێ تۆکنێ دخوینیت)
  if (oauthOverlay) {
    runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: OAuthDoneScreen()));
    return;
  }
  unawaited(SocialService.rememberInvite()); // 🔗 ?f=… / ?t=…
  startAutoUpdate(const String.fromEnvironment('BUILD_ID'));
  await Backend.instance.init();
  // ⚡ هەمی پێکڤە (نە ل دویف ئێک) ➔ ئەپ زووتر ڤەدبیت
  await Cfg.load(); // ⚙️ دل، خەلات، Pro (ژ ئەدمینی)
  await CastStore.load(); // 👥 ناڤێن کاراکتەران (بەری ناڤەرۆکێ)
  // تاقیکرن: ?demo=…&rn=safin:Rebaz:رێباز
  final rn = Uri.base.queryParameters['rn'];
  if (Uri.base.queryParameters['demo'] != null && rn != null) {
    final p = rn.split(':');
    if (p.length == 3) CastStore.names[p[0]] = {'l': p[1], 'k': p[2]};
  }
  await Future.wait<void>([
    Backend.instance.contentOverride('curriculum', fresh: false).then(loadCurriculum),
    loadClozeBank(),
    TrFixes.load().then((_) => loadExamples()),
    loadReplies(),
    loadBook(),
    Exams.load(),
    RewardsService.instance.init(),
    VoiceService.instance.init(),
    CloneService.instance.load(),
    ThemeController.instance.load(),
    Glossary.load(),
    LessonNote.load(),
    SocialLinks.load(),
  ]);
  Backend.instance.contentOverride('tree', fresh: false).then(loadTree); // 🌳 ناڤێن دارێ ژ ئەدمینی
  await ProgressService.instance.init();
  // 👥 کاراکتەرێ نوو یێ ئەدمینی: وێنەیێن وی ل پشتێ بار بکە
  final myChar = ProgressService.instance.mascotId;
  if (myChar != null && (CastStore.customById(myChar) != null || CastStore.overrides(myChar).isNotEmpty)) {
    unawaited(CastStore.ensureImages(myChar));
  }
  await Kurs.init();
  await Kurs.takeCarry(Uri.base.queryParameters['k']).catchError((_) {}); // 📗 پێشکەفتنا پەرتووکێ ژ Safari
  // 📲 iPhone: ئەپا سەر شاشێ ب کۆدێ لینکی هەمان هەژمار بەردەوام دکەت (نە ژ نوی)
  final handoff = Uri.base.queryParameters['h'];
  if (adminMode && !isAdminPage) prepareAdminHomeScreen();
  if (!adminMode && handoff != null && Backend.instance.enabled && !Backend.instance.registered && (isStandalone || !handoff.startsWith('r'))) {
    try {
      final res = await Backend.instance.handoffLogin(handoff).timeout(const Duration(seconds: 12));
      if (res == null) {
        await ProgressService.instance.syncFromCloud(preferServer: true).timeout(const Duration(seconds: 12));
      } else if (res.startsWith('email:')) {
        handoffEmail = res.substring(6);
      } else if (res.startsWith('oauth:')) {
        handoffEmail = ''; // 🔐 Google/Facebook ➔ ب هەمان دوگمێ بچە ژوور
      }
    } catch (_) {}
  }
  // ☁️ پێشکەفتن: ئەگەر ل مۆبایلەکا دی پێشکەفتنەکا مەزنتر هەبیت، وێ بینە؛ یان یا ڤێرێ بپارێزە
  if (!adminMode && Backend.instance.registered && !Backend.instance.isAdmin) {
    unawaited(ProgressService.instance.syncFromCloud(preferServer: Backend.instance.switchedAccount).catchError((_) => false));
  }
  if (Uri.base.queryParameters['demo'] != null) await A1Summary.load();
  // ?theme=light|dark — بۆ تاقیکرنێ
  // ?target=en — بۆ تاقیکرنا رێکا ئینگلیزی
  if (Uri.base.queryParameters['demo'] != null && Uri.base.queryParameters['target'] == 'en') {
    ProgressService.instance.targetLang = AppLanguage.english;
  }
  // ?native=en|de — زمانێ رووکاری
  if (Uri.base.queryParameters['demo'] != null && Uri.base.queryParameters['native'] != null) {
    ProgressService.instance.nativeLang = Uri.base.queryParameters['native'] == 'de' ? AppLanguage.german : AppLanguage.english;
  }
  if (Uri.base.queryParameters['demo'] != null) Pro.test = const {'0': false, '1': true}[Uri.base.queryParameters['pro']];
  final qt = Uri.base.queryParameters['theme'];
  if (qt == 'light' || qt == 'dark' || qt == 'red' || qt == 'pink') AppColors.mode = qt!;
  runApp(const ZimanProApp());
  ThemeController.instance.markStarted();
  unawaited(VoiceService.instance.warmFx());
  // 🔔 نامەکا نوو ➔ ئاوازا ASP
  Backend.onIncoming = Sfx.notify;
  listenPush(() => Backend.instance.loadMessages());
  // 🔄 پشتی ڤەکرنێ ب ٨ چرکان: ناڤونیشانێ ئاگەهداریێ نوو بکە دا هەردەم بگەهیت
  if (Uri.base.queryParameters['demo'] == null && !adminMode) {
    Timer(const Duration(seconds: 8), () async {
      if (!Backend.instance.registered) return;
      final sub = await refreshPush(AppConfig.vapidPublicKey);
      if (sub != null) await Backend.instance.savePushSubscription(sub).catchError((_) {});
    });
  }
  onBackOnline(ProgressService.instance.flushNow); // 📶 پێشکەفتنا نەهاتییە ناردن
  // Safari ل iPhone: لینکێ ئامادە بکە دا «Add to Home Screen» هەژمارێ دگەل خۆ ببەت
  // (هەژمارا نوو یا Google ژی، بەری کو ناڤ هاتبیتە نڤیسین) ➔ ل هەر شاشەکێ بیت، ئەپا سەر شاشێ Google دووبارە ناپرسیت
  if (!adminMode && platformKind == 'ios' && !isStandalone && Backend.instance.userId != null && !Backend.instance.isAdmin) {
    unawaited(Backend.instance.handoffCode(install: true).then((c) {
      if (c != null) prepareHomeScreenHandoff(c);
    }).catchError((_) {}));
  }
}

class ZimanProApp extends StatelessWidget {
  const ZimanProApp({super.key});

  static ThemeData _theme() {
    final dark = AppColors.dark;
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.accent, brightness: dark ? Brightness.dark : Brightness.light);
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      // لاتینی/ئەلمانی/ئینگلیزی ب Roboto؛ هەر پیتەکا کوردی/عەرەبی ب Shasenem
      fontFamily: 'Roboto',
      fontFamilyFallback: const ['Shasenem', 'Sarchia'],
      colorScheme: scheme.copyWith(surface: AppColors.bg, onSurface: AppColors.fg),
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: RoyalTransitions.theme,
      cardColor: AppColors.card,
      dividerColor: AppColors.fg12,
      appBarTheme: AppBarTheme(backgroundColor: Colors.transparent, foregroundColor: AppColors.fg, elevation: 0, scrolledUnderElevation: 0),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: AppColors.card),
      dialogTheme: DialogThemeData(backgroundColor: AppColors.card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, fontFamily: 'Roboto', fontFamilyFallback: ['Shasenem', 'Sarchia']))),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), side: BorderSide(color: AppColors.fg24, width: 2))),
      badgeTheme: const BadgeThemeData(backgroundColor: Color(0xFFE8202E), textColor: Colors.white),
      snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: AppColors.bg),
    );
  }

  static Widget? _demo() {
    final d = Uri.base.queryParameters['demo'];
    if (d == null) return null;
    return switch (d) {
      'mascot' => const MascotDemo(),
      'pick' => const CharacterPickerScreen(),
      'book' => const Scaffold(body: BookScreen()),
      'kurs' => () {
          Kurs.useTarget();
          return const KursScreen();
        }(),
      'kurslock' => () {
          final r = Kurs.parse(Uri.base.queryParameters['n'] ?? '9')!;
          Kurs.book = r.$1;
          return kursPage(r.$2);
        }(),
      'teach' => () {
          final r = Kurs.parse(Uri.base.queryParameters['n'] ?? '1')!;
          Kurs.book = r.$1;
          return FutureBuilder<void>(
              future: Kurs.load(),
              builder: (_, s) => Kurs.lessons.isEmpty ? const SizedBox() : KursTeacherScreen(lesson: Kurs.find(r.$2)!, onQuiz: () {}));
        }(),
      'welcome' => WelcomeScreen(next: () => const InstallGateScreen()),
      'reopen' => ReopenScreen(next: () => const HomeScreen(), force: true),
      'setup' => const SetupScreen(next: HomeScreen()),
      'exam40' => () {
          Kurs.book = Kurs.parse(Uri.base.queryParameters['n'] ?? '40')!.$1;
          return FutureBuilder<void>(
              future: Kurs.load(),
              builder: (_, s) {
                if (Kurs.lessons.isEmpty) return const SizedBox();
                final k = int.tryParse(Uri.base.queryParameters['i'] ?? '') ?? 0, qs = Kurs.finalExam().sublist(k);
                final (p, n) = Kurs.finalParts(25);
                return QuizScreen(examId: 'demo', title: 'ئەزموونا دووماهیێ', lang: Kurs.book.lang, questions: qs, partTitles: p.sublist(k), partNotes: n);
              });
        }(),
      'mail' => () {
          Kurs.book = Kurs.parse(Uri.base.queryParameters['n'] ?? '41')!.$1;
          return FutureBuilder<void>(future: Kurs.load(), builder: (_, s) => Kurs.mails.isEmpty ? const SizedBox() : const KursMailTask(i: 0, demo: true));
        }(),
      'keep' => const KursKeepDemo(),
      'kurscert' => const KursCertScreen(percent: 88),
      'letters' => LetterLessonScreen(unit: appCurriculum.firstWhere((u) => u.isAlphabet)),
      'gpractice' => const _GramPracticeDemo(),
      'article' => const ArticleGameScreen(),
      'backup' => const VoiceBackupScreen(),
      'leader' => const LeaderboardScreen(),
      'conj' => const ConjugationGameScreen(),
      'goethe' => GoetheMockScreen(
          test: int.tryParse(Uri.base.queryParameters['t'] ?? '') ?? 0,
          only: int.tryParse(Uri.base.queryParameters['p'] ?? ''),
          pos: int.tryParse(Uri.base.queryParameters['i'] ?? '') ?? 0),
      'games' => const Scaffold(body: GamesHubScreen()),
      // 🧪 جووتان: پەیڤێن وانا ئێکێ یا ئەلمانی (سلاڤ + رستە) ➔ دڤێت رستە ب نڤیسین بن نە ب ئیمۆجی
      'matchgame' => GameSessionScreen(
          kind: GameKind.matchPairs,
          concepts: Uri.base.queryParameters['g'] == '1'
              ? allConcepts.where((c) => RegExp(r'^(Hallo|Tschüs|Guten Morgen|Herzlich|Woher|Ich komme aus)').hasMatch(c.de)).take(8).toList()
              : [for (final u in appCurriculum.where((u) => u.section >= 1).take(int.tryParse(Uri.base.queryParameters['u'] ?? '') ?? 1)) ...u.concepts]),
      'gram4' => const GrammarLektionScreen(n: 4),
      'grammar' => const GrammarLektionScreen(n: 6),
      'grammarlist' => const GrammarListScreen(),
      'home' => () {
          // 🧪 ?reg=1 — وەکی هەژمارەکا تۆمارکری (ناڤ، نامە، بووست)
          if (Uri.base.queryParameters['reg'] == '1') {
            final b = Backend.instance;
            b.profile = {'name': 'Safin', 'email': 'safin@example.com', 'gender': 'm'};
            b.messages = [AppMessage(1, 'دیاری ژ مامۆستای', '', 'info', DateTime.now(), true, false)];
            final p = ProgressService.instance;
            p.xp = 4824;
            p.mascotId = 'shaho';
            for (final c in allConcepts.take(30)) {
              p.srs[c.id] = (2, 0);
            }
            for (final c in allConcepts.take(6)) {
              p.mistakes[c.id] = 1;
            }
          }
          return const HomeScreen();
        }(),
      'jobs' => const JobsScreen(),
      'jobread' || 'jobtalk' => FutureBuilder<List<JobInfo>>(
          future: loadJobs(),
          builder: (_, s) {
            if (s.data == null) return const SizedBox();
            final j = s.data!.firstWhere((j) => j.id == (Uri.base.queryParameters['j'] ?? 'supermarkt'));
            return d == 'jobread'
                ? JobReadScreen(job: j, color: const Color(0xFF58CC02), onQuiz: (_) {})
                : JobTalkScreen(job: j, color: const Color(0xFF1CB0F6), onQuiz: (_) {});
          }),
      'jobdialog' => FutureBuilder<List<JobInfo>>(
          future: loadJobs(),
          builder: (_, s) => s.data == null
              ? const SizedBox()
              : JobDialogScreen(
                  job: s.data!.firstWhere((j) => j.id == (Uri.base.queryParameters['j'] ?? 'supermarkt')),
                  color: const Color(0xFF58CC02))),
      'job' => FutureBuilder<List<JobInfo>>(
          future: loadJobs(),
          builder: (_, s) => s.data == null
              ? const SizedBox()
              : JobDetailScreen(
                  job: s.data!.firstWhere((j) => j.id == (Uri.base.queryParameters['j'] ?? 'supermarkt')),
                  colors: const [Color(0xFF58CC02), Color(0xFF3A9A00)])),
      'summary' => const SummaryListScreen(),
      'streak' => const StreakScreen(from: 3, to: 4),
      'toast' => const ToastDemo(),
      'combo' => () {
          ProgressService.instance.combo = 14;
          return InteractiveLessonScreen(
              unit: null, concepts: allConcepts.where((c) => c.cloze != null).take(4).toList(), onlyType: ExerciseType.cloze);
        }(),
      'combo10' => () {
          ProgressService.instance.combo = 19;
          return InteractiveLessonScreen(
              unit: null, concepts: allConcepts.where((c) => c.cloze != null).take(4).toList(), onlyType: ExerciseType.cloze);
        }(),
      'cloze' => InteractiveLessonScreen(
          unit: null, concepts: allConcepts.where((c) => c.cloze != null).take(4).toList(), onlyType: ExerciseType.cloze),
      'card' => const SummaryCardScreen(start: 9),
      'shop' => const ShopScreen(),
      'gate' => const InstallGateScreen(),
      'register' => const RegisterScreen(next: HomeScreen()),
      'login' => const LoginScreen(next: HomeScreen()),
      'guestlock' => const GuestLockScreen(),
      'profile' => const Scaffold(body: ProfileScreen()),
      'fire' => const _FxDemo(0),
      'fxfreeze' => const _FxDemo(1),
      'fxshatter' => const _FxDemo(2),
      'fxsmoke' => const _FxDemo(3),
      'reward' => () {
          RewardsService.instance.pending.add(RewardEvent(FxKind.reward, '⚡', '١٠ بەرسڤێن دروست ل دویف ئێک!', '10 richtig!', '10 in a row!',
              const [Reward.dinar(10)]));
          return const HomeScreen();
        }(),
      // ✨ وانەیەکا نوو (کارتێن پەیڤێن نوو + ریزبەندی): ?demo=lesson&u=unit_s3a
      'lesson' => () {
          final u = appCurriculum.firstWhere((u) => u.id == (Uri.base.queryParameters['u'] ?? 'unit_s3a'));
          final cs = u.concepts.skip(int.tryParse(Uri.base.queryParameters['i'] ?? '') ?? 0).take(4).toList(), note = LessonNote.of(u);
          final screen = InteractiveLessonScreen(
              unit: u, concepts: cs, countUnit: false, focus: CourseFocus.values.firstWhere((f) => f.name == Uri.base.queryParameters['f'], orElse: () => CourseFocus.words));
          return note != null && Uri.base.queryParameters['note'] == '1' ? LessonNoteScreen(note: note, words: cs, lesson: screen) : screen;
        }(),
      // 🧪 ?demo=ex&t=article&c=s4a_1 — هەر جۆرەکێ پرسیاران بتنێ
      'ex' => () {
          final q = Uri.base.queryParameters;
          final t = ExerciseType.values.firstWhere((x) => x.name == q['t'], orElse: () => ExerciseType.article);
          final u = appCurriculum.firstWhere((u) => u.id == (q['u'] ?? 'unit_s4a'));
          final re = replyFor(u.id, ProgressService.instance.targetLang);
          return InteractiveLessonScreen(
              unit: null, concepts: t == ExerciseType.reply && re != null ? [replyConcept(re)] : [u.concepts[int.tryParse(q['i'] ?? '') ?? 1]], onlyType: t);
        }(),
      'plan' => () {
          final p = ProgressService.instance;
          for (final l in pathLessons.take(14)) {
            p.pathProg[l.id] = [l.courses, 0];
          }
          return const PlanScreen();
        }(),
      'intro' => InteractiveLessonScreen(
          unit: null,
          concepts: [allConcepts.firstWhere((c) => c.id == (Uri.base.queryParameters['c'] ?? 'a3_04'))],
          onlyType: ExerciseType.intro),
      'result' => LessonResultDemo(perfect: Uri.base.queryParameters['p'] == '1', note: Uri.base.queryParameters['note'] == '1'),
      'pics' => InteractiveLessonScreen(unit: null, concepts: allConcepts.where(hasPic).skip(20).take(5).toList(), onlyType: ExerciseType.pickPicture),
      'match' => InteractiveLessonScreen(
          unit: null, concepts: appCurriculum.firstWhere((u) => u.id == 'unit_s3a').concepts, onlyType: ExerciseType.match),
      'cloze2' => () {
          final u = appCurriculum.firstWhere((u) => u.id == 'unit_s5a');
          return InteractiveLessonScreen(unit: u, concepts: u.concepts, onlyType: ExerciseType.cloze);
        }(),
      'admintree' => const Scaffold(body: TreeEditor()),
      'settings' => const SettingsScreen(),
      'chat' => ChatScreen(demo: Uri.base.queryParameters['e'] == '1' ? const [] : const [('سلاڤ! ئەز چاوا دەنگی هێدی دکەم؟', true), ('سلاڤ! ل 🐢 بدە، دێ پەیڤ ب پەیڤ خوینیت 😊', false), ('گەلەک سوپاس!', true), ('ب خێر بێی، هەر پرسیارەک هەبیت بنڤیسە.', false)]),
      'piko' => const _PikoDemo(),
      'bookpractice' => QuizScreen(examId: 'demo', title: '🏋️ demo', questions: bookPractice(bookChapters[int.tryParse(Uri.base.queryParameters['ch'] ?? '') ?? 5], seed: 3)),
      'daily' => Scaffold(backgroundColor: AppColors.bg, body: const DailyTasksCard()),
      'heartgift' => const _HeartGiftDemo(),
      'nohearts' => const _HeartGiftDemo(empty: true),
      'wear' => const PikoWearScreen(),
      'renametest' => Scaffold(
          body: SafeArea(
              child: ListView(padding: const EdgeInsets.all(16), children: [
            for (final t in [
              '{"de":"Mein Name ist Avin.","ku":"ناڤێ من ئاڤینە.","kuLat":"Navê min Avîn e."}',
              '{"q":"Was liest Avin?","qku":"ئاڤین چ دخوینیت؟"}',
              '{"de":"Hallo Safin! Wie geht\'s?","ku":"سلاڤ سەفین! چاوانی؟ ئەز سەفینم. سەفینێ تەلەفۆن کر."}',
              '{"de":"Das ist Safins Buch.","ku":"ئەڤە پەرتووکا سەفینییە. ئازادی و ئاڤ"}',
              '{"de":"Ich bin Poya.","ku":"ئەز پۆیامە. ناڤێ من پۆیایە."}',
            ])
              Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(CastStore.text(t), style: const TextStyle(fontSize: 15))),
          ]))),
      'league' => const LeaguePreviewScreen(),
      'adminhome' => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
              appBar: AppBar(title: const Text('🛡️ رێڤەبەریا ASP')),
              body: AdminHome(loading: false, stats: [(45, 'هەمی', AppColors.accent), (7, 'ئەڤرۆ', AppColors.green), (18, '٧ رۆژ', AppColors.gold), (5, 'نوو', AppColors.orange)], groups: [
                ('خەلک', [AdminTile('🎓', 'فێرخواز', 'لیست، ئامار، دینار، خەلەتی', () {}), AdminTile('💬', 'گفتوگۆ', '3 نەخواندی', () {}, badge: 3), AdminTile('🛒', 'کتێب کرین', 'کڕیار، ئیمەیل و کتێبێن وان', () {}), AdminTile('📢', 'نامە بۆ هەمییان', 'ئاگەهداری و ئەزموونا دیاری', () {})]),
                ('رێکخستن', [AdminTile('❤️', 'دل', 'هەر رۆژ 24 دل', () {}), AdminTile('🪙', 'خەلات و بها', 'دیاری، ئەرک، ئارمانج، دکان', () {}), AdminTile('🤝', 'هەڤال و تیم', 'خەلاتێن پێشبڕکێ و هەڤپشک', () {}), AdminTile('⭐', 'ASP Pro', 'گرتییە', () {})]),
                ('ناڤەرۆک', [AdminTile('✏️', 'پەیڤ و قۆناغ', 'گوهۆڕین و زێدەکرن', () {}), AdminTile('🌳', 'دار', 'ناڤێن دارێ', () {}), AdminTile('🎨', 'کاراکتەر', 'ناڤ و وێنە', () {}), AdminTile('✅', 'وەرگێڕان', 'پشکنینا وەرگێڕانان', () {}), AdminTile('🔗', 'لینک', 'سۆشیال میدیا و پەیوەندی', () {})]),
              ]))),
      'sethearts' => const SettingsPage(title: 'دل', hearts: true, groups: [('دلێن فێرخوازان', Cfg.hearts), ('دیاریا پیکۆی: دروست ل دویف ئێک', Cfg.heartGifts)]),
      'setrewards' => const SettingsPage(title: 'خەلات و بها', groups: [('خەلات', Cfg.rewards), ('بهایێن دکانێ', Cfg.shop)]),
      'setfriends' => const SettingsPage(title: 'هەڤال و تیم', groups: [('خەلاتێن هەڤالان', Cfg.friends)]),
      'proadmin' => const ProAdminPage(learners: [], demo: true),
      'buyers' => const BuyersPage(demo: true),
      'buyer' => const BuyerEditPage(),
      'booklogin' => () {
          Kurs.book = Kurs.parse(Uri.base.queryParameters['n'] ?? '1')!.$1;
          return const BookLoginScreen();
        }(),
      'booklock' => () {
          final r = Kurs.parse(Uri.base.queryParameters['n'] ?? '9')!;
          Kurs.book = r.$1;
          Cfg.instance.raw = {...Cfg.instance.raw, 'books_lock': true, 'pro_wa': '0750 000 0000'};
          Books.mine = {for (final k in (Uri.base.queryParameters['own'] ?? '').split(',')) k: '2099-12-31'};
          return Uri.base.queryParameters['list'] == '1' ? const KursScreen() : kursPage(r.$2);
        }(),
      'pro' => () {
          Cfg.instance.raw = {'pro_on': true, 'pro_wa': '0750 000 0000', 'pro_price': '٥٬٠٠٠ دینار / هەیڤ', 'pro_pay': 'نموونە: ل ڤێرێ دێ رێکا پارەدانێ یا تە دیار بیت.'};
          return const ProScreen();
        }(),
      'duo' => FutureBuilder<List<JobInfo>>(
          future: loadJobs(),
          builder: (_, s) => s.data == null
              ? const SizedBox()
              : DuoScreen(
                  job: s.data!.last,
                  role: 1,
                  me: const Buddy(id: 'x0', name: 'پۆیا', charId: 'poya', me: true),
                  friend: const Buddy(id: 'x12', name: 'ئاڤین', charId: 'avin'))),
      'ceremony' => const LeagueCeremony(),
      'friends' || 'friendspass' || 'friendsnew' || 'team' || 'noteam' => () {
          SocialService.demoWord = allConcepts.firstWhere((c) => c.letter == null && c.id.length < 20).id;
          SocialService.instance.demo(withTeam: d != 'noteam', pass: d == 'friendspass', duelOn: d != 'friendsnew');
          return FriendsScreen(tab: d!.startsWith('friends') ? 0 : 1, offline: true);
        }(),
      'tradmin' => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(appBar: AppBar(title: const Text('✅ وەرگێڕان')), body: const TranslationReviewTab(offline: true))),
      'castadmin' => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(appBar: AppBar(title: const Text('👥 کاراکتەر')), body: const CastAdminTab(offline: true))),
      'chareditor' => CharEditScreen(
          offline: true,
          char: Uri.base.queryParameters['c'] == null ? null : MascotChar.byId(Uri.base.queryParameters['c'])),
      'chapter' => ChapterScreen(index: int.tryParse(Uri.base.queryParameters['ch'] ?? '') ?? 1),
      'newword' => InteractiveLessonScreen(
          unit: null,
          concepts: allConcepts.where((c) => RegExp(r'^(der|die|das) [A-ZÄÖÜ][a-zäöüß]+$').hasMatch(c.de)).take(4).toList(),
          onlyType: ExerciseType.reverse),
      'write' || 'wordorder' => InteractiveLessonScreen(
          unit: null,
          concepts: [
            const WordConcept('demo_w1', emoji: '🎬', ku: 'ئەز دچمە سینەمایێ.', kuLat: '', de: 'Ich gehe ins Kino.', deHint: '', en: 'I go to the cinema.', enHint: ''),
            if (d != 'write') const WordConcept('demo_w2', emoji: '🍞', ku: 'ئەز نانی دخۆم.', kuLat: '', de: 'Ich esse Brot.', deHint: '', en: 'I eat bread.', enHint: ''),
          ],
          onlyType: d == 'write' ? ExerciseType.write : ExerciseType.wordBank),
      'newcloze' => InteractiveLessonScreen(
          unit: null, concepts: allConcepts.where((c) => c.cloze != null).skip(20).take(6).toList(), onlyType: ExerciseType.cloze),
      'examhint' || 'examtype' => () {
          // 🧪 پرسیارا وێنەیی (رستە) ب چاڤێ هاریکاریێ / نڤیسین «tschüss»
          final all = Exams.lektion.values.expand((x) => x).toList();
          final q = d == 'examhint'
              ? all.firstWhere((x) => x.type == QType.imgchoice && x.q == '☎️', orElse: () => all.first)
              : all.firstWhere((x) => x.type == QType.type && '${x.answer}'.startsWith('Auf Wiedersehen'), orElse: () => all.first);
          return QuizScreen(examId: 'demo', title: '🏁 ئەزموون', questions: [q]);
        }(),
      'pathgold' => () {
          // 🏅 قۆناغا ئێکێ زێڕ + وانەیەک نوکە تەمام بوو (هێل درێژ دبیت) + ⚡×٢
          final p = ProgressService.instance;
          final st = pathStages.where((x) => x.section == 1).toList();
          for (final l in st[0].lessons) {
            p.pathProg[l.id] = [l.courses, 1];
          }
          for (final l in st[1].lessons.take(2)) {
            p.pathProg[l.id] = [l.courses, 0];
          }
          PathFx.justDone = st[1].lessons[1].id;
          RewardsService.instance.demoBoost();
          return const HomeScreen();
        }(),
      'links' => const SocialLinksEditor(),
      'gloss' => const _GlossDemo(),
      'pathdone' => () {
          // بەشێ ١ تەمام ➔ تنێ بەشێ ٢ ل رێکێ + «بەشێ ١ د پرۆفایلێ دایە»
          final p = ProgressService.instance;
          for (final st in pathStages.where((x) => x.section == 1)) {
            for (final l in st.lessons) {
              p.pathProg[l.id] = [l.courses, 0];
            }
          }
          return const HomeScreen();
        }(),
      'newhome' => const HomeScreen(),
      // ⤴️ بازدان: ?s=test تاقیکرن · ?s=ask پرسیار · ?s=ok|no ئەنجام · بێ s = رێک پشتی بازدانێ
      'jump' => () {
          final p = ProgressService.instance, s = Uri.base.queryParameters['s'];
          final st = pathStages.where((x) => x.section == 1).toList();
          for (var k = 0; k < 2; k++) {
            p.pathProg[st[0].lessons[k].id] = [st[0].lessons[k].courses, k];
          }
          final to = st[2].lessons.first;
          if (s == 'test') {
            return InteractiveLessonScreen(
                unit: null, concepts: [for (final l in p.jumpLessons(to)) ...l.concepts.take(2)].take(20).toList(), countUnit: false, hard: true, redo: true, jumpTest: true, maxQuestions: 20);
          }
          if (s == 'ask') return Builder(builder: (c) {
            WidgetsBinding.instance.addPostFrameCallback((_) => openJump(c, to));
            return const Scaffold();
          });
          if (s == 'no') {
            PathFx.pendingJump = (to.id, 65);
            return const HomeScreen();
          }
          p.pathSkipped.addAll(p.jumpLessons(to).map((l) => l.id));
          p.pathJumped.add(to.stage.id);
          s == 'ok' ? PathFx.pendingJump = (to.id, 90) : PathFx.goCurrent = true;
          return const HomeScreen();
        }(),
      'abc' => () {
          // 🔤 پیت: ?t=wordBank|listenBank|reverse|cloze|intro
          final u = appCurriculum.firstWhere((u) => u.isAlphabet);
          final ty = ExerciseType.values.asNameMap()[Uri.base.queryParameters['t'] ?? 'wordBank'] ?? ExerciseType.wordBank;
          return InteractiveLessonScreen(unit: null, concepts: u.concepts.where((c) => c.letter != null).skip(1).take(4).toList(), onlyType: ty);
        }(),
      'path' || 'pathboost' || 'pathcele' => () {
          final p = ProgressService.instance;
          final ls = pathLessons;
          for (var i = 0; i < 11 && i < ls.length; i++) {
            p.pathProg[ls[i].id] = [ls[i].courses, (i == 2 || i == 4 || i == 7 || i == 8) ? 1 : 0];
          }
          if (ls.length > 11) p.pathProg[ls[11].id] = [2, 0];
          if (d == 'pathboost') RewardsService.instance.demoBoost();
          if (d == 'pathcele') PathFx.pendingGold = ls[7].id;
          return const HomeScreen();
        }(),
      'lesson' => InteractiveLessonScreen(unit: appCurriculum[10], concepts: appCurriculum[10].concepts),
      _ => null,
    };
  }

  /// 📗 QR ـا پەرتووکێ: asp-poya.com/?b=<وانە> ➔ ئێکسەر وانە (بێ چوونا ژوور ژی)
  static Widget? _bookLink() {
    final r = Kurs.parse(Uri.base.queryParameters['b']);
    if (r == null) return null;
    Kurs.book = r.$1;
    return kursPage(r.$2, exit: (_) => _start(), quiz: Kurs.wantsQuiz(Uri.base.queryParameters['b']));
  }

  /// 🧪 تاقیکرنا رێکا نوو یا Google (?gd=1)، و ئەنجام پشتی زڤڕینێ
  static Widget? _googleTest() {
    final b = Backend.instance, back = b.googleTest && (b.oauthReturned || b.oauthError != null);
    if (Uri.base.queryParameters['gd'] != '1' && !back) return null;
    return GoogleTestScreen(done: back && b.oauthReturned, error: back ? b.oauthError : null, next: _start);
  }

  static Widget _start() =>
      // 🧭 iPhone: پشتی Google بارێن Safari ماینە ➔ جارەکێ بگرە و ژ ئایکۆنێ ڤەکە
      (Backend.instance.oauthReturned && barsVisible ? ReopenScreen(next: _start) : null) ??
      // 👋 نوو یان هەژمار هەیە؟
      (WelcomeScreen.needed && handoffEmail == null && !ProgressService.instance.onboarded ? WelcomeScreen(next: _start) : null) ??
      // 📲 بەری هەر تشتەکی: ئەپ ل سەر شاشێ (Home Screen)
      // 🛒 کڕیارێ کتێبێ: ئەپ نە فەرە، د براوزەری دا ژی کتێبا خۆ دخوینیت
      (installGateNeeded ? (Backend.instance.registered && Books.any ? const KursScreen(home: true) : const InstallGateScreen()) : null) ??
      (handoffEmail != null && !Backend.instance.registered ? LoginScreen(next: const HomeScreen(), prefillEmail: handoffEmail) : null) ??
      (!ProgressService.instance.onboarded
          ? const LanguageOnboardingScreen()
          : (Backend.instance.enabled && !Backend.instance.registered && !Backend.instance.isAdmin)
              ? const RegisterScreen(next: HomeScreen())
              : SetupScreen.needed()
                  ? const SetupScreen(next: HomeScreen())
                  : const HomeScreen());

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) => MaterialApp(
      title: 'ASP',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      navigatorObservers: [RouteCounter.instance],
      scrollBehavior: const AspScroll(),
      builder: (context, child) => WideShell(child: child ?? const SizedBox.shrink()), // 🖥️ شاشەیێن مەزن
      home: (adminMode ? const AdminEntry() : null) ?? _demo() ?? _googleTest() ?? _bookLink() ?? _start(),
      ),
    );
  }
}


/// 🎯 بۆ وێنەگرتنا تاقیکرنێ
class _GramPracticeDemo extends StatefulWidget {
  const _GramPracticeDemo();
  @override
  State<_GramPracticeDemo> createState() => _GramPracticeDemoState();
}

class _GramPracticeDemoState extends State<_GramPracticeDemo> {
  @override
  void initState() {
    super.initState();
    Grammar.load().then((_) => mounted ? setState(() {}) : null);
  }

  @override
  Widget build(BuildContext context) {
    final t = Grammar.byLektion[6]?.first;
    if (t == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return GrammarPracticeScreen(topic: t, color: const Color(0xFF00CD9C), pool: Grammar.byLektion[6]!);
  }
}


/// 🎬 تاقیکرنا ئەنیمەیشنان (?demo=fire|fxfreeze|fxshatter|fxsmoke)
class _FxDemo extends StatelessWidget {
  final int kind;
  const _FxDemo(this.kind);
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0B1116),
        body: Center(
          child: switch (kind) {
            1 => const FreezeAnim(size: 300),
            2 => const ShatterAnim(size: 300),
            3 => const SmokeAnim(size: 300),
            _ => const RealFire(size: 300),
          },
        ),
      );
}


/// 🧪 ?demo=gloss — بالۆنا رامانا پەیڤێ ل سەر وانەکێ
class _GlossDemo extends StatefulWidget {
  const _GlossDemo();
  @override
  State<_GlossDemo> createState() => _GlossDemoState();
}

class _GlossDemoState extends State<_GlossDemo> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 8), () {
      final g = Glossary.lookup('Tisch', AppLanguage.german);
      if (mounted && g != null) TapWords.showGloss(context, 'Tisch', g, const Offset(214, 300));
    });
  }

  @override
  Widget build(BuildContext context) => InteractiveLessonScreen(
      unit: null, concepts: allConcepts.where((c) => c.cloze != null).take(4).toList(), onlyType: ExerciseType.cloze);
}


/// 🧪 ?demo=piko&clip=jump — هەر ١٤ لڤینێن پیکۆی
class _PikoDemo extends StatefulWidget {
  const _PikoDemo();
  @override
  State<_PikoDemo> createState() => _PikoDemoState();
}

class _PikoDemoState extends State<_PikoDemo> {
  late PikoClip clip = PikoClip.values.firstWhere((m) => m.name == Uri.base.queryParameters['clip'], orElse: () => PikoClip.wave);
  int seq = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Column(children: [
            const SizedBox(height: 20),
            Expanded(child: Center(child: Piko(size: 230, clip: clip, then: clip, seq: seq))),
            Wrap(spacing: 8, runSpacing: 4, alignment: WrapAlignment.center, children: [
              for (final m in PikoClip.values)
                ChoiceChip(
                    label: Text(m.name),
                    selected: clip == m,
                    onSelected: (_) => setState(() {
                          clip = m;
                          seq++;
                        })),
            ]),
            const SizedBox(height: 24),
          ]),
        ),
      );
}

/// 🧪 ?demo=heartgift&run=5 · ?demo=nohearts
class _HeartGiftDemo extends StatefulWidget {
  final bool empty;
  const _HeartGiftDemo({this.empty = false});
  @override
  State<_HeartGiftDemo> createState() => _HeartGiftDemoState();
}

class _HeartGiftDemoState extends State<_HeartGiftDemo> {
  @override
  void initState() {
    super.initState();
    final r = int.tryParse(Uri.base.queryParameters['run'] ?? '') ?? 5;
    void go() => mounted ? (widget.empty ? showNoHearts(context) : showHeartGift(context, r, 3, xp: Cfg.freeHearts ? 15 : 0)) : null;
    Future.delayed(const Duration(milliseconds: 1500), go);
    if (!widget.empty) Timer.periodic(const Duration(milliseconds: 3300), (_) => go());
  }

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(actions: [HeartCount(ProgressService.instance.heartsText), const SizedBox(width: 14)]));
}
