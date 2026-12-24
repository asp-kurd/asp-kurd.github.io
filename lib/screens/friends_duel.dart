part of 'friends_screen.dart';

// ⚔️ هەڤڕکێ من · 📈 لیستا ب لڤین · 💬 نامەیێن بەرهەڤ

extension _DuelUi on _FriendsScreenState {
  List<Widget> _duelPart() {
    final d = s.duel;
    return [
      for (final a in s.asks) _askCard(a),
      if (d == null)
        if (s.asks.isEmpty) _pickCard() else const SizedBox.shrink()
      else if (!d.on)
        _sentCard(d)
      else ...[
        if (d.last case final l? when !l.$3 && l.$1 > 0) _lastWeek(d, l.$1, l.$2),
        _duelCard(d),
      ],
    ];
  }

  Widget _askCard(Buddy a) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.gold, width: 2.5)),
        child: Column(children: [
          Row(children: [
            _avatar(a, 54, AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Text('${a.name} دخوازیت ڤێ هەفتیێ دگەل تە پێشبڕکێیێ بکەت!',
                  style: TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w800, color: AppColors.fg)),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              flex: 2,
              child: BigButton(
                  label: 'قەبیل دکەم ⚔️',
                  onPressed: busy != null
                      ? null
                      : () => _run('y', () => s.answerDuel(a.id, true), done: 'پێشبڕکێ دەستپێکر! 🔥', ok: Sfx.star)),
            ),
            const SizedBox(width: 10),
            Expanded(child: BigButton(label: 'نە', color: AppColors.lockLip, onPressed: busy != null ? null : () => _run('y', () => s.answerDuel(a.id, false)))),
          ]),
        ]),
      );

  /// هێشتا هەڤڕک نینە ➔ ئێکێ هەلبژێرە
  Widget _pickCard() => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: _duelBox,
        child: Column(children: [
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [EmojiPic('🏁', size: 40), SizedBox(width: 10), Text('هەڤڕکێ خۆ هەلبژێرە', style: _white20)]),
          const SizedBox(height: 6),
          const Text('هەڤالەکێ تایبەت هەلبژێرە. هەر هەفتی بزانن کی پتر XP کۆم دکەت، و خەلاتێ وەربگرن.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.6)),
          const SizedBox(height: 14),
          SizedBox(
            height: 92,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final f in s.friends)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GestureDetector(
                    onTap: busy != null ? null : () => _run('d', () => s.askDuel(f.id), done: 'داخواز بۆ ${f.name} هاتە هنارتن ⚔️', ok: Sfx.star),
                    child: Column(children: [_avatar(f, 62, Colors.white70), const SizedBox(height: 4), Text(f.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))]),
                  ),
                ),
            ]),
          ),
        ]),
      );

  Widget _sentCard(DuelInfo d) => Container(
        padding: const EdgeInsets.all(14),
        decoration: _box,
        child: Row(children: [
          _avatar(d.who, 50, AppColors.accent),
          const SizedBox(width: 12),
          Expanded(child: Text('ل هیڤیا بەرسڤا ${d.who.name} …', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.fg))),
          TextButton(onPressed: busy != null ? null : () => _run('e', s.endDuel), child: const Text('ڤەگێڕە')),
        ]),
      );

  /// 🏁 ئەنجامێ هەفتیا چوویی + خەلات
  Widget _lastWeek(DuelInfo d, int x, int y) {
    final win = x > y, tie = x == y;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: win ? AppColors.gold : AppColors.fg24, width: 2.5)),
      child: Row(children: [
        EmojiPic(win ? '🏆' : (tie ? '🤝' : '💪'), size: 52),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(win ? 'هەفتیا چوویی تو سەرکەفتی!' : (tie ? 'هەفتیا چوویی وەکهەڤ بوون' : 'هەفتیا چوویی ${d.who.name} سەرکەفت'),
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.fg)),
            Text('\u2066$x XP — $y XP\u2069', style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 104,
          child: BigButton(
            label: 'خەلات 🎁',
            color: AppColors.gold,
            onPressed: busy != null
                ? null
                : () async {
                    var n = 0;
                    await _run('w', () async {
                      final (e, k) = await s.claimDuel();
                      n = k;
                      return e;
                    }, ok: () {
                      Sfx.perfect();
                      if (win) _party();
                    });
                    if (mounted && n > 0) _toast('${kuNum(n)} دینار بۆ تە 🎉');
                  },
          ),
        ),
      ]),
    );
  }

  static const _white20 = TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900);
  static const _duelBox = BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF2F6BD8), Color(0xFF4B2C86), Color(0xFFB03A5B)]),
    borderRadius: BorderRadius.all(Radius.circular(24)),
    boxShadow: [BoxShadow(color: Color(0xFF241542), offset: Offset(0, 5))],
  );

  /// ⚔️ دو کاراکتەرێن زیندی بەرامبەری ئێک + شریتا هێزێ
  Widget _duelCard(DuelInfo d) {
    final me = s.me!;
    final sum = d.mine + d.theirs, f = sum == 0 ? .5 : (d.mine / sum).clamp(.08, .92);
    final diff = (d.mine - d.theirs).abs();
    Widget side(Buddy b, int xp, bool lead) => Expanded(
          child: Column(children: [
            SizedBox(
              height: 132,
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.bottomCenter, children: [
                LiveChar(char: b.char, pose: lead && sum > 0 ? 'happy' : 'base', height: 118),
                if (lead && sum > 0) const Positioned(top: -8, child: _Crown()),
              ]),
            ),
            const SizedBox(height: 4),
            Text(b.me ? 'تو' : b.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
            _Count(xp, builder: (v) => Text('\u2066$v XP\u2069', style: const TextStyle(color: Color(0xFFFFD84D), fontSize: 20, fontWeight: FontWeight.w900))),
          ]),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: _duelBox,
      child: Column(children: [
        Row(children: [
          const Text('هەڤڕکێ من', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
          const Spacer(),
          const Icon(Icons.timer_outlined, size: 16, color: Colors.white70),
          const SizedBox(width: 4),
          Text(_left, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white70),
            onSelected: (_) => _run('e', s.endDuel, done: 'پێشبڕکێ ب دووماهی هات.'),
            itemBuilder: (_) => const [PopupMenuItem(value: 1, child: Text('پێشبڕکێیێ ب دووماهی بینە'))],
          ),
        ]),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          side(me, d.mine, d.mine >= d.theirs),
          const Padding(padding: EdgeInsets.only(bottom: 56), child: Text('VS', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic))),
          side(d.who, d.theirs, d.theirs > d.mine),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: .5, end: f),
            duration: const Duration(milliseconds: 1300),
            curve: Curves.easeOutBack,
            builder: (_, v, __) => SizedBox(
              height: 18,
              child: Row(children: [
                Expanded(flex: (v * 1000).round().clamp(1, 999), child: Container(color: const Color(0xFF39D0FF))),
                Container(width: 4, color: Colors.white),
                Expanded(flex: 1000 - (v * 1000).round().clamp(1, 999), child: Container(color: const Color(0xFFFF6B7A))),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          sum == 0
              ? 'هەفتیەکا نوو! کی دێ ئێکەم وانە خوینیت؟'
              : d.mine == d.theirs
                  ? 'وەکهەڤن! ئێک وانە بەسە دا بکەڤیە پێشیێ.'
                  : d.mine > d.theirs
                      ? 'تو ب \u2066${diff} XP\u2069 ل پێشیێ یی. نەراوەستە!'
                      : 'تنێ \u2066$diff XP\u2069 ماینە دا بگەهیە ${d.who.name}.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 12),
        _coop(d),
        const SizedBox(height: 10),
        Row(children: [
          _chip('🏆', '${kuNum(d.wins)} – ${kuNum(d.losses)}', 'سەرکەفتن'),
          const SizedBox(width: 8),
          _chip('🔥', kuNum(d.together), 'ڕۆژ پێکڤە'),
          const SizedBox(width: 8),
          Expanded(
            child: Pressable(
              onTap: () => _friendSheet(s.friends.firstWhere((x) => x.id == d.who.id, orElse: () => d.who)),
              face: Colors.white,
              lip: const Color(0xFFC9D3E6),
              radius: 14,
              padding: const EdgeInsets.symmetric(vertical: 10),
              alignment: Alignment.center,
              child: const Icon(Icons.chat_bubble_rounded, color: Color(0xFF2F6BD8), size: 24),
            ),
          ),
        ]),
      ]),
    );
  }

  /// 🎯 ئارمانجا هەڤپشک: هەردوو پێکڤە
  Widget _coop(DuelInfo d) {
    final goal = Cfg.i('coop_goal'), sum = d.mine + d.theirs, ok = sum >= goal;
    return GestureDetector(
      onTap: !ok || d.coop || busy != null
          ? null
          : () async {
              var n = 0;
              await _run('k', () async {
                final (e, k) = await s.claimCoop();
                n = k;
                return e;
              }, ok: () {
                Sfx.perfect();
                _party();
              });
              if (mounted && n > 0) _toast('${kuNum(n)} دینار بۆ تە 🎉');
            },
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: .22),
            borderRadius: BorderRadius.circular(16),
            border: ok && !d.coop ? Border.all(color: const Color(0xFFFFD84D), width: 2) : null),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.coop ? 'ئارمانجا هەڤپشک تەمام بوو ✓' : (ok ? 'هوین گەهشتن! سندوقێ ڤەکە' : 'پێکڤە: \u2066$sum / $goal XP\u2069'),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: (sum / goal).clamp(0, 1).toDouble()),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 11, color: const Color(0xFFFFC83D), backgroundColor: Colors.black26),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 10),
          EmojiPic(d.coop ? '✅' : '🎁', size: ok && !d.coop ? 44 : 34),
        ]),
      ),
    );
  }

  Widget _chip(String e, String v, String t) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: .22), borderRadius: BorderRadius.circular(14)),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              EmojiPic(e, size: 24),
              const SizedBox(width: 6),
              Column(children: [
                Text(v, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                Text(t, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              ]),
            ]),
          ),
        ),
      );
}

/// 👑 تاج: ژ سەری دکەڤیتە خوارێ و ب نەرمی دلەرزیت
class _Crown extends StatelessWidget {
  const _Crown();
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.bounceOut,
        builder: (_, v, c) => Opacity(opacity: v.clamp(0, 1), child: Transform.translate(offset: Offset(0, -46 * (1 - v)), child: c)),
        child: const EmojiPic('👑', size: 34),
      );
}

/// 🔢 ژمارە ب نەرمی بلند دبیت
class _Count extends StatelessWidget {
  final int to;
  final int from;
  final Widget Function(int) builder;
  const _Count(this.to, {this.from = 0, required this.builder});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: from.toDouble(), end: to.toDouble()),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => builder(v.round()),
      );
}

/// 📈 لیستا هەڤالان: پێشی ب ڕێزا جارا بۆری، پاشی هەر کەس ب نەرمی دچیتە جهێ خۆ یێ نوو
class _RankList extends StatefulWidget {
  final List<Buddy> list;
  final Widget Function(Buddy, int place, int xp) row;
  const _RankList({required this.list, required this.row});
  @override
  State<_RankList> createState() => _RankListState();
}

class _RankListState extends State<_RankList> {
  static const h = 77.0;
  Map<String, int>? old; // XP یا جارا بۆری
  bool moved = false, ready = false, party = false;
  String? note;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(_RankList o) {
    super.didUpdateWidget(o);
    final a = {for (final b in o.list) b.id: b.xp}, b = {for (final b in widget.list) b.id: b.xp};
    if (a.toString() != b.toString()) {
      old = a;
      moved = false;
      _go();
    }
  }

  Future<void> _start() async {
    final m = await SocialService.instance.lastSeen();
    if (!mounted) return;
    setState(() {
      old = m;
      ready = true;
      moved = m == null;
    });
    if (m == null) {
      unawaited(SocialService.instance.saveSeen());
    } else {
      await _go();
    }
  }

  List<String> _order(int Function(Buddy) xp) => ([...widget.list]..sort((a, b) {
          final c = xp(b).compareTo(xp(a));
          return c != 0 ? c : a.id.compareTo(b.id);
        }))
      .map((b) => b.id)
      .toList();

  Future<void> _go() async {
    final me = widget.list.where((b) => b.me).firstOrNull;
    final was = _order((b) => old?[b.id] ?? 0), now = _order((b) => b.xp);
    final up = me == null ? 0 : was.indexOf(me.id) - now.indexOf(me.id);
    await Future.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    setState(() {
      moved = true;
      if (up > 0) {
        final passed = now[now.indexOf(me!.id) + 1];
        note = 'تە ${widget.list.firstWhere((b) => b.id == passed).name} دەرباز کر!';
        party = now.first == me.id;
      } else if (up < 0) {
        note = '${widget.list.firstWhere((b) => b.id == now[now.indexOf(me!.id) - 1]).name} کەفتە پێشیا تە. وانەیەکێ بخوینە!';
      }
    });
    if (up > 0) party ? Sfx.perfect() : Sfx.star();
    unawaited(SocialService.instance.saveSeen());
    await Future.delayed(const Duration(milliseconds: 4200));
    if (mounted) setState(() => note = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return SizedBox(height: widget.list.length * h);
    int xp(Buddy b) => moved ? b.xp : (old?[b.id] ?? 0);
    final order = _order(xp);
    // یێ دلڤیت (ئەز) ل سەر یێن دی دهێتە کێشان
    final paint = [...widget.list]..sort((a, b) => (a.me ? 1 : 0) - (b.me ? 1 : 0));
    return Column(children: [
      AnimatedSize(
        duration: const Duration(milliseconds: 260),
        child: note == null
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .18), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.gold, width: 2)),
                child: Text(note!, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.goldText)),
              ),
      ),
      SizedBox(
        height: widget.list.length * h,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final b in paint)
            AnimatedPositioned(
              key: ValueKey(b.id),
              duration: Duration(milliseconds: b.me ? 1000 : 820),
              curve: b.me ? Curves.easeInOutBack : Curves.easeInOutCubic,
              top: order.indexOf(b.id) * h,
              left: 0,
              right: 0,
              child: AnimatedScale(
                scale: b.me && moved && note != null ? 1.03 : 1,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutBack,
                child: _Count(xp(b), from: old?[b.id] ?? 0, builder: (v) => widget.row(b, order.indexOf(b.id), v)),
              ),
            ),
          if (party) const Positioned.fill(child: IgnorePointer(child: Confetti(count: 90))),
        ]),
      ),
    ]);
  }
}

/// 💬 پەرێ هەڤالی: نامەیێن بەرهەڤ (ئەلمانی + کوردی)، هاندان، پێشبڕکێ
class _FriendSheet extends StatefulWidget {
  final Buddy b;
  final VoidCallback? onNudge, onDuel;
  final VoidCallback onRemove;
  final void Function(String kind) onAct;
  const _FriendSheet({required this.b, this.onNudge, this.onDuel, required this.onRemove, required this.onAct});
  @override
  State<_FriendSheet> createState() => _FriendSheetState();
}

class _FriendSheetState extends State<_FriendSheet> {
  List<(int, bool)>? items;
  bool failed = false, sending = false;
  int jump = 0;
  String? err;
  final _sc = ScrollController();

  @override
  void initState() {
    super.initState();
    SocialService.instance.cheers(widget.b.id).then((v) {
      if (!mounted) return;
      setState(() {
        items = v ?? [];
        failed = v == null;
      });
      _end();
    });
  }

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  void _end() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_sc.hasClients) _sc.animateTo(_sc.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      });

  Future<void> _send(int k) async {
    if (sending) return;
    Sfx.tap();
    setState(() {
      sending = true;
      err = null;
    });
    final e = await SocialService.instance.cheer(widget.b.id, k);
    if (!mounted) return;
    setState(() {
      sending = false;
      if (e == null) {
        items = [...?items, (k, true)];
        jump++;
      } else {
        err = SocialService.errorText(e);
      }
    });
    _end();
  }

  Widget _bubble((int, bool) m) {
    if (m.$1 < 1 || m.$1 > cheerTexts.length) return const SizedBox.shrink();
    final (e, de, ku) = cheerTexts[m.$1 - 1];
    return Align(
      alignment: m.$2 ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(color: m.$2 ? AppColors.accent : AppColors.cardAlt, borderRadius: BorderRadius.circular(18), border: m.$2 ? null : Border.all(color: AppColors.fg12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          EmojiPic(e, size: 26),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(de, textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, color: m.$2 ? Colors.white : AppColors.fg)),
            Text(ku, style: TextStyle(fontSize: 12.5, color: m.$2 ? Colors.white70 : AppColors.fg60)),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.b;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .86, maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.fg24, borderRadius: BorderRadius.circular(3))),
              const SizedBox(height: 6),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                LiveChar(char: b.char, height: 104, jump: jump, shadow: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.fg)),
                      Text('\u2066${b.xp} XP\u2069 ڤێ هەفتیێ · 🔥 ${kuNum(b.streak)}', style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
                IconButton(
                    tooltip: 'هەڤالی رابکە',
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onRemove();
                    },
                    icon: Icon(Icons.person_remove_rounded, color: AppColors.fg38)),
              ]),
              const SizedBox(height: 6),
              Flexible(
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 90),
                  child: items == null
                      ? const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                      : items!.isEmpty
                          ? Center(
                              child: Text(failed ? 'ئینتەرنێت نینە.' : 'نامەیا ئێکێ تو بهنێرە 👇', style: TextStyle(color: AppColors.fg60)))
                          : ListView(controller: _sc, shrinkWrap: true, children: [for (final m in items!) _bubble(m)]),
                ),
              ),
              if (err != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(err!, style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700))),
              const SizedBox(height: 8),
              SizedBox(
                height: 112,
                child: GridView.count(
                  scrollDirection: Axis.horizontal,
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: .3,
                  children: [
                    for (var k = 0; k < cheerTexts.length; k++)
                      Pressable(
                        onTap: () => _send(k + 1),
                        face: AppColors.cardAlt,
                        lip: AppColors.optionLip,
                        border: AppColors.fg12,
                        radius: 14,
                        depth: 3,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(children: [
                            EmojiPic(cheerTexts[k].$1, size: 24),
                            const SizedBox(width: 6),
                            Text(cheerTexts[k].$2, textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.fg)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                for (final (k, (kind, e, t)) in const [('quiz', '❓', 'پرسیار'), ('duo', '🎭', 'دیالۆگ'), ('gift', '🧊', 'قەشا بدێ')].indexed) ...[
                  if (k > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Pressable(
                      onTap: () {
                        Navigator.pop(context);
                        widget.onAct(kind);
                      },
                      face: AppColors.cardAlt,
                      lip: AppColors.optionLip,
                      border: AppColors.accent,
                      radius: 16,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      alignment: Alignment.center,
                      child: Column(children: [EmojiPic(e, size: 30), const SizedBox(height: 2), Text(t, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: AppColors.fg))]),
                    ),
                  ),
                ],
              ]),
              if (widget.onNudge != null || widget.onDuel != null) ...[
                const SizedBox(height: 12),
                Row(children: [
                  if (widget.onDuel != null)
                    Expanded(
                        child: BigButton(
                            label: 'پێشبڕکێ ⚔️',
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onDuel!();
                            })),
                  if (widget.onDuel != null && widget.onNudge != null) const SizedBox(width: 10),
                  if (widget.onNudge != null)
                    Expanded(
                        child: BigButton(
                            label: 'هاندان 👋',
                            color: AppColors.orange,
                            onPressed: () {
                              Navigator.pop(context);
                              widget.onNudge!();
                            })),
                ]),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
