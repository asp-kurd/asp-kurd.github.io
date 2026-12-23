import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zimanpro/data/curriculum.dart';
import 'package:zimanpro/data/distractors.dart';
import 'package:zimanpro/data/emoji_index.dart';
import 'package:zimanpro/models.dart';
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
    expect(ids.length, 604);
  });

  test('🖼️ هەمی ئیمۆجیێن 3D فایل هەنە', () {
    for (final k in emoji3d) {
      expect(File('assets/img/emoji/$k.webp').existsSync(), isTrue, reason: k);
    }
  });
}
