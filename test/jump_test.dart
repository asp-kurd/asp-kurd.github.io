import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zimanpro/data/curriculum.dart';
import 'package:zimanpro/data/distractors.dart';
import 'package:zimanpro/data/path.dart';
import 'package:zimanpro/models.dart';
import 'package:zimanpro/screens/new_year.dart';
import 'package:zimanpro/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final p = ProgressService.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCurriculum();
    await p.init();
  });

  test('⤴️ بازدان: وانەیێن د ناڤبەرێ دا ڤەدبن، بەلێ وەکی «خواندی» ناهێنە هژمارتن', () async {
    final st = pathStages.where((s) => s.section == 1).toList();
    final to = st[2].lessons.first, a = st[0].lessons.first, b = st[1].lessons.last;
    expect(p.stageUnlocked(st[2]), isFalse);
    expect(p.jumpLessons(to).length, st[0].lessons.length + st[1].lessons.length);
    await p.jumpPass(to);
    expect(p.currentLesson, to, reason: 'وانا نوکە دبیتە یا بازدای');
    for (final l in [a, b]) {
      expect(p.lessonUnlocked(l), isTrue);
      expect(p.lessonDone(l), isFalse);
      expect(p.lessonSkipped(l), isTrue);
    }
    expect(p.stageDone(st[0]), isFalse);
    expect(p.lessonUnlocked(st[3].lessons.first), isFalse, reason: 'قۆناغا پشتی وێ قفلکری دمینیت');
    // وانەیەکا بازدای بخوینە ➔ دبیتە خواندی، و وانا نوکە ناهێتە گوهۆڕین
    for (var k = 0; k < a.courses; k++) {
      await p.pathCourseDone(a);
    }
    expect(p.lessonDone(a), isTrue);
    expect(p.lessonSkipped(a), isFalse);
    expect(p.currentLesson, to);
    // پشتی ڤەکرنا ئەپێ ژ نوو ژی دمینیت (و د کۆپیا سێرڤەری دا ژی هەیە)
    expect(p.exportState().keys.any((k) => k.startsWith('pathk_')), isTrue);
    await p.init();
    expect(p.lessonSkipped(b), isTrue);
    expect(p.currentLesson, to);
  });

  test('⤴️ هەمی وانە بازدان ➔ بەشێ بهێت ڤەدبیت', () async {
    final sec = pathSections.firstWhere((s) => s.n == 1);
    final last = sec.stages.last.lessons.last;
    await p.jumpPass(last);
    expect(p.currentLesson, last);
    for (var k = 0; k < last.courses; k++) {
      await p.pathCourseDone(last);
    }
    expect(p.sectionDone(sec), isTrue);
    expect(p.activeSection!.n, 2);
    expect(p.currentLesson, isNotNull);
  });

  test('🔤 پیت: پەیڤێن زێدە بتنێ ژ ئەلفوبێیێ نە', () {
    final letters = {for (final u in allUnitsRaw) for (final c in u.concepts) if (c.letter != null && c.id.startsWith('abc_')) c.id: c}.values.toList();
    expect(letters.length, 26);
    final ok = {for (final c in letters) ...[c.letter!.upper, c.letter!.word]};
    for (final c in letters) {
      expect(c.ku, contains(' وەکی '));
      final right = c.de.split(' ').toSet();
      final d = bankDistractors(c, right, 2, AppLanguage.german, Random(3));
      expect(d.length, 2);
      expect(d.every((w) => ok.contains(w) && !right.contains(w)), isTrue, reason: '${c.de}: $d');
    }
  });

  test('🎆 سالا نوو: بتنێ ژ ٣١/١٢ هەتا ٧/١', () {
    expect(NewYearCard.year(DateTime(2026, 12, 30)), isNull);
    expect(NewYearCard.year(DateTime(2026, 12, 31)), 2027);
    expect(NewYearCard.year(DateTime(2027, 1, 7, 23)), 2027);
    expect(NewYearCard.year(DateTime(2027, 1, 8)), isNull);
  });
}
