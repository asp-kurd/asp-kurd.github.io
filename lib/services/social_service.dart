import 'dart:async';

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/widgets/mascot.dart' show MascotChar;
import 'backend.dart';
import 'rewards_service.dart';

/// 👤 کەسەک د لیستا هەڤالان / تیمێ دا (تنێ ناڤێ ئێکێ، کاراکتەر، XP و ستریک)
class Buddy {
  final String id, name;
  final String? charId;
  final int xp, streak, unread;
  final bool today, nudged, me, pro;
  const Buddy({required this.id, required this.name, this.charId, this.xp = 0, this.streak = 0, this.today = false, this.nudged = false, this.me = false, this.unread = 0, this.pro = false});
  factory Buddy.of(Map m, {String? myId}) => Buddy(
        id: '${m['id']}',
        name: '${m['name'] ?? '؟'}',
        charId: m['char'] as String?,
        xp: (m['xp'] as num?)?.toInt() ?? 0,
        streak: (m['streak'] as num?)?.toInt() ?? 0,
        today: m['today'] == true,
        nudged: m['nudged'] == true,
        pro: m['pro'] == true,
        unread: (m['unread'] as num?)?.toInt() ?? 0,
        me: '${m['id']}' == myId,
      );
  MascotChar get char => MascotChar.values.firstWhere((c) => c.id == charId, orElse: () => MascotChar.builtIn[id.hashCode.abs() % MascotChar.builtIn.length]);
}

/// ⚔️ هەڤڕکێ من: پێشبڕکێیا حەفتیێ دگەل هەڤالێ تایبەت
class DuelInfo {
  final Buddy who;
  final bool coop; // سندووقا هەڤپشک یا ڤێ حەفتیێ هاتییە وەرگرتن
  final bool on; // false = داخواز هاتییە هنارتن، هێشتا قەبیل نەکرییە
  final int mine, theirs, wins, losses, draws, together;
  final (int mine, int theirs, bool claimed)? last;
  DuelInfo(Map m)
      : who = Buddy.of(m),
        on = m['status'] == 'on',
        coop = m['coop'] == true,
        mine = _i(m['mine']),
        theirs = _i(m['theirs']),
        wins = _i(m['wins']),
        losses = _i(m['losses']),
        draws = _i(m['draws']),
        together = _i(m['together']),
        last = m['last'] is Map ? (_i(m['last']['mine']), _i(m['last']['theirs']), m['last']['claimed'] == true) : null;
  static int _i(dynamic v) => (v as num?)?.toInt() ?? 0;
}

/// 🎁 تشتەک د ناڤبەرا دوو هەڤالان دا: quiz (پرسیار) · gift (قەشا) · duo (دیالۆگ)
class FriendItem {
  final int id;
  final String kind, key;
  final bool mine, ok, myDone, itsDone; // mine = من هنارتییە
  final Buddy who;
  FriendItem(Map m)
      : id = (m['id'] as num).toInt(),
        kind = '${m['kind']}',
        key = '${m['key'] ?? ''}',
        mine = m['mine'] == true,
        ok = m['ok'] == true,
        myDone = m['myDone'] == true,
        itsDone = m['itsDone'] == true,
        who = Buddy.of(m['who'] as Map);
}

/// 💬 نامەیێن بەرهەڤ — رێزبەندی دڤێت وەکی cheer_send ل سێرڤەری بیت
const cheerTexts = <(String emoji, String de, String ku)>[
  ('👏', 'Super gemacht!', 'دەستخۆش!'),
  ('💪', 'Du schaffst das!', 'تو دشێی!'),
  ('🔥', 'Weiter so!', 'هەر وەسا بەردەوام بە!'),
  ('👋', "Hallo! Wie geht's?", 'سلاڤ! چاوانی؟'),
  ('😄', "Mir geht's gut!", 'ئەز باشم!'),
  ('📚', 'Lernen wir zusammen?', 'پێکڤە بخوینین؟'),
  ('✅', 'Ja, gern!', 'بەلێ، ب کەیفخۆشی!'),
  ('⏰', 'Später!', 'پاشی!'),
  ('🏃', 'Ich hole dich ein!', 'ئەز دێ گەهمە تە!'),
  ('🤩', 'Heute gewinne ich!', 'ئەڤرۆ ئەز دێ سەرکەڤم!'),
  ('🎉', 'Herzlichen Glückwunsch!', 'پیرۆزە!'),
  ('❤️', 'Danke!', 'سوپاس!'),
];

class TeamInfo {
  final String name, emoji, code;
  final int goal;
  final bool claimed;
  final List<Buddy> members;
  const TeamInfo(this.name, this.emoji, this.code, this.goal, this.claimed, this.members);
  int get xp => members.fold(0, (a, b) => a + b.xp);
}

/// 👥 هەڤال و تیم (Supabase RPC: social_state, friend_*, team_*, nudge_send)
class SocialService extends ChangeNotifier {
  SocialService._();
  static final SocialService instance = SocialService._();

  /// null = هێشتا نەزانرایە · false = سێرڤەر هێشتا ئامادە نینە (دوگمە ڤەشارتی دمینیت)
  bool? available;
  String? code;
  Buddy? me;
  List<Buddy> friends = [];
  TeamInfo? team;
  DuelInfo? duel;
  List<Buddy> asks = [];
  List<FriendItem> items = [];
  bool loading = false;
  String? lastError;

  int get studiedToday => friends.where((f) => f.today).length;
  List<Buddy> get ranked => [...friends, if (me != null) me!]..sort((a, b) => b.xp.compareTo(a.xp));

  Future<bool> load() async {
    if (loading) return available ?? false;
    if (!Backend.instance.enabled || !Backend.instance.registered || Backend.instance.isAdmin) return false;
    loading = true;
    try {
      final j = await Backend.instance.rpc('social_state', {'p_char': MascotChar.forUser().id});
      if (j == null) {
        // ٤٠٤ ➔ فەنکشن ل سێرڤەری نینە
        if (Backend.instance.lastRpcStatus == 404) available = false;
        return available ?? false;
      }
      if (j['error'] != null) {
        lastError = '${j['error']}';
        return available ?? false;
      }
      available = true;
      _parse(j);
      return true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _parse(Map j) {
    code = j['code'] as String?;
    final myId = '${(j['me'] as Map?)?['id']}';
    me = j['me'] is Map ? Buddy.of(j['me'] as Map, myId: myId) : null;
    friends = [for (final f in (j['friends'] as List? ?? const [])) Buddy.of(f as Map)]..sort((a, b) => b.xp.compareTo(a.xp));
    duel = j['duel'] is Map ? DuelInfo(j['duel'] as Map) : null;
    asks = [for (final a in (j['asks'] as List? ?? const [])) Buddy.of(a as Map)];
    items = [for (final i in (j['items'] as List? ?? const [])) if (i is Map && i['who'] is Map) FriendItem(i)];
    _week = '${j['week'] ?? ''}';
    final t = j['team'];
    team = t is Map
        ? TeamInfo('${t['name']}', '${t['emoji']}', '${t['code']}', (t['goal'] as num?)?.toInt() ?? 600, t['claimed'] == true,
            [for (final m in (t['members'] as List? ?? const [])) Buddy.of(m as Map, myId: myId)])
        : null;
  }

  // ───────── 📈 رێزبەندی ل جارا بۆری (بۆ لڤینا نەرم) ─────────
  String _week = '';

  /// id ➔ XP ل جارا بۆری؛ null = جارا ئێکێ یان حەفتیەکا نوو
  Future<Map<String, int>?> lastSeen() async {
    if (_demoSeen != null) return _demoSeen;
    try {
      final j = jsonDecode((await SharedPreferences.getInstance()).getString('friends_seen') ?? 'null');
      if (j is! Map || j['w'] != _week) return null;
      return {for (final e in (j['x'] as Map).entries) '${e.key}': (e.value as num).toInt()};
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSeen() async {
    if (_demoSeen != null) return;
    await (await SharedPreferences.getInstance()).setString('friends_seen', jsonEncode({'w': _week, 'x': {for (final b in ranked) b.id: b.xp}}));
  }

  Map<String, int>? _demoSeen;

  /// 🧪 بۆ تاقیکرنێ (?demo=friends)
  static String demoWord = '';
  static Timer? _demoTimer;
  void demo({bool withTeam = true, bool duelOn = true, bool pass = false, int myXp = 420}) {
    if (pass) {
      _demoSeen = {'x0': 80, 'x12': 640, 'x3': 310, 'x6': 95};
      _demoTimer ??= Timer.periodic(const Duration(seconds: 6), (t) {
        demo(myXp: t.tick.isOdd ? 80 : 420, duelOn: duelOn);
        notifyListeners();
      });
    }
    available = true;
    final c = MascotChar.builtIn;
    Map p(int i, String n, int xp, int st, bool td, {bool nd = false}) =>
        {'id': 'x$i', 'pro': i == 12, 'unread': i == 12 ? 2 : 0, 'name': n, 'char': const {0: 'poya', 3: 'abusafin', 6: 'nazdar'}[i] ?? c[i % c.length].id, 'xp': xp, 'streak': st, 'today': td, 'nudged': nd};
    _parse({
      'code': 'K7M2QX',
      'me': p(0, 'پۆیا', myXp, 9, true),
      'friends': [p(12, 'ئاڤین', 640, 14, true), p(3, 'مەتین', 310, 4, false), p(6, 'هودا', 95, 0, false, nd: true)],
      'items': duelOn
          ? [
              {'id': 1, 'kind': 'quiz', 'key': demoWord, 'mine': false, 'myDone': false, 'itsDone': true, 'who': p(12, 'ئاڤین', 640, 14, true)},
              {'id': 2, 'kind': 'gift', 'key': '', 'mine': false, 'myDone': false, 'itsDone': true, 'who': p(3, 'مەتین', 310, 4, false)},
              {'id': 3, 'kind': 'duo', 'key': 'job:bewerbung', 'mine': false, 'myDone': false, 'itsDone': true, 'who': p(12, 'ئاڤین', 640, 14, true)},
            ]
          : [],
      'duel': duelOn
          ? {...p(12, 'ئاڤین', 640, 14, true), 'status': 'on', 'mine': myXp, 'theirs': 640, 'wins': 3, 'losses': 2, 'draws': 0, 'together': 6, 'last': {'mine': 510, 'theirs': 480, 'claimed': false}}
          : null,
      'asks': duelOn ? [] : [p(3, 'مەتین', 310, 4, false)],
      'team': withTeam
          ? {
              'name': 'هەلۆیێن دهۆکێ', 'emoji': '🦅', 'code': 'TQ4RZ8B', 'goal': 1200, 'claimed': false,
              'members': [p(0, 'پۆیا', 420, 9, true), p(12, 'ئاڤین', 640, 14, true), p(3, 'مەتین', 310, 4, false)]
            }
          : null,
    });
  }

  /// null = سەرکەفت؛ یان کۆدێ خەلەتیێ
  Future<String?> _do(String fn, Map<String, dynamic> args, {void Function(Map)? ok}) async {
    final j = await Backend.instance.rpc(fn, args);
    if (j == null) return 'net';
    if (j['error'] != null) return '${j['error']}';
    ok?.call(j);
    await load();
    return null;
  }

  Future<(String?, String)> addFriend(String c) async {
    var name = '';
    final e = await _do('friend_add', {'p_code': _clean(c)}, ok: (j) => name = '${(j['friend'] as Map?)?['name'] ?? ''}');
    return (e, name);
  }

  Future<String?> removeFriend(String id) => _do('friend_remove', {'p_id': id});
  Future<String?> nudge(String id) => _do('nudge_send', {'p_to': id});
  Future<String?> askDuel(String id) => _do('duel_ask', {'p_id': id});
  Future<String?> answerDuel(String id, bool yes) => _do('duel_answer', {'p_id': id, 'p_yes': yes});
  /// 🎯 سندووقا هەڤپشک
  Future<(String?, int)> claimCoop() async {
    var d = 0;
    final e = await _do('coop_claim', {}, ok: (j) => d = (j['dinar'] as num?)?.toInt() ?? 0);
    if (e == null && d > 0) await RewardsService.instance.grant([Reward.dinar(d)], 'coop');
    return (e, d);
  }

  Future<String?> sendItem(String to, String kind, [String key = '']) => _do('item_send', {'p_to': to, 'p_kind': kind, 'p_key': key});

  /// وەرگر: بەرسڤ دا / وەرگرت / رۆلا خۆ خواند ➔ (خەلەتی، XP)
  Future<(String?, int)> doneItem(int id, bool ok) async {
    var x = 0;
    final e = await _do('item_done', {'p_id': id, 'p_ok': ok}, ok: (j) => x = (j['xp'] as num?)?.toInt() ?? 0);
    return (e, x);
  }

  Future<(String?, int xp, int dinar)> collectItem(int id) async {
    var x = 0, d = 0;
    final e = await _do('item_collect', {'p_id': id}, ok: (j) {
      x = (j['xp'] as num?)?.toInt() ?? 0;
      d = (j['dinar'] as num?)?.toInt() ?? 0;
    });
    if (e == null && d > 0) await RewardsService.instance.grant([Reward.dinar(d)], 'duo');
    return (e, x, d);
  }

  Future<String?> endDuel() => _do('duel_end', {});
  Future<(String?, int)> claimDuel() async {
    var d = 0;
    final e = await _do('duel_claim', {}, ok: (j) => d = (j['dinar'] as num?)?.toInt() ?? 0);
    if (e == null && d > 0) await RewardsService.instance.grant([Reward.dinar(d)], 'duel');
    return (e, d);
  }

  Future<String?> cheer(String id, int key) async {
    if (_demoSeen != null || id.startsWith('x')) return null;
    final j = await Backend.instance.rpc('cheer_send', {'p_to': id, 'p_key': key});
    return j == null ? 'net' : (j['error'] == null ? null : '${j['error']}');
  }

  /// نامەیێن د ناڤبەرا من و هەڤالی دا (null = ئینتەرنێت نینە)
  Future<List<(int key, bool me)>?> cheers(String id) async {
    if (id.startsWith('x')) return [(4, false), (5, true), (9, false)];
    final j = await Backend.instance.rpc('cheer_list', {'p_with': id});
    if (j == null || j['items'] is! List) return null;
    unawaited(load());
    return [for (final m in j['items'] as List) ((m['k'] as num).toInt(), m['me'] == true)];
  }

  Future<String?> createTeam(String name, String emoji) => _do('team_create', {'p_name': name, 'p_emoji': emoji});
  Future<String?> joinTeam(String c) => _do('team_join', {'p_code': _clean(c)});
  Future<String?> leaveTeam() => _do('team_leave', {});
  Future<String?> claimTeam() async {
    var d = 0;
    final e = await _do('team_claim', {}, ok: (j) => d = (j['dinar'] as num?)?.toInt() ?? 0);
    if (e == null && d > 0) await RewardsService.instance.grant([Reward.dinar(d)], 'team');
    return e;
  }

  /// کۆد یان لینکەکێ تەمام ➔ کۆد
  static String _clean(String s) {
    final m = RegExp(r'[?&][ft]=([A-Za-z0-9]+)').firstMatch(s);
    return (m?.group(1) ?? s).toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  static const site = 'https://asp-poya.com/';
  String get friendLink => '$site?f=$code';
  String get teamLink => '$site?t=${team?.code}';

  // ───────── 🔗 لینکێ ڤەخواندنێ ─────────
  /// ?f=… / ?t=… ➔ بپارێزە هەتا هەژمار ئامادە بیت
  static Future<void> rememberInvite() async {
    final f = Uri.base.queryParameters['f'], t = Uri.base.queryParameters['t'];
    if (f == null && t == null) return;
    final p = await SharedPreferences.getInstance();
    if (f != null && f.length <= 12) await p.setString('invite_f', f);
    if (t != null && t.length <= 12) await p.setString('invite_t', t);
  }

  /// ئەگەر لینکەک هەبیت و هەژمار ئامادە بیت ➔ ب کار بینە. نامەیەکێ بۆ نیشاندانێ دزڤڕینیت.
  Future<String?> useInvite() async {
    if (available != true) return null;
    final p = await SharedPreferences.getInstance();
    final f = p.getString('invite_f'), t = p.getString('invite_t');
    String? msg;
    if (f != null) {
      await p.remove('invite_f');
      final (e, name) = await addFriend(f);
      msg = e == null ? 'تو و $name نوکە هەڤالن! 🎉' : (e == 'net' ? null : null);
      if (e == 'net') await p.setString('invite_f', f);
    }
    if (t != null) {
      await p.remove('invite_t');
      final e = await joinTeam(t);
      if (e == null) msg = 'تو چوویە د تیما «${team?.name ?? ''}» دا! ${team?.emoji ?? ''}';
      if (e == 'net') await p.setString('invite_t', t);
    }
    return msg;
  }

  static String errorText(String e) => switch (e) {
        'notfound' => 'ئەڤ کۆدە نەهاتە دیتن. جارەکا دی سەحکێ.',
        'self' => 'ئەڤە کۆدێ تە ب خۆ یە 🙂 کۆدێ هەڤالێ خۆ بنڤیسە.',
        'already' => 'ئەڤە بەرێ هاتییە کرن.',
        'full' => 'جه نەمایە.',
        'inteam' => 'تو ژ نوکە د تیمەکێ دایی. پێشی ژێ دەرکەڤە.',
        'name' => 'ناڤێ تیمێ دڤێت ٢–٢٤ پیت بن.',
        'login' => 'پێشی هەژمارا خۆ چێکە.',
        'alone' => 'سندووق بۆ تیمێن ٢+ کەسانە. هەڤالەکێ بینە!',
        'goal' => 'هێشتا نەگەهشتینە ئارمانجێ. پێکڤە بەردەوام بن!',
        'study' => 'ڤێ حەفتیێ تە ب خۆ ژی دڤێت وانەیەکێ بخوینی 🙂',
        'induel' => 'تو ژ نوکە هەڤڕکەک هەی. پێشی یا نوکە ب دووماهی بینە.',
        'busy' => 'ئەڤ هەڤالە نوکە د پێشبڕکێیەکا دی دایە.',
        'gone' => 'ئەڤ داخوازە نەمایە.',
        'limit' => 'ئەڤرۆ بەسە 🙂 سوبەهی دیسا بهنێرە.',
        'today' => 'ئەڤرۆ تە پرسیارەک بۆ وی هنارتییە. سوبەهی دیسا.',
        'week' => 'ڤێ حەفتیێ تە دیاریا خۆ دایە. حەفتیا بهێت دیسا.',
        'open' => 'دیالۆگەک د ناڤبەرا هەوە دا هێشتا ڤەکرییە.',
        'notfriend' => 'هوین نوکە نە هەڤالن.',
        'net' => 'ئینتەرنێت نینە. پاشی تاقی بکە.',
        _ => 'تشتەک خەلەت چوو ($e).',
      };
}
