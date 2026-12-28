import 'dart:math';

import '../models.dart';
import 'progress_service.dart';
import 'voice_service.dart';

/// 🎵 دەنگێن کورت یێن یاریێ — ل دویف رێکخستنێن بکارهێنەری
class Sfx {
  static final _rng = Random();
  static ProgressService get _p => ProgressService.instance;

  static void _fx(String n, {double rate = 1}) {
    if (_p.gameSounds) VoiceService.instance.playFx(n, rate: rate);
  }

  /// نیشانا دروست: ب هەر بەرسڤەکا ل دویف ئێک دەنگ هندەکێ بلندتر دبیت (هەتا ٧ پێنگاڤان) 🎶
  static void correct([int? combo]) {
    const steps = [0, 0, 2, 4, 5, 7, 9, 12];
    final k = steps[(combo ?? _p.combo).clamp(0, steps.length - 1)];
    _fx('v3_correct', rate: pow(2, k / 12).toDouble());
  }

  /// 👏 بەرسڤا دروست: دەنگێ یاریێ + مەدحکرن ب کوردی. [shown] = دەقێ ل سەر شاشێ (دا دەنگ و نڤیسین ئێک بن)
  /// نە پشتی هەر بەرسڤەکێ: یا ئێکێ، پاشی هەر یا سێیێ، و یا پشتی خەلەتیێ — دا لەز و گوهـ بۆ زمانی بمینن
  static int _run = 0;
  static void good([String? shown]) {
    correct();
    if (_run++ % 3 != 0) return;
    praise(shown == null ? nextPraise() : shown);
  }

  static bool get kuVoice => _p.nativeLang == AppLanguage.badini && _p.gameSounds && VoiceService.instance.kuOn;

  static void praise(String text, {int delay = 280}) {
    if (kuVoice) VoiceService.instance.cheer(text.replaceAll(RegExp(r'[👏🌟🎉✅]', unicode: true), '').trim(), delay: delay);
  }

  /// یێن کو دەنگ هەیە؛ چ جاران هەمان رستە دوو جاران ل دویف ئێک ناهێت
  static const praises = ['دەستخۆش! 👏', 'گەلەک باشە! 🌟', 'تەمام! ✅', 'تەمام! گەلەک باشە 🎉'];
  static int _lastPraise = -1;
  static String nextPraise() {
    var k = _rng.nextInt(praises.length);
    if (k == _lastPraise) k = (k + 1) % praises.length;
    _lastPraise = k;
    return praises[k];
  }

  /// 🏁 دووماهیا وانێ
  static const perfectLine = 'بێ خەلەتی! ئەز پێ سەربلندم', doneLine = 'دەستخۆش! وانە تەمامە.';

  /// پشتی خەلەتیێ؛ جار جار دەنگەکێ کەنی (ئەگەر ڤەکری بیت)
  static void wrong() {
    _run = 0;
    final funny = _p.funnySounds && _rng.nextInt(3) == 0;
    _fx(funny ? 'v3_funny' : 'v3_wrong');
  }

  static void tap() => _fx('v4_tap');
  static void pick() => _fx('v4_pick');
  static void pair([int k = 0]) => _fx('v3_pair', rate: pow(2, min(k, 5) * 2 / 12).toDouble());
  static void whoosh() => _fx('v3_whoosh');
  static void coin() => _fx('v3_coin');
  static void done() => _fx('v3_done');
  static void perfect() => _fx('v3_perfect');
  static void star() => _fx('v3_star');
  static void streak() => _fx('v3_streak'); // 🔥
  static void gift() => _fx('v3_gift'); // 🎁

  /// 🔔 ئاوازا تایبەت یا ASP بۆ نامە و ئاگەهداریان
  static void notify() {
    if (_p.gameSounds) VoiceService.instance.playFx('v3_notify');
  }
}
