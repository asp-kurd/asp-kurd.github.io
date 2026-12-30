import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zimanpro/data/kurs.dart';
import 'package:zimanpro/screens/kurs_screen.dart';
import 'package:zimanpro/services/voice_service.dart';

/// 📥 دەنگێن هەر وانەیەکا هەر کتێبەکێ: لیستا داگرتنێ تژی یە و هەر فایلەک ب راستی هەیە
void main() {
  final m = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  // د تاقیکرنێ دا مایکرۆفۆن و بلندگۆ نینن
  for (final c in const ['com.llfbandit.record/messages', 'xyz.luan/audioplayers.global', 'xyz.luan/audioplayers', 'flutter_tts']) {
    m.setMockMethodCallHandler(MethodChannel(c), (_) async => null);
  }
  test('هەمی وانە: لیستا دەنگان دروستە', () async {
    SharedPreferences.setMockInitialValues({});
    VoiceService.instance.loadIndex(File('assets/tts_index.bin').readAsBytesSync());
    var most = 0;
    for (final b in kursBooks) {
      for (final e in b.en ? const ['uk', 'us'] : const ['uk']) {
        Kurs.edition = e;
        Kurs.book = b;
        await Kurs.load();
        expect(Kurs.lessons.length, 40, reason: b.id);
        for (final g in const ['m', 'f']) {
          VoiceService.instance.aiGender = g;
          for (final l in [...Kurs.lessons, ...Kurs.grammar]) {
            final fs = KursSounds.of(l);
            expect(fs.length, greaterThan(3), reason: '${b.id} ${l.n}');
            expect([for (final f in fs) if (!File(f).existsSync()) f], isEmpty, reason: '${b.id} ${l.n}');
            final kb = fs.fold<int>(0, (a, f) => a + File(f).lengthSync()) ~/ 1024;
            if (kb > most) most = kb;
          }
        }
      }
    }
    // ignore: avoid_print
    print('KURS_SOUNDS max lesson KB: $most');
    expect(most, lessThan(4096));
  });
}
