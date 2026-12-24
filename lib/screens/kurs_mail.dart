part of 'kurs_screen.dart';

/// ✉️ ئیمەیل بۆ ئەزموونێ: ئەرک ب ٣ خالان ➔ قوتابی دنڤیسیت ➔ نموونە ب رەنگێن خالان، و خۆ دپشکنیت.

/// QR ➔ وانە (١–٤٠) یان بەشێ ئیمەیلان (٤١)
Widget kursPage(int n, {WidgetBuilder? exit}) => n == Kurs.mailN ? KursMailScreen(exit: exit) : KursLessonScreen(n: n, exit: exit);

/// رەنگێن خالان (هەمان رەنگ د پەرتووکێ دا: mails.py)، ڕوونتر بۆ پشتەکا تاری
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
                        if (!proGate(context, Pro.open || i < 2)) return;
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
                        if (!Pro.open && i >= 2)
                          const ProBadge()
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

class _KursMailTaskState extends State<KursMailTask> {
  late final KursMail m = Kurs.mails[widget.i];
  late final c = TextEditingController(text: Kurs.draft(widget.i));
  final ticks = <int>{};
  bool show = false, ku = true;
  int _run = 0;

  /// هندی پەیڤێن د ئەزموونێ دا دهێنە داخوازکرن
  int get target => switch (Kurs.book.level) { 'A1' => 25, 'A2' => m.words < 38 ? 20 : 30, _ => m.words < 70 ? 40 : 80 };
  int get words => c.text.trim().isEmpty ? 0 : c.text.trim().split(RegExp(r'\s+')).length;

  static final _hi = RegExp(r'^\s*(liebe|lieber|hallo|hi|hey|sehr geehrte|sehr geehrter|dear|hello|guten tag)\b', caseSensitive: false);
  static final _bye = RegExp(r'(grüße|grüßen|gruß|bis bald|bis dann|tschüss|regards|sincerely|faithfully|love|see you|wishes|take care|bis gleich)', caseSensitive: false);

  /// گۆتار و چیرۆک سلاڤ و دووماهی نینن
  bool get isMail => m.bye.isNotEmpty;

  @override
  void initState() {
    super.initState();
    if (widget.demo) {
      c.text = _en ? 'Hi Dilin,\nhow are you? I can come on Saturday.' : 'Liebe Dilin,\nwie geht es dir? Ich komme am Samstag.';
      show = true;
    }
  }

  @override
  void dispose() {
    _run++;
    VoiceService.instance.stopPlayback();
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

  Widget _box(Widget child, {Color? border}) => Container(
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

  Widget _check(bool ok, String t) => Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(children: [
        Icon(ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: ok ? AppColors.green : AppColors.fg38),
        const SizedBox(width: 8),
        Expanded(child: Text(t, style: TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w700, color: ok ? AppColors.fg : AppColors.fg60))),
      ]));

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: _ui.direction,
        child: Scaffold(
          appBar: AppBar(title: Text(_ui == AppLanguage.badini ? m.ku : m.title, style: const TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900, fontSize: 20))),
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 40), children: [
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
                    onChanged: (t) {
                      Kurs.setDraft(widget.i, t);
                      setState(() {});
                    },
                    decoration: InputDecoration(
                      hintText: isMail ? (_en ? 'Dear …,' : 'Liebe … / Lieber …,') : '…',
                      hintTextDirection: TextDirection.ltr,
                      filled: true,
                      fillColor: AppColors.cardAlt,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (isMail) _check(_hi.hasMatch(c.text), tr(_ui, 'سلاڤ ل دەستپێکێ', 'Anrede am Anfang', 'A greeting at the start')),
                  _check(words >= target, tr(_ui, 'ب کێمی ${_ar(target)} پەیڤ', 'mindestens $target Wörter', 'at least $target words')),
                  if (isMail) _check(_bye.hasMatch(c.text), tr(_ui, 'سلاڤ ل دووماهیێ', 'Gruß am Ende', 'A closing at the end')),
                ]),
                border: AppColors.accent),
            if (!show)
              BigButton(
                  label: tr(_ui, 'نموونەیێ نیشا من بدە', 'Lösung zeigen', 'Show the model answer'),
                  icon: Icons.visibility_rounded,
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
              _box(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _h(tr(_ui, 'خۆ بپشکنە: تە ئەڤ خالە نڤیسین؟', 'Prüf dich: Hast du die Punkte?', 'Check: did you cover the points?')),
                for (final (k, p) in m.points.indexed)
                  InkWell(
                    onTap: () => setState(() => ticks.contains(k) ? ticks.remove(k) : ticks.add(k)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(children: [
                        Icon(ticks.contains(k) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: _pc(k + 1), size: 28),
                        const SizedBox(width: 10),
                        Expanded(child: Text(_ui == AppLanguage.badini ? p.$2 : p.$1, style: TextStyle(fontSize: 15.5, height: 1.45, fontWeight: FontWeight.w800, color: _pc(k + 1)))),
                      ]),
                    ),
                  ),
              ])),
              BigButton(
                  label: ticks.length == 3 ? tr(_ui, 'تەمام! 👏', 'Fertig! 👏', 'Done! 👏') : tr(_ui, 'دێ جارەکا دی بنڤیسم', 'Ich schreibe es nochmal', "I'll write it again"),
                  color: ticks.length == 3 ? AppColors.green : AppColors.accent,
                  onPressed: () async {
                    if (ticks.length < 3) {
                      setState(() {
                        show = false;
                        ticks.clear();
                      });
                      return;
                    }
                    Sfx.correct();
                    await Kurs.setMailDone(widget.i);
                    if (context.mounted) Navigator.pop(context);
                  }),
            ],
          ]),
        ),
      );
}
