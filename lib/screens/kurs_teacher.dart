part of 'kurs_screen.dart';

// ═════════════════════════ 👨‍🏫 مامۆستا ═════════════════════════
// فێرخواز پەرتووکێ د دەستی دا دگریت؛ ئەپ وەکی مامۆستای ل تەنشتا وی: دبێژیت کیژ لاپەڕ، پەیڤان دخوینیت،
// ل هیڤیا وی دمینیت دا دووبارە بکەت، دیالۆگێ دگەل دکەت، پرسیاران ژێ دکەت و راهێنانێن پەرتووکێ دپشکنیت.

class _Item {
  final String de, ku, laut, pic;
  const _Item(this.de, this.ku, this.laut, this.pic);
}

enum _StepKind { hello, explain, repeat, check, dialog, read, write }

class _Step {
  final _StepKind kind;
  final String title;
  final int page;
  final List<Map<String, dynamic>> blocks;
  final List<_Item> items;
  const _Step(this.kind, this.title, this.page, {this.blocks = const [], this.items = const []});
}

List<_Item> _itemsOf(Map<String, dynamic> b) {
  List<List<dynamic>> rows(String k) => [for (final x in b[k] as List) x as List];
  return switch (b['k']) {
    'w' => [for (final x in rows('items')) _Item(_base('${x[0]}'), '${x[1]}', '${x[3]}', '${x[2]}')],
    's' => [for (final x in rows('items')) _Item('${x[0]}', '${x[1]}', '${x[2]}', '-')],
    'n' => [for (final x in rows('items')) _Item('${x[1]}', '${x[2]}', '${x[3]}', '-')],
    'col' => [for (final x in rows('items')) _Item('${x[0]}', '${x[1]}', '${x[3]}', '-')],
    'clk' => [for (final x in rows('items')) _Item(_clk('${x[1]}'), '${x[2]}', '', '-')],
    'abc' => [for (final x in rows('items')) _Item('${x[2]}', '${x[3]}', '', '${x[4]}')],
    'v7' => [for (final x in rows('items')) _Item('${x[1]}', '${x[2]}', '', '-')],
    'pm' => [for (final x in rows('items')) ...[_Item(_plain('${x[0]}'), '${x[1]}', '', '-'), _Item(_plain('${x[2]}'), '${x[3]}', '', '-')]],
    _ => const [],
  };
}

List<_Step> _stepsOf(KursLesson l) {
  final out = <_Step>[_Step(_StepKind.hello, '', l.page)];
  var head = l.ku;
  var pend = <Map<String, dynamic>>[]; // شرۆڤەیێن ل دویف ئێک پێکڤە
  int pageOf(Map b) => (b['pg'] as num?)?.toInt() ?? l.page;
  void flush() {
    if (pend.isNotEmpty) out.add(_Step(_StepKind.explain, head, pageOf(pend.first), blocks: pend));
    pend = [];
  }

  for (final b in l.blocks) {
    final k = b['k'];
    if (k == 'h') {
      flush();
      head = '${b['ku']}';
      continue;
    }
    if (k == 'ref') continue;
    if (const {'w', 's', 'n', 'col', 'clk', 'abc', 'v7', 'pm'}.contains(k)) {
      flush();
      final it = _itemsOf(b);
      final many = k == 'pm' ? 8 : 9; // ئەرێ و نەرێ ژ ئێک نەهێنە ڤەقەتاندن
      for (var i = 0; i < it.length; i += many) {
        // گرووپێن بچووک (هەتا ٩) ➔ پاشی پرسیار
        final part = it.sublist(i, (i + many).clamp(0, it.length));
        out.add(_Step(_StepKind.repeat, head, pageOf(b), items: part, blocks: [b]));
        if (part.length >= 4 && k != 'pm') out.add(_Step(_StepKind.check, head, pageOf(b), items: part));
      }
    } else if (k == 'd') {
      flush();
      out.add(_Step(_StepKind.dialog, head, pageOf(b), blocks: [b]));
    } else if (k == 'z' || k == 'mail') {
      flush();
      out.add(_Step(_StepKind.read, head, pageOf(b), blocks: [b]));
    } else if (k != 'listen' && !(l.isFinal && (k == 'sign' || k == 't'))) {
      pend.add(b);
      if (pend.length >= 3) flush(); // گەلەک شرۆڤە ل ئێک شاشێ نەبن
    }
  }
  flush();
  out.add(_Step(_StepKind.write, '', l.exPage));
  return out;
}

class KursTeacherScreen extends StatefulWidget {
  final KursLesson lesson;
  final VoidCallback onQuiz;
  const KursTeacherScreen({super.key, required this.lesson, required this.onQuiz});
  @override
  State<KursTeacherScreen> createState() => _KursTeacherScreenState();
}

class _KursTeacherScreenState extends State<KursTeacherScreen> {
  late final steps = _stepsOf(widget.lesson);
  late int i = Kurs.step(widget.lesson.n).clamp(0, steps.length - 1);
  KursReader? rd; // 🔊 د شرۆڤەیێ دا مامۆستا هەمی نموونەیان دخوینیت

  // 🎙️ مامۆستا ب کوردی دئاخڤیت: هەر رستەیەک جارەکێ ب خۆ، و هەر گاڤ ب کلیککرنا دەنگی
  final _told = <String>{};
  int _talk = 0;
  Future<void> intro = Future.value();

  /// ب خۆ: بتنێ رستەیەک یان دوو (دا گوهـ بۆ زمانێ نوی بمینیت)؛ [all] = ب داخوازا فێرخوازی، هەمی شرۆڤە
  List<String> _lines(_Step s, {bool all = false}) => switch (s.kind) {
        _StepKind.hello => [_spoken(s), if (widget.lesson.n == 1) _kuTitle(widget.lesson) else ...['وانە ${_ar(widget.lesson.n)}', widget.lesson.ku], if (all) ...['ئەڤرۆ دێ فێری ڤان تشتان بی:', ...widget.lesson.goal]],
        _StepKind.explain => [
            if (all) ...[
              if (s.title.isNotEmpty) s.title,
              for (final b in s.blocks)
                if (const {'p', 'r', 'info', 'warn'}.contains(b['k'])) '${b['text'] ?? ''}',
            ],
          ],
        _ => [_spoken(s)],
      };

  /// دەنگ: هەمان رستە بێ ژمارا لاپەڕی (ژمارە ل سەرێ شاشێ دیارە) ➔ ئێک تۆمار بۆ هەمی وانەیان
  String _spoken(_Step s) => widget.lesson.n == 1
      ? _say0(s)
      : switch (s.kind) {
          _StepKind.hello => 'سلاڤ! ئەز مامۆستایێ تە مە. پەرتووکا خۆ ڤەکە، قەلەمەکی بگرە و دا دەستپێبکەین.',
          _StepKind.write => 'دەستخۆش! نوکە قەلەمی بگرە و راهێنانێن «نۆرا تە یە» چارسەر بکە. پاشی ئەز دێ پشکنم.',
          _ => _say0(s),
        };

  Future<void> _tell({bool again = false}) async {
    final me = ++_talk;
    bool ok() => mounted && me == _talk;
    await Future.delayed(Duration(milliseconds: again ? 60 : 550));
    for (final t in _lines(steps[i], all: again)) {
      if (!ok()) return;
      if (_told.add(t) || again) await _kuSay(t, ok);
    }
  }

  void _reader() {
    rd?.dispose();
    rd = null;
    if (steps[i].kind != _StepKind.explain) return;
    final xs = readList(steps[i].blocks, talk: false);
    if (xs.isEmpty) return;
    final r = rd = KursReader(xs)..addListener(() => mounted ? setState(() {}) : null);
    Future.wait([intro, Future.delayed(const Duration(milliseconds: 1200))]).then((_) {
      if (mounted && identical(r, rd) && !r.started) r.play();
    });
  }

  @override
  void initState() {
    super.initState();
    _kuOpen(widget.lesson);
    intro = _tell();
    _reader();
  }

  void _go(int k) {
    _talk++;
    VoiceService.instance.stopPlayback();
    if (k >= steps.length) return;
    setState(() {
      i = k.clamp(0, steps.length - 1);
      intro = _tell();
      _reader();
    });
    Kurs.setStep(widget.lesson.n, i);
  }

  void _finish() {
    Kurs.setStep(widget.lesson.n, 0);
    Navigator.pop(context);
    widget.onQuiz();
  }

  @override
  void dispose() {
    _talk++;
    rd?.dispose();
    VoiceService.instance.stopPlayback();
    super.dispose();
  }

  String _say0(_Step s) => switch (s.kind) {
        _StepKind.hello => i == 0 ? 'سلاڤ! ئەز مامۆستایێ تە مە. کتێبا \u2066${Kurs.book.half(widget.lesson.spot)}\u2069 ڤەکە ل لاپەڕێ ${_ar(s.page)}، قەلەمەکی بگرە و دا دەستپێبکەین.' : '',
        _StepKind.explain => const ['ڤێ ب هێدی د پەرتووکێ دا بخوینە. ئەز هەمی نموونەیان بۆ تە دخوینم.', 'ئەڤە گرنگە! بخوینە و د پەرتووکێ دا هێلەکێ ل بن پەیڤا سەرەکی بینە.', 'هەول بدە تێبگەهی، نە ژبەر بکەی. ل پەیڤان بدە دا بخوینم.'][i % 3],
        _StepKind.repeat => 'ئەز دبێژم، تو ل دویف من ب دەنگێ بلند بێژە. چاڤێ تە بلا ل پەرتووکێ بیت.',
        _StepKind.check => 'پەرتووکێ بگرە! 📕 دا ببینم تە چەند ل بیرە.',
        _StepKind.dialog => 'پێشی گوهداری بکە. پاشی تو دبیە ئێک ژ وان و ئەز یێ دی.',
        _StepKind.read => 'دەقی د پەرتووکێ دا ببینە. ئەز رستە ب رستە دخوینم، تو ل دویف من بخوینە.',
        _StepKind.write => 'دەستخۆش! نوکە قەلەمی بگرە: راهێنانێن «نۆرا تە یە» ل لاپەڕێ ${_ar(s.page)} چارسەر بکە. پاشی ئەز دێ پشکنم.',
      };

  @override
  Widget build(BuildContext context) {
    final s = steps[i], l = widget.lesson;
    void next() => _go(i + 1);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
          titleSpacing: 0,
          title: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: (i + 1) / steps.length),
              duration: const Duration(milliseconds: 350),
              builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 13, color: AppColors.gold, backgroundColor: AppColors.fg12),
            ),
          ),
          actions: [
            // 📖 کیژ لاپەڕ د پەرتووکێ دا
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.gold, width: 1.4)),
              child: Text('📖 \u2066${Kurs.book.half(l.spot)}\u2069 · لاپەڕێ ${_ar(s.page)}', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.goldText)),
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(key: ValueKey('st$i'), cacheExtent: rd == null ? null : 20000, padding: const EdgeInsets.fromLTRB(18, 4, 18, 20), children: [
                _teacher(s),
                const SizedBox(height: 14),
                switch (s.kind) {
                  _StepKind.hello => _hello(l),
                  _StepKind.explain => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (s.title.isNotEmpty) _head(s.title),
                      for (final (k, b) in s.blocks.indexed) KursBlock(b, id: k),
                    ]),
                  _StepKind.repeat => _Repeat(items: s.items, title: s.title, wait: intro, onDone: next),
                  _StepKind.check => _Check(items: s.items, wait: intro, onDone: next),
                  _StepKind.dialog => _Dialog(b: s.blocks.first, wait: intro, onDone: next),
                  _StepKind.read => _Repeat(items: _sentences(s.blocks.first), title: s.title, wait: intro, onDone: next),
                  _StepKind.write => _write(l),
                },
              ]),
            ),
            if (rd != null) ReadBar(rd!, closable: false),
            Container(
              padding: EdgeInsets.fromLTRB(18, 10, 18, 12 + MediaQuery.paddingOf(context).bottom * .6),
              decoration: BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.fg10, width: 1.5))),
              child: Row(children: [
                if (i > 0) ...[
                  SizedBox(
                    width: 58,
                    child: Pressable(
                      onTap: () => _go(i - 1),
                      face: AppColors.card,
                      lip: AppColors.optionLip,
                      border: AppColors.fg12,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      alignment: Alignment.center,
                      child: Icon(Icons.undo_rounded, color: AppColors.fg70),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: BigButton(
                    label: switch (s.kind) {
                      _StepKind.hello => 'ئەز بەرهەڤم، دەستپێبکە',
                      _StepKind.explain => 'تێگەهشتم',
                      _StepKind.write => l.isFinal ? 'دەست ب ئەزموونێ بکە' : 'من چارسەر کر، بپشکنە',
                      _ => 'بەردەوام بە',
                    },
                    color: s.kind == _StepKind.write ? AppColors.gold : AppColors.green,
                    onPressed: s.kind == _StepKind.write ? _finish : next,
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  static List<_Item> _sentences(Map<String, dynamic> b) {
    final raw = b['k'] == 'z' ? ['${b['de']}'] : [for (final p in b['body'] as List) '$p'];
    return [
      for (final p in raw)
        for (final s in p.split(RegExp(r'(?<=[.?!])(?<!\d\.) +')))
          if (s.trim().isNotEmpty) _Item(s.trim(), '', '', '-'),
    ];
  }

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(t, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 21, height: 1.4, fontWeight: FontWeight.w900)),
      );

  Widget _teacher(_Step s) {
    final t = _say0(s);
    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      if (pikoOn)
        ValueListenableBuilder<bool>(
          valueListenable: VoiceService.instance.speaking,
          builder: (_, on, __) => Piko(
            clip: on
                ? PikoClip.talk
                : switch (s.kind) { _StepKind.hello => PikoClip.wave, _StepKind.check => PikoClip.think, _StepKind.write => PikoClip.happy, _ => PikoClip.coach },
            then: on ? PikoClip.talk : PikoClip.idle,
            size: 92,
          ),
        )
      else
        MascotAvatar(char: MascotChar.forUser(), size: 74),
      const SizedBox(width: 10),
      Expanded(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
          decoration: BoxDecoration(
            color: AppColors.dark ? const Color(0xFF12305F) : Colors.white,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(4), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(18)),
            border: Border.all(color: AppColors.accent.withValues(alpha: .45), width: 1.5),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: TextStyle(fontSize: 15.5, height: 1.7, fontWeight: FontWeight.w700, color: AppColors.fg)),
            if (_ui == AppLanguage.badini && _lines(s, all: true).skip(s.kind == _StepKind.explain && s.title.isNotEmpty ? 1 : 0).any((x) => VoiceService.instance.hasKu(_plain(x)))) _kuBar(s.kind == _StepKind.explain),
          ]),
        ),
      ),
    ]);
  }

  /// 🎙️ دیسا بێژە · دەنگێ کوردی ڤەکە / بگرە
  Widget _kuBar(bool explain) {
    final v = VoiceService.instance;
    Widget b(IconData ic, String t, VoidCallback f, bool on) => Pressable(
          onTap: f,
          sound: false,
          face: on ? AppColors.accent.withValues(alpha: .22) : AppColors.card,
          lip: AppColors.optionLip,
          border: on ? AppColors.accent : AppColors.fg12,
          radius: 13,
          depth: 3,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(ic, size: 19, color: on ? AppColors.accent : AppColors.fg54), const SizedBox(width: 6), Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.fg70))]),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(spacing: 8, runSpacing: 6, children: [
        if (v.kuOn)
          b(explain ? Icons.record_voice_over_rounded : Icons.replay_rounded, explain ? 'شرۆڤەیێ بۆ من بخوینە' : 'دیسا بێژە', () {
            rd?.pause();
            _tell(again: true);
          }, true),
        b(v.kuOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, v.kuOn ? 'ب کوردی' : 'کوردی گرتییە', () async {
          _talk++;
          rd?.pause();
          await v.setKu(!v.kuOn);
          if (mounted) setState(() {});
        }, v.kuOn),
      ]),
    );
  }

  Widget _hello(KursLesson l) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.fg12, width: 1.5)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_name(l)}: ${l.ku}', style: TextStyle(fontFamily: 'Sarchia', fontSize: 21, height: 1.5, fontWeight: FontWeight.w900, color: AppColors.goldText)),
            const SizedBox(height: 8),
            const Text('ئەڤرۆ دێ فێری ڤان تشتان بی:', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final g in l.goal) Padding(padding: const EdgeInsets.only(top: 6), child: _tx('✓ $g', size: 15.5)),
          ]),
        ),
        const SizedBox(height: 12),
        for (final (e, t) in const [('📖', 'ئەز دبێژم کیژ لاپەڕ، تو د پەرتووکێ دا ل دویف من بخوینە.'), ('🔊', 'هەمی پەیڤان ب دەنگێ دروست دبهیسی و دووبارە دکەی.'), ('✍️', 'ل دووماهیێ راهێنانێن پەرتووکێ دنڤیسی و ئەز دپشکنم.')])
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(children: [EmojiPic(e, size: 32), const SizedBox(width: 12), Expanded(child: Text(t, style: TextStyle(fontSize: 15, height: 1.6, color: AppColors.fg70)))]),
          ),
      ]);

  Widget _write(KursLesson l) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: goldDeep, width: 2),
            color: Color.alphaBlend(goldDeep.withValues(alpha: .10), AppColors.card),
          ),
          child: Column(children: [
            const EmojiPic('✍️', size: 70),
            const SizedBox(height: 8),
            Text('لاپەڕێ ${_ar(l.exPage)}', style: TextStyle(fontFamily: 'Sarchia', fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.goldText)),
            const SizedBox(height: 4),
            const Text('نۆرا تە یە', style: TextStyle(fontFamily: 'Sarchia', fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(l.isFinal ? 'ئەڤە ئەزموونا دووماهیێ یە: ٢٥ پرسیار. ب ٦٠٪ باوەرنامەیێ وەردگری.' : 'پێشی ب قەلەمی د پەرتووکێ دا، بێ سەحکرنا بەرسڤان. پاشی ل ڤێرێ ${_ar(l.quiz.length)} پرسیاران بەرسڤ بدە دا بزانی کا تە چەند دروست کرینە.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.75, color: AppColors.fg70)),
          ]),
        ),
      ]);
}

/// 🔁 «ئەز دبێژم، تو دووبارە بکە»: دەنگ ➔ وەختێ فێرخوازی (ل دویف درێژیا رستێ) ➔ یا دی
class _Repeat extends StatefulWidget {
  final List<_Item> items;
  final String title;
  final Future<void> wait;
  final VoidCallback onDone;
  const _Repeat({required this.items, required this.title, required this.wait, required this.onDone});
  @override
  State<_Repeat> createState() => _RepeatState();
}

class _RepeatState extends State<_Repeat> with SingleTickerProviderStateMixin {
  late final AnimationController turn = AnimationController(vsync: this);
  int k = 0, run = 0;
  int stage = 0; // ٠ گوهداری · ١ رامان · ٢ دیسا · ٣ نۆرا تە
  bool auto = true, mine = false, finished = false;

  _Item get it => widget.items[k];

  @override
  void initState() {
    super.initState();
    Future.wait([widget.wait, Future.delayed(const Duration(milliseconds: 900))]).then((_) {
      if (mounted && run == 0) _play();
    });
  }

  @override
  void dispose() {
    run++;
    turn.dispose();
    super.dispose();
  }

  Future<void> _play({double rate = 1}) async {
    final me = ++run;
    turn.stop();
    setState(() {
      mine = false;
      stage = 0;
    });
    bool ok() => mounted && me == run;
    Future<void> de() async {
      await _say(it.de, rate: rate);
      await Future.delayed(const Duration(milliseconds: 250));
      while (ok() && VoiceService.instance.speaking.value) {
        await Future.delayed(const Duration(milliseconds: 80));
      }
    }

    await de();
    // 🎙️ رامان ب کوردی، و پاشی دیسا زمانێ نوی: دووماهی دەنگێ بەری «نۆرا تە» هەردەم یێ زمانێ فێربوونێ یە
    if (ok() && it.ku.isNotEmpty && _kuCan(it.ku)) {
      setState(() => stage = 1);
      await _kuSay(it.ku, ok);
      if (!ok()) return;
      setState(() => stage = 2);
      await de();
    }
    if (!ok() || !auto) return;
    // 🗣️ وەختێ تە: ل دویف درێژیا رستێ
    setState(() {
      mine = true;
      stage = 3;
    });
    turn.duration = Duration(milliseconds: (1300 + it.de.length * 95).clamp(1700, 6500));
    try {
      await turn.forward(from: 0);
    } catch (_) {
      return;
    }
    if (!ok()) return;
    setState(() => mine = false);
    await Future.delayed(const Duration(milliseconds: 260));
    if (!ok()) return;
    if (k + 1 < widget.items.length) {
      setState(() => k++);
      _play();
    } else {
      setState(() {
        finished = true;
        auto = false;
      });
      _kuSay('تەمام! گەلەک باشە', ok);
    }
  }

  void _jump(int d) {
    final n = (k + d).clamp(0, widget.items.length - 1);
    setState(() {
      k = n;
      finished = false;
    });
    _play();
  }

  Widget _btn(IconData ic, VoidCallback f, {bool big = false}) => Pressable(
        onTap: f,
        sound: false,
        face: big ? AppColors.accent : AppColors.card,
        lip: big ? lipOf(AppColors.accent) : AppColors.optionLip,
        border: big ? null : AppColors.fg12,
        radius: 20,
        padding: EdgeInsets.all(big ? 15 : 11),
        child: Icon(ic, size: big ? 34 : 26, color: big ? Colors.white : AppColors.fg70),
      );

  @override
  Widget build(BuildContext context) {
    final c = !_en && it.de.startsWith(RegExp(r'(der|die|das) ')) ? _gen(it.de) : AppColors.germanText;
    return Column(children: [
      Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 232),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: mine ? AppColors.gold : AppColors.accent.withValues(alpha: .5), width: 2.4),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Row(children: [
            Text('${_ar(k + 1)} / ${_ar(widget.items.length)}', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.fg54)),
            const Spacer(),
            Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.fg54)),
          ]),
          const SizedBox(height: 8),
          if (it.pic != '-') _KPic(it.pic, 92),
          const SizedBox(height: 6),
          Text(it.de, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: TextStyle(fontSize: it.de.length > 42 ? 20 : (it.de.length > 22 ? 24 : 30), height: 1.35, fontWeight: FontWeight.w900, color: c)),
          if (it.laut.isNotEmpty) Text(it.laut, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.6, color: AppColors.goldText)),
          if (it.ku.isNotEmpty) _tx(it.ku, size: 17, align: TextAlign.center, color: AppColors.fg70),
          const SizedBox(height: 12),
          if (it.ku.isNotEmpty && _kuCan(it.ku)) ...[_order(), const SizedBox(height: 10)],
          AnimatedBuilder(
            animation: turn,
            builder: (_, __) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (mine)
                SizedBox(width: 26, height: 26, child: CircularProgressIndicator(value: 1 - turn.value, strokeWidth: 4, color: AppColors.gold, backgroundColor: AppColors.fg12))
              else
                Icon(finished ? Icons.check_circle_rounded : Icons.volume_up_rounded, color: finished ? AppColors.green : AppColors.accent, size: 26),
              const SizedBox(width: 9),
              Text(finished ? 'تەمام! گەلەک باشە' : (mine ? 'نۆرا تە: ب دەنگێ بلند بێژە' : 'گوهداری بکە'),
                  style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: finished ? AppColors.green : (mine ? AppColors.goldText : AppColors.accent))),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _btn(Icons.skip_previous_rounded, () => _jump(-1)),
          const SizedBox(width: 10),
          _btn(Icons.slow_motion_video_rounded, () => _play(rate: .7)),
          const SizedBox(width: 10),
          _btn(auto ? Icons.pause_rounded : (finished ? Icons.replay_rounded : Icons.play_arrow_rounded), () {
            if (auto) {
              run++;
              turn.stop();
              VoiceService.instance.stopPlayback();
              setState(() {
                auto = false;
                mine = false;
              });
            } else {
              setState(() {
                if (finished) k = 0;
                finished = false;
                auto = true;
              });
              _play();
            }
          }, big: true),
          const SizedBox(width: 10),
          _btn(Icons.mic_rounded, _mic),
          const SizedBox(width: 10),
          _btn(Icons.skip_next_rounded, () => k + 1 < widget.items.length ? _jump(1) : widget.onDone()),
        ]),
      ),
    ]);
  }

  /// رێز ل بەر چاڤان: گوهداری ➔ رامان ➔ دیسا ➔ نۆرا تە
  Widget _order() => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (final (n, t) in const ['گوهداری', 'رامان', 'دیسا', 'نۆرا تە'].indexed) ...[
          if (n > 0) Container(width: 12, height: 2, color: AppColors.fg12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: !finished && n == stage ? (n == 3 ? AppColors.gold : AppColors.accent) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: finished || n <= stage ? (n == 3 ? AppColors.gold : AppColors.accent) : AppColors.fg12, width: 1.4),
            ),
            child: Text(t, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: !finished && n == stage ? (n == 3 ? Colors.black : Colors.white) : AppColors.fg54)),
          ),
        ],
      ]);

  /// 🎤 مامۆستا گوهداریا تە دکەت
  Future<void> _mic() async {
    run++;
    turn.stop();
    VoiceService.instance.stopPlayback();
    setState(() {
      auto = false;
      mine = false;
    });
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(it.de, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.germanText)),
            const SizedBox(height: 14),
            if (speechSupported)
              SpeakCheck(target: it.de, lang: Kurs.book.lang)
            else
              const Text('ل سەر ڤێ مۆبایلێ مایک نەشێت پەیڤان بناسیت. ب دەنگێ بلند بێژە و دگەل دەنگێ من بەراورد بکە.', textAlign: TextAlign.center, style: TextStyle(height: 1.7)),
          ]),
        ),
      ),
    );
  }
}

class _KPic extends StatelessWidget {
  final String p;
  final double s;
  const _KPic(this.p, this.s);
  @override
  Widget build(BuildContext context) => KursBlock.pic(p, s);
}

/// 🧠 پەرتووکێ بگرە: ٣ پرسیارێن بلەز ژ تشتێ نوکە خواندی
class _Check extends StatefulWidget {
  final List<_Item> items;
  final Future<void> wait;
  final VoidCallback onDone;
  const _Check({required this.items, required this.wait, required this.onDone});
  @override
  State<_Check> createState() => _CheckState();
}

class _CheckState extends State<_Check> {
  late final List<(_Item, List<_Item>, bool)> qs = () {
    final a = [...widget.items]..shuffle();
    final out = <(_Item, List<_Item>, bool)>[];
    for (final (n, x) in a.take(3).indexed) {
      final o = [for (final y in a) if (y.ku != x.ku && y.de != x.de) y]..shuffle();
      out.add((x, [x, ...o.take(2)]..shuffle(), n.isOdd)); // کورد ➔ ئەلمانی، یان دەنگ ➔ رامان
    }
    return out;
  }();
  int k = 0;
  _Item? picked;

  @override
  void initState() {
    super.initState();
    Future.wait([widget.wait, Future.delayed(const Duration(milliseconds: 700))]).then((_) {
      if (mounted && k == 0 && picked == null) _voice();
    });
  }

  void _voice() {
    if (k >= qs.length) {
      _kuSay('گەلەک باشە! دا بچینە پێش.', () => mounted);
    } else if (qs[k].$3) {
      _kuSay(qs[k].$1.ku, () => mounted);
    } else {
      _say(qs[k].$1.de);
    }
  }

  Future<void> _pick(_Item o) async {
    if (picked != null) return;
    final ok = identical(o, qs[k].$1);
    setState(() => picked = o);
    ok ? Sfx.correct() : Sfx.wrong();
    await Future.delayed(const Duration(milliseconds: 350));
    if (qs[k].$3 || !ok) _say(qs[k].$1.de);
    await Future.delayed(Duration(milliseconds: ok ? 1100 : 2400));
    if (!mounted) return;
    setState(() {
      picked = null;
      k++;
    });
    _voice();
  }

  @override
  Widget build(BuildContext context) {
    if (k >= qs.length) {
      return Column(children: [
        const SizedBox(height: 26),
        const EmojiPic('👏', size: 96),
        const SizedBox(height: 10),
        Text('گەلەک باشە! دا بچینە پێش.', style: TextStyle(fontFamily: 'Sarchia', fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.green)),
      ]);
    }
    final (x, os, toDe) = qs[k];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.fg12, width: 2)),
        child: Column(children: [
          Text('${_ar(k + 1)} / ${_ar(qs.length)}', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.fg54)),
          const SizedBox(height: 8),
          if (toDe) _tx(x.ku, size: 23, align: TextAlign.center, w: FontWeight.w900) else SoundButton(size: 74, onTap: _voice),
        ]),
      ),
      const SizedBox(height: 14),
      for (final o in os)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Pressable(
            onTap: () => _pick(o),
            sound: false,
            face: picked == null
                ? AppColors.card
                : Color.alphaBlend((identical(o, x) ? AppColors.green : (identical(o, picked) ? AppColors.red : AppColors.fg12)).withValues(alpha: .2), AppColors.card),
            lip: AppColors.optionLip,
            border: picked == null ? AppColors.fg12 : (identical(o, x) ? AppColors.green : (identical(o, picked) ? AppColors.red : AppColors.fg12)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            alignment: Alignment.center,
            child: _tx(toDe ? o.de : o.ku, size: 18, align: TextAlign.center, w: FontWeight.w800),
          ),
        ),
    ]);
  }
}

/// 🎭 دیالۆگ: گوهداری ➔ تو دبیە ئێک ژ کەسان، مامۆستا یێ دی دخوینیت و ل هیڤیا تە دمینیت
class _Dialog extends StatefulWidget {
  final Map<String, dynamic> b;
  final Future<void> wait;
  final VoidCallback onDone;
  const _Dialog({required this.b, required this.wait, required this.onDone});
  @override
  State<_Dialog> createState() => _DialogState();
}

class _DialogState extends State<_Dialog> {
  late final lines = [for (final x in widget.b['lines'] as List) x as List];
  late final who = <String>{for (final x in lines) '${x[0]}'}.toList();
  int at = -1, run = 0;
  String? me; // کیژ کەسە فێرخواز
  static const _mean = '\u0000'; // ٢: رستە ب رستە دگەل رامانا کوردی
  bool get _hasKu => lines.any((x) => _kuCan('${x[2]}'));

  @override
  void initState() {
    super.initState();
    // 🔊 پێشی مامۆستا هەمی دیالۆگێ دخوینیت
    Future.wait([widget.wait, Future.delayed(const Duration(milliseconds: 1200))]).then((_) {
      if (mounted && run == 0) _play(null);
    });
  }

  @override
  void dispose() {
    run++;
    super.dispose();
  }

  Future<void> _play(String? role) async {
    final id = ++run;
    bool ok() => mounted && id == run;
    setState(() => me = role);
    for (var k = 0; k < lines.length; k++) {
      if (!ok()) return;
      setState(() => at = k);
      final de = '${lines[k][1]}', w = '${lines[k][0]}';
      if (w == role) {
        await Future.delayed(Duration(milliseconds: (1500 + de.length * 100).clamp(2200, 7500)));
      } else {
        await _say(de, gender: KursBlock.voice(who, lines[k]));
        await Future.delayed(const Duration(milliseconds: 250));
        while (ok() && VoiceService.instance.speaking.value) {
          await Future.delayed(const Duration(milliseconds: 80));
        }
        await Future.delayed(const Duration(milliseconds: 350));
        if (role == _mean && _kuCan('${lines[k][2]}')) {
          await _kuSay('${lines[k][2]}', ok);
          await Future.delayed(const Duration(milliseconds: 450));
        }
      }
    }
    if (ok()) setState(() => at = -1);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          _chip(_hasKu ? '١ 🔊 گوهداری بکە' : '🔊 گوهداری بکە', null),
          if (_hasKu) _chip('٢ 💬 دگەل رامانێ', _mean),
          for (final w in who.take(2)) _chip('${_hasKu ? '٣ ' : ''}🎭 تو \u2066$w\u2069 بە', w),
        ]),
        const SizedBox(height: 12),
        for (final (k, x) in lines.indexed)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: EdgeInsets.only(bottom: 8, right: who.indexOf('${x[0]}').isEven ? 0 : 36, left: who.indexOf('${x[0]}').isEven ? 36 : 0),
            padding: const EdgeInsets.fromLTRB(13, 8, 13, 10),
            decoration: BoxDecoration(
              color: at == k ? Color.alphaBlend((x[0] == me ? AppColors.gold : AppColors.accent).withValues(alpha: .20), AppColors.card) : AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: at == k ? (x[0] == me ? AppColors.gold : AppColors.accent) : AppColors.fg12, width: at == k ? 2.4 : 1.4),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${x[0]}${at == k && x[0] == me ? '  ·  🗣️' : ''}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.fg54)),
              Text(at == k && x[0] == me ? 'نۆرا تە: ژ پەرتووکێ بخوینە!' : '${x[1]}',
                  textDirection: at == k && x[0] == me ? TextDirection.rtl : TextDirection.ltr,
                  style: TextStyle(fontSize: 16.5, height: 1.45, fontWeight: FontWeight.w900, color: at == k && x[0] == me ? AppColors.goldText : AppColors.germanText)),
              _tx('${x[2]}', size: 14, color: AppColors.fg70),
            ]),
          ),
      ]);

  Widget _chip(String t, String? role) => Pressable(
        onTap: () => _play(role),
        sound: false,
        face: at >= 0 && me == role ? AppColors.accent.withValues(alpha: .25) : AppColors.card,
        lip: AppColors.optionLip,
        border: at >= 0 && me == role ? AppColors.accent : AppColors.fg12,
        radius: 14,
        depth: 3,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14.5)),
      );
}

// ═════════════════════════ 📋 راپۆرتا مامۆستای ═════════════════════════
class KursReportScreen extends StatelessWidget {
  final KursLesson lesson;
  final List<bool> results;
  const KursReportScreen({super.key, required this.lesson, required this.results});

  @override
  Widget build(BuildContext context) {
    final qs = lesson.quiz, ok = results.where((r) => r).length, pct = (ok * 100 / results.length).round(), pass = pct >= Kurs.pass;
    final wrong = [for (var k = 0; k < results.length && k < qs.length; k++) if (!results[k]) qs[k]];
    String right(ExamQuestion q) => q.type == QType.type || q.type == QType.order ? '${q.answer}' : q.options[(q.answer as num).toInt()];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Stack(children: [
            Column(children: [
              Expanded(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 20), children: [
                  _SayOnce(pct == 100 ? 'بێ خەلەتی! ئەز پێ سەربلندم' : (pass ? 'دەستخۆش! وانە تەمامە.' : 'خەم نینە.')),
                  if (pikoOn) Center(child: Piko(clip: pass ? PikoClip.happy : PikoClip.coach, then: pass ? PikoClip.jump : PikoClip.idle, size: 140)),
                  const SizedBox(height: 6),
                  Text('\u2066$pct%\u2069', textAlign: TextAlign.center, style: TextStyle(fontSize: 54, height: 1.15, fontWeight: FontWeight.w900, color: pass ? AppColors.green : AppColors.orange)),
                  Text('${_ar(ok)} ژ ${_ar(results.length)} دروستن', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppColors.fg70)),
                  const SizedBox(height: 10),
                  Text(
                      pct == 100
                          ? 'بێ خەلەتی! ئەز پێ سەربلندم 🏆'
                          : pass
                              ? 'دەستخۆش! وانە تەمامە. ڤان خەلەتیان د پەرتووکێ دا ب قەلەمەکێ سۆر راست بکە:'
                              : 'خەم نینە. ڤان تشتان جارەکا دی بخوینە و پاشی دیسا تاقی بکە:',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 17, height: 1.7, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  for (final q in wrong)
                    Container(
                      margin: const EdgeInsets.only(bottom: 9),
                      padding: const EdgeInsets.fromLTRB(14, 9, 10, 10),
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.red.withValues(alpha: .5), width: 1.5)),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            _tx(q.type == QType.order ? (q.prompt ?? '') : (q.type == QType.listen && q.q == '🎧' ? '🎧 ${q.audio}' : q.q), size: 14, color: AppColors.fg70),
                            _tx('✓ ${q.explain.isNotEmpty ? q.explain : right(q)}', size: 16.5, w: FontWeight.w900, color: AppColors.green),
                          ]),
                        ),
                        if (q.audio != null || !_isKu(right(q)))
                          IconButton(icon: Icon(Icons.volume_up_rounded, color: AppColors.accent, size: 28), onPressed: () => _say(q.say ?? q.audio ?? (q.explain.isNotEmpty ? q.explain : right(q)))),
                      ]),
                    ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: BigButton(
                  label: pass && lesson.gram == 0 && lesson.n < 40 ? 'باشە! وانا بهێت: ${_ar(lesson.n + 1)}' : 'باشە',
                  onPressed: () async {
                    await showKeepSheet(context); // 📲 ئەپ ل سەر شاشێ نینە؟
                    if (!context.mounted) return;
                    if (!await maybeShowStreak(context, replace: true) && context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ]),
            if (pass) const Positioned.fill(child: IgnorePointer(child: Confetti(count: 90))),
          ]),
        ),
      ),
    );
  }
}

/// 🎙️ جارەکێ ب کوردی بێژە دەمێ شاشە ڤەدبیت
class _SayOnce extends StatefulWidget {
  final String t;
  const _SayOnce(this.t);
  @override
  State<_SayOnce> createState() => _SayOnceState();
}

class _SayOnceState extends State<_SayOnce> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1300), () => _kuSay(widget.t, () => mounted));
  }

  @override
  void dispose() {
    VoiceService.instance.stopPlayback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// 📲 د Safari / Chrome دا (نە ژ سەر شاشێ): دا پێشکەفتن بەرزە نەبیت
bool get needsInstall => installGateNeeded;

/// 📲 پشتی هەر وانەیەکێ د براوزەری دا: «ASP ل سەر شاشێ دابنێ». «پاشی» ➔ دێ پشتی وانا بهێت دیسا دیار بیت.
Future<void> showKeepSheet(BuildContext context, {bool demo = false}) async {
  if (!demo && !needsInstall) return;
  final ios = platformKind == 'ios', c = Kurs.carry();
  if (ios && c.isNotEmpty) carryToHomeScreen(c); // پێشکەفتن دگەل ئەپی دچیت
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 14),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF17509F), Color(0xFF050E26)]),
          border: Border.all(color: AppColors.gold, width: 2),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset('assets/brand/logo.png', width: 74, height: 74)),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('دەستخۆش! وانە خلاس بوو 👏', style: TextStyle(fontFamily: 'Sarchia', fontSize: 21, height: 1.4, fontWeight: FontWeight.w900, color: Color(0xFFFFD97A))),
                Text('نوکە ASP ل سەر شاشا مۆبایلێ دانە', style: TextStyle(fontSize: 16, height: 1.6, fontWeight: FontWeight.w800, color: Colors.white)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          for (final (ic, t) in const [
            (Icons.verified_rounded, 'پێشکەفتنا تە بەرزە نابیت'),
            (Icons.qr_code_scanner_rounded, 'کتێبێ ژ ناڤ ئەپی ب ئێک کلیک سکان دکەی'),
            (Icons.notifications_active_rounded, 'هەر رۆژ وانا تە ل بیرا تە دئینیت'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Icon(ic, color: const Color(0xFF7BE495), size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(t, style: const TextStyle(fontSize: 15, height: 1.6, color: Color(0xFFDCE7FF)))),
              ]),
            ),
          const SizedBox(height: 8),
          BigButton(
              label: canPromptInstall ? 'دانە' : 'چاوا؟ نیشا من بدە',
              icon: canPromptInstall ? Icons.install_mobile_rounded : Icons.add_to_home_screen_rounded,
              color: AppColors.gold,
              onPressed: () async {
                // Android/Samsung: پەنجەرا دانانێ ئێکسەر؛ iPhone: رێنمایا ب وێنە
                if (canPromptInstall && await promptInstall()) {
                  if (ctx.mounted) Navigator.pop(ctx);
                  return;
                }
                if (!ctx.mounted) return;
                await Navigator.push(ctx, MaterialPageRoute(builder: (_) => const InstallGateScreen(closable: true)));
                if (ctx.mounted) Navigator.pop(ctx);
              }),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('پاشی', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFFB9C9EE)))),
        ]),
      ),
    ),
  );
}

/// 🧪 ?demo=keep
class KursKeepDemo extends StatefulWidget {
  const KursKeepDemo({super.key});
  @override
  State<KursKeepDemo> createState() => _KursKeepDemoState();
}

class _KursKeepDemoState extends State<KursKeepDemo> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => showKeepSheet(context, demo: true));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}
