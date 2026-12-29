import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../services/app_settings.dart' show Books;
import '../services/progress_service.dart';
import 'cast.dart';
import 'exams.dart';

/// 📗 پەرتووکا «Deutsch mit ASP» د ئەپی دا (assets/kurs.json — ژ content/kurs دهێتە چێکرن)
class KursLesson {
  final int n;
  final String de, ku, pose;
  final List<String> goal;
  final List<Map<String, dynamic>> blocks;
  final List<ExamQuestion> quiz;

  /// لاپەڕێن پەرتووکێ: دەستپێکا وانێ و راهێنان
  final int page, exPage;

  /// ناڤونیشانێ بیانی دهێتە خواندن
  final bool say;

  /// 📖 شرۆڤەیا رێزمانێ: ژمارا وێ (١، ٢ …) و پشتی کیژ وانێ دهێت. ٠ = وانەیەکا ئاسایی
  final int gram, after;
  const KursLesson(this.n, this.de, this.ku, this.pose, this.goal, this.blocks, this.quiz, this.page, this.exPage, {this.say = false, this.gram = 0, this.after = 0});

  /// د کیژ نیڤا کتێبێ دا یە (A1 یان A1.5)
  int get spot => gram > 0 ? after : n;

  /// پێداچوون = ئەزموونا حەفتیێ
  bool get review => blocks.any((b) => b['k'] == 'rev');
  bool get isFinal => n == 40;
}

/// ✉️ ئیمەیلا ئەزموونێ: ٣ خال، و نموونە ب رەنگێ خالان (body: [ژمارا خالێ ٠–٣، دەق])
class KursMail {
  final String title, ku, emoji, task, taskKu, hi, bye, name, tr;
  final List<(String, String)> points;
  final List<(int, String)> body;
  KursMail(Map j)
      : title = '${j['t']}',
        ku = '${j['ku']}',
        emoji = '${j['e']}',
        task = '${j['task']}',
        taskKu = '${j['taskKu']}',
        hi = '${j['hi']}',
        bye = '${j['bye']}',
        name = '${j['name']}',
        tr = '${j['tr']}',
        points = [for (final p in j['pts'] as List) ('${p[0]}', '${p[1]}')],
        body = [for (final b in j['body'] as List) ((b[0] as num).toInt(), '${b[1]}')];
  int get words => body.map((b) => b.$2.split(RegExp(r'\s+')).length).fold(0, (a, b) => a + b);
}

class KursPlan {
  final int days, minutes;
  final String titleKu, titleDe, titleEn;
  final int color, color2;
  const KursPlan(this.days, this.minutes, this.titleKu, this.titleDe, this.titleEn, this.color, this.color2);

  /// کیژ رۆژ وانا [n] دەستپێدکەت: ٤٠ وانە ب وەکهەڤی ل سەر هەمی رۆژان (هەمان خشتا پەرتووکێ: front.py)
  int dayOf(int n) => 1 + (n - 1) * days ~/ 40;
}

/// ⏱️ پلان: رۆژ × خولەک ≈ سەعەتێن ئاستی (ئەلمانی A1 ≈ ٦٠، ئینگلیزی A1 ≈ ٩٠). هەمان ژمارە د پەرتووکێ دا (front.py / en_front.py)
const _p120 = KursPlan(120, 30, '٤ هەیڤ', '4 Monate', '4 months', 0xFF2E9E44, 0xFF14572A);
const _deA1 = [
  _p120,
  KursPlan(90, 40, '٣ هەیڤ', '3 Monate', '3 months', 0xFF0E8F9C, 0xFF07434A),
  KursPlan(60, 60, '٢ هەیڤ', '2 Monate', '2 months', 0xFF1E63D0, 0xFF0B2A5B),
  KursPlan(40, 90, '٤٠ رۆژ', '40 Tage', '40 days', 0xFFE0590B, 0xFF8C1D0D),
];
const _enA1 = [
  KursPlan(180, 30, '٦ هەیڤ', '6 Monate', '6 months', 0xFF2E9E44, 0xFF14572A),
  KursPlan(120, 45, '٤ هەیڤ', '4 Monate', '4 months', 0xFF0E8F9C, 0xFF07434A),
  KursPlan(90, 60, '٣ هەیڤ', '3 Monate', '3 months', 0xFF1E63D0, 0xFF0B2A5B),
  KursPlan(60, 90, '٢ هەیڤ', '2 Monate', '2 months', 0xFFE0590B, 0xFF8C1D0D),
];
const _a2 = [
  KursPlan(200, 30, '٢٠٠ رۆژ', '200 Tage', '200 days', 0xFF2E9E44, 0xFF14572A),
  KursPlan(150, 45, '١٥٠ رۆژ', '150 Tage', '150 days', 0xFF0E8F9C, 0xFF07434A),
  KursPlan(100, 60, '١٠٠ رۆژ', '100 Tage', '100 days', 0xFF1E63D0, 0xFF0B2A5B),
  KursPlan(70, 90, '٧٠ رۆژ', '70 Tage', '70 days', 0xFFE0590B, 0xFF8C1D0D),
];
const _b1 = [
  KursPlan(320, 30, '٣٢٠ رۆژ', '320 Tage', '320 days', 0xFF2E9E44, 0xFF14572A),
  KursPlan(240, 45, '٢٤٠ رۆژ', '240 Tage', '240 days', 0xFF0E8F9C, 0xFF07434A),
  KursPlan(160, 60, '١٦٠ رۆژ', '160 Tage', '160 days', 0xFF1E63D0, 0xFF0B2A5B),
  KursPlan(110, 90, '١١٠ رۆژ', '110 Tage', '110 days', 0xFFE0590B, 0xFF8C1D0D),
];

/// 📚 هەر زمان و ئاست کتێبەکا جودا
class KursBook {
  /// [code]: پێشگرا QR ـێ (?b=<code><وانە>) — ئەلمانی A1 بێ پێشگرە دا پەرتووکێن چاپکری کار بکەن
  final String id, code, level, title, _cover, file;
  final AppLanguage lang;
  final int hours;
  final List<KursPlan> plans;
  const KursBook(this.id, this.code, this.lang, this.level, this.title, this._cover, this.file, this.hours, this.plans);
  bool get en => lang == AppLanguage.english;

  String get asset => id == 'de-a1' ? 'assets/kurs.json' : 'assets/kurs/$id${en ? '-${Kurs.edition}' : ''}.json';

  /// فایلا قفلکری و کلیلا وێ
  String get lock => en ? '$id-${Kurs.edition}' : id;
  String get probe => '/$file${level == 'A1' ? '' : '-$level'}${en ? '-${Kurs.edition.toUpperCase()}' : ''}-Probe.pdf';
  /// بەرگێ ئینگلیزیا ئەمریکی وێنەیێ خۆ هەیە
  String get cover => en && Kurs.edition == 'us' ? _cover.replaceFirst('.webp', '_us.webp') : _cover;
  /// 📚 هەر ئاست دوو کتێبن: A1 = وانێن ١–٢٠، A1.5 = وانێن ٢١–٤٠
  String half(int n) => n <= 20 ? level : '$level.5';
  String halfCover(int n) => n <= 20 ? cover : cover.replaceFirst('.webp', '_5.webp');
  String bin(int n) => '/books/$lock${n <= 20 ? '' : '-5'}.bin';
  String pdfName(int n) => '$file-${half(n)}${en ? '-${Kurs.edition.toUpperCase()}' : ''}.pdf';
}

const kursBooks = [
  KursBook('de-a1', '', AppLanguage.german, 'A1', 'Deutsch mit ASP', 'assets/img/ui/buch.webp', 'Deutsch-mit-ASP', 60, _deA1),
  KursBook('en-a1', 'e', AppLanguage.english, 'A1', 'English with ASP', 'assets/img/ui/buch_en.webp', 'English-with-ASP', 90, _enA1),
  KursBook('de-a2', 'f', AppLanguage.german, 'A2', 'Deutsch mit ASP', 'assets/img/ui/buch_de_a2.webp', 'Deutsch-mit-ASP', 100, _a2),
  KursBook('en-a2', 'h', AppLanguage.english, 'A2', 'English with ASP', 'assets/img/ui/buch_en_a2.webp', 'English-with-ASP', 100, _a2),
  KursBook('de-b1', 'g', AppLanguage.german, 'B1', 'Deutsch mit ASP', 'assets/img/ui/buch_de_b1.webp', 'Deutsch-mit-ASP', 160, _b1),
  KursBook('en-b1', 'i', AppLanguage.english, 'B1', 'English with ASP', 'assets/img/ui/buch_en_b1.webp', 'English-with-ASP', 160, _b1),
];

class Kurs {
  Kurs._();
  static KursBook _book = kursBooks.first;
  static bool _picked = false;
  static KursBook get book => _book;

  /// کتێبا ڤەکری دهێتە پاراستن، دا جارا بهێت هەمان ئاست ڤەبیت
  static set book(KursBook b) {
    _book = b;
    _picked = true;
    _p?.setString('kurs_last_${b.lang.name}', b.id);
  }
  static final Map<String, List<KursLesson>> _all = {};
  static final Map<String, Future<void>> _loads = {};
  static List<KursLesson> get lessons => _all[book.asset] ?? const [];

  /// 📖 شرۆڤەیێن رێزمانێ (n = ٥١، ٥٢ …؛ QR: ?b=51)
  static const gramN = 50;
  static final Map<String, List<KursLesson>> _gram = {};
  static List<KursLesson> get grammar => _gram[book.asset] ?? const [];
  static KursLesson? find(int n) => (n > gramN ? grammar : lessons).where((x) => x.n == n).firstOrNull;
  static final Map<String, List<KursMail>> _mails = {};
  static List<KursMail> get mails => _mails[book.asset] ?? const [];

  /// پەڕێ «ئیمەیل بۆ ئەزموونێ» د پەرتووکێ دا، و QR ـا وێ (…?b=41)
  static const mailN = 41;
  static final Map<String, int> _mailPage = {};
  static int get mailPage => _mailPage[book.asset] ?? 0;
  static String draft(int i) => _p?.getString(_k('mail_$i')) ?? '';
  static Future<void> setDraft(int i, String t) async => _p?.setString(_k('mail_$i'), t);
  static bool mailDone(int i) => _p?.getBool(_k('maild_$i')) ?? false;
  static Future<void> setMailDone(int i) async => _p?.setBool(_k('maild_$i'), true);

  /// 🇬🇧 uk · 🇺🇸 us
  static String edition = 'uk';
  static bool editionChosen = false;
  static Future<void> setEdition(String e) async {
    edition = e == 'us' ? 'us' : 'uk';
    editionChosen = true;
    await (_p ??= await SharedPreferences.getInstance()).setString('kurs_edition', edition);
  }

  /// 🛒 کتێبا کڕی: بریتانی/ئەمریکی ب خۆ ل دویف کتێبا وی. [pick]: ئەگەر کتێبەکا دی ڤەکری بیت، بچە سەر یا وی.
  static void fitOwned({bool pick = false}) {
    if (!Books.any || Books.has(book.lock)) return;
    final to = [
      for (final b in kursBooks)
        for (final e in b.en ? const ['uk', 'us'] : const [''])
          if (Books.has(b.en ? '${b.id}-$e' : b.id)) (b, e)
    ];
    final same = to.where((x) => x.$1.id == book.id).firstOrNull, hit = same ?? (pick ? to.firstOrNull : null);
    if (hit == null) return;
    if (hit.$2.isNotEmpty) setEdition(hit.$2);
    book = hit.$1;
  }

  /// هەمی کتێبێن هەین (بۆ ئەدمینی): (کۆدێ قفلی، ناڤ ب کوردی، ناڤێ کتێبێ، لینکێ QR)
  static final List<(String, String, String, String)> shelf = [
    for (final b in kursBooks)
      for (final e in b.en ? const ['uk', 'us'] : const [''])
        (b.en ? '${b.id}-$e' : b.id, '${b.en ? 'ئینگلیزی' : 'ئەلمانی'} ${b.level}${e == 'uk' ? ' 🇬🇧' : e == 'us' ? ' 🇺🇸' : ''}', '${b.title} ${b.level}${e.isEmpty ? '' : ' (${e.toUpperCase()})'}', 'https://asp-poya.com/?b=${b.code}1')
  ]..sort((a, b) => (a.$1.startsWith('de') ? 0 : 1) - (b.$1.startsWith('de') ? 0 : 1));

  /// کتێبا زمانێ نوکە یێ فێربوونێ (ئەگەر کتێبەک ژێ نەهاتبیتە ڤەکرن)
  static void useTarget() {
    final l = ProgressService.instance.targetLang;
    if (_picked && _book.lang == l) return;
    final last = _p?.getString('kurs_last_${l.name}');
    final mine = [for (final b in kursBooks) if (b.lang == l) b];
    if (mine.isEmpty) return;
    book = mine.firstWhere((b) => b.id == last, orElse: () => mine.first);
  }

  /// QR: «7» ➔ ئەلمانی A1 وانە ٧ · «e7» ➔ ئینگلیزی A1 وانە ٧
  static (KursBook, int)? parse(String? s) {
    final m = RegExp(r'^([a-z]?(?:\d-)?)(\d{1,2})q?$').firstMatch((s ?? '').trim().toLowerCase());
    if (m == null) return null;
    final n = int.parse(m[2]!);
    if (n < 1 || (n > mailN && n <= gramN)) return null;
    for (final b in kursBooks) {
      if (b.code == m[1]) return (b, n);
    }
    return null;
  }

  /// QR ـا راهێنانان ل سەر «نۆرا تە یە»: «e7q» ➔ ئێکسەر راهێنان
  static bool wantsQuiz(String? s) => (s ?? '').trim().toLowerCase().endsWith('q');

  static Future<void> load() {
    final b = book;
    return _loads[b.asset] ??= _load(b.asset);
  }

  static const pass = 60;

  static Future<void> _load(String asset) async {
    try {
      _p ??= await SharedPreferences.getInstance();
      final j = jsonDecode(CastStore.text(await rootBundle.loadString(asset))) as Map<String, dynamic>;
      _mails[asset] = [for (final m in (j['mails'] as List?) ?? const []) KursMail(m as Map)];
      _mailPage[asset] = (j['mailPage'] as num?)?.toInt() ?? 0;
      List<KursLesson> read(List? xs) => [
        for (final l in xs ?? const [])
          KursLesson(
            (l['n'] as num).toInt(),
            '${l['de']}',
            '${l['ku']}',
            '${l['pose']}',
            [for (final g in l['goal'] as List) '$g'],
            [for (final b in l['blocks'] as List) Map<String, dynamic>.from(b as Map)],
            [for (final q in l['quiz'] as List) ExamQuestion.fromJson(Map<String, dynamic>.from(q as Map))],
            (l['page'] as num).toInt(),
            (l['exPage'] as num).toInt(),
            say: l['say'] != null,
            gram: (l['gram'] as num?)?.toInt() ?? 0,
            after: (l['after'] as num?)?.toInt() ?? 0,
          ),
      ];
      _gram[asset] = read(j['grammar'] as List?);
      _all[asset] = read(j['lessons'] as List);
    } catch (_) {
      _loads.remove(asset); // جارەکا دی دهێتە تاقیکرن
    }
  }

  static SharedPreferences? _p;
  static Future<void> init() async {
    _p ??= await SharedPreferences.getInstance();
    final e = _p!.getString('kurs_edition');
    editionChosen = e != null;
    if (e != null) edition = e;
  }

  // ───────── پلان ─────────
  /// کلیلێن پاشەکەفتکرنێ: ئەلمانی A1 وەکی بەرێ، یێن دی ب ناڤێ کتێبێ
  static String _k(String x) => book.id == 'de-a1' ? 'kurs_$x' : 'kurs_${book.id}_$x';

  static KursPlan? get plan {
    final d = _p?.getInt(_k('plan'));
    for (final x in book.plans) {
      if (x.days == d) return x;
    }
    return null;
  }

  static Future<void> setPlan(KursPlan p) async {
    await _p?.setInt(_k('plan'), p.days);
    if (_p?.getString(_k('start')) == null) await _p?.setString(_k('start'), DateTime.now().toIso8601String());
  }

  /// رۆژا چەندێ یا پلانێ (١ = رۆژا دەستپێکێ)
  static int get day {
    final s = DateTime.tryParse(_p?.getString(_k('start')) ?? '');
    if (s == null) return 1;
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(s.year, s.month, s.day)).inDays + 1;
  }

  // ───────── پێشکەفتن (دگەل ئەزموونێن دی دهێتە پاشەکەفتکرن) ─────────
  static String exam(int n) => _k('$n');
  static int? best(int n) => ProgressService.instance.examBest(exam(n));
  static bool done(int n) => (best(n) ?? 0) >= pass;
  static int get doneCount => lessons.where((l) => done(l.n)).length;

  // ───────── 📲 ژ Safari بۆ ئەپا سەر شاشێ ─────────
  /// «3.90-4.75» = وانە ٣ ب ٩٠٪، وانە ٤ ب ٧٥٪
  static String carry() => [
        for (final l in lessons)
          if (best(l.n) != null) '${book.code}${l.n}.${best(l.n)}'
      ].join('-');

  static Future<void> takeCarry(String? k) async {
    if (k == null) return;
    final keep = book;
    for (final x in k.split('-')) {
      final m = RegExp(r'^([a-z]?\d{1,2})\.(\d{1,3})$').firstMatch(x), r = m == null ? null : parse(m[1]);
      final v = m == null ? 0 : int.parse(m[2]!);
      if (r == null || v > 100) continue;
      book = r.$1;
      await ProgressService.instance.saveExam(exam(r.$2), v);
    }
    book = keep;
  }

  /// پێنگاڤا مامۆستای یا هەر وانەیەکێ (دا ژ هەمان جهی بەردەوام ببیت)
  static int step(int n) => _p?.getInt(_k('step_$n')) ?? 0;
  static Future<void> setStep(int n, int s) async => _p?.setInt(_k('step_$n'), s);

  /// وانا بهێت: ئێکەم یا نە تەمام
  static KursLesson? get next {
    for (final l in lessons) {
      if (!done(l.n)) return l;
    }
    return null;
  }

  /// ل دویف پلانێ دڤێت هەتا دوهی چەند وانە تەمام بن (یا ئەڤرۆ هێشتا دەم هەیە)
  static int get planned {
    final p = plan;
    if (p == null) return 0;
    return lessons.where((l) => p.dayOf(l.n) < day).length;
  }

  /// 🏁 ئەزموونا دووماهیێ: گوهداری و خواندن (وانا ٤٠) + ١٥ پرسیار ژ هەمی پەرتووکێ
  static List<ExamQuestion> finalExam() {
    final last = lessons.last.quiz;
    final rest = [for (final l in lessons.where((l) => !l.isFinal)) ...l.quiz.where((q) => q.prompt == null || q.type == QType.order)]..shuffle();
    final mix = <ExamQuestion>[];
    for (final t in const [QType.choice, QType.type, QType.order]) {
      mix.addAll(rest.where((q) => q.type == t).take(5));
    }
    return [...last, ...mix];
  }

  /// 🧭 پشکێن ئەزموونا دووماهیێ: ٥ گوهداری، ٥ خواندن، یێن دی پەیڤ و رێزمان
  static (List<String>, Map<String, (String, String)>) finalParts(int n) {
    const h = 'گوهداری', r = 'خواندن', g = 'پەیڤ و رێزمان';
    return (
      [for (var i = 0; i < n; i++) i < 5 ? h : i < 10 ? r : g],
      const {
        h: ('🎧', 'دەنگی دوو جاران گوهداری بکە، پاشی بەرسڤێ هەلبژێرە.'),
        r: ('📖', 'پێشی پرسیارێ بخوینە، پاشی بەرسڤێ د دەقی دا ببینە.'),
        g: ('🧩', 'پرسیار ژ هەمی وانێن کتێبێ: هەلبژارتن، نڤیسین و رێزکرنا رستان.'),
      }
    );
  }
}
