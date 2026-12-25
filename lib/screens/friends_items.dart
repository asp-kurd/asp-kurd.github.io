part of 'friends_screen.dart';

// ❓ پرسیار · 🧊 قەشا · 🎭 دیالۆگ — د ناڤبەرا دو هەڤالان دا

extension _ItemsUi on _FriendsScreenState {
  AppLanguage get _target => ProgressService.instance.targetLang;

  List<Widget> _itemCards() => [
        for (final i in s.items)
          if (i.kind == 'quiz' && !i.mine && conceptById(i.key) != null)
            _card(i, '❓', 'پرسیارەک ژ ${i.who.name}', 'دروست بەرسڤێ بدە: هەردوو \u2066+${Cfg.i('ask_xp')} XP\u2069', 'بەرسڤ', () => _answer(i))
          else if (i.kind == 'quiz' && i.mine)
            _card(i, i.ok ? '✅' : '🙂', i.ok ? '${i.who.name} دروست بەرسڤ دا!' : '${i.who.name} ڤێ جارێ نەزانی', i.ok ? '\u2066+${Cfg.i('ask_xp')} XP\u2069 بۆ تە' : 'سوبەهی پرسیارەکا دی بهنێرە',
                i.ok ? 'وەربگرە' : 'باشە', () => _collect(i))
          else if (i.kind == 'gift')
            _card(i, '🧊', '${i.who.name} قەشایەک دا تە!', 'ئەگەر رۆژەکێ نەخوینی، ئاگرێ تە ناڤەمریت', 'وەربگرە', () => _takeGift(i))
          else if (i.kind == 'duo' && i.myDone && i.itsDone)
            _card(i, '🎭', 'دیالۆگا هەوە تەمام بوو!', '\u2066+${Cfg.i('duo_reward')}\u2069 دینار بۆ تە', 'وەربگرە', () => _collect(i))
          else if (i.kind == 'duo' && !i.myDone)
            _card(i, '🎭', '${i.who.name} ڕۆلا خۆ خواند', 'نوکە نۆرا تە یە', 'دەستپێکە', () => _duo(i))
          else if (i.kind == 'duo')
            _card(i, '🎭', 'ل هیڤیا ${i.who.name}', 'تە ڕۆلا خۆ خواند. نوکە نۆرا وی/وێ یە', null, null),
      ];

  Widget _card(FriendItem i, String e, String t, String sub, String? btn, VoidCallback? onTap) => Appear(
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: btn == null ? AppColors.fg12 : AppColors.accent, width: 2)),
          child: Row(children: [
            Stack(clipBehavior: Clip.none, children: [
              _avatar(i.who, 50, AppColors.accent),
              PositionedDirectional(bottom: -5, end: -7, child: EmojiPic(e, size: 27)),
            ]),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15.5, height: 1.4, color: AppColors.fg)),
                Text(sub, style: TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.fg60)),
              ]),
            ),
            if (btn != null) ...[
              const SizedBox(width: 8),
              SizedBox(width: 92, child: _Mini(btn, onTap: busy != null ? null : onTap)),
            ],
          ]),
        ),
      );

  Future<void> _collect(FriendItem i) async {
    var x = 0, d = 0;
    await _run('i${i.id}', () async {
      final (e, a, b) = await s.collectItem(i.id);
      x = a;
      d = b;
      return e;
    }, ok: Sfx.star);
    if (x > 0) await ProgressService.instance.earn(x);
    if (mounted && (x > 0 || d > 0)) _toast(x > 0 ? '\u2066+$x XP\u2069 بۆ تە 🎉' : '${kuNum(d)} دینار بۆ تە 🎉');
  }

  Future<void> _takeGift(FriendItem i) async {
    if (RewardsService.instance.freezes >= RewardsService.maxFreezes) {
      return _toast('تە ${kuNum(RewardsService.maxFreezes)} قەشا هەنە. دەمێ جهـ هەبوو، وەربگرە.', bad: true);
    }
    await _run('i${i.id}', () async {
      final (e, _) = await s.doneItem(i.id, true);
      if (e == null) await RewardsService.instance.grant(const [Reward.freeze()], '🎁 ${i.who.name}');
      return e;
    }, done: 'قەشا هاتە وەرگرتن 🧊', ok: Sfx.star);
  }

  Future<void> _answer(FriendItem i) async {
    final c = conceptById(i.key)!;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _AskSheet(c: c, from: i.who),
    );
    if (ok == null || !mounted) return; // پاشی
    var x = 0;
    await _run('i${i.id}', () async {
      final (e, k) = await s.doneItem(i.id, ok);
      x = k;
      return e;
    });
    if (x > 0) {
      await ProgressService.instance.earn(x);
      if (mounted) _toast('هەردوو \u2066+$x XP\u2069 وەردگرن! 🎉');
    }
  }

  Future<void> _duo(FriendItem i) async {
    final j = await _jobOf(i.key);
    if (j == null || !mounted) return;
    final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => DuoScreen(job: j, role: 1, me: s.me!, friend: i.who)));
    if (ok != true || !mounted) return;
    await _run('i${i.id}', () async => (await s.doneItem(i.id, true)).$1, done: 'دیالۆگ تەمام بوو! خەلاتێ خۆ وەربگرە 🎁', ok: Sfx.perfect);
  }

  static Future<JobInfo?> _jobOf(String key) async {
    final id = key.startsWith('job:') ? key.substring(4) : '';
    return (await loadJobs()).where((j) => j.id == id).firstOrNull;
  }

  /// ژ پەڕێ هەڤالی: پرسیار / دیالۆگ / قەشا
  Future<void> _act(Buddy b, String kind) async {
    switch (kind) {
      case 'gift':
        if (!proGate(context, RewardsService.freezeOpen)) return;
        if (RewardsService.instance.freezes < 1) return _toast('تە چ قەشا نینن. ل دووکانێ دشێی بکڕی.', bad: true);
        final y = await showDialog<bool>(
          context: context,
          builder: (c) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text('قەشایەکێ 🧊 بدەیە ${b.name}؟'),
              content: Text('ژ یێن تە ئێک کێم دبیت (تە ${kuNum(RewardsService.instance.freezes)} هەنە). ئاگرێ ${b.name} دێ پاراستی بیت.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('نە')),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('بەلێ، بدێ')),
              ],
            ),
          ),
        );
        if (y != true || !mounted) return;
        await _run('g', () async {
          final e = await s.sendItem(b.id, 'gift');
          if (e == null) await RewardsService.instance.giveFreeze();
          return e;
        }, done: 'دیاری بۆ ${b.name} هاتە هنارتن 🧊', ok: Sfx.star);
      case 'quiz':
        final c = await showModalBottomSheet<WordConcept>(
          context: context,
          backgroundColor: AppColors.card,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          builder: (_) => _PickWord(words: _words(), target: _target, name: b.name),
        );
        if (c == null || !mounted) return;
        await _run('q', () => s.sendItem(b.id, 'quiz', c.id), done: 'پرسیار بۆ ${b.name} هاتە هنارتن ❓', ok: Sfx.star);
      case 'duo':
        final jobs = await loadJobs();
        if (!mounted) return;
        final j = await showModalBottomSheet<JobInfo>(
          context: context,
          isScrollControlled: true,
          backgroundColor: AppColors.card,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
          builder: (c) => Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: MediaQuery.sizeOf(c).height * .72,
              child: ListView(padding: const EdgeInsets.all(18), children: [
                Text('کیژ دیالۆگ دگەل ${b.name}؟', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
                Text('تو ڕۆلا ئێکێ دخوینی، و پاشی ${b.name} یا دووێ.', style: TextStyle(color: AppColors.fg60, height: 1.6)),
                const SizedBox(height: 10),
                for (final j in jobs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Pressable(
                      onTap: () => Navigator.pop(c, j),
                      face: AppColors.cardAlt,
                      lip: AppColors.optionLip,
                      border: AppColors.fg12,
                      radius: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      child: Row(children: [
                        EmojiPic(j.emoji, size: 34),
                        const SizedBox(width: 12),
                        Expanded(child: Text(j.ku, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.fg))),
                        Text(j.dialog.map((l) => l.who).toSet().join(' · '), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, color: AppColors.fg54)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ),
        );
        if (j == null || !mounted) return;
        final ok = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => DuoScreen(job: j, role: 0, me: s.me!, friend: b)));
        if (ok != true || !mounted) return;
        await _run('o', () => s.sendItem(b.id, 'duo', 'job:${j.id}'), done: 'نوکە نۆرا ${b.name} یە 🎭', ok: Sfx.star);
    }
  }

  /// ٤ پەیڤێن من خواندین (یان یێن دەستپێکێ)
  List<WordConcept> _words() {
    final p = ProgressService.instance;
    bool fit(WordConcept c) => c.letter == null && c.text(_target).length < 40 && RegExp(r'^[A-Za-z0-9_:.\-]{1,60}$').hasMatch(c.id);
    var l = [for (final id in p.srs.keys) conceptById(id)].whereType<WordConcept>().where(fit).toList();
    if (l.length < 4) l = allConcepts.where(fit).take(40).toList();
    return (l..shuffle()).take(4).toList();
  }
}

/// دوگمەیا بچووک یا کارتان
class _Mini extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  const _Mini(this.label, {this.onTap, this.color = AppColors.green});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        face: onTap == null ? AppColors.lockFace : color,
        lip: onTap == null ? AppColors.lockLip : lipOf(color),
        radius: 14,
        depth: 4,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, maxLines: 1, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color == AppColors.gold ? const Color(0xFF3A2A00) : Colors.white)),
        ),
      );
}

class _PickWord extends StatelessWidget {
  final List<WordConcept> words;
  final AppLanguage target;
  final String name;
  const _PickWord({required this.words, required this.target, required this.name});
  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('کیژ پەیڤێ ژ $name بپرسی؟', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
              Text('ژ پەیڤێن تە خواندین. ئەگەر بزانیت، هەردوو XP وەردگرن.', style: TextStyle(color: AppColors.fg60, height: 1.6)),
              const SizedBox(height: 12),
              for (final c in words)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Pressable(
                    onTap: () => Navigator.pop(context, c),
                    face: AppColors.cardAlt,
                    lip: AppColors.optionLip,
                    border: AppColors.fg12,
                    radius: 16,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    child: Row(children: [
                      Expanded(child: Text(c.ku, style: TextStyle(color: AppColors.fg70, fontWeight: FontWeight.w700))),
                      Text(c.text(target), textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.fg)),
                    ]),
                  ),
                ),
            ]),
          ),
        ),
      );
}

/// ❓ بەرسڤدانا پرسیارا هەڤالی: پەیڤ (دەنگ) ➔ ٤ رامان
class _AskSheet extends StatefulWidget {
  final WordConcept c;
  final Buddy from;
  const _AskSheet({required this.c, required this.from});
  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  final AppLanguage t = ProgressService.instance.targetLang;
  late final List<WordConcept> o = [widget.c, ...smartDistractors(widget.c, 3, t, AppLanguage.badini)]..shuffle();
  int? pick;

  @override
  void initState() {
    super.initState();
    _say();
  }

  void _say() => VoiceService.instance.speakText(widget.c.text(t), t);

  @override
  Widget build(BuildContext context) {
    final done = pick != null, ok = done && o[pick!].id == widget.c.id;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Align(alignment: AlignmentDirectional.centerEnd, child: TextButton(onPressed: done ? null : () => Navigator.pop(context), child: const Text('پاشی'))),
            LiveChar(char: widget.from.char, pose: done ? (ok ? 'happy' : 'sad') : 'base', height: 120, shadow: true),
            const SizedBox(height: 6),
            Text('${widget.from.name}: ئەڤە چ رامان ددەت؟', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.fg70)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _say,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, textDirection: TextDirection.ltr, children: [
                Icon(Icons.volume_up_rounded, color: AppColors.accent),
                const SizedBox(width: 10),
                Flexible(child: Text(widget.c.text(t), textDirection: TextDirection.ltr, textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.fg))),
              ]),
            ),
            const SizedBox(height: 14),
            for (final (k, c) in o.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: SizedBox(
                  width: double.infinity,
                  child: Pressable(
                    onTap: done
                        ? null
                        : () {
                            setState(() => pick = k);
                            c.id == widget.c.id ? Sfx.star() : Sfx.wrong();
                          },
                    face: !done ? AppColors.cardAlt : (c.id == widget.c.id ? AppColors.green.withValues(alpha: .3) : (k == pick ? AppColors.red.withValues(alpha: .3) : AppColors.cardAlt)),
                    lip: AppColors.optionLip,
                    border: !done ? AppColors.fg12 : (c.id == widget.c.id ? AppColors.green : (k == pick ? AppColors.red : AppColors.fg12)),
                    radius: 16,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                    alignment: Alignment.center,
                    child: Text(c.ku, textAlign: TextAlign.center, style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: AppColors.fg)),
                  ),
                ),
              ),
            if (done) SizedBox(width: double.infinity, child: BigButton(label: ok ? 'خەلاتێ خۆ وەربگرە' : 'باشە', onPressed: () => Navigator.pop(context, ok))),
          ]),
        ),
      ),
    );
  }
}

/// 🎭 دیالۆگ دگەل هەڤالی: ڕێزێن وی ب دەنگێ ئەپێ، یێن من ئەز دبێژم. دزڤڕینیت true دەمێ تەمام بوو
class DuoScreen extends StatefulWidget {
  final JobInfo job;
  final int role; // 0 = ئاخفتنکەرێ ئێکێ
  final Buddy me, friend;
  const DuoScreen({super.key, required this.job, required this.role, required this.me, required this.friend});
  @override
  State<DuoScreen> createState() => _DuoScreenState();
}

class _DuoScreenState extends State<DuoScreen> {
  int k = 0;
  bool talking = false, show = true;
  final _sc = ScrollController();
  bool _mine(int i) => i % 2 == widget.role;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), _go);
  }

  @override
  void dispose() {
    VoiceService.instance.stopPlayback();
    _sc.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (!mounted || k >= widget.job.dialog.length || _mine(k)) return;
    final at = k;
    setState(() => talking = true);
    await VoiceService.instance.speakText(widget.job.dialog[k].c.de, AppLanguage.german, gender: k.isEven ? 'f' : 'm');
    if (!mounted || at != k) return;
    setState(() => talking = false);
    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted && at == k) _next();
  }

  void _next() {
    VoiceService.instance.stopPlayback();
    if (k + 1 >= widget.job.dialog.length) {
      setState(() => k = widget.job.dialog.length);
      Sfx.perfect();
      return;
    }
    setState(() => k++);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_sc.hasClients) _sc.animateTo(_sc.position.maxScrollExtent, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    });
    _go();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.job.dialog, end = k >= d.length, mine = !end && _mine(k);
    Widget face(Buddy b, bool on, String who) => Expanded(
          child: AnimatedOpacity(
            opacity: on || end ? 1 : .55,
            duration: const Duration(milliseconds: 250),
            child: Column(children: [
              LiveChar(char: b.char, pose: end ? 'happy' : 'base', height: 112, talking: on && (b == widget.friend ? talking : false), listening: !on && !end, shadow: true),
              Text(b == widget.me ? 'تو' : b.name, style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.fg)),
              Text(who, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12.5, color: AppColors.fg60)),
            ]),
          ),
        );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text('🎭 ${widget.job.ku}')),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Row(children: [
              face(widget.me, mine, d[widget.role].who),
              face(widget.friend, !mine && !end, d[1 - widget.role].who),
            ]),
          ),
          Expanded(
            child: ListView(controller: _sc, padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
              for (var i = 0; i < min(k + 1, d.length); i++)
                Align(
                  alignment: _mine(i) ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 330),
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: _mine(i) ? AppColors.accent.withValues(alpha: .22) : AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: i == k ? AppColors.gold : AppColors.fg12, width: i == k ? 2.4 : 1.2),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                      Text(d[i].c.de, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, height: 1.4, color: AppColors.fg)),
                      const SizedBox(height: 4),
                      Text(d[i].c.ku, style: TextStyle(fontSize: 14, height: 1.5, color: AppColors.fg60)),
                    ]),
                  ),
                ),
              if (mine && speechSupported) SpeakCheck(key: ValueKey('d$k'), target: d[k].c.de, lang: AppLanguage.german),
            ]),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: end
                  ? SizedBox(width: double.infinity, child: BigButton(label: 'تەمام ✓', onPressed: () => Navigator.pop(context, true)))
                  : mine
                      ? Row(children: [
                          SizedBox(
                            width: 62,
                            child: BigButton(label: '🔊', color: AppColors.accent, onPressed: () => VoiceService.instance.speakText(d[k].c.de, AppLanguage.german, gender: k.isEven ? 'f' : 'm')),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: BigButton(label: 'من ب دەنگێ بلند گۆت', onPressed: _next)),
                        ])
                      : SizedBox(width: double.infinity, child: BigButton(label: '${widget.friend.name} دئاخڤیت …', onPressed: _next, color: AppColors.lockLip)),
            ),
          ),
        ]),
      ),
    );
  }
}
