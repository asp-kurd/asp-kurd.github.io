import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zimanpro/services/sfx.dart';
import 'package:zimanpro/services/voice_service.dart';

/// 🎙️ وانە ١ ب کوردی: هەر دەقەکێ مامۆستا دبێژیت، فایلێ دەنگی هەیە
void main() {
  String plain(String s) => s.replaceAll(RegExp('[\u2066\u2069]|\\*\\*'), '').trim();
  bool has(String t) => File('assets/tts/ku_t/${VoiceService.textKey(plain(t))}.mp3').existsSync();

  test('👏 هەر رستەیەکا مەدحکرنێ دەنگ هەیە', () {
    expect([for (final t in VoiceService.kuCheers) if (!has(t)) t], isEmpty);
    for (final p in [...Sfx.praises, Sfx.perfectLine, Sfx.doneLine]) {
      expect(VoiceService.kuCheers, contains(p.replaceAll(RegExp(r'[👏🌟🎉✅]', unicode: true), '').trim()));
    }
  });

  test('وانە ١: دەنگێ کوردی یێ تەمامە', () {
    final l = (jsonDecode(File('assets/kurs.json').readAsStringSync())['lessons'] as List).first as Map<String, dynamic>;
    final blocks = [for (final b in l['blocks'] as List) b as Map<String, dynamic>];
    Iterable<Map<String, dynamic>> k(String x) => blocks.where((b) => b['k'] == x);
    final teacher = File('lib/screens/kurs_teacher.dart').readAsStringSync();
    final fixed = [
      'ڤێ ب هێدی د پەرتووکێ دا بخوینە. ئەز هەمی نموونەیان بۆ تە دخوینم.',
      'ئەڤە گرنگە! بخوینە و د پەرتووکێ دا هێلەکێ ل بن پەیڤا سەرەکی بینە.',
      'هەول بدە تێبگەهی، نە ژبەر بکەی. ل پەیڤان بدە دا بخوینم.',
      'ئەز دبێژم، تو ل دویف من ب دەنگێ بلند بێژە. چاڤێ تە بلا ل پەرتووکێ بیت.',
      'پەرتووکێ بگرە! 📕 دا ببینم تە چەند ل بیرە.',
      'پێشی گوهداری بکە. پاشی تو دبیە ئێک ژ وان و ئەز یێ دی.',
      'ئەڤرۆ دێ فێری ڤان تشتان بی:',
      'تەمام! گەلەک باشە',
      'گەلەک باشە! دا بچینە پێش.',
      'دەستخۆش! وانە تەمامە.',
      'بێ خەلەتی! ئەز پێ سەربلندم',
      'خەم نینە.',
    ];
    for (final t in fixed) {
      expect(teacher.contains(t), isTrue, reason: 'د کۆدی دا نینە: $t');
    }
    final all = [
      'سلاڤ! ئەز مامۆستایێ تە مە. کتێبا A1 ڤەکە ل لاپەڕێ ٧، قەلەمەکی بگرە و دا دەستپێبکەین.',
      'دەستخۆش! نوکە قەلەمی بگرە: راهێنانێن «نۆرا تە یە» ل لاپەڕێ ٩ چارسەر بکە. پاشی ئەز دێ پشکنم.',
      'وانە ١: ${l['ku']}',
      ...fixed,
      for (final g in l['goal'] as List) '$g',
      for (final b in blocks)
        if (const {'p', 'r', 'warn'}.contains(b['k'])) '${b['text']}',
      for (final b in k('h')) '${b['ku']}',
      for (final b in k('abc'))
        for (final x in b['items'] as List) '${x[3]}',
      for (final b in k('t'))
        for (final r in b['rows'] as List) '${r[3]}',
    ];
    expect([for (final t in all) if (!has(t)) t], isEmpty);
    expect(l['page'], 7);
    expect(l['exPage'], 9);
  });
}
