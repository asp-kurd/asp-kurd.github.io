import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/path.dart';

import '../data/curriculum.dart';
import '../data/tree.dart';
import '../models.dart';
import 'app_settings.dart';
import 'backend.dart';
import 'rewards_service.dart';
import 'voice_service.dart';

/// پاشەکەفتکرنا پێشکەفتنێ: XP، Streak، دل، پێنگاڤێن تەمامکری، و زمان.
class ProgressService extends ChangeNotifier {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  /// ❤️ هەر رۆژ ٢٤ دلێن نوو (⚙️ ئەدمین). هەر پرسیارەک ١ دل؛ د ناڤبەرێ دا نوو نابن، تنێ دیاریا پیکۆی.
  static int get maxHearts => Cfg.i('hearts_day');

  /// ❤️ بێ سنۆر (Pro یان ئەدمین بۆ هەمییان ڤەکرییە)
  String get heartsText => Cfg.freeHearts ? '∞' : '$hearts';
  late SharedPreferences _p;

  AppLanguage nativeLang = AppLanguage.badini;
  AppLanguage targetLang = AppLanguage.german;
  bool onboarded = false;
  int xp = 0;
  int streak = 0;
  int combo = 0, bestCombo = 0; // ⚡ بەرسڤێن دروست ل دویف ئێک
  (int, int)? streakEvent; // 🔥 ستریک ژ ٣ بوو ٤ ➔ شاشا ئاهەنگێ
  int hearts = maxHearts;

  /// 🎁 دروست ل دویف ئێک د پرسیارێن وانان دا (٣ · ٥ · ١٠ · ٢٠ · ٢٥ ➔ دیاری، پاشی ژ سفرێ)
  int heartRun = 0;
  final List<bool?> _runKinds = []; // true = گوهداری · false = نڤیسین · null = یێن دی
  Set<String> completedUnits = {};
  Map<String, int> mistakes = {}; // conceptId -> ژمارا خەلەتیان (بۆ دووبارەکرنێ)

  // ئارمانجا رۆژانە و ئامار
  int dailyGoal = 30; // XP
  int todayXp = 0;
  int lessonsDone = 0;

  // ───────── 🛤️ رێکا نوو (asp 2.22) ─────────
  /// وانە ➔ [کۆرسێن تەمامکری، زێڕ ٠/١]
  Map<String, List<int>> pathProg = {};

  /// قۆناغێن فێرخواز بازدایە سەر (Jump)
  Set<String> pathJumped = {};

  /// ⤴️ وانەیێن ب تاقیکرنا بازدانێ دەرباز بووین (هێشتا نەهاتینە خواندن، بەلێ ڤەکرینە)
  Set<String> pathSkipped = {};
  int perfectLessons = 0;
  int bestStreak = 0;

  // 📊 ئامار: هەر رۆژ ➔ XP و چرکە
  Map<String, int> dayXp = {};
  Map<String, int> daySeconds = {};
  int correctTotal = 0;
  int wrongTotal = 0;

  // 🔁 Spaced Repetition (Leitner): conceptId ➔ (box, dueDay)
  static const srsIntervals = [0, 1, 2, 4, 7, 15, 30]; // رۆژ
  Map<String, (int, int)> srs = {};

  // ⭐ ستێرێن یاریان: 'game|unitId' ➔ 0..3
  Map<String, int> stars = {};

  // ⚙️ رێکخستن
  bool gameSounds = true;
  bool funnySounds = true;

  /// 🦜 پیکۆ د وانان دا ل جهێ کاراکتەری
  bool piko = true;
  bool paleLetters = true;
  /// 👑 جلکێ پیکۆی (Super ASP)
  String? pikoWear;
  Future<void> setPikoWear(String? id) async {
    pikoWear = id;
    id == null ? await _p.remove('piko_wear') : await _p.setString('piko_wear', id);
    notifyListeners();
  }

  String? mascotId; // 🦸 کاراکتەرێ هەلبژارتی

  Future<void> setMascot(String id) async {
    mascotId = id;
    await _p.setString('mascot', id);
    notifyListeners();
  }

  double get dailyProgress => (todayXp / dailyGoal).clamp(0.0, 1.0);
  bool get dailyGoalMet => todayXp >= dailyGoal;

  String get _pairKey => '${nativeLang.code}_${targetLang.code}';

  // ───────── ☁️ پاراستنا پێشکەفتنێ ل سەر سێرڤەری ─────────
  bool _ready = false;
  Timer? _cloudTimer;
  String _lastCloud = '';

  static bool _noSync(String k) => k.startsWith('sb_') || k.startsWith('flag_') || k.startsWith('asp_') || k == 'theme_mode';

  /// هەمی پێشکەفتن وەکی JSON (بۆ سێرڤەری)
  Map<String, Object> exportState() {
    final out = <String, Object>{};
    for (final k in _p.getKeys()) {
      if (_noSync(k)) continue;
      final v = _p.get(k);
      if (v == null || (v is String && v.length > 20000)) continue;
      out[k] = v is List ? v.map((e) => '$e').toList() : v;
    }
    return out;
  }

  Future<void> importState(Map<String, dynamic> m) async {
    for (final e in m.entries) {
      if (_noSync(e.key)) continue;
      final v = e.value;
      if (v is bool) {
        await _p.setBool(e.key, v);
      } else if (v is int) {
        await _p.setInt(e.key, v);
      } else if (v is double) {
        await _p.setDouble(e.key, v);
      } else if (v is String) {
        await _p.setString(e.key, v);
      } else if (v is List) {
        await _p.setStringList(e.key, v.map((x) => '$x').toList());
      }
    }
    await init();
    await RewardsService.instance.reload();
    _lastCloud = jsonEncode(exportState());
    notifyListeners();
  }

  /// ئەگەر ل سەر سێرڤەری پێشکەفتنەکا مەزنتر هەبیت (ژ مۆبایلەکا دی)، وێ بینە
  Future<bool> syncFromCloud({bool preferServer = false}) async {
    final m = await Backend.instance.pullProgress();
    if (m == null) {
      _scheduleCloud(immediate: true);
      return false;
    }
    final serverXp = (m['xp'] as num?)?.toInt() ?? 0;
    final data = m['data'];
    if (data is Map<String, dynamic> && (preferServer ? serverXp >= xp : serverXp > xp)) {
      await importState(data);
      return true;
    }
    _scheduleCloud(immediate: true);
    return false;
  }

  void _scheduleCloud({bool immediate = false}) {
    if (!_ready) return;
    // throttle: نە debounce (دلێن دزڤڕن هەر چرکەکێ notify دکەن)
    if (!immediate && (_cloudTimer?.isActive ?? false)) return;
    _cloudTimer?.cancel();
    _cloudTimer = Timer(Duration(seconds: immediate ? 1 : 8), () async {
      final s = exportState();
      final j = jsonEncode(s);
      if (j == _lastCloud) return;
      // 📶 تنێ پشتی گەهشتنێ «هاتە ناردن» دهێتە نیشانکرن — ئەگەر ئینتەرنێت نەبیت، دیسا دهێتە ناردن
      if (await Backend.instance.pushProgress(s, xp)) {
        _lastCloud = j;
      } else {
        _retryTimer?.cancel();
        _retryTimer = Timer(const Duration(seconds: 45), () => _scheduleCloud(immediate: true));
      }
    });
  }

  Timer? _retryTimer;

  /// 📶 ئینتەرنێت زڤڕی / ئەپ دیسا هاتە ڤەکرن ➔ پێشکەفتنا نەهاتییە ناردن ئێکسەر بهنێرە
  void flushNow() => _scheduleCloud(immediate: true);

  @override
  void notifyListeners() {
    super.notifyListeners();
    _scheduleCloud();
  }

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    _ready = true;
    nativeLang = AppLanguage.fromCode(_p.getString('native'), AppLanguage.badini);
    targetLang = AppLanguage.fromCode(_p.getString('target'), AppLanguage.german);
    onboarded = _p.getBool('onboarded') ?? false;
    xp = _p.getInt('xp') ?? 0;
    streak = _p.getInt('streak') ?? 0;
    combo = _p.getInt('combo') ?? 0;
    bestCombo = _p.getInt('best_combo') ?? 0;
    dailyGoal = _p.getInt('daily_goal') ?? 30;
    lessonsDone = _p.getInt('lessons_done') ?? 0;
    perfectLessons = _p.getInt('perfect_lessons') ?? 0;
    bestStreak = _p.getInt('best_streak') ?? 0;
    correctTotal = _p.getInt('correct_total') ?? 0;
    wrongTotal = _p.getInt('wrong_total') ?? 0;
    dayXp = _intMap(_p.getString('day_xp'));
    daySeconds = _intMap(_p.getString('day_sec'));
    gameSounds = _p.getBool('set_sounds') ?? true;
    funnySounds = _p.getBool('set_funny') ?? true;
    piko = _p.getBool('set_piko') ?? true;
    paleLetters = _p.getBool('set_pale') ?? true;
    mascotId = _p.getString('mascot');
    pikoWear = _p.getString('piko_wear');
    _loadPair();
    _refreshDaily();
  }

  static Map<String, int> _intMap(String? raw) {
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {
      return {};
    }
  }

  /// 🔺◼️⬟⬢ شێوێن وانەیان هاتنە تێکەلکرن: وانەیێن تە بەری نوکە ب شێوەیێ کەڤن تەمام کرین، تەمام دمینن
  void _migrateShapes() {
    if (pathProg.containsKey('__v')) return;
    try {
      if (pathLessons.isEmpty) return;
      for (final l in pathLessons) {
        if (l.isAlphabet) continue;
        final cur = pathProg[l.id];
        if (cur == null || cur.isEmpty) continue;
        final legacy = legacyCourses(l.id);
        if (cur[0] >= legacy && cur[0] < l.courses) cur[0] = l.courses;
        if (cur[0] > l.courses) cur[0] = l.courses;
      }
    } catch (_) {
      return; // دەرس هێشتا بار نەبووینە — جارەکا دی
    }
    pathProg['__v'] = [2, 0];
    _p.setString('path_$_pairKey', jsonEncode(pathProg));
  }

  void _loadPair() {
    completedUnits = (_p.getStringList('done_$_pairKey') ?? []).toSet();
    // ئینگلیزی: ئەلفوبێیا نوو ب ناڤێن جودا — یێن بەری نوکە تەمامکرین ب جه بینە
    if (targetLang == AppLanguage.english) {
      for (var k = 1; k <= 3; k++) {
        if (completedUnits.contains('unit_alpha$k')) completedUnits.add('unit_enalpha$k');
      }
    }
    srs = {};
    for (final e in _p.getStringList('srs_$_pairKey') ?? <String>[]) {
      final parts = e.split(':');
      if (parts.length == 3) srs[parts[0]] = (int.tryParse(parts[1]) ?? 0, int.tryParse(parts[2]) ?? 0);
    }
    stars = _intMap(_p.getString('stars_$_pairKey'));
    mistakes = {};
    for (final e in _p.getStringList('mist_$_pairKey') ?? <String>[]) {
      final parts = e.split(':');
      if (parts.length == 2) mistakes[parts[0]] = int.tryParse(parts[1]) ?? 0;
    }
    pathProg = {};
    try {
      final raw = _p.getString('path_$_pairKey');
      if (raw != null) {
        (jsonDecode(raw) as Map<String, dynamic>).forEach((k, v) {
          pathProg[k] = (v as List).map((e) => (e as num).toInt()).toList();
        });
      }
    } catch (_) {}
    _migrateShapes();
    pathJumped = (_p.getStringList('pathj_$_pairKey') ?? []).toSet();
    pathSkipped = (_p.getStringList('pathk_$_pairKey') ?? []).toSet();
  }

  // ───────── 🛤️ رێکا نوو: شێوە، زێڕ، بازدان ─────────
  int _pc(PathLesson l) => (pathProg[l.id]?.firstOrNull ?? 0);

  /// وانە تەمامە: هەمی کۆرس، یان ژ پێشکەفتنا کەڤن (قۆناغا وێ هاتبوو تەمامکرن)
  bool lessonDone(PathLesson l) => _pc(l) >= l.courses || completedUnits.contains(l.unit.id);
  int coursesDone(PathLesson l) => lessonDone(l) ? l.courses : _pc(l).clamp(0, l.courses);
  bool lessonGold(PathLesson l) => (pathProg[l.id]?.elementAtOrNull(1) ?? 0) == 1;
  bool stageDone(PathStage s) => s.lessons.every(lessonDone);
  bool stageGold(PathStage s) => s.lessons.every(lessonGold);
  bool stageStarted(PathStage s) => s.lessons.any((l) => lessonDone(l) || _pc(l) > 0);
  bool stageOpen(PathStage s) => stageStarted(s) && !stagePassed(s);

  /// ⤴️ ب تاقیکرنێ دەرباز بووی (نە خواندی) · دەربازبوون = تەمام یان بازدای
  bool lessonSkipped(PathLesson l) => !lessonDone(l) && pathSkipped.contains(l.id);
  bool lessonPassed(PathLesson l) => lessonDone(l) || pathSkipped.contains(l.id);
  bool stagePassed(PathStage s) => s.lessons.every(lessonPassed);

  bool stageUnlocked(PathStage s) {
    if (s.section == 0 || s.gIndex == 0) return true;
    if (pathJumped.contains(s.id) || stageStarted(s)) return true;
    final prev = pathStages[s.gIndex - 1];
    if (prev.section == 0) return true; // قۆناغا ئێکێ یا بەشا ١: ئەلفوبێ نە مەرجە
    return stagePassed(prev);
  }

  bool lessonUnlocked(PathLesson l) =>
      stageUnlocked(l.stage) && (l.index == 0 || lessonPassed(l) || _pc(l) > 0 || lessonPassed(l.stage.lessons[l.index - 1]));

  // ───────── 📚 بەش: تنێ بەشێ نوکە ل رێکێ دیارە ─────────

  /// بەش تەمام بوو؟ (هەمی قۆناغێن وی)
  bool sectionDone(PathSection s) => s.stages.isNotEmpty && s.stages.every(stagePassed);

  List<PathSection> get _realSections => pathSections.where((s) => s.n > 0 && !s.comingSoon && s.stages.isNotEmpty).toList();

  /// 📍 بەشێ نوکە: ئێکەم بەش کو هێشتا تەمام نەبوویە (بەشێن پشتی وی دیار نابن)
  PathSection? get activeSection {
    final secs = _realSections;
    if (secs.isEmpty) return null;
    for (final s in secs) {
      if (!sectionDone(s)) return s;
    }
    return secs.last;
  }

  /// بەشێن ل سەر رێکا سەرەکی: بەشێ نوکە (+ ئەلفوبێ هەتا بەشێ ئێکێ تەمام دبیت)
  List<PathSection> get visibleSections {
    final a = activeSection;
    if (a == null) return pathSections;
    final first = _realSections.first;
    return [
      if (a == first) ...pathSections.where((s) => s.n == 0),
      a,
    ];
  }

  /// بەشێن تەمامکری (دچنە د پرۆفایلێ دا)
  List<PathSection> get finishedSections {
    final a = activeSection;
    if (a == null) return const [];
    return _realSections.where((s) => s.n < a.n && sectionDone(s)).toList();
  }

  /// بەشێ پشتی بەشێ نوکە (بۆ «پشتی تەمامکرنێ دێ چییە …»)
  PathSection? get nextSection {
    final a = activeSection;
    if (a == null) return null;
    return pathSections.where((s) => s.n > a.n).firstOrNull;
  }

  bool _onPath(PathStage st) => visibleSections.any((s) => s.n == st.section);

  /// وانەیا نوکە (بالۆنا «دەستپێبکە» + ئەلقەیا پێشکەفتنێ)
  PathLesson? get currentLesson {
    final vis = visibleSections.map((s) => s.n).toSet();
    for (final st in pathStages) {
      // قۆناغەکا دەستپێکری، یان یا فێرخواز بازدایە سەر (خۆ ئەگەر ئەلفوبێ نەخواندبیت)
      if (st.section > 0 && vis.contains(st.section) && (stageOpen(st) || (pathJumped.contains(st.id) && !stagePassed(st)))) {
        for (final l in st.lessons) {
          if (!lessonPassed(l)) return l;
        }
      }
    }
    for (final l in pathLessons) {
      if (vis.contains(l.stage.section) && !lessonPassed(l) && lessonUnlocked(l)) return l;
    }
    // هەمی دەرباز بوون ➔ وانەیێن بازدای یێن هێشتا نەخواندی
    for (final l in pathLessons) {
      if (vis.contains(l.stage.section) && !lessonDone(l) && lessonUnlocked(l)) return l;
    }
    return null;
  }

  /// 🔁 بازنا دووبارەکرنێ د ناڤ قۆناغێ دا
  bool reviewDone(PathStage s) => (pathProg['rev_${s.id}']?.firstOrNull ?? 0) > 0;
  Future<void> markReview(PathStage s) async {
    pathProg['rev_${s.id}'] = [1, 0];
    await _p.setString('path_$_pairKey', jsonEncode(pathProg));
    notifyListeners();
  }

  /// ⤴️ وانەیێن د ناڤبەرا تە و [to] دا یێن هێشتا نەهاتینە تەمامکرن (ژ بلی ئەلفوبێ)
  List<PathLesson> jumpLessons(PathLesson to) => [
        for (final l in pathLessons)
          if (l.stage.section > 0 &&
              l.stage.section == to.stage.section &&
              (l.stage.gIndex < to.stage.gIndex || (l.stage == to.stage && l.index < to.index)) &&
              !lessonPassed(l))
            l,
      ];

  /// تاقیکرنا بازدانێ سەرکەفت (٨٠٪+): وانەیێن بەری [to] ڤەدبن (ب نیشانا «نەخواندی»)، و [to] دبیتە وانا نوکە
  Future<void> jumpPass(PathLesson to) async {
    pathSkipped.addAll(jumpLessons(to).map((l) => l.id));
    pathJumped.add(to.stage.id);
    await _p.setStringList('pathk_$_pairKey', pathSkipped.toList());
    await _p.setStringList('pathj_$_pairKey', pathJumped.toList());
    notifyListeners();
  }

  /// کۆرسەک تەمام بوو. [hard] = دووبارەکرنا زێڕ ➔ ب ٧٠٪+ وانە دبیتە زێڕ. ئەگەر نوکە بوو زێڕ ➔ true
  Future<bool> pathCourseDone(PathLesson l, {bool hard = false, int percent = 100}) async {
    final cur = [...(pathProg[l.id] ?? const [0, 0])];
    while (cur.length < 2) {
      cur.add(0);
    }
    var gold = false;
    if (hard) {
      if (percent >= 70 && cur[1] == 0) {
        cur[1] = 1;
        gold = true;
      }
    } else if (!lessonDone(l)) {
      cur[0] = (cur[0] + 1).clamp(0, l.courses);
    }
    pathProg[l.id] = cur;
    // هەمی وانەیێن ڤێ قۆناغا کەڤن تەمام بوون ➔ قۆناغا کەڤن ژی (بۆ ئەزموون، ئامار و هەڤدەمکرنێ)
    if (lessonDone(l) && pathLessons.where((x) => x.unit.id == l.unit.id).every(lessonDone)) {
      completedUnits.add(l.unit.id);
      await _p.setStringList('done_$_pairKey', completedUnits.toList());
    }
    await _p.setString('path_$_pairKey', jsonEncode(pathProg));
    notifyListeners();
    return gold;
  }

  /// 🌙 رۆژەکا نوو هات و ئەپ ڤەکری مایە ➔ دل و ئامارێن رۆژانە نوو دبن
  void checkDay() {
    if (!_ready || _p.getString('last_open') == _day(DateTime.now())) return;
    _refreshDaily();
    notifyListeners();
  }

  /// دەم هەتا دلێن نوو (نیڤا شەڤێ)
  Duration get heartsIn {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 1).difference(n);
  }

  /// دل هەر رۆژ تژی دبن، و Streak ئەگەر رۆژەک هاتە بەرزەکرن دبیتە ٠
  void _refreshDaily() {
    final today = _day(DateTime.now());
    final lastOpen = _p.getString('last_open');
    if (lastOpen != today) {
      hearts = maxHearts;
      _p.setInt('hearts', hearts);
      todayXp = 0;
      _p.setString('last_open', today);
      _p.setInt('today_xp', 0);
    } else {
      hearts = _p.getInt('hearts') ?? maxHearts;
      todayXp = _p.getInt('today_xp') ?? 0;
    }
    // asp 3: دلێن کەڤن (١٥، هەر خولەکەکێ ئێک) ➔ سیستەمێ رۆژانە
    if (!(_p.getBool('hearts_v3') ?? false)) {
      _p.setBool('hearts_v3', true);
      hearts = maxHearts;
      _p.setInt('hearts', hearts);
    }
    heartRun = _p.getInt('heart_run') ?? 0;
    final lastStudy = _p.getString('last_study');
    if (lastStudy != null) {
      final diff = DateTime.parse(today).difference(DateTime.parse(lastStudy)).inDays;
      if (diff > 1 && streak > 0) {
        final missed = diff - 1;
        // 🧊 پاراستنا Streak: رۆژا نەخواندی ب قەشایێ دهێتە هژمارتن (٤ ➔ رۆژا ٥ قەشا ➔ رۆژا ٦ دبیتە ٦)
        if (RewardsService.instance.useFreezes(missed)) {
          streak += missed;
          final y = _day(DateTime.now().subtract(const Duration(days: 1)));
          _p.setString('last_study', y);
          _p.setInt('streak', streak);
          if (streak > bestStreak) bestStreak = streak;
        } else {
          RewardsService.instance.streakLost(streak);
          streak = 0;
          _p.setInt('streak', 0);
        }
      }
    }
  }

  String _day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> setLanguages(AppLanguage native, AppLanguage target) async {
    nativeLang = native;
    targetLang = target;
    onboarded = true;
    await _p.setString('native', native.code);
    await _p.setString('target', target.code);
    await _p.setBool('onboarded', true);
    _loadPair();
    notifyListeners();
  }

  // 🙊 «نوکە نەشێم بئاخڤم / گوهداریێ بکەم» — بۆ ٥ خولەکان ئەو پرسیار ناهێن
  static const voicePause = Duration(minutes: 5);
  DateTime? _noSpeakUntil, _noListenUntil;
  bool get speakPaused => _noSpeakUntil != null && DateTime.now().isBefore(_noSpeakUntil!);
  bool get listenPaused => _noListenUntil != null && DateTime.now().isBefore(_noListenUntil!);
  void pauseSpeak() {
    _noSpeakUntil = DateTime.now().add(voicePause);
    notifyListeners();
  }

  void pauseListen() {
    _noListenUntil = DateTime.now().add(voicePause);
    notifyListeners();
  }

  bool isUnlocked(int unitIndex) =>
      unitIndex == 0 || completedUnits.contains(appCurriculum[unitIndex - 1].id);

  /// ❤️ هەر پرسیارەک ١ دل (دروست یان خەلەت)
  void spendHeart() {
    checkDay();
    if (Cfg.freeHearts || hearts <= 0) return;
    hearts--;
    _p.setInt('hearts', hearts);
    notifyListeners();
  }

  /// پرسیارەک د وانێ دا هاتە بەرسڤدان ➔ دیاری (دل)، یان ٠.
  /// [heard]: true = گوهداری/ئاخفتن · false = نڤیسین · null = هەلبژارتن
  int heartAnswer(bool ok, {bool? heard}) {
    if (!ok) {
      heartRun = 0;
      _runKinds.clear();
      _p.setInt('heart_run', 0);
      return 0;
    }
    if (heartRun >= 25) {
      heartRun = 0;
      _runKinds.clear();
    }
    heartRun++;
    _runKinds.add(heard);
    _p.setInt('heart_run', heartRun);
    bool hard(int n) {
      final l = _runKinds.length > n ? _runKinds.sublist(_runKinds.length - n) : _runKinds;
      return l.contains(true) && l.contains(false);
    }

    final gift = switch (heartRun) {
      3 => Cfg.i(hard(3) ? 'hg3h' : 'hg3'),
      5 => Cfg.i('hg5'),
      10 => Cfg.i(hard(10) ? 'hg10h' : 'hg10'),
      20 => Cfg.i('hg20'),
      25 => Cfg.i('hg25'),
      _ => 0,
    };
    if (gift > 0 && !Cfg.freeHearts) {
      hearts += gift;
      _p.setInt('hearts', hearts);
      notifyListeners();
    }
    return gift;
  }

  Future<void> recordMistake(String conceptId) async {
    mistakes[conceptId] = (mistakes[conceptId] ?? 0) + 1;
    await _saveMistakes();
  }

  Future<void> clearMistake(String conceptId) async {
    if (mistakes.remove(conceptId) != null) await _saveMistakes();
  }

  Future<void> _saveMistakes() =>
      _p.setStringList('mist_$_pairKey', mistakes.entries.map((e) => '${e.key}:${e.value}').toList());

  List<WordConcept> get weakConcepts =>
      allConcepts.where((c) => (mistakes[c.id] ?? 0) > 0).toList();

  Future<void> setDailyGoal(int goal) async {
    dailyGoal = goal;
    await _p.setInt('daily_goal', goal);
    notifyListeners();
  }

  /// XP بۆ هەر بەرسڤەکێ ل دویف کۆمبۆیێ: ٢ · ١٠+ ➔ ٤ · ٢٥+ ➔ ٥ · ٥٠+ ➔ ٧
  static int xpFor(int combo) => combo >= 50 ? 7 : (combo >= 25 ? 5 : (combo >= 10 ? 4 : 2));

  /// بەرسڤەک تۆمار بکە: کۆمبۆ زێدە دبیت یان دبیتە ٠. XP ـا ڤێ بەرسڤێ ددەتە دەر.
  int registerAnswer(bool ok) {
    // ⚡ دیاریا دوهی (XP ×٤): دەمێ ئەڤرۆ دەست ب خواندنێ دکەت چالاک دبیت
    if (RewardsService.instance.hasNextBoost) RewardsService.instance.activateNextBoost();
    if (ok) {
      combo++;
      if (combo > bestCombo) {
        bestCombo = combo;
        _p.setInt('best_combo', bestCombo);
      }
      RewardsService.instance.onCombo(combo);
    } else {
      combo = 0;
    }
    _p.setInt('combo', combo);
    notifyListeners();
    return ok ? xpFor(combo) : 0;
  }

  /// ئایا ل ڤی رۆژی خواندن هەبوو؟ (بۆ شاشا ستریکێ)
  bool studiedOn(DateTime d) => (dayXp[_day(d)] ?? 0) > 0;

  (int, int)? takeStreakEvent() {
    final e = streakEvent;
    streakEvent = null;
    return e;
  }

  Future<void> completeLesson({required String? unitId, required int earnedXp, bool perfect = false, int? percent}) async {
    lessonsDone++;
    await RewardsService.instance.onLesson(percent ?? (perfect ? 100 : 80));
    Backend.instance.track(lessons: 1);
    if (perfect) perfectLessons++;
    if (unitId != null) completedUnits.add(unitId);
    await earn(earnedXp);
  }

  // ───────── 📝 ئەزموون ─────────
  /// باشترین ئەنجام بۆ ئەزموونەکێ (٠–١٠٠)، یان null
  int? examBest(String id) => _p.getInt('exam_${_pairKey}_$id');

  Future<void> saveExam(String id, int percent) async {
    final best = examBest(id) ?? -1;
    if (percent > best) await _p.setInt('exam_${_pairKey}_$id', percent);
    notifyListeners();
  }

  /// پشتی تاقیکرنا ئاستی: قۆناغێن بەری وێ وەکی تەمامکری نیشان بدە
  Future<void> markUnitsDone(Iterable<String> ids) async {
    completedUnits.addAll(ids);
    await _p.setStringList('done_$_pairKey', completedUnits.toList());
    notifyListeners();
  }

  bool get placementDone => _p.getBool('placement_$_pairKey') ?? false;
  Future<void> setPlacementDone() async {
    await _p.setBool('placement_$_pairKey', true);
    notifyListeners();
  }

  /// کارتا رێزمانێ هاتییە دیتن؟
  bool grammarSeen(String unitId) => _p.getBool('gseen_$unitId') ?? false;
  Future<void> setGrammarSeen(String unitId) => _p.setBool('gseen_$unitId', true);

  /// XP بۆ هەر چالاکیەکێ (وانە، یاری، دووبارەکرن) — Streak و ئامارێن رۆژانە ژی نوی دکەت
  Future<void> earn(int earnedXp) async {
    _refreshDaily(); // ئەگەر ئەپ ژ دوهی ڤەکری مابیت
    // ⚡ بووست: XP ×٢ / ×٣
    earnedXp *= RewardsService.instance.xpMultiplier;
    final oldXp = xp;
    xp += earnedXp;
    todayXp += earnedXp;
    final today = _day(DateTime.now());
    dayXp[today] = (dayXp[today] ?? 0) + earnedXp;
    await _p.setString('day_xp', jsonEncode(dayXp));
    final lastStudy = _p.getString('last_study');
    if (lastStudy != today) {
      final yesterday = _day(DateTime.now().subtract(const Duration(days: 1)));
      final old = (lastStudy == yesterday) ? streak : 0;
      streak = old + 1;
      streakEvent = (old, streak);
      await _p.setString('last_study', today);
    }
    await _p.setInt('xp', xp);
    await _p.setInt('streak', streak);
    if (streak > bestStreak) bestStreak = streak;
    await _p.setInt('best_streak', bestStreak);
    await _p.setInt('today_xp', todayXp);
    await _p.setInt('lessons_done', lessonsDone);
    await _p.setInt('perfect_lessons', perfectLessons);
    await _p.setStringList('done_$_pairKey', completedUnits.toList());
    Backend.instance.track(xp: earnedXp);
    await RewardsService.instance
        .onXp(todayXp: todayXp, oldTotal: oldXp, newTotal: xp, treeXp: [for (final t in treeStages) t.xp]);
    Backend.instance.syncStats(
      xp: xp,
      streak: streak,
      completedUnits: completedUnits.length,
      currentUnit: _currentUnit(),
      lastStudy: today,
    );
    notifyListeners();
  }

  String? _currentUnit() {
    for (var i = 0; i < appCurriculum.length; i++) {
      if (!completedUnits.contains(appCurriculum[i].id)) return appCurriculum[i].titleKu;
    }
    return null;
  }

  /// ئێڤار و Streak د مەترسیێ دایە (ئەڤرۆ هێشتا نەخواندییە)
  bool get streakAtRisk {
    final last = _p.getString('last_study');
    return streak > 0 && last != _day(DateTime.now()) && DateTime.now().hour >= 17;
  }

  // ───────── 📊 ئامار ─────────
  int get _todayNum {
    final n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day).difference(DateTime.utc(2024)).inDays;
  }

  /// هەر بەرسڤەک: ئامار + Spaced Repetition
  Future<void> recordAnswer(String conceptId, bool ok) async {
    if (ok) {
      correctTotal++;
    } else {
      wrongTotal++;
    }
    final (box, _) = srs[conceptId] ?? (0, 0);
    final last = srsIntervals.length - 1;
    final nb = ok ? (box + 1 > last ? last : box + 1) : 0;
    srs[conceptId] = (nb, _todayNum + srsIntervals[nb]);
    await _p.setInt('correct_total', correctTotal);
    await _p.setInt('wrong_total', wrongTotal);
    await _p.setStringList('srs_$_pairKey', srs.entries.map((e) => '${e.key}:${e.value.$1}:${e.value.$2}').toList());
  }

  /// ئەو پەیڤێن دەمێ دووبارەکرنا وان هاتی (کەڤنترین ل پێشیێ)
  List<WordConcept> get dueConcepts {
    final today = _todayNum;
    final due = allConcepts.where((c) {
      final s = srs[c.id];
      return s != null && s.$2 <= today;
    }).toList()
      ..sort((a, b) => srs[a.id]!.$2.compareTo(srs[b.id]!.$2));
    return due;
  }

  /// پەیڤێن فێربووی = ٢ جاران ل دویف ئێک دروست
  int get wordsLearned => srs.values.where((v) => v.$1 >= 2).length;

  int get accuracy {
    final t = correctTotal + wrongTotal;
    return t == 0 ? 0 : (correctTotal * 100 / t).round();
  }

  Future<void> addStudyTime(Duration d) async {
    final sec = d.inSeconds > 3600 ? 3600 : d.inSeconds;
    if (sec < 3) return;
    final today = _day(DateTime.now());
    daySeconds[today] = (daySeconds[today] ?? 0) + sec;
    await _p.setString('day_sec', jsonEncode(daySeconds));
    await RewardsService.instance.onStudySeconds(daySeconds[today]!);
    Backend.instance.track(seconds: sec);
    notifyListeners();
  }

  int get totalSeconds => daySeconds.values.fold(0, (a, b) => a + b);
  int get daysPracticed => {...dayXp.keys.where((k) => (dayXp[k] ?? 0) > 0), ...daySeconds.keys}.length;

  int xpOn(DateTime d) => dayXp[_day(d)] ?? 0;
  int secondsOn(DateTime d) => daySeconds[_day(d)] ?? 0;

  // ───────── ⭐ ستێر ─────────
  int starsFor(String game, String unitId) => stars['$game|$unitId'] ?? 0;
  int totalStars(String game) => stars.entries.where((e) => e.key.startsWith('$game|')).fold(0, (a, e) => a + e.value);

  Future<void> setStars(String game, String unitId, int value) async {
    final k = '$game|$unitId';
    if ((stars[k] ?? 0) >= value) return;
    stars[k] = value;
    await _p.setString('stars_$_pairKey', jsonEncode(stars));
    notifyListeners();
  }

  // ───────── ⚙️ رێکخستن ─────────
  Future<void> setGameSounds(bool v) async {
    gameSounds = v;
    await _p.setBool('set_sounds', v);
    notifyListeners();
  }

  Future<void> setPiko(bool v) async {
    piko = v;
    await _p.setBool('set_piko', v);
    notifyListeners();
  }

  Future<void> setFunnySounds(bool v) async {
    funnySounds = v;
    await _p.setBool('set_funny', v);
    notifyListeners();
  }

  Future<void> setPaleLetters(bool v) async {
    paleLetters = v;
    await _p.setBool('set_pale', v);
    notifyListeners();
  }

  /// خەلات بۆ تۆمارکرنا دەنگی: +١ دل
  Future<void> addHeart() async {
    if (Cfg.freeHearts) return;
    hearts++;
    await _p.setInt('hearts', hearts);
    notifyListeners();
  }

  /// دەستکەفت (Badges)
  List<Achievement> get achievements {
    final v = VoiceService.instance;
    final myVoice = AppLanguage.values.fold<int>(0, (s, l) => s + v.countMyVoice(l, allConcepts));
    final recorded = AppLanguage.values.fold<int>(0, (s, l) => s + v.countRecordings(l, allConcepts));
    return [
      Achievement('first', '🌱', 'وانەیا ئێکێ', 'Erste Lektion', 'First lesson', lessonsDone >= 1),
      Achievement('ten', '📚', '١٠ وانە', '10 Lektionen', '10 lessons', lessonsDone >= 10),
      Achievement('perfect', '💎', 'وانەیەکا بێ خەلەتی', 'Fehlerfrei', 'Flawless lesson', perfectLessons >= 1),
      Achievement('streak3', '🔥', '٣ رۆژ ل دویف ئێک', '3-Tage-Serie', '3-day streak', bestStreak >= 3),
      Achievement('streak7', '🏔️', 'حەفتیەکا تەمام', '7-Tage-Serie', '7-day streak', bestStreak >= 7),
      Achievement('xp500', '⚡', '٥٠٠ XP', '500 XP', '500 XP', xp >= 500),
      Achievement('half', '🗺️', 'نیڤا رێکێ', 'Halbzeit', 'Halfway there',
          completedUnits.length * 2 >= appCurriculum.length),
      Achievement('all', '👑', 'هەمی قۆناغ', 'Alle Einheiten', 'All units', completedUnits.length >= appCurriculum.length),
      Achievement('voice10', '🎤', '١٠ تۆمار ب دەنگێ خۆ', '10 Aufnahmen', '10 recordings', recorded >= 10),
      Achievement('clone', '🧬', 'دەنگێ من کلۆن بوو', 'Stimme geklont', 'Voice cloned', myVoice > recorded),
    ];
  }

  Future<void> resetAll() async {
    await _p.clear();
    await init();
    notifyListeners();
  }
}
