import 'dart:convert';
import 'dart:io';

import 'package:zimanpro/data/check/base.dart';
import 'package:zimanpro/data/check/check.dart';
import 'package:zimanpro/data/check/de_rules.dart' as de;
import 'package:zimanpro/data/check/en_rules.dart' as en;
import 'package:zimanpro/data/check/explain.dart';
import 'package:zimanpro/data/kurs.dart';
import 'package:zimanpro/models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _j(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final g = de.GermanCheck(_j('assets/check/de.json')), e = en.EnglishCheck(_j('assets/check/en.json'));

  test('ئەنجامێن راستکرنێ وەکی یێن پشکنین ', () {
    final bad = <String>[];
    for (final c in jsonDecode(File('test/check_gold.json').readAsStringSync()) as List) {
      final mail = c[1] == 1, t = c[3] as String;
      final r = c[0] == 'de' ? g.check(t, mail: mail) : e.check(t, mail: mail, uk: c[2] == '' ? null : c[2] == 'uk');
      final got = [for (final f in r) [f.k, f.s, f.e, f.fix, f.soft ? 1 : 0]]
        ..sort((a, b) => (a[1] as int) != (b[1] as int) ? (a[1] as int) - (b[1] as int) : (a[0] as String).compareTo(b[0] as String));
      if (jsonEncode(got) != jsonEncode(c[4])) bad.add('${c[3]}\n   want ${jsonEncode(c[4])}\n   got  ${jsonEncode(got)}');
    }
    expect(bad.length, 0, reason: bad.take(12).join('\n'));
  });

  test('هەر یاسایەک شلوڤەکرن ب سێ زمانان هەیە', () {
    final keys = {
      for (final p in ['lib/data/check/de_rules.dart', 'lib/data/check/en_rules.dart', 'lib/data/check/de_grammar.dart', 'lib/data/check/en_grammar.dart'])
        p: {for (final m in RegExp(r"(?<![.\w])(?:add|R|put)\((?:[^()',]*\?)?'(\w+)'").allMatches(File(p).readAsStringSync())) m[1]!}
    };
    for (final (p, ks) in [for (final x in keys.entries) (x.key, x.value)]) {
      expect(ks.length, greaterThan(30));
      for (final k in ks) {
        expect(hasWhy(k, p.contains('de_')), isTrue, reason: '$p: $k');
        for (final ui in AppLanguage.values) {
          final (t, b) = explain(Finding(k, 0, 1, 'x', false, const ['a', 'F', 'c']), german: p.contains('de_'), ui: ui, old: 'o');
          expect(t.trim().isNotEmpty && b.trim().isNotEmpty, isTrue, reason: '$k $ui');
          expect(b.contains(RegExp(r'\{[a-z]')), isFalse, reason: '$k: $b');
        }
      }
    }
  });

  test('نموونەیێن هەمی ئیمەیلان بێ خەلەتی دهێنە دیتن', () async {
    await WriteCheck.load(true);
    await WriteCheck.load(false);
    for (final f in ['assets/kurs.json', 'assets/kurs/de-a2.json', 'assets/kurs/de-b1.json', for (final l in ['a1', 'a2', 'b1']) for (final x in ['uk', 'us']) 'assets/kurs/en-$l-$x.json']) {
      final german = !f.contains('/en-');
      for (final j in _j(f)['mails'] as List) {
        final m = KursMail(j as Map);
        final t = [m.hi, m.body.map((b) => b.$2).join(' '), m.bye, m.name].join('\n');
        final r = WriteCheck.review(m, t, german: german, target: m.words, uk: f.contains('-uk') ? true : f.contains('-us') ? false : null);
        final hard = [for (final x in r) if (!x.soft || x.k == 'point') '${x.k} ${x.s < 0 ? '' : t.substring(x.s, x.e)} ➔ ${x.fix}'];
        expect(hard, isEmpty, reason: '$f · ${m.title}');
      }
    }
  });

  test('راستکرنا هەمییان پێکڤە', () {
    const t = 'liebe Dilin,\nMorgen ich komme zu dir weil ich habe Zeit. Ich habe ein hund.\nViele Grüßen\nPoya';
    final r = WriteCheck.fixAll(t, (s) => g.check(s));
    expect(r, 'Liebe Dilin,\nMorgen komme ich zu dir, weil ich Zeit habe. Ich habe einen Hund.\nViele Grüße\nPoya');
  });

  test('تێکستێن نەتەمام و نەرێک شاشێ ناڕاوەستینن', () {
    const t = ['', ' ', '.', ',', '?!', 'Liebe', 'Liebe ', 'Liebe Dilin,', 'Hallo\n', 'ich', 'Ich habe ein', 'weil ich', 'im ein', 'Wie geht es', 'mit der', 'Am', 'Viele Grüße', '😀 ich', 'سلاڤ ئەز پۆیامە', 'I', 'Dear', 'Dear Sir', 'he', 'does', 'more', 'there is', 'to', 'I am', 'Thank', '5', '5.', 'a a a a', '\n\n\n', '„Ja“, sagt', "I'm", "'ll"];
    const full = 'Liebe Dilin,\nwie geht es dir? Ich habe gestern einen Kuchen gekauft, weil du am Samstag kommst. Am 5. Juli um 8 Uhr fahre ich mit dem Bus nach Hause.\nViele Grüße\nPoya';
    const fen = "Dear Sir,\nI am 20 years old and I would like to visit you next week. There are two rooms, aren't there? He doesn't know.\nBest wishes\nPoya";
    for (final x in [...t, for (var k = 0; k <= full.length; k++) full.substring(0, k), for (var k = 0; k <= fen.length; k++) fen.substring(0, k), for (var k = 0; k < full.length; k += 3) full.substring(k)]) {
      for (final mail in [true, false]) {
        for (final f in [...g.check(x, mail: mail), ...e.check(x, mail: mail, uk: true)]) {
          expect(f.s >= -1 && f.e <= x.length && f.s <= f.e, isTrue, reason: '$x ${f.k}');
        }
      }
    }
  });
}
