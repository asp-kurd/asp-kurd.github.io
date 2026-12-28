part of 'kurs_screen.dart';

/// ✉️ ئیمەیل بۆ ئەزموونێ: ئەرک ب ٣ خالان ➔ قوتابی دنڤیسیت ➔ نموونە ب رەنگێن خالان، و خۆ دپشکنیت.

/// QR ➔ وانە (١–٤٠) یان بەشێ ئیمەیلان (٤١)
Widget kursPage(int n, {WidgetBuilder? exit, bool quiz = false}) => n == Kurs.mailN ? KursMailScreen(exit: exit) : KursLessonScreen(n: n, exit: exit, quiz: quiz);

/// رەنگێن خالان (هەمان رەنگ د پەرتووکێ دا: mails.py)، روونتر بۆ پشتەکا تاری
Color _pc(int i) {
  final dark = AppColors.dark;
  return switch (i) {
    1 => dark ? const Color(0xFF4CC3E6) : const Color(0xFF0E7C9C),
    2 => dark ? const Color(0xFFC59BFF) : const Color(0xFF7A3CC8),
    3 => dark ? const Color(0xFFFF9A57) : const Color(0xFFD9560B),
    _ => AppColors.fg,
  };
}

final _sentRe = RegExp(r'(?<=[.?!])(?<!\d\.) +');

class KursMailScreen extends StatefulWidget {
  final WidgetBuilder? exit;
  const KursMailScreen({super.key, this.exit});
  @override
  State<KursMailScreen> createState() => _KursMailScreenState();
}

class _KursMailScreenState extends State<KursMailScreen> {
  @override
  void initState() {
    super.initState();
    Kurs.fitOwned();
    Kurs.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _close() => widget.exit != null ? Navigator.pushReplacement(context, MaterialPageRoute(builder: widget.exit!)) : Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final ms = Kurs.mails;
    return Directionality(
      textDirection: _ui.direction,
      child: Scaffold(
        appBar: AppBar(
            leading: IconButton(onPressed: _close, icon: Icon(widget.exit != null ? Icons.close_rounded : Icons.arrow_back_rounded)),
            title: Text(tr(_ui, 'ئیمەیل · ${Kurs.book.level}', 'E-Mails · ${Kurs.book.level}', 'E-mails · ${Kurs.book.level}'), style: const TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900))),
        body: ms.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 40), children: [
                if (!Books.open(Kurs.book.lock) || (widget.exit != null && !Backend.instance.registered))
                  BuyCard(n: Kurs.mailN, exit: widget.exit, slim: Books.open(Kurs.book.lock)),
                Text(
                    tr(_ui, 'د ئەزموونێ دا هەر ئەرکەک سێ خال هەنە. ل ڤێرێ هەر خالەک ب رەنگەکیە، و د نموونەیێ دا دبینی کیژ رستە بەرسڤا کیژ خالێیە.',
                        'Jede Prüfungsaufgabe hat drei Punkte. Jeder Punkt hat hier eine Farbe, und die Lösung zeigt dir, welcher Satz zu welchem Punkt gehört.',
                        'Every exam task has three points. Each point has a colour, and the model answer shows which sentence answers which point.'),
                    style: TextStyle(fontSize: 15, height: 1.7, color: AppColors.fg70)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (var k = 1; k <= 3; k++)
                    Container(
                        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: _pc(k), width: 1.6)),
                        child: Text(tr(_ui, 'خالا ${_ar(k)}', 'Punkt $k', 'Point $k'), style: TextStyle(color: _pc(k), fontWeight: FontWeight.w900, fontSize: 14))),
                ]),
                const SizedBox(height: 16),
                for (final (i, m) in ms.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Pressable(
                      onTap: () async {
                        if (!bookGate(context, Books.open(Kurs.book.lock) || i < 2)) return;
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => KursMailTask(i: i)));
                        if (mounted) setState(() {});
                      },
                      face: AppColors.card,
                      lip: AppColors.optionLip,
                      border: Kurs.mailDone(i) ? AppColors.green : AppColors.fg12,
                      radius: 18,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(children: [
                        EmojiPic(m.emoji, size: 40),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(m.ku, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.4)),
                            Text(m.title, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, color: AppColors.fg60)),
                          ]),
                        ),
                        if (!Books.open(Kurs.book.lock) && i >= 2)
                          const BookLock()
                        else if (Kurs.mailDone(i))
                          Icon(Icons.check_circle_rounded, color: AppColors.green, size: 27)
                        else if (Kurs.draft(i).isNotEmpty)
                          Icon(Icons.edit_note_rounded, color: AppColors.goldText, size: 28),
                      ]),
                    ),
                  ),
              ]),
      ),
    );
  }
}

class KursMailTask extends StatefulWidget {
  final int i;
  final bool demo;
  const KursMailTask({super.key, required this.i, this.demo = false});
  @override
  State<KursMailTask> createState() => _KursMailTaskState();
}

/// ✍️ تێکست ب رەنگێن خەلەتیان: سۆر = خەلەت، پرتەقالی = «دروستە، بەلێ …»
class _MarkCtrl extends TextEditingController {
  _MarkCtrl({super.text});
  List<Finding> marks = const [];
  int? on; // خەلەتیا هەلبژارتی

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final t = text, ms = [for (final f in marks) if (f.s >= 0 && f.e <= t.length && f.e > f.s) f];
    if (ms.isEmpty) return TextSpan(text: t, style: style);
    final out = <TextSpan>[];
    var p = 0;
    for (final f in ms) {
      if (f.s < p) continue;
      if (f.s > p) out.add(TextSpan(text: t.substring(p, f.s)));
      final c = f.soft ? AppColors.orange : AppColors.red;
      out.add(TextSpan(
          text: t.substring(f.s, f.e),
          style: TextStyle(backgroundColor: c.withValues(alpha: on == f.s ? .38 : .15), decoration: TextDecoration.underline, decorationColor: c, decorationStyle: TextDecorationStyle.wavy, decorationThickness: 1.6)));
      p = f.e;
    }
    if (p < t.length) out.add(TextSpan(text: t.substring(p)));
    return TextSpan(style: style, children: out);
  }
}

class _KursMailTaskState extends State<KursMailTask> {
  late final KursMail m = Kurs.mails[widget.i];
  late final c = _MarkCtrl(text: Kurs.draft(widget.i));
  final _sc = ScrollController();
  final _resKey = GlobalKey(), _boxKey = GlobalKey();
  bool show = false, ku = true, busy = false, cheer = false;
  int _run = 0;

  /// ئەنجامێ راستکرنێ (null = هێشتا نەهاتییە پشکنین)
  List<Finding>? found;

  /// چەند جاران هەمان خەلەتی پشتی دوگمەیێ مایە: ١ = «دیسا هەول بدە»، ٢+ = راستکرن دیار دبیت
  String _snap = ''; // تێکستێ دەمێ پشکنینێ (جه ل دویف وی نە)
  final Map<String, int> _tries = {};
  final Set<String> _open = {};
  int _fixed = 0;
  Timer? _live;

  bool get _german => !Kurs.book.en;
  bool? get _uk => _german ? null : Kurs.edition == 'uk';

  /// هندی پەیڤێن د ئەزموونێ دا دهێنە داخوازکرن
  int get target => switch (Kurs.book.level) { 'A1' => 25, 'A2' => m.words < 38 ? 20 : 30, _ => m.words < 70 ? 40 : 80 };
  int get words => c.text.trim().isEmpty ? 0 : c.text.trim().split(RegExp(r'\s+')).length;

  /// گۆتار و چیرۆک سلاڤ و دووماهی نینن
  bool get isMail => m.bye.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      final q = Uri.base.queryParameters['m'] ?? '1';
      c.text = _en
          ? 'Hi Dilin,\nhow are you? I recieve you message yesterday. I can to come on saturday, but my brother have no time. I will bring a apple cake.\nBest wishes\nPoya'
          : 'Liebe Dilin,\nwie geht es dich? Ich habe gestern nach Duhok gefahren. Morgen ich komme zu dir, weil ich habe Zeit. Ich bringe ein kuchen mit\nViele Grüßen\nPoya';
      if (q == '3') {
        c.text = _en
            ? 'Hi Dilin,\nI hear you sick. Why your brother not tell me? I come tomorrow and I bring nice flower for you. What you need?\nBest wish\nPoya'
            : 'Liebe Dilin,\nIch höre du krank bist, warum dein Bruder sagt nicht mich? Ich komme morgen für dich um zwanzig Uhr. Ich bringe schön Blume.\nViele Großer\nPoya';
      }
      if (q == '0') {
        show = true;
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await _check();
          if (q == '2' || q == '3') await _check();
        });
      }
    }
  }

  @override
  void dispose() {
    _run++;
    _live?.cancel();
    VoiceService.instance.stopPlayback();
    _sc.dispose();
    c.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    final r = ++_run;
    for (final s in [m.hi, for (final b in m.body) ...b.$2.split(_sentRe), if (m.bye.isNotEmpty) m.bye]) {
      if (r != _run || !mounted) return;
      await _say(s);
    }
  }

  // ───────────────────────── ✅ راستکرن ─────────────────────────

  /// ناسناما خەلەتیێ (نە ب جه، دا پشتی نڤیسینێ ژی بهێتە نیاسین)
  String _id(Finding f) => '${f.k}|${f.s < 0 ? f.a.join() : _snap.substring(f.s, f.e)}';
  bool _shown(Finding f) => f.soft || (_tries[_id(f)] ?? 0) >= 2 || _open.contains(_id(f));

  List<Finding> _review(String t) => WriteCheck.review(m, t, german: _german, target: target, uk: _uk, ku: _ui == AppLanguage.badini);

  Future<void> _check() async {
    FocusScope.of(context).unfocus();
    if (c.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(_ui, 'پێشی ئیمەیلا خۆ بنڤیسە.', 'Schreib zuerst deine E-Mail.', 'Write your e-mail first.'))));
      return;
    }
    setState(() => busy = true);
    try {
      await WriteCheck.load(_german);
    } catch (_) {
      if (mounted) {
        setState(() => busy = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(_ui, 'ئینتەرنێت لاوازە. جارەکا دی تاقی بکە.', 'Schwaches Internet. Versuch es noch einmal.', 'Weak connection. Try again.'))));
      }
      return;
    }
    if (!mounted) return;
    _snap = c.text;
    final r = _review(_snap), ids = {for (final f in r) _id(f)};
    _tries.removeWhere((k, _) => !ids.contains(k));
    for (final k in ids) {
      _tries[k] = (_tries[k] ?? 0) + 1;
    }
    _set(r);
    setState(() => busy = false);
    r.any((f) => !f.soft) ? Sfx.wrong() : Sfx.correct();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final x = _resKey.currentContext;
      if (x != null && x.mounted) Scrollable.ensureVisible(x, duration: const Duration(milliseconds: 450), curve: Curves.easeOutCubic, alignment: .06);
    });
  }

  void _set(List<Finding> r, {bool mine = true}) {
    _snap = c.text;
    final was = found;
    if (was != null) {
      final now = {for (final f in r) f.k};
      final gone = [for (final f in was) if (!f.soft && !now.contains(f.k)) f].length;
      if (mine) _fixed += gone;
      if (gone > 0 && r.length < was.length) Sfx.star();
    }
    c
      ..marks = r
      ..on = null;
    setState(() {
      found = r;
      if (r.where((f) => !f.soft).isEmpty) _win();
    });
  }

  /// چ خەلەتی نەمان ➔ تەمام + خەلات (جارا ئێکێ)
  void _win() {
    if (cheer) return;
    cheer = true;
    final first = !Kurs.mailDone(widget.i);
    if (widget.demo || !first || (found ?? const []).any((f) => f.k == 'point' || f.k == 'short' || f.k == 'unklar' || f.k == 'noverb')) return;
    Kurs.setMailDone(widget.i);
    ProgressService.instance.earn(15);
    payLesson(Cfg.i('lesson_dinar') * m.points.length);
    showXpPop(context, 15);
  }

  void _typed(String t) {
    Kurs.setDraft(widget.i, t);
    cheer = false;
    if (found != null) {
      c.marks = const []; // جه گوهۆڕین ➔ پشتی پیچەکێ ژ نوو
      _live?.cancel();
      _live = Timer(const Duration(milliseconds: 700), () {
        if (mounted && c.text.trim().isNotEmpty && !c.value.composing.isValid) _set(_review(c.text));
      });
    }
    setState(() {});
  }

  void _apply(Finding f) {
    if (c.text != _snap) return; // ل هیڤیا پشکنینا نوو
    _put(WriteCheck.apply(_snap, f));
  }

  void _put(String t) {
    c.text = t;
    Kurs.setDraft(widget.i, t);
    _set(_review(t), mine: false);
  }

  void _find(Finding f) {
    if (f.s < 0) return;
    setState(() => c.on = f.s);
    final x = _boxKey.currentContext;
    if (x != null) Scrollable.ensureVisible(x, duration: const Duration(milliseconds: 380), alignment: .1);
  }

  /// ⓘ شلوڤەکرن: بۆچی وەسایە؟
  void _why(Finding f) {
    final old = f.s < 0 ? '' : _snap.substring(f.s, f.e);
    final (t, b) = explain(f, german: _german, ui: _ui, old: old);
    if (!f.soft && f.fix != null) setState(() => _open.add(_id(f)));
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (x) => Directionality(
        textDirection: _ui.direction,
        child: Container(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.paddingOf(x).bottom),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: AppColors.fg12, borderRadius: BorderRadius.circular(3)))),
            const SizedBox(height: 14),
            Row(children: [
              if (pikoOn) const Piko(clip: PikoClip.talk, size: 84, shadow: false) else Icon(Icons.info_rounded, size: 50, color: AppColors.accent),
              const SizedBox(width: 38),
              Expanded(child: _tx(t, size: 21, w: FontWeight.w900, color: AppColors.goldText, h: 1.4)),
            ]),
            const SizedBox(height: 12),
            if (old.trim().isNotEmpty && f.fix != null)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: Center(child: _change(old, f.fix!, f.soft, 18))),
            _tx(b, size: 16.5, h: 1.8, color: AppColors.fg),
            const SizedBox(height: 16),
            BigButton(label: tr(_ui, 'تێگەهشتم', 'Verstanden', 'Got it'), onPressed: () => Navigator.pop(x)),
          ]),
        ),
      ),
    );
  }

  Widget _change(String old, String fix, bool soft, double size) => Wrap(textDirection: TextDirection.ltr, crossAxisAlignment: WrapCrossAlignment.center, alignment: WrapAlignment.center, spacing: 8, runSpacing: 4, children: [
        Text(old.trim(), textDirection: TextDirection.ltr, style: TextStyle(fontSize: size, height: 1.4, fontWeight: FontWeight.w700, color: soft ? AppColors.orange : AppColors.red, decoration: TextDecoration.lineThrough, decorationThickness: 2)),
        Icon(Icons.arrow_forward_rounded, size: size + 2, color: AppColors.fg38, textDirection: TextDirection.ltr),
        Text(fix.trim().isEmpty ? '×' : fix.trim(), textDirection: TextDirection.ltr, style: TextStyle(fontSize: size, height: 1.4, fontWeight: FontWeight.w900, color: AppColors.green)),
      ]);

  /// چەند پەیڤ ل دۆر خەلەتیێ: «… ich [komme] morgen …»
  Widget _around(Finding f) {
    final t = _snap;
    var a = f.s, b = f.e;
    for (var k = 0; k < 2 && a > 0; k++) {
      a = t.lastIndexOf(RegExp(r'\s'), (a - 2).clamp(0, t.length)) + 1;
    }
    for (var k = 0; k < 2 && b < t.length; k++) {
      final n = t.indexOf(RegExp(r'\s'), (b + 1).clamp(0, t.length));
      b = n < 0 ? t.length : n;
    }
    final col = f.soft ? AppColors.orange : AppColors.red;
    String cl(String s) => s.replaceAll('\n', ' ');
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: '${a > 0 ? '… ' : ''}${cl(t.substring(a, f.s))}'),
        TextSpan(text: cl(t.substring(f.s, f.e)), style: TextStyle(color: col, fontWeight: FontWeight.w900, backgroundColor: col.withValues(alpha: .14))),
        TextSpan(text: '${cl(t.substring(f.e, b))}${b < t.length ? ' …' : ''}'),
      ]),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      style: TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.fg),
    );
  }

  Widget _pill(String t, Color col, VoidCallback onTap, {IconData? icon, bool fill = false}) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(color: fill ? col : col.withValues(alpha: .12), borderRadius: BorderRadius.circular(14), border: Border.all(color: col.withValues(alpha: .6), width: 1.3)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 18, color: fill ? Colors.white : col), const SizedBox(width: 6)],
            Text(t, style: TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w900, color: fill ? Colors.white : col)),
          ]),
        ),
      );

  Widget _card(Finding f) {
    final open = _shown(f), col = f.soft ? AppColors.orange : AppColors.red;
    final old = f.s < 0 ? '' : _snap.substring(f.s, f.e);
    final (title, body) = explain(f, german: _german, ui: _ui, old: old);
    final info = f.s < 0 && f.fix == null; // خال، درێژی، ناڤ
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(14, 11, 8, 13),
      decoration: BoxDecoration(color: AppColors.cardAlt, borderRadius: BorderRadius.circular(18), border: Border.all(color: col.withValues(alpha: .5), width: 1.6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Expanded(
            child: Text(
              f.soft
                  ? (info || f.fix == null ? title : tr(_ui, 'دروستە، بەلێ دروستتر:', 'Richtig, aber besser:', 'Right, but better:'))
                  : open
                      ? tr(_ui, 'راستکرن', 'Korrektur', 'Correction')
                      : tr(_ui, 'خەلەتیەک ل ڤێرێ هەیە. دیسا هەول بدە!', 'Hier stimmt etwas nicht. Versuch es noch einmal!', 'Something is wrong here. Try again!'),
              style: TextStyle(fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w900, color: col),
            ),
          ),
          Semantics(
            button: true,
            label: tr(_ui, 'بۆچی؟', 'Warum?', 'Why?'),
            child: InkResponse(onTap: () => _why(f), radius: 24, child: Padding(padding: const EdgeInsets.all(5), child: Icon(Icons.info_outline_rounded, size: 27, color: AppColors.accent))),
          ),
        ]),
        const SizedBox(height: 4),
        if (info)
          Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: _tx(body, size: 14.5, h: 1.65, color: AppColors.fg70))
        else if (f.s < 0) ...[
          _tx(title, size: 15.5, w: FontWeight.w800),
          if (open) Text(f.fix!, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w900, color: AppColors.green)),
        ] else if (!open)
          InkWell(onTap: () => _find(f), child: _around(f))
        else if (f.fix != null)
          InkWell(onTap: () => _find(f), child: Align(alignment: Alignment.centerLeft, child: _change(old, f.fix!, f.soft, 17)))
        else ...[
          InkWell(onTap: () => _find(f), child: _around(f)),
          const SizedBox(height: 4),
          _tx(body, size: 14.5, h: 1.65, color: AppColors.fg70),
        ],
        if (f.fix != null) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (open)
              _pill(tr(_ui, 'راست بکە', 'Übernehmen', 'Fix it'), AppColors.green, () => _apply(f), icon: Icons.check_rounded, fill: true)
            else
              _pill(tr(_ui, 'نزانم، بۆ من راست بکە', 'Ich weiß es nicht', 'I don’t know, fix it'), AppColors.fg60, () => setState(() => _open.add(_id(f))), icon: Icons.lightbulb_rounded),
          ]),
        ],
      ]),
    );
  }

  /// 🧾 ئەنجام: پیکۆ + هژمار + خال + کارت
  Widget _result() {
    final r = found!, err = [for (final f in r) if (!f.soft) f], soft = [for (final f in r) if (f.soft) f];
    final miss = {for (final f in r) if (f.k == 'point') int.parse(f.a[1])};
    final ok = err.isEmpty, all = ok && soft.isEmpty;
    // رستێن مە باش تێنەگەهشتین: ناشێین بێژین «دروستە»
    final dim = [for (final f in soft) if (f.k == 'unklar' || f.k == 'noverb') f].length;
    String n(int x) => _ui == AppLanguage.badini ? _ar(x) : '$x';
    return _box(
        KeyedSubtree(
          key: _resKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              if (pikoOn)
                Padding(padding: const EdgeInsets.only(top: 6), child: Piko(key: ValueKey('mp$ok'), clip: ok ? PikoClip.happy : PikoClip.think, size: 92, shadow: false))
              else
                Icon(ok ? Icons.verified_rounded : Icons.edit_note_rounded, size: 60, color: ok ? AppColors.green : AppColors.orange),
              const SizedBox(width: 30),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                      all
                          ? tr(_ui, 'نایاب! مە چ خەلەتی نەدیتن', 'Super! Keine Fehler gefunden', 'Great! No mistakes found')
                          : ok && dim > 0
                              ? tr(_ui, '${n(dim)} رستە بۆ مە نە یا دیارە', '$dim ${dim == 1 ? 'Satz ist' : 'Sätze sind'} nicht klar', '$dim ${dim == 1 ? 'sentence is' : 'sentences are'} not clear')
                          : ok
                              ? tr(_ui, 'دروستە! تنێ ${n(soft.length)} پێشنیار هەنە', 'Richtig! Nur ${soft.length} Tipps', 'Correct! Just ${soft.length} tips')
                              : tr(_ui, '${n(err.length)} خەلەتی هەنە', '${err.length} ${err.length == 1 ? 'Fehler' : 'Fehler'}', '${err.length} ${err.length == 1 ? 'mistake' : 'mistakes'}'),
                      style: TextStyle(fontFamily: 'Sarchia', fontSize: 20, height: 1.45, fontWeight: FontWeight.w900, color: ok ? AppColors.green : AppColors.fg)),
                  Text(
                      ok && dim > 0
                          ? tr(_ui, 'وێ رستێ کورتتر بنڤیسە، پاشی بەراوردی نموونەیێ بکە.', 'Schreib den Satz kürzer und vergleich dann mit der Lösung.', 'Write it shorter, then compare it with the model.')
                          : ok
                          ? tr(_ui, 'نوکە بەراوردی نموونەیێ بکە.', 'Vergleich jetzt mit der Lösung.', 'Now compare it with the model.')
                          : _fixed > 0
                              ? tr(_ui, 'تە ${n(_fixed)} ب خۆ راست کرن. بەردەوام بە!', 'Du hast $_fixed selbst korrigiert. Weiter so!', 'You fixed $_fixed yourself. Keep going!')
                              : tr(_ui, 'پێشی ب خۆ هەول بدە. ئەگەر نەزانی، ئەز دێ راست کەم.', 'Versuch es zuerst selbst. Ich helfe dir, wenn du nicht weiterkommst.', 'Try it yourself first. I will help if you get stuck.'),
                      style: TextStyle(fontSize: 14, height: 1.6, color: AppColors.fg60)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              for (var k = 1; k <= m.points.length; k++)
                Expanded(
                  child: Container(
                    margin: EdgeInsetsDirectional.only(end: k < m.points.length ? 7 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(color: _pc(k).withValues(alpha: miss.contains(k) ? .05 : .15), borderRadius: BorderRadius.circular(13), border: Border.all(color: _pc(k).withValues(alpha: miss.contains(k) ? .3 : .8), width: 1.4)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(miss.contains(k) ? Icons.help_outline_rounded : Icons.check_circle_rounded, size: 18, color: _pc(k)),
                      const SizedBox(width: 5),
                      Text(tr(_ui, 'خالا ${n(k)}', 'Punkt $k', 'Point $k'), style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: _pc(k))),
                    ]),
                  ),
                ),
            ]),
            const SizedBox(height: 14),
            for (final f in err) _card(f),
            if (err.any((f) => _shown(f) && f.fix != null) && err.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _pill(tr(_ui, 'هەمییان بۆ من راست بکە', 'Alles korrigieren', 'Fix everything'), AppColors.green, () => _put(WriteCheck.fixAll(c.text, _review)), icon: Icons.auto_fix_high_rounded),
              ),
            for (final f in soft) _card(f),
            Text(
                tr(_ui, 'ئەڤ راستکرنە ئۆتۆماتیکە: پترییا خەلەتیێن بەربەلاڤ دبینیت، بەلێ دبیت هندەک نەهێنە دیتن.', 'Die Korrektur ist automatisch: Sie findet die häufigsten Fehler, aber vielleicht nicht alle.',
                    'This check is automatic: it finds the most common mistakes, but maybe not every one.'),
                style: TextStyle(fontSize: 12.5, height: 1.6, color: AppColors.fg38)),
          ]),
        ),
        border: ok ? AppColors.green : AppColors.orange);
  }

  Widget _box(Widget child, {Color? border, Key? key}) => Container(
      key: key,
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: border ?? AppColors.fg12, width: 1.6)),
      child: child);

  Widget _h(String t, {Widget? end}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(child: Text(t, style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldText))),
        if (end != null) end,
      ]));

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: _ui.direction,
        child: Scaffold(
          appBar: AppBar(title: Text(_ui == AppLanguage.badini ? m.ku : m.title, style: const TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900, fontSize: 20))),
          body: ListView(controller: _sc, padding: const EdgeInsets.fromLTRB(16, 6, 16, 40), children: [
            _box(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _h(tr(_ui, 'ئەرک', 'Aufgabe', 'Task'),
                  end: TextButton(onPressed: () => setState(() => ku = !ku), child: Text(ku ? tr(_ui, 'کوردی ڤەشێرە', 'Kurdisch aus', 'Hide Kurdish') : tr(_ui, 'کوردی نیشا بدە', 'Kurdisch an', 'Show Kurdish')))),
              Text(m.task, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: TextStyle(fontSize: 16.5, height: 1.55, fontWeight: FontWeight.w600, color: AppColors.fg)),
              if (ku) Padding(padding: const EdgeInsets.only(top: 3), child: _tx(m.taskKu, size: 14, color: AppColors.fg60, align: TextAlign.right)),
              const SizedBox(height: 8),
              for (final (k, p) in m.points.indexed)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.fromLTRB(11, 7, 11, 8),
                  decoration: BoxDecoration(color: _pc(k + 1).withValues(alpha: .1), borderRadius: BorderRadius.circular(13), border: Border.all(color: _pc(k + 1).withValues(alpha: .55), width: 1.3)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text('${k + 1}. ${p.$1}', textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: TextStyle(fontSize: 15.5, height: 1.45, fontWeight: FontWeight.w800, color: _pc(k + 1))),
                    if (ku) _tx(p.$2, size: 13.5, color: AppColors.fg70, align: TextAlign.right, h: 1.5),
                  ]),
                ),
            ])),
            _box(
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _h(tr(_ui, 'نۆرا تە یە: بنڤیسە', 'Du bist dran', 'Your turn'),
                      end: Text(tr(_ui, '${_ar(words)} / ${_ar(target)} پەیڤ', '$words / $target Wörter', '$words / $target words'),
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: words >= target ? AppColors.green : AppColors.fg60))),
                  TextField(
                    controller: c,
                    minLines: 6,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    autocorrect: false,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 17, height: 1.6),
                    onChanged: _typed,
                    decoration: InputDecoration(
                      hintText: isMail ? (_en ? 'Dear …,' : 'Liebe … / Lieber …,') : '…',
                      hintTextDirection: TextDirection.ltr,
                      filled: true,
                      fillColor: AppColors.cardAlt,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  BigButton(
                      label: busy
                          ? tr(_ui, 'ل هیڤیێ بە …', 'Einen Moment …', 'One moment …')
                          : found == null
                              ? tr(_ui, 'ئیمەیلا من راست بکە', 'Meine E-Mail prüfen', 'Check my e-mail')
                              : tr(_ui, 'دیسا بپشکنە', 'Noch einmal prüfen', 'Check again'),
                      icon: Icons.spellcheck_rounded,
                      color: AppColors.accent,
                      onPressed: busy ? null : _check),
                ]),
                border: AppColors.accent, key: _boxKey),
            if (found != null) _result(),
            if (!show)
              BigButton(
                  label: tr(_ui, 'نموونەیێ نیشا من بدە', 'Lösung zeigen', 'Show the model answer'),
                  icon: Icons.visibility_rounded,
                  color: found == null ? AppColors.fg24 : AppColors.green,
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    setState(() => show = true);
                  })
            else ...[
              _box(
                  Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _h(tr(_ui, 'نموونە', 'Musterlösung', 'Model answer'), end: SoundButton(size: 42, onTap: _play)),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m.hi, style: TextStyle(fontSize: 16.5, height: 1.6, fontWeight: FontWeight.w900, color: AppColors.fg)),
                        Wrap(children: [
                          for (final b in m.body)
                            for (final s in b.$2.split(_sentRe))
                              InkWell(
                                  onTap: () {
                                    _run++;
                                    _say(s);
                                  },
                                  child: Padding(padding: const EdgeInsets.only(right: 5), child: Text(s, style: TextStyle(fontSize: 16.5, height: 1.65, fontWeight: FontWeight.w700, color: _pc(b.$1))))),
                        ]),
                        const SizedBox(height: 4),
                        if (m.bye.isNotEmpty) Text(m.bye, style: TextStyle(fontSize: 16.5, height: 1.6, fontWeight: FontWeight.w900, color: AppColors.fg)),
                        Text(m.name, style: TextStyle(fontSize: 16.5, height: 1.5, color: AppColors.fg)),
                      ]),
                    ),
                    Divider(color: AppColors.fg12, height: 22),
                    _tx(m.tr, size: 14.5, color: AppColors.fg70, h: 1.75),
                  ]),
                  border: AppColors.gold),
              BigButton(
                  label: Kurs.mailDone(widget.i) || (found != null && found!.every((f) => f.soft)) ? tr(_ui, 'تەمام! 👏', 'Fertig! 👏', 'Done! 👏') : tr(_ui, 'دێ جارەکا دی بنڤیسم', 'Ich schreibe es nochmal', "I'll write it again"),
                  color: AppColors.green,
                  onPressed: () {
                    if (Kurs.mailDone(widget.i) || (found != null && found!.every((f) => f.soft))) {
                      Kurs.setMailDone(widget.i);
                      Navigator.pop(context);
                      return;
                    }
                    setState(() => show = false);
                    _sc.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
                  }),
            ],
          ]),
        ),
      );
}
