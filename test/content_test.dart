import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zimanpro/data/exams.dart';
import 'package:zimanpro/data/kurs.dart';
import 'package:zimanpro/services/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zimanpro/data/course_plan.dart';
import 'package:zimanpro/data/curriculum.dart';
import 'package:zimanpro/data/distractors.dart';
import 'package:zimanpro/data/emoji_index.dart';
import 'package:zimanpro/data/path.dart';
import 'package:zimanpro/models.dart';
import 'package:zimanpro/screens/games/goethe_mock.dart';
import 'package:zimanpro/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const de = AppLanguage.german, ku = AppLanguage.badini;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await loadCurriculum();
    ProgressService.instance.targetLang = de;
  });

  test('🎯 هەلبژارتنێن خەلەت: چ جاران هەمان رامان نین، و پتریا وان ژ هەمان جۆری نە', () {
    final r = Random(1);
    var nouns = 0, sameKind = 0, total = 0;
    for (final c in allConcepts.where((c) => c.letter == null)) {
      final ds = smartDistractors(c, 3, de, ku, rng: r);
      expect(ds.length, 3, reason: c.de);
      for (final d in ds) {
        expect(sameMeaning(c, d, de, ku), isFalse, reason: '${c.de} ⇄ ${d.de}');
        total++;
        if (kindOf(d, de) == kindOf(c, de)) sameKind++;
      }
      expect({c.ku, for (final d in ds) d.ku}.length, 4, reason: 'دەقێن وەکهەڤ: ${c.de}');
      if (kindOf(c, de) == WordKind.noun) nouns++;
    }
    expect(nouns, greaterThan(150));
    expect(sameKind / total, greaterThan(0.93));
  });

  test('✨ نموونە: هەمی ب پەیڤەکا هەی ڤە گرێداینە و وەرگێڕان هەیە', () {
    final ids = {for (final u in allUnitsRaw) for (final c in u.concepts) c.id};
    final items = (jsonDecode(File('assets/examples.json').readAsStringSync()) as Map)['items'] as Map;
    expect(items.length, greaterThan(230));
    for (final e in items.entries) {
      expect(ids, contains(e.key));
      for (final x in e.value as List) {
        expect('${x['ku']}'.trim(), isNotEmpty);
        expect(RegExp(r'[.!?]$').hasMatch('${x['de']}'), isTrue, reason: '${x['de']}');
      }
    }
  });

  test('💼 کار: ناسناڤێن تایبەت و چ وەرگێڕانێن ڤالا نینن', () {
    final jobs = (jsonDecode(File('assets/jobs.json').readAsStringSync()) as Map)['jobs'] as List;
    final ids = <String>{};
    for (final j in jobs) {
      for (final i in (j as Map)['items'] as List) {
        expect(ids.add('${i['id']}'), isTrue);
        expect('${i['ku']}'.trim(), isNotEmpty);
        expect('${i['ku']}'.contains('زۆر باش'), isFalse);
      }
    }
    expect(ids.length, 648);
  });

  test('✍️ نامەیێن نموونە: هەمی خال، سلاڤ و دووماهی دهێنە ناسین · نامەیا ڤالا نا', () {
    final g = jsonDecode(File('assets/goethe.json').readAsStringSync()) as Map;
    var n = 0;
    for (final parts in [g['parts'], for (final t in [...g['tests'] as List, ...g['osd'] as List]) t['parts']]) {
      for (final p in parts as List) {
        for (final s in p['sections'] as List) {
          for (final it in s['items'] as List) {
            if (it['t'] != 'write') continue;
            n++;
            final c = writeCheck(it as Map<String, dynamic>, '${it['model']}');
            expect(c.points.every((x) => x) && c.hello && c.bye && c.words >= 28, isTrue, reason: '$c ${it['model']}');
            expect(writeCheck(it, '').points.any((x) => x), isFalse);
          }
        }
      }
    }
    expect(n, 7);
  });

  test('🖼️ هەمی ئیمۆجیێن 3D فایل هەنە', () {
    for (final k in emoji3d) {
      expect(File('assets/img/emoji/$k.webp').existsSync(), isTrue, reason: k);
    }
  });

  test('🗺️ پلان: هەر وانەیەک ب پەیڤێن نوو دەستپێدکەت و هەر کۆرس ئێک ئارمانج هەیە', () {
    expect(pathStages.length, greaterThan(60));
    final seen = <String>{};
    for (final l in pathLessons) {
      final plan = focusPlan(l);
      expect(plan.length, l.courses, reason: l.id);
      expect(plan.first, CourseFocus.words);
      expect(plan.toSet().length, plan.length, reason: 'ئارمانج دووبارەنە: ${l.id}');
      for (final c in l.concepts) {
        expect(seen.add(c.id), isTrue, reason: 'پەیڤ دوو جاران د رێکێ دا: ${c.id}');
      }
    }
    // چ پەیڤ ژ رێکێ نەمایە دەر
    for (final u in appCurriculum) {
      for (final c in u.concepts) {
        expect(seen, contains(c.id), reason: '${u.id} ${c.de}');
      }
    }
  });

  test('🎲 جۆرێن پرسیاران: ئێک جۆر گەلەک دووبارە نابیت', () {
    final r = Random(4);
    for (final f in CourseFocus.values) {
      final used = <ExerciseType, int>{};
      for (var k = 0; k < 12; k++) {
        final t = pickVaried(f.types, (_) => true, used, r.nextDouble)!;
        used[t] = (used[t] ?? 0) + 1;
      }
      expect(used.length, min(12, f.types.length), reason: f.name);
      expect(used.values.reduce(max), lessThanOrEqualTo((12 / f.types.length).ceil() + 1), reason: f.name);
    }
  });

  test('💬 دیالۆگ: هەر بابەتەک پرسیارەک هەیە و هەلبژارتن وەکی ئێک نینن', () {
    final items = (jsonDecode(File('assets/replies.json').readAsStringSync()) as Map)['items'] as Map;
    for (final u in appCurriculum.where((u) => u.section >= 2)) {
      expect(items.keys, contains(u.id));
      final de = items[u.id]['de'] as List;
      expect(de.skip(1).toSet().length, 3);
    }
  });

  test('🔤 پیت و ئارتیکل', () {
    expect(articleOf('der Tisch'), 'der');
    expect(articleOf('die Eltern'), isNull);
    expect(articleOf('der Arzt / die Ärztin'), isNull);
    expect(articleOf('Die Sonne scheint.'), isNull);
    expect(spellWord('das Mädchen'), 'Mädchen');
    expect(spellWord('Guten Morgen!'), isNull);
    final tiles = spellTiles('Tisch', Random(2));
    for (final ch in 'Tisch'.split('')) {
      expect(tiles, contains(ch));
    }
    expect(tiles.length, 6);
  });

  test('💬 ژمارا واتسابێ ب هەر شێوازەکی', () {
    for (final x in ['0750 000 0000', '٠٧٥٠٠٠٠٠٠٠٠', '+964 750 000 0000', '00964 750 000 0000', '750-000-0000', '9640750 0000000']) {
      expect(Pro.waNumber(x), '9647500000000', reason: x);
    }
    for (final x in ['', '0750', 'abc']) {
      expect(Pro.waNumber(x), '');
      expect(Pro.waLink(x, 'سلاڤ'), '');
    }
    expect(Pro.waLink('0750 000 0000', 'سلاڤ ⭐'), startsWith('https://wa.me/9647500000000?text=%D8%B3'));
  });

  test('📗 پلانێن کتێبێ: وانا ٤٠ د ناڤ پلانێ دا یە و ژ ٥٥ سەعەتان کێمتر نینە', () {
    for (final b in kursBooks) for (final p in b.plans) {
      final d = [for (var n = 1; n <= 40; n++) p.dayOf(n)];
      expect(d.first, 1);
      expect(d.last <= p.days, isTrue);
      for (var i = 1; i < 40; i++) {
        expect(d[i] > d[i - 1], isTrue, reason: '${p.days}/$i');
      }
      expect(p.days * p.minutes / 60 >= b.hours - 1, isTrue);
    }
  });

  test('📚 هەر نەه فایلێن کتێبان: وانە، لاپەڕ، پرسیار و ئیمەیل دروستن', () {
    final files = ['assets/kurs.json', for (final f in Directory('assets/kurs').listSync()) if (f.path.endsWith('.json')) f.path];
    expect(files.length, 9);
    for (final f in files) {
      final j = jsonDecode(File(f).readAsStringSync()) as Map;
      final ls = j['lessons'] as List;
      expect(ls.length, 40, reason: f);
      var page = 0;
      for (final (i, l) in ls.indexed) {
        expect(l['n'], i + 1);
        if (i == 20) page = 0; // کتێبا دووێ (A1.5 …): ژمارا لاپەڕان ژ نوو دەستپێدکەت
        expect(l['page'] > page, isTrue, reason: '$f ${l['n']}');
        final end = i == 39 ? j['mailPage'] as int : i == 19 ? 999 : ls[i + 1]['page'] as int;
        expect(l['exPage'] >= l['page'] && l['exPage'] < end, isTrue, reason: '$f ${l['n']} exPage');
        var pg = l['page'] as int;
        for (final b in l['blocks'] as List) {
          if (b['k'] == 'ref') continue;
          expect(b['pg'] >= pg && b['pg'] < end, isTrue, reason: '$f ${l['n']} ${b['k']}');
          pg = b['pg'] as int;
        }
        page = l['page'] as int;
        for (final q in l['quiz'] as List) {
          final e = ExamQuestion.fromJson(Map<String, dynamic>.from(q as Map));
          if (e.type == QType.choice || e.type == QType.listen) {
            expect(e.options.toSet().length, e.options.length, reason: '$f ${l['n']} ${e.q}');
            expect((e.answer as num) < e.options.length, isTrue);
          }
        }
      }
      final ms = [for (final m in j['mails'] as List) KursMail(m as Map)];
      expect(ms.length >= 8, isTrue);
      for (final m in ms) {
        expect(m.points.length, 3);
        expect(m.body.map((b) => b.$1).toSet().containsAll({1, 2, 3}), isTrue, reason: '$f ${m.title}');
      }
    }
  });
}
