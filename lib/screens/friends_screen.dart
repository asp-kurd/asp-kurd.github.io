import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr/qr.dart';
import 'package:share_plus/share_plus.dart';

import '../data/curriculum.dart';
import '../data/distractors.dart';
import '../models.dart' show AppLanguage, WordConcept;
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/rewards_service.dart';
import '../services/sfx.dart';
import '../services/social_service.dart';
import '../services/speech_stub.dart' if (dart.library.js_interop) '../services/speech_web.dart' show speechSupported;
import '../services/voice_service.dart';
import '../royal.dart';
import '../ui.dart';
import 'pro_screen.dart' show SuperCrown, proGate;
import 'jobs_screen.dart' show JobInfo, loadJobs;
import 'widgets/combo.dart' show kuNum;
import 'widgets/confetti.dart';
import 'widgets/living.dart';
import 'widgets/speak_check.dart';

part 'friends_duel.dart';
part 'friends_items.dart';

/// 👥 هەڤال و تیم — XP یا ڤێ حەفتیێ (ژ دووشەمبیێ، دەمێ بەغدا)
class FriendsScreen extends StatefulWidget {
  final int tab;
  final bool offline;
  const FriendsScreen({super.key, this.tab = 0, this.offline = false});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final s = SocialService.instance;
  late int tab = widget.tab;
  bool party = false;
  String? busy;

  @override
  void initState() {
    super.initState();
    if (!widget.offline) s.load();
  }

  void _toast(String t, {bool bad = false}) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
        backgroundColor: bad ? AppColors.red : AppColors.green,
        content: Text(t, textDirection: TextDirection.rtl, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15))));

  Future<void> _run(String key, Future<String?> Function() f, {String? done, VoidCallback? ok}) async {
    if (busy != null) return;
    setState(() => busy = key);
    final e = await f();
    if (!mounted) return;
    setState(() => busy = null);
    if (e == null) {
      ok?.call();
      if (done != null) _toast(done);
    } else {
      _toast(SocialService.errorText(e), bad: true);
    }
  }

  void _party() => setState(() => party = true);

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(title: const Text('هەڤال و تیم', style: TextStyle(fontWeight: FontWeight.w900))),
          body: ListenableBuilder(
            listenable: s,
            builder: (_, __) => Stack(children: [
              Column(children: [
                Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 10), child: _tabs()),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => s.load(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 40),
                      children: s.code == null && s.available != true
                          ? [
                              const SizedBox(height: 90),
                              Center(child: s.loading ? const CircularProgressIndicator() : const EmojiPic('📡', size: 90)),
                              const SizedBox(height: 14),
                              if (!s.loading) const Text('نەشێم بگەهمە سێرڤەری. راکێشە خوارێ دا جارەکا دی تاقی بکەی.', textAlign: TextAlign.center),
                            ]
                          : (tab == 0 ? _friends() : _team()),
                    ),
                  ),
                ),
              ]),
              if (party) const Positioned.fill(child: Confetti(count: 140)),
            ]),
          ),
        ),
      );

  Widget _tabs() {
    Widget t(int k, String emoji, String label) => Expanded(
          child: GestureDetector(
            onTap: () {
              Sfx.tap();
              setState(() => tab = k);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: tab == k ? AppColors.accent : Colors.transparent, borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                EmojiPic(emoji, size: 24),
                const SizedBox(width: 8),
                Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: tab == k ? Colors.white : AppColors.fg60)),
              ]),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [t(0, '👋', 'هەڤال'), t(1, '🦅', 'تیم')]),
    );
  }

  String get _left {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    final end = DateTime.utc(now.year, now.month, now.day).add(Duration(days: 8 - now.weekday));
    final d = end.difference(DateTime.utc(now.year, now.month, now.day, now.hour, now.minute));
    return d.inDays >= 1 ? '${kuNum(d.inDays)} رۆژ و ${kuNum(d.inHours % 24)} دەمژمێر' : '${kuNum(d.inHours)} دەمژمێر';
  }

  BoxDecoration get _box => BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.fg12, width: 2));

  // ───────── 👋 هەڤال ─────────
  List<Widget> _friends() {
    final code = _CodeCard(
      title: 'کۆدێ من',
      code: s.code ?? '…',
      link: s.friendLink,
      share: 'وەرە دگەل من ئەلمانیێ ب کوردی فێر ببە ل ASP! 🇩🇪\n${s.friendLink}\nکۆدێ من: ${s.code}',
      hint: 'کۆدێ خۆ بۆ هەڤالەکێ بهنێرە. دەمێ ئەو بنڤیسیت، هەردوو دبنە هەڤال.',
    );
    final add = BigButton(label: 'کۆدێ هەڤالەکێ بنڤیسە', icon: Icons.person_add_rounded, color: AppColors.accent, onPressed: () => _codeDialog(friend: true));
    if (s.friends.isEmpty) {
      return [
        code,
        const SizedBox(height: 14),
        add,
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: _box,
          child: Column(children: [
            const EmojiPic('🤝', size: 92),
            const SizedBox(height: 10),
            Text('هێشتا چ هەڤال نینن', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
            const SizedBox(height: 4),
            Text('هەڤالەکێ بینە، پێشبڕکێیێ بکەن، و بزانن کی پتر XP کۆم دکەت.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60, height: 1.6)),
          ]),
        ),
      ];
    }
    return [
      ..._itemCards(),
      ..._duelPart(),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: Text('ڤێ حەفتیێ', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg))),
        Icon(Icons.timer_outlined, size: 17, color: AppColors.fg54),
        const SizedBox(width: 4),
        Text(_left, style: TextStyle(color: AppColors.fg54, fontSize: 13)),
      ]),
      const SizedBox(height: 10),
      _RankList(list: s.ranked, row: (b, k, xp) => _row(b, k, xp: xp)),
      const SizedBox(height: 12),
      add,
      const SizedBox(height: 14),
      code,
    ];
  }

  Widget _row(Buddy b, int k, {int? xp}) {
    final top = list3[min(k, 3)];
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
      decoration: BoxDecoration(
        color: b.me ? Color.alphaBlend(AppColors.accent.withValues(alpha: 0.18), AppColors.card) : AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: b.me ? AppColors.accent : AppColors.fg12, width: 2),
      ),
      child: Row(children: [
        SizedBox(
          width: 34,
          child: k < 3
              ? EmojiPic(const ['🥇', '🥈', '🥉'][k], size: 32)
              : Text(kuNum(k + 1), textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.fg60)),
        ),
        const SizedBox(width: 8),
        _avatar(b, 46, top),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: b.me || tab != 0 ? null : () => _friendSheet(b),
            onLongPress: b.me ? null : () => _remove(b),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(child: Text(b.me ? '${b.name} (تو)' : b.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.fg))),
                if (b.pro) const Padding(padding: EdgeInsetsDirectional.only(start: 5), child: SuperCrown(size: 25)),
              ]),
              Row(children: [
                Icon(Icons.local_fire_department_rounded, size: 17, color: b.streak > 0 ? AppColors.orange : AppColors.fg30),
                Text(' ${kuNum(b.streak)}', style: TextStyle(fontSize: 13, color: AppColors.fg60, fontWeight: FontWeight.w700)),
                if (b.today) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.check_circle_rounded, size: 15, color: AppColors.green),
                  Text(' ئەڤرۆ خواند', style: TextStyle(fontSize: 12.5, color: AppColors.fg60)),
                ],
              ]),
            ]),
          ),
        ),
        Text('\u2066${xp ?? b.xp} XP\u2069', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.goldText)),
        if (!b.me && tab == 0) ...[const SizedBox(width: 10), _say(b)] else if (!b.me && !b.today) ...[const SizedBox(width: 10), _nudge(b)],
      ]),
    );
  }

  static const list3 = [Color(0xFFFFC83D), Color(0xFFB9C4CE), Color(0xFFD08B52), Color(0xFF5C7FC4)];

  Widget _avatar(Buddy b, double size, Color ring) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.chip, border: Border.all(color: ring, width: 3)),
        child: ClipOval(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            maxWidth: size * 1.2,
            maxHeight: size * 1.35,
            child: Image(image: b.char.img('base'), height: size * 1.35, fit: BoxFit.fitHeight),
          ),
        ),
      );

  Widget _nudge(Buddy b) => SizedBox(
        width: 46,
        height: 46,
        child: Pressable(
          onTap: b.nudged || busy != null ? null : () => _run('n${b.id}', () => s.nudge(b.id), done: 'هاندان بۆ ${b.name} هاتە هنارتن 👋'),
          face: b.nudged ? AppColors.lockFace : AppColors.orange,
          lip: b.nudged ? AppColors.lockLip : lipOf(AppColors.orange),
          radius: 14,
          padding: EdgeInsets.zero,
          alignment: Alignment.center,
          child: Opacity(opacity: b.nudged ? 0.4 : 1, child: EmojiPic(b.nudged ? '✅' : '👋', size: 26)),
        ),
      );

  /// 💬 دوگمەیا نامەیان (+ ژمارا نەخواندی)
  Widget _say(Buddy b) => SizedBox(
        width: 46,
        height: 46,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Pressable(
              onTap: () => _friendSheet(b),
              face: AppColors.accent,
              lip: lipOf(AppColors.accent),
              radius: 14,
              padding: EdgeInsets.zero,
              alignment: Alignment.center,
              child: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 23),
            ),
          ),
          if (b.unread > 0)
            Positioned(
              top: -5,
              left: -5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.card, width: 2)),
                child: Text(kuNum(b.unread), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
              ),
            ),
        ]),
      );

  void _friendSheet(Buddy b) {
    Sfx.tap();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => _FriendSheet(
        b: b,
        onNudge: b.nudged || b.today ? null : () => _run('n${b.id}', () => s.nudge(b.id), done: 'هاندان بۆ ${b.name} هاتە هنارتن 👋'),
        onDuel: s.duel == null ? () => _run('d', () => s.askDuel(b.id), done: 'داخواز بۆ ${b.name} هاتە هنارتن ⚔️', ok: Sfx.star) : null,
        onRemove: () => _remove(b),
        onAct: (k) => _act(b, k),
      ),
    );
  }

  Future<void> _remove(Buddy b) async {
    final y = await showDialog<bool>(
      context: context,
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('${b.name} ژ لیستا هەڤالان رابکەی؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('نە')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('بەلێ، رابکە', style: TextStyle(color: AppColors.red))),
          ],
        ),
      ),
    );
    if (y == true) await _run('r', () => s.removeFriend(b.id));
  }

  // ───────── 🦅 تیم ─────────
  List<Widget> _team() {
    final t = s.team;
    if (t == null) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: _box,
          child: Column(children: [
            const EmojiPic('🏆', size: 96),
            const SizedBox(height: 10),
            Text('پێکڤە ب هێزترن', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.fg)),
            const SizedBox(height: 6),
            Text('تیم ٢–٥ کەسە. XP یا هەمییان پێکڤە کۆم دبیت. ئەگەر هوین گەهشتنە ئارمانجا حەفتیێ، هەر ئێک سندووقەکا دیناران وەردگریت 🎁',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60, height: 1.7, fontSize: 15)),
          ]),
        ),
        const SizedBox(height: 16),
        BigButton(label: 'تیمەکا نوو چێکە', icon: Icons.add_rounded, onPressed: _createDialog),
        const SizedBox(height: 12),
        BigButton(label: 'ب کۆدی هەرە د تیمەکێ دا', icon: Icons.login_rounded, color: AppColors.accent, onPressed: () => _codeDialog(friend: false)),
      ];
    }
    final f = t.goal == 0 ? 0.0 : (t.xp / t.goal).clamp(0.0, 1.0);
    final reached = t.xp >= t.goal;
    final ms = [...t.members]..sort((a, b) => b.xp.compareTo(a.xp));
    return [
      Container(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3E6FC2), Color(0xFF5E2F86)]),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0xFF2B1B4D), offset: Offset(0, 5))],
        ),
        child: Column(children: [
          Row(children: [
            EmojiPic(t.emoji, size: 60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.name, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                Text('${kuNum(t.members.length)} ژ ${kuNum(5)} ئەندامان · $_left ماینە', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            for (final m in ms)
              Column(children: [
                _avatar(m, 50, m.today ? AppColors.green : Colors.white38),
                const SizedBox(height: 4),
                Text(m.name, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                Text('\u2066+${m.xp}\u2069', style: const TextStyle(color: Color(0xFFFFD84D), fontSize: 12.5, fontWeight: FontWeight.w900)),
              ]),
            if (ms.length < 5)
              GestureDetector(
                onTap: () => Share.share('وەرە د تیما «${t.name}» دا ل ASP! ${t.emoji}\n${s.teamLink}\nکۆدێ تیمێ: ${t.code}'),
                child: Column(children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.14), border: Border.all(color: Colors.white54, width: 2)),
                    child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 4),
                  const Text('ڤەخوینە', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                  const Text(' ', style: TextStyle(fontSize: 12.5)),
                ]),
              ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: f),
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 20, color: const Color(0xFFFFC83D), backgroundColor: Colors.black26),
                ),
              ),
            ),
            const SizedBox(width: 10),
            EmojiPic('🎁', size: reached && !t.claimed ? 46 : 38),
          ]),
          const SizedBox(height: 6),
          Text('\u2066${t.xp} / ${t.goal} XP\u2069', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
        ]),
      ),
      const SizedBox(height: 16),
      BigButton(
        label: t.claimed ? 'سندووق هاتە وەرگرتن ✓' : (reached ? 'سندووقێ ڤەکە!' : '${kuNum(max(0, t.goal - t.xp))} XP ماینە بۆ سندووقێ'),
        icon: t.claimed ? null : (reached ? Icons.redeem_rounded : Icons.lock_rounded),
        color: AppColors.gold,
        onPressed: t.claimed || !reached || busy != null
            ? null
            : () => _run('c', s.claimTeam, ok: () {
                  Sfx.perfect();
                  setState(() => party = true);
                }, done: 'پیرۆزە! ${kuNum(Cfg.i('team_chest'))} دینار بۆ تە 🎉'),
      ),
      const SizedBox(height: 18),
      for (var k = 0; k < ms.length; k++) Appear(index: k, child: _row(ms[k], k)),
      const SizedBox(height: 10),
      _CodeCard(
        title: 'کۆدێ تیمێ',
        code: t.code,
        link: s.teamLink,
        share: 'وەرە د تیما «${t.name}» دا ل ASP! ${t.emoji}\n${s.teamLink}\nکۆدێ تیمێ: ${t.code}',
        hint: 'ڤی کۆدی بۆ هەڤالێن خۆ بهنێرە دا بێنە د تیمێ دا.',
      ),
      const SizedBox(height: 14),
      Center(
        child: TextButton(
          onPressed: () async {
            final y = await showDialog<bool>(
              context: context,
              builder: (c) => Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  title: const Text('ژ تیمێ دەرکەڤی؟'),
                  content: const Text('XP یا تە ئێدی دگەل تیمێ ناهێتە هەژمارتن.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('نە')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('دەرکەڤە', style: TextStyle(color: AppColors.red))),
                  ],
                ),
              ),
            );
            if (y == true) await _run('l', s.leaveTeam);
          },
          child: Text('ژ تیمێ دەرکەڤە', style: TextStyle(color: AppColors.fg54)),
        ),
      ),
    ];
  }

  // ───────── دیالۆگ ─────────
  Future<void> _codeDialog({required bool friend}) async {
    final c = TextEditingController();
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(friend ? 'کۆدێ هەڤالێ خۆ بنڤیسە' : 'کۆدێ تیمێ بنڤیسە'),
          content: TextField(
            controller: c,
            autofocus: true,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 4),
            decoration: InputDecoration(hintText: friend ? 'K7M2QX' : 'TQ4RZ8B', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
            onSubmitted: (x) => Navigator.pop(ctx, x),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('بەردان')),
            FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(friend ? 'زێدە بکە' : 'هەرە ژوور')),
          ],
        ),
      ),
    );
    if (v == null || v.trim().isEmpty || !mounted) return;
    if (friend) {
      setState(() => busy = 'a');
      final (e, name) = await s.addFriend(v);
      if (!mounted) return;
      setState(() => busy = null);
      if (e == null) {
        Sfx.star();
        _toast('تو و $name نوکە هەڤالن! 🎉');
      } else {
        _toast(SocialService.errorText(e), bad: true);
      }
    } else {
      await _run('j', () => s.joinTeam(v), done: 'ب خێر بێی د تیمێ دا! 🎉', ok: Sfx.star);
    }
  }

  Future<void> _createDialog() async {
    const emojis = ['🦅', '🦁', '🐺', '🐎', '🚀', '⚡', '🌟', '🔥', '🏔️', '🌹'];
    final c = TextEditingController();
    var emo = emojis.first;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (ctx, set) => AlertDialog(
            title: const Text('تیمەکا نوو'),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                for (final e in emojis)
                  GestureDetector(
                    onTap: () => set(() => emo = e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: emo == e ? AppColors.accent.withValues(alpha: 0.25) : AppColors.cardAlt,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: emo == e ? AppColors.accent : AppColors.fg12, width: 2)),
                      child: EmojiPic(e, size: 34),
                    ),
                  ),
              ]),
              const SizedBox(height: 14),
              TextField(
                controller: c,
                maxLength: 24,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                decoration: InputDecoration(hintText: 'ناڤێ تیمێ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
              ),
            ]),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('بەردان')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('چێکە')),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await _run('t', () => s.createTeam(c.text, emo), done: 'تیما تە هاتە چێکرن! نوکە هەڤالان ڤەخوینە 🎉', ok: Sfx.star);
  }
}

/// 🔑 کارتا کۆدی: کۆد + QR + کۆپی + پارڤەکرن
class _CodeCard extends StatelessWidget {
  final String title, code, link, share, hint;
  const _CodeCard({required this.title, required this.code, required this.link, required this.share, required this.hint});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.fg12, width: 2)),
        child: Column(children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: CustomPaint(size: const Size(96, 96), painter: _QrPainter(link)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.w700)),
                FittedBox(
                  child: Text(code,
                      textDirection: TextDirection.ltr, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 4, color: AppColors.accent)),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: _b(Icons.copy_rounded, 'کۆپی', () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(duration: Duration(seconds: 1), content: Text('کۆد هاتە کۆپیکرن')));
                  })),
                  const SizedBox(width: 8),
                  Expanded(child: _b(Icons.ios_share_rounded, 'بهنێرە', () => Share.share(share))),
                ]),
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          Text(hint, style: TextStyle(color: AppColors.fg54, fontSize: 13, height: 1.5)),
        ]),
      );

  Widget _b(IconData i, String t, VoidCallback onTap) => Pressable(
        onTap: onTap,
        face: AppColors.cardAlt,
        lip: AppColors.optionLip,
        border: AppColors.fg12,
        radius: 12,
        depth: 3,
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        child: FittedBox(
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(i, size: 18, color: AppColors.accent),
            const SizedBox(width: 5),
            Text(t, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.fg)),
          ]),
        ),
      );
}

class _QrPainter extends CustomPainter {
  final String data;
  late final QrImage img = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M));
  _QrPainter(this.data);
  @override
  void paint(Canvas canvas, Size s) {
    final n = img.moduleCount;
    final c = s.width / n;
    final p = Paint()..color = const Color(0xFF131F24);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (img.isDark(y, x)) canvas.drawRect(Rect.fromLTWH(x * c, y * c, c + 0.3, c + 0.3), p);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter o) => o.data != data;
}

/// 🏠 کارتا هەڤالان ل شاشا سەرەکی
class FriendsTile extends StatelessWidget {
  const FriendsTile({super.key});
  @override
  Widget build(BuildContext context) {
    final s = SocialService.instance;
    final t = s.team;
    final sub = s.friends.isEmpty && t == null
        ? 'هەڤالەکێ ڤەخوینە و پێکڤە بخوینن'
        : [
            if (s.friends.isNotEmpty) '${kuNum(s.friends.length)} هەڤال · ${kuNum(s.studiedToday)} ئەڤرۆ خواندینە',
            if (t != null) '${t.name}: \u2066${t.xp}/${t.goal}\u2069',
          ].join('  ·  ');
    return GlowCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FriendsScreen(tab: s.friends.isEmpty && t != null ? 1 : 0))),
      color: const Color(0xFF12B5A6),
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Row(children: [
        const EmojiPic('🤝', size: 46),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('هەڤال و تیم', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: AppColors.fg)),
            Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.fg60, fontSize: 12.5, fontWeight: FontWeight.w700)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: AppColors.fg38),
      ]),
    );
  }
}
