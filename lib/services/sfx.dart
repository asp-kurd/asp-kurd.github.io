import 'dart:math';

import 'progress_service.dart';
import 'voice_service.dart';

/// 🎵 دەنگێن کورت یێن یاریێ — ل دویڤ ڕێکخستنێن بکارهێنەری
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

  /// پشتی خەلەتیێ؛ جار جار دەنگەکێ کەنی (ئەگەر ڤەکری بیت)
  static void wrong() {
    final funny = _p.funnySounds && _rng.nextInt(3) == 0;
    _fx(funny ? 'v3_funny' : 'v3_wrong');
  }

  static void tap() => _fx('v3_tap');
  static void pick() => _fx('v3_pick');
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
