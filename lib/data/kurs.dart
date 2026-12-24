import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../services/progress_service.dart';
import 'cast.dart';
import 'exams.dart';

/// 📗 پەرتووکا «Deutsch mit Poya» د ئەپی دا (assets/kurs.json — ژ content/kurs دهێتە چێکرن)
class KursLesson {
  final int n;
  final String de, ku, pose;
  final List<String> goal;
  final List<Map<String, dynamic>> blocks;
  final List<ExamQuestion> quiz;

  /// لاپەڕێن پەرتووکێ: دەستپێکا وانێ و راهێنان
  final int page, exPage;
  const KursLesson(this.n, this.de, this.ku, this.pose, this.goal, this.blocks, this.quiz, this.page, this.exPage);

  /// پێداچوون = ئەزموونا حەفتیێ
  bool get review => blocks.any((b) => b['k'] == 'rev');
  bool get isFinal => n == 40;
}

class KursPlan {
  final int days, minutes;
  final String titleKu, titleDe, titleEn;
  final int color, color2;
  const KursPlan(this.days, this.minutes, this.titleKu, this.titleDe, this.titleEn, this.color, this.color2);

  /// کیژ رۆژ وانا [n] دەستپێدکەت: ٤٠ وانە ب وەکهەڤی ل سەر هەمی رۆژان (هەمان خشتا پەرتووکێ: front.py)
  int dayOf(int n) => 1 + (n - 1) * days ~/ 40;
}

/// ⏱️ A1 ب کێمی ٦٠ سەعەتان دخوازیت (Goethe: ٦٠–١٥٠) ➔ هەر پلانەک = رۆژ × خولەک ≈ ٦٠ سەعەت

const kursPlans = [
  KursPlan(120, 30, '٤ هەیڤ', '4 Monate', '4 months', 0xFF2E9E44, 0xFF14572A),
  KursPlan(90, 40, '٣ هەیڤ', '3 Monate', '3 months', 0xFF0E8F9C, 0xFF07434A),
  KursPlan(60, 60, '٢ هەیڤ', '2 Monate', '2 months', 0xFF1E63D0, 0xFF0B2A5B),
  KursPlan(40, 90, '٤٠ رۆژ', '40 Tage', '40 days', 0xFFE0590B, 0xFF8C1D0D),
];

class Kurs {
  Kurs._();
  static List<KursLesson> lessons = [];
  static Future<void>? _loading;
  static const pass = 60;

  static Future<void> load() => _loading ??= _load();
  static Future<void> _load() async {
    try {
      final j = jsonDecode(CastStore.text(await rootBundle.loadString('assets/kurs.json'))) as Map<String, dynamic>;
      lessons = [
        for (final l in j['lessons'] as List)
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
          ),
      ];
      _p = await SharedPreferences.getInstance();
    } catch (_) {
      _loading = null; // جارەکا دی دهێتە تاقیکرن
    }
  }

  static SharedPreferences? _p;

  // ───────── پلان ─────────
  static KursPlan? get plan {
    final d = _p?.getInt('kurs_plan');
    for (final x in kursPlans) {
      if (x.days == d) return x;
    }
    return null;
  }

  static Future<void> setPlan(KursPlan p) async {
    await _p?.setInt('kurs_plan', p.days);
    if (_p?.getString('kurs_start') == null) await _p?.setString('kurs_start', DateTime.now().toIso8601String());
  }

  /// رۆژا چەندێ یا پلانێ (١ = رۆژا دەستپێکێ)
  static int get day {
    final s = DateTime.tryParse(_p?.getString('kurs_start') ?? '');
    if (s == null) return 1;
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(s.year, s.month, s.day)).inDays + 1;
  }

  // ───────── پێشکەفتن (دگەل ئەزموونێن دی دهێتە پاشەکەفتکرن) ─────────
  static int? best(int n) => ProgressService.instance.examBest('kurs_$n');
  static bool done(int n) => (best(n) ?? 0) >= pass;
  static int get doneCount => lessons.where((l) => done(l.n)).length;

  // ───────── 📲 ژ Safari بۆ ئەپا سەر شاشێ ─────────
  /// «3.90-4.75» = وانە ٣ ب ٩٠٪، وانە ٤ ب ٧٥٪
  static String carry() => [
        for (final l in lessons)
          if (best(l.n) != null) '${l.n}.${best(l.n)}'
      ].join('-');

  static Future<void> takeCarry(String? k) async {
    if (k == null || !RegExp(r'^\d{1,2}\.\d{1,3}(-\d{1,2}\.\d{1,3})*$').hasMatch(k)) return;
    for (final x in k.split('-')) {
      final p = x.split('.').map(int.parse).toList();
      if (p[0] >= 1 && p[0] <= 40 && p[1] <= 100) await ProgressService.instance.saveExam('kurs_${p[0]}', p[1]);
    }
  }

  /// پێنگاڤا مامۆستای یا هەر وانەیەکێ (دا ژ هەمان جهی بەردەوام ببیت)
  static int step(int n) => _p?.getInt('kurs_step_$n') ?? 0;
  static Future<void> setStep(int n, int s) async => _p?.setInt('kurs_step_$n', s);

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
}
