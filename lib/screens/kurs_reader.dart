part of 'kurs_screen.dart';

// ═════════════════════════ 🔊 «هەمی وانێ بۆ من بخوینە» ═════════════════════════
// هەر پەیڤ، رستە، خشتە، دیالۆگ و نموونەیەک ل دویف ئێک دهێتە خواندن؛ یا نوکە رۆهن دبیت و شاشە ب خۆ دچیتە سەر.

class _Say {
  final int id; // ژمارا پارچێ د وانێ دا
  final String t;
  final String? g; // دەنگێ دیالۆگێ: f · m · f2 · m2
  final bool ku; // 🎙️ ب کوردی (دەنگێ مامۆستای)
  final bool end; // دووماهیا پەیڤەکێ یان رێزەکێ ➔ بێهنەکا درێژتر
  const _Say(this.id, this.t, [this.g, this.ku = false, this.end = false]);
  _Say get last => _Say(id, t, g, ku, true);
}

/// هەمان دەقێن kurs_texts د voice_lab/make_ai_voices.py دا (دەنگێ هەر ئێکی هەیە)
/// [talk] = شرۆڤەیێن درێژ ژی ب کوردی بخوینە (د وانا مامۆستای دا بتنێ ب داخوازێ)
List<_Say> readList(List<Map<String, dynamic>> blocks, {String? title, bool talk = true}) {
  final out = <_Say>[if (title != null) _Say(-2, _plain(title))];
  final split = RegExp(r'(?<=[.?!])(?<!\d\.) +');
  for (final (i, b) in blocks.indexed) {
    List<List<dynamic>> rows(String k) => [for (final x in b[k] as List) x as List];
    void add(Iterable<String> xs, [String? g]) {
      for (final x in xs) {
        final t = _plain(x);
        if (t.isNotEmpty && _latRe.hasMatch(t)) out.add(_Say(i, t, g));
      }
    }

    void ku(String x) {
      if (_isKu(x) && _kuCan(x)) out.add(_Say(i, _plain(x), null, true));
    }

    void close() {
      if (out.isNotEmpty) out.add(out.removeLast().last);
    }

    // پەیڤ ➔ رامانا وێ ب کوردی ➔ دیسا پەیڤ
    void word(String de, String mean) {
      add([de]);
      final n = out.length;
      ku(mean);
      if (out.length > n) {
        add([de]);
        close();
      }
    }

    void pair(Iterable<List<dynamic>> xs, String Function(List<dynamic>) de, int k) {
      for (final x in xs) {
        word(de(x), '${x[k]}');
      }
    }

    if (talk && const {'p', 'r', 'info', 'warn', 'tea'}.contains(b['k'])) ku('${b['text'] ?? ''}');
    switch (b['k']) {
      case 'h':
        ku('${b['ku'] ?? ''}');
        if (b['say'] != null) add(['${b['de']}']);
      case 'p' || 'r' || 'info' || 'warn' || 'tea':
        add([for (final x in (b['say'] as List?) ?? const []) x is List ? '${x[1]}' : '$x']);
      case 'w':
        pair(rows('items'), (x) => _base('${x[0]}'), 1);
      case 's' || 'col':
        pair(rows('items'), (x) => '${x[0]}', 1);
      case 'n' || 'v7':
        pair(rows('items'), (x) => '${x[1]}', 2);
      case 'pm':
        for (final x in rows('items')) {
          word('${x[0]}', '${x[1]}');
          word('${x[2]}', '${x[3]}');
        }
      case 'cs':
        for (final x in rows('items')) {
          word([for (final p in x[0] as List) '${p[1]}'].join(' '), '${x[1]}');
        }
      case 'clk':
        add([for (final x in rows('items')) _clk('${x[1]}')]);
      case 'abc':
        for (final x in rows('items')) {
          add(['${x[0]}']);
          word('${x[2]}', '${x[3]}');
        }
      case 'art':
        add([for (final x in rows('items')) for (final y in x[2] as List) '${y[0]}']);
      case 'listen':
        add([for (final x in b['items'] as List) '$x']);
      case 'z':
        add('${b['de']}'.split(split));
      case 'mail':
        add([for (final p in b['body'] as List) ...'$p'.split(split)]);
      case 'b':
        add([[for (final p in b['parts'] as List) '$p'.replaceAll('*', '').replaceFirst(RegExp(r'^\d+ '), '')].join(' ')]);
      case 'd':
        final who = <String>{for (final x in rows('lines')) '${x[0]}'}.toList();
        for (final x in rows('lines')) {
          add(['${x[1]}'], KursBlock.voice(who, x));
          ku('${x[2]}');
        }
      case 't':
        for (final r in rows('rows')) {
          for (final c in r) {
            if (_isKu('$c')) {
              ku('$c');
            } else if (!_noSay.hasMatch('$c')) {
              add(['$c']);
            }
          }
          if (r.any((c) => _isKu('$c') && _kuCan('$c'))) close();
        }
    }
  }
  return out;
}

// ═════════════════════════ 📥 دەنگێن وانێ ب خۆ دهێنە داگرتن ═════════════════════════
/// دەمێ وانەیەکا کتێبێ دهێتە ڤەکرن: دەنگێن وێ، پاشی یێن وانا بهێت، ل پشتێ دهێنە داگرتن.
/// service worker وان ل سەر مۆبایلێ دپارێزیت ➔ جارا دووێ (و بێ ئینتەرنێت) ئێکسەر دلەیزن.
class KursSounds {
  KursSounds._();
  static int _run = 0;
  static final _kept = <String>{};

  static Set<String> of(KursLesson l) {
    final v = VoiceService.instance, lang = Kurs.book.lang, out = <String>{};
    void say(String? t, [String? g]) {
      if (t != null) out.addAll(v.filesOf(_plain(t), lang, g));
    }

    for (final s in readList(l.blocks, title: l.say ? l.de : null)) {
      if (!s.ku) say(s.t, s.g);
    }
    for (final q in l.quiz) {
      final a = q.answer;
      say(q.audio);
      say(q.say);
      say(q.explain);
      say(a is int && a >= 0 && a < q.options.length ? q.options[a] : a is String ? a : null);
    }
    // 🎙️ مامۆستا ب کوردی (بتنێ وانەیێن تەمام)
    if (l.gram == 0 && l.n <= (_kuReady[Kurs.book.id] ?? 0) && _ui == AppLanguage.badini && v.kuOn) {
      void ku(Object? x) {
        final f = x is String ? v.kuFile(_plain(x)) : null;
        if (f != null) out.add(f);
        if (x is List) x.forEach(ku);
        if (x is Map) x.values.forEach(ku);
      }

      [_kuTitle(l), l.goal, l.blocks].forEach(ku);
    }
    return out;
  }

  static Future<void> fetch(KursLesson l) async {
    if (!kIsWeb) return; // د ئەپا ستۆری دا دەنگ د ناڤ ئەپی دا نە
    final me = ++_run, v = VoiceService.instance, lock = Kurs.book.lock;
    await v.init();
    await Future.delayed(const Duration(milliseconds: 2500)); // پێشی لاپەڕ و دەنگێ ئێکێ
    if (me != _run) return;
    final next = l.gram > 0 ? null : Kurs.find(l.n + 1);
    final files = {
      ...of(l),
      if (next != null && Books.free(lock, next.n)) ...of(next),
    }.difference(_kept).toList();
    var i = 0, bad = 0;
    Future<void> worker() async {
      while (me == _run && i < files.length && bad < 6) {
        final f = files[i++];
        await v.keep(f) ? _kept.add(f) : bad++;
      }
    }

    await Future.wait([for (var k = 0; k < 3; k++) worker()]);
  }
}

/// ل سەر تشتەکی هاتە کلیککرن: خواندنا بەردەوام رادوەستیت و ئەو بتنێ دهێتە خواندن
Future<void> _tap(String t, {String? gender}) {
  KursReader.active?.pause();
  return _say(t, gender: gender);
}

class KursReader extends ChangeNotifier {
  final List<_Say> all;
  KursReader(this.all);

  static final now = ValueNotifier<_Say?>(null);
  static KursReader? active;

  int k = 0, _run = 0;
  bool playing = false, started = false, open = false, done = false, slow = false, _dead = false;

  /// نێزیکی چەند خولەک
  int get minutes => (all.fold<double>(0, (a, s) => a + 1.4 + s.t.length * .078) / 60).ceil();

  Future<void> play([int? at]) async {
    if (all.isEmpty || _dead) return;
    final me = ++_run;
    if (at != null) {
      k = at.clamp(0, all.length - 1);
    } else if (done) {
      k = 0;
    }
    final first = !open;
    active = this;
    playing = started = open = true;
    done = false;
    notifyListeners();
    if (first) await Future.delayed(const Duration(milliseconds: 120)); // پارچێن ل خوارێ بهێنە ئاڤاکرن
    final v = VoiceService.instance;
    bool ok() => me == _run && !_dead;
    while (ok()) {
      final s = all[k];
      now.value = s;
      notifyListeners();
      if (k + 1 < all.length && !all[k + 1].ku) v.preload(all[k + 1].t, Kurs.book.lang, gender: all[k + 1].g);
      await (s.ku ? v.speakKu(s.t) : _say(s.t, rate: slow ? .7 : 1, gender: s.g));
      await Future.delayed(const Duration(milliseconds: 150));
      while (ok() && v.speaking.value) {
        await Future.delayed(const Duration(milliseconds: 60));
      }
      if (!ok()) return;
      await Future.delayed(Duration(milliseconds: (slow ? 900 : 480) + (s.end ? 650 : 0)));
      if (!ok()) return;
      if (k + 1 >= all.length) {
        done = true;
        pause();
        return;
      }
      k++;
    }
  }

  void pause() {
    _run++;
    playing = false;
    if (identical(active, this)) {
      active = null;
      now.value = null;
      VoiceService.instance.stopPlayback();
    }
    if (!_dead) notifyListeners();
  }

  void toggle() => playing ? pause() : play();
  void jump(int d) => play(k + d);

  void setSlow(bool on) {
    slow = on;
    playing ? play(k) : notifyListeners();
  }

  void close() {
    if (!open) return;
    open = false;
    pause();
  }

  @override
  void dispose() {
    _dead = true;
    pause();
    super.dispose();
  }
}

/// 🔊 کارتا مەزن ل سەرێ وانێ
class ReadAllCard extends StatelessWidget {
  final KursReader r;
  const ReadAllCard(this.r, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Pressable(
          onTap: () => r.play(r.done ? 0 : null),
          sound: false,
          gloss: true,
          face: AppColors.accent,
          lip: lipOf(AppColors.accent),
          radius: 20,
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
          child: Row(children: [
            const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 46),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(r.k > 0 && !r.done ? 'بەردەوام بە ل خواندنێ' : 'هەمی وانێ بۆ من بخوینە',
                    style: const TextStyle(fontFamily: 'Sarchia', fontSize: 20, height: 1.4, fontWeight: FontWeight.w900, color: Colors.white)),
                Text('${_ar(r.all.length)} پەیڤ و رستە · نێزیکی ${_ar(r.minutes)} خولەک', style: const TextStyle(fontSize: 13.5, height: 1.5, fontWeight: FontWeight.w700, color: Color(0xE6FFFFFF))),
              ]),
            ),
          ]),
        ),
      );
}

/// ⏯️ پەنێلا خواندنێ ل خوارێ
class ReadBar extends StatelessWidget {
  final KursReader r;
  final bool closable;
  const ReadBar(this.r, {super.key, this.closable = true});

  Widget _b(IconData ic, VoidCallback f, {bool on = false, bool big = false}) => Pressable(
        onTap: f,
        sound: false,
        face: big ? AppColors.accent : (on ? Color.alphaBlend(AppColors.gold.withValues(alpha: .28), AppColors.card) : AppColors.card),
        lip: big ? lipOf(AppColors.accent) : AppColors.optionLip,
        border: big ? null : (on ? AppColors.gold : AppColors.fg12),
        depth: 3,
        radius: 15,
        padding: EdgeInsets.all(big ? 11 : 9),
        child: Icon(ic, size: big ? 28 : 23, color: big ? Colors.white : (on ? AppColors.goldText : AppColors.fg70)),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
        decoration: BoxDecoration(color: AppColors.card, border: Border(top: BorderSide(color: AppColors.accent.withValues(alpha: .5), width: 1.6))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(value: r.all.isEmpty ? 0 : (r.done ? 1 : r.k / r.all.length), minHeight: 6, color: AppColors.gold, backgroundColor: AppColors.fg12),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              _b(Icons.skip_previous_rounded, () => r.jump(-1)),
              const SizedBox(width: 8),
              _b(r.playing ? Icons.pause_rounded : (r.done ? Icons.replay_rounded : Icons.play_arrow_rounded), r.toggle, big: true),
              const SizedBox(width: 8),
              _b(Icons.skip_next_rounded, () => r.jump(1)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(r.done ? 'تەمام ✓' : (r.playing ? 'ئەز دخوینم · ${_ar(r.k + 1)} / ${_ar(r.all.length)}' : '${_ar(r.k + 1)} / ${_ar(r.all.length)}'),
                    maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.fg70)),
              ),
              _b(Icons.slow_motion_video_rounded, () => r.setSlow(!r.slow), on: r.slow),
              if (closable) ...[const SizedBox(width: 8), _b(Icons.close_rounded, r.close)],
            ]),
          ),
        ]),
      );
}

/// ✨ تشتێ نوکە دهێتە خواندن رۆهن دبیت و دهێتە بەر چاڤان
class _Lit extends StatefulWidget {
  final int id;
  final String t;
  final double r;
  final Widget child;
  const _Lit({required this.id, required this.t, required this.child, this.r = 16});
  @override
  State<_Lit> createState() => _LitState();
}

mixin _Listen<T extends StatefulWidget> on State<T> {
  bool on = false;
  bool hit(_Say s);

  void _f() {
    final n = KursReader.now.value, v = n != null && hit(n);
    if (v) _show();
    if (v != on) setState(() => on = v);
  }

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Scrollable.maybeOf(context) != null) {
          Scrollable.ensureVisible(context, alignment: .42, duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
        }
      });

  @override
  void initState() {
    super.initState();
    KursReader.now.addListener(_f);
    final n = KursReader.now.value;
    on = n != null && hit(n);
    if (on) _show();
  }

  @override
  void dispose() {
    KursReader.now.removeListener(_f);
    super.dispose();
  }
}

class _LitState extends State<_Lit> with _Listen {
  @override
  bool hit(_Say s) => s.id == widget.id && s.t == widget.t;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: on
            ? BoxDecoration(color: AppColors.gold.withValues(alpha: .20), borderRadius: BorderRadius.circular(widget.r), border: Border.all(color: AppColors.gold, width: 2.4))
            : const BoxDecoration(),
        child: widget.child,
      );
}

/// 📖 شرۆڤە ب کوردی: هەر نموونەیەکا بیانی تێدا ب کلیکەکێ دهێتە خواندن
class _SayText extends StatefulWidget {
  final String s;

  /// نڤیسین ➔ خواندن («the: by bus» ➔ «by bus»)
  final Map<String, String> says;
  final int id;
  final double size, h;
  const _SayText(this.s, {required this.says, required this.id, required this.size, required this.h});
  @override
  State<_SayText> createState() => _SayTextState();
}

class _SayTextState extends State<_SayText> with _Listen {
  final _taps = <String, TapGestureRecognizer>{};
  String cur = '';

  @override
  bool hit(_Say s) {
    final v = s.id == widget.id && widget.says.containsValue(s.t), c = v ? s.t : '';
    if (c != cur) {
      cur = c;
      if (on && v) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
    }
    return v;
  }

  @override
  void dispose() {
    for (final r in _taps.values) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var bold = false;
    void put(String part, String? phrase) {
      final ps = part.split('**');
      for (var i = 0; i < ps.length; i++) {
        if (i > 0) bold = !bold;
        if (ps[i].isEmpty) continue;
        final lit = phrase != null && on && phrase == cur;
        spans.add(TextSpan(
          text: ps[i],
          recognizer: phrase == null ? null : _taps[phrase] ??= (TapGestureRecognizer()..onTap = () => _tap(phrase)),
          style: TextStyle(
            fontWeight: bold ? FontWeight.w900 : (phrase != null ? FontWeight.w700 : null),
            color: bold ? AppColors.goldText : (phrase != null ? AppColors.germanText : null),
            backgroundColor: lit ? AppColors.gold.withValues(alpha: .38) : null,
            decoration: phrase != null ? TextDecoration.underline : null,
            decorationStyle: TextDecorationStyle.dotted,
            decorationColor: AppColors.accent.withValues(alpha: .7),
          ),
        ));
      }
    }

    final whole = _plain(widget.s);
    if (widget.says[whole] case final p?) {
      put(widget.s, p);
    } else {
      var i = 0;
      for (final m in RegExp('\u2066([^\u2069]*)\u2069').allMatches(widget.s)) {
        put(widget.s.substring(i, m.start), null);
        put(m[0]!, widget.says[_plain(m[1]!)]);
        i = m.end;
      }
      put(widget.s.substring(i), null);
    }
    return Text.rich(TextSpan(children: spans), textDirection: _isKu(widget.s) ? TextDirection.rtl : TextDirection.ltr, style: TextStyle(fontSize: widget.size, height: widget.h, color: AppColors.fg));
  }
}
