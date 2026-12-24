import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backend.dart';

/// ⚙️ ژمارەیەک یێ ئەدمین دشێت بگوهۆڕیت
class CfgItem {
  final String key, emoji, ku, unit, hint;
  final int def, min, max, step;
  const CfgItem(this.key, this.emoji, this.ku, this.def, this.min, this.max, this.step, {this.unit = '', this.hint = ''});
}

/// ⚙️ ڕێکخستنێن ئەپێ (Supabase ➔ content.settings). بێ ئینتەرنێت: یێن دویماهیێ یان بنەڕەت.
class Cfg extends ChangeNotifier {
  Cfg._();
  static final Cfg instance = Cfg._();

  static const hearts = [
    CfgItem('hearts_max', '❤️', 'ژمارا دلان بۆ هەر کەسەکی', 15, 3, 50, 1, unit: 'دل'),
    CfgItem('heart_min', '⏳', 'هەر چەند خولەکان دلەک نوو دبیت؟', 1, 1, 240, 1, unit: 'خولەک'),
  ];
  static const rewards = [
    CfgItem('gift_welcome', '🎁', 'دیاریا دەستپێکێ بۆ کەسێ نوو', 100, 0, 1000, 10, unit: 'دینار'),
    CfgItem('quest_pct', '🎯', 'خەلاتێ ئەرکێن رۆژانە', 100, 0, 500, 25, unit: '٪', hint: '١٠٠٪ = وەکی نوکە، ٢٠٠٪ = دوجار'),
    CfgItem('goal_250', '⚡', 'ئارمانجا ٢٥٠ XP', 15, 0, 500, 5, unit: 'دینار'),
    CfgItem('goal_400', '⚡', 'ئارمانجا ٤٠٠ XP', 25, 0, 500, 5, unit: 'دینار'),
    CfgItem('goal_500', '⚡', 'ئارمانجا ٥٠٠ XP', 35, 0, 500, 5, unit: 'دینار'),
    CfgItem('goal_750', '⚡', 'ئارمانجا ٧٥٠ XP', 50, 0, 500, 5, unit: 'دینار'),
    CfgItem('exam_coin', '🪙', 'پرسیارا دیاریێ ل ئەزموونێ', 10, 0, 200, 5, unit: 'دینار'),
  ];
  static const shop = [
    CfgItem('price_boost5', '⚡', 'XP ×٢ بۆ ٥ خولەکان', 35, 0, 2000, 5, unit: 'دینار'),
    CfgItem('price_boost10', '⚡', 'XP ×٢ بۆ ١٠ خولەکان', 70, 0, 2000, 5, unit: 'دینار'),
    CfgItem('price_freeze', '🧊', 'قەشایا ئاگری', 50, 0, 2000, 5, unit: 'دینار'),
    CfgItem('freeze_week', '🧊', 'د هەفتیێ دا چەند قەشا دشێت بکڕیت', 3, 0, 20, 1),
    CfgItem('freeze_max', '🧊', 'پترین قەشا ل دەف کەسەکی', 3, 1, 20, 1),
  ];
  static const friends = [
    CfgItem('duel_win', '🏆', 'هەڤڕک: سەرکەفتی', 25, 0, 500, 5, unit: 'دینار'),
    CfgItem('duel_draw', '🤝', 'هەڤڕک: وەکهەڤ', 15, 0, 500, 5, unit: 'دینار'),
    CfgItem('duel_lose', '💪', 'هەڤڕک: یێ دی', 10, 0, 500, 5, unit: 'دینار'),
    CfgItem('coop_goal', '🎯', 'ئارمانجا هەڤپشک یا هەفتیێ', 500, 50, 20000, 50, unit: 'XP'),
    CfgItem('coop_reward', '🎁', 'سندوقا ئارمانجا هەڤپشک', 20, 0, 500, 5, unit: 'دینار'),
    CfgItem('team_chest', '🦅', 'سندوقا تیمێ', 30, 0, 500, 5, unit: 'دینار'),
    CfgItem('ask_xp', '❓', 'پرسیارا هەڤالی (بۆ هەردووان)', 10, 0, 200, 5, unit: 'XP'),
    CfgItem('duo_reward', '🎭', 'دیالۆگ پێکڤە (بۆ هەر ئێکی)', 15, 0, 500, 5, unit: 'دینار'),
    CfgItem('gift_freeze_week', '🧊', 'د هەفتیێ دا چەند قەشا دشێت بکەتە دیاری', 1, 0, 20, 1),
  ];
  static const pro = [
    CfgItem('pro_mult', '🪙', 'دینارێن ئەرکان بۆ Pro', 200, 100, 500, 50, unit: '٪', hint: '٢٠٠٪ = دوجار'),
  ];
  static const all = [...hearts, ...rewards, ...shop, ...friends, ...pro];
  static final Map<String, CfgItem> _by = {for (final c in all) c.key: c};

  Map<String, dynamic> raw = {};

  static int i(String k) {
    final c = _by[k]!, v = instance.raw[k];
    return (v is num ? v.toInt() : c.def).clamp(c.min, c.max);
  }

  static bool flag(String k, [bool def = false]) => instance.raw[k] is bool ? instance.raw[k] as bool : def;
  static String text(String k, [String def = '']) => instance.raw[k] is String ? instance.raw[k] as String : def;

  // ───────── ❤️ دل ─────────
  static bool get freeHearts => flag('hearts_free') || (Pro.active && flag('pro_hearts', true));

  static void _parse(String? s) {
    try {
      final j = s == null ? null : jsonDecode(s);
      instance.raw = j is Map ? Map<String, dynamic>.from(j) : {};
    } catch (_) {
      instance.raw = {};
    }
  }

  /// زوی: یێن پاشەکەفتکری؛ پاشی ل پشتێ ژ سێرڤەری نوی دبن
  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _parse(p.getString('content_settings'));
    await Pro.load();
    unawaited(refresh());
  }

  static Future<void> refresh() async {
    try {
      final before = jsonEncode(instance.raw);
      _parse(await Backend.instance.contentOverride('settings'));
      if (jsonEncode(instance.raw) != before) instance.notifyListeners();
    } catch (_) {}
  }

  /// تنێ ئەدمین. null = سەرکەفت
  static Future<String?> save(Map<String, dynamic> m) async {
    // دەم ژ نوی بخوینە دا تشتەکێ دی یێ گوهۆڕی ژ ناڤ نەچیت
    await refresh();
    final next = {...instance.raw, ...m};
    final e = await Backend.instance.saveContent('settings', next);
    if (e == null) {
      instance.raw = next;
      await (await SharedPreferences.getInstance()).setString('content_settings', jsonEncode(next));
      instance.notifyListeners();
    }
    return e;
  }
}

/// ⭐ ASP Pro — ئەدمین ددەت (هەتا ڕۆژەکێ). دیاربوونا پەڕی ب «pro_on» ڤەدبیت.
class Pro {
  Pro._();
  static DateTime? until;

  static bool get active {
    final u = until;
    if (u == null) return false;
    final n = DateTime.now();
    return !DateTime(u.year, u.month, u.day).isBefore(DateTime(n.year, n.month, n.day));
  }

  static bool get shown => Cfg.flag('pro_on');

  static Future<void> load() async => until = DateTime.tryParse((await SharedPreferences.getInstance()).getString('pro_until') ?? '');

  /// ژ سێرڤەری (تنێ یێ من دهێتە خواندن)
  static Future<void> refresh() async {
    final r = await Backend.instance.myPro();
    if (r == null) return; // بێ ئینتەرنێت ➔ یێ کەڤن
    final p = await SharedPreferences.getInstance();
    final was = active;
    until = DateTime.tryParse(r);
    r.isEmpty ? await p.remove('pro_until') : await p.setString('pro_until', r);
    if (was != active) Cfg.instance.notifyListeners();
  }
}
