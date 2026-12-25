import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zimanpro/models.dart';
import 'package:zimanpro/screens/widgets/hearts_ui.dart' show lessonDinars;
import 'package:zimanpro/screens/widgets/mascot.dart';
import 'package:zimanpro/screens/widgets/piko.dart' show PikoClip;
import 'package:zimanpro/services/app_settings.dart';
import 'package:zimanpro/services/progress_service.dart';
import 'package:zimanpro/services/rewards_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final p = ProgressService.instance;

  Future<void> fresh([Map<String, Object> v = const {}]) async {
    SharedPreferences.setMockInitialValues(v);
    Cfg.instance.raw = {};
    Pro.test = null;
    await p.init();
  }

  test('❤️ رۆژانە ٢٤، هەر پرسیارەک ١، و دیاری ل ٣ · ٥ · ١٠ · ٢٠ · ٢٥', () async {
    await fresh();
    expect(p.hearts, 24);
    final gifts = <int, int>{};
    for (var k = 1; k <= 25; k++) {
      p.spendHeart();
      final g = p.heartAnswer(true);
      if (g > 0) gifts[k] = g;
    }
    expect(gifts, {3: 1, 5: 3, 10: 3, 20: 3, 25: 4});
    expect(p.hearts, 24 - 25 + 14);
    // پشتی ٢٥ ژ سفرێ
    for (var k = 1; k <= 3; k++) {
      p.spendHeart();
      expect(p.heartAnswer(true), k == 3 ? 1 : 0);
    }
  });

  test('❤️ زەحمەت (گوهداری + نڤیسین) ➔ پتر؛ خەلەتی ➔ ژ سفرێ', () async {
    await fresh();
    expect([p.heartAnswer(true, heard: true), p.heartAnswer(true, heard: false), p.heartAnswer(true)], [0, 0, 2]);
    p.heartAnswer(false);
    expect(p.heartRun, 0);
    for (var k = 1; k <= 9; k++) {
      p.heartAnswer(true, heard: k.isEven);
    }
    expect(p.heartAnswer(true), 4);
  });

  test('❤️ ناچیتە خوارێ ژ ٠؛ رۆژا نوو ➔ ٢٤؛ Super ➔ ∞', () async {
    await fresh();
    for (var k = 0; k < 30; k++) {
      p.spendHeart();
    }
    expect(p.hearts, 0);
    final d = DateTime.now().subtract(const Duration(days: 1));
    await fresh({'last_open': '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}', 'hearts': 0, 'hearts_v3': true});
    expect(p.hearts, 24);
    Pro.test = true;
    expect(p.heartsText, '∞');
    p.spendHeart();
    expect(p.hearts, 24);
    expect(p.heartsIn.inHours, lessThan(25));
  });

  test('🧊 قەشا، 🎭 کاراکتەر و 🎩 جلک تنێ ب Super', () async {
    await fresh();
    Pro.test = false;
    await RewardsService.instance.init();
    RewardsService.instance.dinar = 9999;
    expect(await RewardsService.instance.buyFreeze(AppLanguage.badini), isNotNull);
    expect([for (final c in MascotChar.builtIn) if (Pro.char(c.id)) c.id]..sort(), ['avin', 'hawraz', 'poya', 'shaho']);
    await p.setMascot('hani');
    expect(MascotChar.forUser().id, 'hawraz');
    Pro.test = true;
    expect(MascotChar.forUser().id, 'hani');
    expect(await RewardsService.instance.buyFreeze(AppLanguage.badini), isNull);
    expect(RewardsService.instance.freezes, 1);
    Pro.test = null;
  });

  test('🪙 هەر پرسیارەکا دروست ٢ دینار، دووبارەکرن نیڤ', () {
    Cfg.instance.raw = {};
    expect(lessonDinars(12), 24);
    expect(lessonDinars(11, redo: true), 11);
  });

  test('🎩 جهێ سەرێ پیکۆی بۆ هەمی لڤینان هەیە', () {
    final b = ByteData.sublistView(File('assets/piko/wear/track.bin').readAsBytesSync());
    var o = 4;
    for (final c in PikoClip.values) {
      final n = b.getUint16(o, Endian.little);
      final d = ByteData.sublistView(File('assets/piko/${c.name}.bin').readAsBytesSync());
      expect(n, d.getUint16(4, Endian.little), reason: c.name);
      o += 4 + n * 8;
    }
    expect(o, b.lengthInBytes);
  });
}
