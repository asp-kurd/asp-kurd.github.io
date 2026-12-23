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
  final int xp, streak;
  final bool today, nudged, me;
  const Buddy({required this.id, required this.name, this.charId, this.xp = 0, this.streak = 0, this.today = false, this.nudged = false, this.me = false});
  factory Buddy.of(Map m, {String? myId}) => Buddy(
        id: '${m['id']}',
        name: '${m['name'] ?? '؟'}',
        charId: m['char'] as String?,
        xp: (m['xp'] as num?)?.toInt() ?? 0,
        streak: (m['streak'] as num?)?.toInt() ?? 0,
        today: m['today'] == true,
        nudged: m['nudged'] == true,
        me: '${m['id']}' == myId,
      );
  MascotChar get char => MascotChar.values.firstWhere((c) => c.id == charId, orElse: () => MascotChar.builtIn[id.hashCode.abs() % MascotChar.builtIn.length]);
}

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
    final t = j['team'];
    team = t is Map
        ? TeamInfo('${t['name']}', '${t['emoji']}', '${t['code']}', (t['goal'] as num?)?.toInt() ?? 600, t['claimed'] == true,
            [for (final m in (t['members'] as List? ?? const [])) Buddy.of(m as Map, myId: myId)])
        : null;
  }

  /// 🧪 بۆ تاقیکرنێ (?demo=friends)
  void demo({bool withTeam = true}) {
    available = true;
    final c = MascotChar.builtIn;
    Map p(int i, String n, int xp, int st, bool td, {bool nd = false}) =>
        {'id': 'x$i', 'name': n, 'char': c[i % c.length].id, 'xp': xp, 'streak': st, 'today': td, 'nudged': nd};
    _parse({
      'code': 'K7M2QX',
      'me': p(0, 'پۆیا', 420, 9, true),
      'friends': [p(12, 'ئاڤین', 640, 14, true), p(3, 'مەتین', 310, 4, false), p(6, 'هوودا', 95, 0, false, nd: true)],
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
        'full' => 'جهـ نەمایە.',
        'inteam' => 'تو ژ نوکە د تیمەکێ دایی. پێشی ژێ دەرکەڤە.',
        'name' => 'ناڤێ تیمێ دڤێت ٢–٢٤ پیت بن.',
        'login' => 'پێشی هەژمارا خۆ چێکە.',
        'alone' => 'سندوق بۆ تیمێن ٢+ کەسانە. هەڤالەکێ بینە!',
        'goal' => 'هێشتا نەگەهشتینە ئارمانجێ. پێکڤە بەردەوام بن!',
        'study' => 'ڤێ هەفتیێ تە ب خۆ ژی دڤێت وانەیەکێ بخوینی 🙂',
        'net' => 'ئینتەرنێت نینە. پاشی تاقی بکە.',
        _ => 'تشتەک خەلەت چوو ($e).',
      };
}
