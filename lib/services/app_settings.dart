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

/// ⚙️ رێکخستنێن ئەپێ (Supabase ➔ content.settings). بێ ئینتەرنێت: یێن دووماهیێ یان بنەڕەت.
class Cfg extends ChangeNotifier {
  Cfg._();
  static final Cfg instance = Cfg._();

  static const hearts = [
    CfgItem('hearts_day', '❤️', 'دلێن هەر رۆژێ', 24, 5, 200, 1, unit: 'دل', hint: 'هەر پرسیارەک ١ دل. ب شەڤ دیسا تژی دبن'),
  ];

  /// 🎁 دیاریا پیکۆی: چەند دروست ل دویف ئێک ➔ چەند دل (h = پرسیارێن تێکەل: دەنگ + نڤیسین)
  static const heartGifts = [
    CfgItem('hg3', '3️⃣', '٣ ل دویف ئێک', 1, 0, 20, 1, unit: 'دل'),
    CfgItem('hg3h', '3️⃣', '٣ ل دویف ئێک (زەحمەت)', 2, 0, 20, 1, unit: 'دل', hint: 'زەحمەت = گوهداری و نڤیسین تێدا هەنە'),
    CfgItem('hg5', '5️⃣', '٥ ل دویف ئێک', 3, 0, 20, 1, unit: 'دل'),
    CfgItem('hg10', '🔟', '١٠ ل دویف ئێک', 3, 0, 20, 1, unit: 'دل'),
    CfgItem('hg10h', '🔟', '١٠ ل دویف ئێک (زەحمەت)', 4, 0, 20, 1, unit: 'دل'),
    CfgItem('hg20', '🔥', '٢٠ ل دویف ئێک', 3, 0, 20, 1, unit: 'دل'),
    CfgItem('hg25', '👑', '٢٥ ل دویف ئێک', 4, 0, 20, 1, unit: 'دل', hint: 'پاشی هەژمار ژ سفرێ دەستپێدکەت'),
    CfgItem('hg_xp', '⚡', 'Super: ل جهێ هەر دلەکێ', 5, 0, 50, 1, unit: 'XP'),
  ];
  static const rewards = [
    CfgItem('gift_welcome', '🎁', 'دیاریا دەستپێکێ بۆ کەسێ نوو', 100, 0, 1000, 10, unit: 'دینار'),
    CfgItem('lesson_dinar', '📚', 'بۆ هەر پرسیارەکا دروست د وانێ دا', 2, 0, 50, 1, unit: 'دینار', hint: 'دەمێ وانە تەمام دبیت. دووبارەکرن: نیڤ'),
    CfgItem('quest_pct', '🎯', 'خەلاتێ ئەرکێن رۆژانە', 100, 0, 500, 25, unit: '٪', hint: '١٠٠٪ = وەکی نوکە، ٢٠٠٪ = دووجار'),
    CfgItem('goal_250', '⚡', 'ئارمانجا ٢٥٠ XP', 15, 0, 500, 5, unit: 'دینار'),
    CfgItem('goal_400', '⚡', 'ئارمانجا ٤٠٠ XP', 25, 0, 500, 5, unit: 'دینار'),
    CfgItem('goal_500', '⚡', 'ئارمانجا ٥٠٠ XP', 35, 0, 500, 5, unit: 'دینار'),
    CfgItem('goal_750', '⚡', 'ئارمانجا ٧٥٠ XP', 50, 0, 500, 5, unit: 'دینار'),
    CfgItem('exam_coin', '🪙', 'پرسیارا دیاریێ ل ئەزموونێ', 10, 0, 200, 5, unit: 'دینار'),
  ];
  static const shop = [
    CfgItem('price_boost5', '⚡', 'XP ×٢ بۆ ٥ خولەکان', 35, 0, 20000, 5, unit: 'دینار'),
    CfgItem('price_boost10', '⚡', 'XP ×٢ بۆ ١٠ خولەکان', 70, 0, 20000, 5, unit: 'دینار'),
    CfgItem('price_freeze', '🧊', 'قەشایا ئاگری', 50, 0, 20000, 5, unit: 'دینار'),
    CfgItem('freeze_week', '🧊', 'د حەفتیێ دا چەند قەشا دشێت بکڕیت', 3, 0, 20, 1),
    CfgItem('freeze_max', '🧊', 'پترین قەشا ل دەف کەسەکی', 3, 1, 20, 1),
  ];
  static const friends = [
    CfgItem('duel_win', '🏆', 'هەڤڕک: سەرکەفتی', 25, 0, 500, 5, unit: 'دینار'),
    CfgItem('duel_draw', '🤝', 'هەڤڕک: وەکهەڤ', 15, 0, 500, 5, unit: 'دینار'),
    CfgItem('duel_lose', '💪', 'هەڤڕک: یێ دی', 10, 0, 500, 5, unit: 'دینار'),
    CfgItem('coop_goal', '🎯', 'ئارمانجا هەڤپشک یا حەفتیێ', 500, 50, 20000, 50, unit: 'XP'),
    CfgItem('coop_reward', '🎁', 'سندووقا ئارمانجا هەڤپشک', 20, 0, 500, 5, unit: 'دینار'),
    CfgItem('team_chest', '🦅', 'سندووقا تیمێ', 30, 0, 500, 5, unit: 'دینار'),
    CfgItem('ask_xp', '❓', 'پرسیارا هەڤالی (بۆ هەردووان)', 10, 0, 200, 5, unit: 'XP'),
    CfgItem('duo_reward', '🎭', 'دیالۆگ پێکڤە (بۆ هەر ئێکی)', 15, 0, 500, 5, unit: 'دینار'),
    CfgItem('gift_freeze_week', '🧊', 'د حەفتیێ دا چەند قەشا دشێت بکەتە دیاری', 1, 0, 20, 1),
  ];
  static const pro = [
    CfgItem('pro_mult', '🪙', 'دینارێن ئەرکان بۆ Super', 200, 100, 500, 50, unit: '٪', hint: '٢٠٠٪ = دووجار'),
  ];
  /// 🔓 چەند بێ پارە بۆ کەسێ بێ Pro (تنێ دەمێ Pro ڤەکری بیت)
  static const free = [
    CfgItem('free_path', '🗺️', 'قۆناغێن وانەیان', 5, 0, 100, 1, unit: 'قۆناغ', hint: 'ئەلفوبێ هەردەم بێ پارەیە'),
    CfgItem('free_book', '📗', 'وانەیێن هەر کتێبەکێ', 5, 1, 40, 1, unit: 'وانە'),
    CfgItem('free_games', '🎮', 'قۆناغ د هەر یاریەکێ دا', 3, 1, 100, 1, unit: 'قۆناغ'),
    CfgItem('free_gram', '📘', 'نموونە ل هەر بابەتەکێ رێزمانێ', 2, 1, 20, 1, unit: 'نموونە'),
    CfgItem('free_jobs', '💼', 'پەیڤێن کاری', 1, 0, 15, 1, unit: 'کار'),
  ];
  static const all = [...hearts, ...heartGifts, ...rewards, ...shop, ...friends, ...pro, ...free];
  static final Map<String, CfgItem> _by = {for (final c in all) c.key: c};

  Map<String, dynamic> raw = {};

  static int i(String k) {
    final c = _by[k]!, v = instance.raw[k];
    return (v is num ? v.toInt() : c.def).clamp(c.min, c.max);
  }

  static bool flag(String k, [bool def = false]) => instance.raw[k] is bool ? instance.raw[k] as bool : def;
  static String text(String k, [String def = '']) => instance.raw[k] is String ? instance.raw[k] as String : def;

  // ───────── ❤️ دل ─────────
  static bool get freeHearts => flag('hearts_free') || ((Pro.test ?? Pro.active) && flag('pro_hearts', true));

  static void _parse(String? s) {
    try {
      final j = s == null ? null : jsonDecode(s);
      instance.raw = j is Map ? Map<String, dynamic>.from(j) : {};
    } catch (_) {
      instance.raw = {};
    }
  }

  /// زوو: یێن پاشەکەفتکری؛ پاشی ل پشتێ ژ سێرڤەری نوی دبن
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
      if (jsonEncode(instance.raw) != before) {
        instance.notifyListeners();
        await Pro.refresh();
      }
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

/// ⭐ ASP Pro — ئەدمین ددەت (هەتا رۆژەکێ). دیاربوونا پەڕی ب «pro_on» ڤەدبیت.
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

  /// 🧪 ?pro=0 / ?pro=1، یان ئەدمین «ئەپێ وەکی … ببینە» (تنێ ل سەر ڤێ مۆبایلێ)
  static bool? test;
  static Future<void> view(bool? v) async {
    test = v;
    final p = await SharedPreferences.getInstance();
    v == null ? await p.remove('asp_view') : await p.setBool('asp_view', v);
    Cfg.instance.notifyListeners();
  }

  /// سێرڤەری بەرسڤ دایە (دەمێ Pro ڤەکری): هەتا هنگێ کەس ناهێتە راوەستاندن
  static bool _checked = false;

  /// 🔓 هەمی تشت ڤەکرینە؟ (Pro گرتییە، یان ئەندام، یان ئەدمین)
  static bool get open => test ?? (!shown || active || Backend.instance.isAdmin || (Backend.instance.registered && !_checked));
  static bool free(String key, int n) => open || n <= Cfg.i(key);

  /// 🦸 کاراکتەرێن بێ پارە: هەوراز، شاهۆ، ئاڤین، پۆیا. یێن دی ب Super
  static const freeChars = {'hawraz', 'shaho', 'avin', 'poya'};
  static bool char(String id) => open || freeChars.contains(id);

  /// 👑 ناڤ و تاجا Super ASP
  static bool get crown => test ?? active;

  /// ژمارا واتسابێ یا ئەدمینی ➔ ب شێوازێ wa.me (964750…)
  static String waNumber(String s) {
    var d = s.runes.map((c) => c >= 0x660 && c <= 0x669 ? '${c - 0x660}' : c >= 0x6F0 && c <= 0x6F9 ? '${c - 0x6F0}' : String.fromCharCode(c)).join().replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith('9640')) d = '964${d.substring(4)}';
    if (d.startsWith('0')) d = '964${d.substring(1)}';
    if (d.length == 10 && d.startsWith('7')) d = '964$d';
    return d.length >= 10 && d.length <= 15 ? d : '';
  }

  static String waLink(String number, String text) {
    final n = waNumber(number);
    return n.isEmpty ? '' : 'https://wa.me/$n?text=${Uri.encodeComponent(text)}';
  }

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    until = DateTime.tryParse(p.getString('pro_until') ?? '');
    test ??= p.getBool('asp_view');
    Books.load(p);
    _checked = p.getBool('pro_checked') ?? false;
  }

  /// ژ سێرڤەری (تنێ یێ من دهێتە خواندن)
  static Future<void> refresh() async {
    await Books.refresh();
    final r = await Backend.instance.myPro();
    if (r == null) return; // بێ ئینتەرنێت ➔ یێ کەڤن
    final p = await SharedPreferences.getInstance();
    final was = open, wasPro = active;
    until = DateTime.tryParse(r);
    r.isEmpty ? await p.remove('pro_until') : await p.setString('pro_until', r);
    if (shown != _checked) {
      _checked = shown;
      await p.setBool('pro_checked', shown);
    }
    if (was != open || wasPro != active) Cfg.instance.notifyListeners();
  }
}

/// 📗 کتێبێن کڕی: ئەدمین ددەتە ئیمەیلەکێ. تنێ ئەو کتێب ڤەدبن، نە Super.
class Books {
  Books._();
  static Map<String, String> mine = {};

  /// قفلێ کتێبان کار دکەت؟ (Super ڤەکرییە، یان «کتێب بتنێ بۆ کڕیاران»)
  static bool get gated => Pro.shown || Cfg.flag('books_lock');

  static bool has(String lock) {
    final u = DateTime.tryParse(mine[lock] ?? ''), n = DateTime.now();
    return u != null && !u.isBefore(DateTime(n.year, n.month, n.day));
  }

  static bool get any => mine.keys.any(has);

  /// ئەڤ کتێبە بۆ من ڤەکرییە؟
  static bool open(String lock) {
    if (has(lock)) return true;
    if (Pro.test != null) return Pro.test!;
    if (!gated || Pro.active || Backend.instance.isAdmin) return true;
    return Pro.shown && Pro.open;
  }

  /// وانا [n] یا ڤێ کتێبێ: یا کڕی، یان د پشکا بێ پارە دا
  static bool free(String lock, int n) => open(lock) || n <= Cfg.i('free_book');

  static void load(SharedPreferences p) {
    try {
      mine = {for (final e in (jsonDecode(p.getString('asp_books') ?? '{}') as Map).entries) '${e.key}': '${e.value}'};
    } catch (_) {
      mine = {};
    }
  }

  static Future<void> refresh() async {
    final m = await Backend.instance.myBooks();
    if (m == null || mapEquals(m, mine)) return; // بێ ئینتەرنێت ➔ یێن کەڤن
    mine = m;
    await (await SharedPreferences.getInstance()).setString('asp_books', jsonEncode(m));
    Cfg.instance.notifyListeners();
  }
}
