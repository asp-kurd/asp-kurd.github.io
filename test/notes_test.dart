import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zimanpro/services/voice_service.dart';

/// 📖 هەر لاپەڕەکێ تێبینیان: پشک هەیە، بۆ هەر پەیڤەکێ «بۆچی» هەیە، و دەنگ هەنە
void main() {
  test('تێبینیێن وانەیان تەمامن', () {
    final cur = jsonDecode(File('assets/curriculum.json').readAsStringSync()) as Map<String, dynamic>;
    final units = {for (final u in cur['units'] as List) '${u['id']}': u as Map<String, dynamic>};
    final notes = jsonDecode(File('assets/notes/de.json').readAsStringSync()) as Map<String, dynamic>;
    final less = jsonDecode(File('assets/kurs.json').readAsStringSync())['lessons'] as List;
    bool has(String f, String t) => File('assets/tts/$f/${VoiceService.textKey(t)}.mp3').existsSync();
    final miss = <String>[];
    notes.forEach((id, n) {
      final cs = units[id]!['concepts'] as List;
      for (final c in cs) {
        if ((n['why'] as Map)[c['id']] == null) miss.add('why ${c['id']}');
        if (!has('ku_t', '${c['ku']}')) miss.add('ku ${c['ku']}');
        if (!has('de', '${c['de']}')) miss.add('de ${c['de']}');
      }
      for (final r in [...(n['table']?['rows'] as List? ?? const []), ...n['ex'] as List]) {
        if (!has('de', '${r[0]}')) miss.add('de ${r[0]}');
      }
      final l = less.firstWhere((l) => l['n'] == n['book']['n']);
      if (l['page'] != n['book']['page']) miss.add('page $id');
    });
    expect(miss, isEmpty);
  });
}
