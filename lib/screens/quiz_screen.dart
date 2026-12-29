import 'dart:math';

import 'package:flutter/material.dart';

import '../data/answer_check.dart';
import '../data/curriculum.dart';
import '../data/exams.dart';
import '../models.dart';
import '../services/backend.dart';
import '../services/progress_service.dart';
import '../services/sfx.dart';
import '../services/voice_service.dart';
import '../ui.dart';
import 'streak_screen.dart';
import 'widgets/combo.dart';
import 'widgets/confetti.dart';
import 'widgets/example_card.dart';
import 'widgets/feedback_sheet.dart';
import 'widgets/living.dart';
import 'widgets/mascot.dart';
import 'widgets/piko.dart';
import 'widgets/reorder_wrap.dart';
import 'widgets/spell_diff.dart';

/// 📝 ئەزموون: ئەزموونا وانێ، ئەزموونا A1، و تاقیکرنا ئاستی.
/// جۆرێن جودا: هەلبژارتن، دروست/خەلەت، وێنە (٢–٦)، ئیمۆجی ➔ پەیڤ، گوهداری، نڤیسین، رێزکرنا رستێ.
class QuizScreen extends StatefulWidget {
  final String examId; // e.g. 'lek_3', 'final', 'placement'
  final String title;
  final List<ExamQuestion> questions;
  final List<String> partTitles; // بۆ ئەزموونا A1: ناڤێ پشکێ بۆ هەر پرسیارەکێ
  final Map<String, (String, String)> partNotes; // پشک ➔ (ئیمۆجی، چاوا دهێتە کرن)
  final void Function(BuildContext context, List<bool> results)? onDone;

  /// زمانێ پرسیاران (کتێبا ئینگلیزی د دەمێ فێربوونا ئەلمانی دا ژی دهێتە ڤەکرن)
  final AppLanguage? lang;

  const QuizScreen({
    super.key,
    required this.examId,
    required this.title,
    required this.questions,
    this.partTitles = const [],
    this.partNotes = const {},
    this.onDone,
    this.lang,
  });

  /// «بەشێ ١: گوهداری · ٤/٥» بۆ هەر پشکەکێ
  static String? partReport(List<String> parts, List<bool> res) {
    if (parts.length != res.length || parts.toSet().length < 2) return null;
    return [
      for (final p in parts.toSet())
        '$p · \u2066${[for (final (k, r) in res.indexed) if (parts[k] == p && r) 1].length}/${parts.where((x) => x == p).length}\u2069'
    ].join('\n');
  }

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final voice = VoiceService.instance;
  final progress = ProgressService.instance;
  AppLanguage get ui => progress.nativeLang;
  AppLanguage get tl => widget.lang ?? (progress.targetLang == AppLanguage.english ? AppLanguage.english : AppLanguage.german);
  bool get en => tl == AppLanguage.english;

  int i = 0;
  int? picked;
  bool checked = false;
  bool ok = false;
  AnswerResult? verdict; // ✅ دروست بەلێ تێبینی هەیە (Tschüss ⇄ Auf Wiedersehen)
  int hintLevel = 0; // 👁️ چاڤێ هاریکاریێ (٠–٣)
  int quizXp = 0; // XP ل دویف کۆمبۆیێ
  final results = <bool>[];
  final typeCtrl = TextEditingController();
  List<String> tiles = [];
  List<int> order = [];

  ExamQuestion get q => widget.questions[i];

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void dispose() {
    typeCtrl.dispose();
    voice.stopPlayback();
    super.dispose();
  }

  /// 🧭 بەری هەر پشکەکێ لاپەڕەکێ بچووک: چ پشکە، چەند پرسیارن و چاوا دهێتە کرن
  bool intro = false;
  String _part(int k) => k >= 0 && k < widget.partTitles.length ? widget.partTitles[k] : '';
  List<String> get _parts => widget.partTitles.toSet().toList();
  (int, int) _partScore(String p) {
    var a = 0, n = 0;
    for (final (k, t) in widget.partTitles.indexed) {
      if (t != p) continue;
      n++;
      if (k < results.length && results[k]) a++;
    }
    return (a, n);
  }

  void _prepare() {
    voice.stopPlayback(); // دەنگێ پرسیارا بەرێ راوەستینە
    intro = _part(i).isNotEmpty && _part(i) != _part(i - 1);
    picked = null;
    checked = false;
    ok = false;
    verdict = null;
    hintLevel = 0;
    typeCtrl.clear();
    order = [];
    if (q.type == QType.order) {
      tiles = q.q.split('|').map((e) => e.trim()).where((e) => e.isNotEmpty).toList()..shuffle(Random());
    }
    if (!intro) _autoPlay();
  }

  void _autoPlay() {
    if (q.audio != null && (q.type == QType.listen || q.q == '🎧')) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    } else if (q.audio == null && ui == AppLanguage.badini && voice.kuOn) {
      // 🎙️ پرسیار ب کوردی
      final t = q.q.replaceAll(RegExp('[\u2066\u2069]|\\*\\*'), '').trim(), k = i;
      if (voice.hasKu(t)) Future.delayed(const Duration(milliseconds: 450), () { if (mounted && i == k && !checked) voice.speakKu(t); });
    }
  }

  void _play([double rate = 1.0]) {
    final a = q.audio;
    if (a != null) voice.speakText(a, tl, rate: rate);
  }

  static final _ku = RegExp(r'[\u0600-\u06FF]');

  /// 🔊 رستا تەمام و دروست (نە بتنێ پەیڤا کێم)
  String? get _full {
    final s = q.say ??
        switch (q.type) {
          QType.type when q.explain.isNotEmpty && !_ku.hasMatch(q.explain) => q.explain,
          QType.order => q.answer.toString(),
          _ => null,
        };
    return s != null && voice.hasAi(s, tl) ? s : null;
  }

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[.,!?;:„“"«»]'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

  bool get _canCheck => switch (q.type) {
        QType.type => typeCtrl.text.trim().isNotEmpty,
        QType.order => order.length == tiles.length,
        _ => picked != null,
      };

  void _check() {
    final lang = tl;
    AnswerResult? v;
    switch (q.type) {
      case QType.type:
        // «although / though»: هەر ئێک ژ وان دروستە
        for (final a in q.answer.toString().split(' / ')) {
          final r = judgeAnswer(typeCtrl.text, a, lang, typed: true, ui: ui);
          if (v == null || (r.accepted && !v.accepted)) v = r;
        }
      case QType.order:
        v = _norm(order.map((k) => tiles[k]).join(' ')) == _norm(q.answer.toString()) ? const AnswerResult(Verdict.exact) : null;
      case QType.choice || QType.imgchoice || QType.listen:
        final a = (q.answer as num).toInt();
        if (picked == a) {
          v = const AnswerResult(Verdict.exact);
        } else if (picked != null) {
          // هەلبژارتنەکا دی کو هەمان رامان هەیە ➔ دروستە دگەل تێبینیێ
          v = judgeAnswer(q.options[picked!], q.options[a], lang, ui: ui);
        }
      default:
        v = picked == (q.answer as num).toInt() ? const AnswerResult(Verdict.exact) : null;
    }
    final good = v?.accepted ?? false;
    setState(() {
      checked = true;
      ok = good;
      verdict = v;
    });
    if (good) {
      Sfx.good();
    } else {
      Sfx.wrong();
    }
    final gained = progress.registerAnswer(good);
    quizXp += gained;
    if (gained > 0) showXpPop(context, gained, combo: progress.combo);
    if (good && progress.combo % 5 == 0) showComboToast(context, progress.combo, ui);
    if (_full case final f?) {
      final k = i;
      Future.delayed(const Duration(milliseconds: 550), () {
        if (mounted && checked && i == k) voice.speakText(f, tl);
      });
    } else if (q.audio != null && q.type != QType.listen) {
      _play();
    }
  }

  Future<void> _next() async {
    results.add(ok);
    if (i + 1 < widget.questions.length) {
      setState(() {
        i++;
        _prepare();
      });
      return;
    }
    final score = results.where((r) => r).length;
    final pct = (score * 100 / results.length).round();
    await progress.saveExam(widget.examId, pct);
    Backend.instance.examResult(widget.examId, score, results.length);
    await progress.earn(5 + quizXp);
    Sfx.done();
    if (!mounted) return;
    if (widget.onDone != null) {
      widget.onDone!(context, results);
      return;
    }
    if (pct >= 60) Sfx.praise(pct == 100 ? Sfx.perfectLine : 'دەستخۆش!', delay: 1300);
    await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => QuizResultScreen(
                title: widget.title, score: score, total: results.length, extra: QuizScreen.partReport(widget.partTitles, results))));
  }

  // ─────────────────────────── UI ───────────────────────────
  Color get _stateColor => ok ? ((verdict?.soft ?? false) ? AppColors.orange : AppColors.green) : AppColors.red;

  Widget _introCard() {
    final ps = _parts, p = _part(i), k = ps.indexOf(p), note = widget.partNotes[p];
    final (_, n) = _partScore(p);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 14),
      Appear(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppColors.gold, width: 2.5)),
          child: Column(children: [
            EmojiPic(note?.$1 ?? '📝', size: 84),
            const SizedBox(height: 12),
            Text(tr(ui, 'پشکا ${kuNum(k + 1)} ژ ${kuNum(ps.length)}', 'Teil ${k + 1} von ${ps.length}', 'Part ${k + 1} of ${ps.length}'),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.goldText)),
            const SizedBox(height: 4),
            Text(p, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 27, height: 1.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(tr(ui, '${kuNum(n)} پرسیار', '$n Fragen', '$n questions'), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.fg70)),
            if (note != null) ...[
              const SizedBox(height: 14),
              Text(note.$2, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.75, color: AppColors.fg70)),
            ],
          ]),
        ),
      ),
      const SizedBox(height: 16),
      // پشکێن بەرێ: ئەنجام · یێن بهێن: ژمارا پرسیاران
      for (final (j, x) in ps.indexed)
        if (j != k)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: AppColors.cardAlt, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.fg12)),
              child: Row(children: [
                Icon(j < k ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: j < k ? AppColors.green : AppColors.fg38),
                const SizedBox(width: 10),
                Expanded(child: Text(x, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800))),
                Text(j < k ? '\u2066${_partScore(x).$1}/${_partScore(x).$2}\u2069' : tr(ui, '${kuNum(_partScore(x).$2)} پرسیار', '${_partScore(x).$2} Fragen', '${_partScore(x).$2} questions'),
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: j < k ? AppColors.green : AppColors.fg54)),
              ]),
            ),
          ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final part = i < widget.partTitles.length ? widget.partTitles[i] : '';
    return Directionality(
      textDirection: ui.direction,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: Icon(Icons.close_rounded, size: 28, color: AppColors.fg70), onPressed: () => Navigator.pop(context)),
          titleSpacing: 0,
          title: ListenableBuilder(
            listenable: progress,
            builder: (_, __) => Row(children: [
              Expanded(
                child: ComboBar(value: (i + (checked ? 1 : 0)) / widget.questions.length, combo: progress.combo, color: AppColors.gold, height: 15),
              ),
              ComboBadge(combo: progress.combo),
            ]),
          ),
          actions: [
            Center(
                child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text('\u2066${i + 1}/${widget.questions.length}\u2069', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.goldText)),
            )),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                child: KeyedSubtree(
                  key: ValueKey('q$i$intro'),
                  child: intro ? _introCard() : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(part.isNotEmpty ? part : widget.title, style: TextStyle(color: AppColors.goldText, fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(_instruction(), style: TextStyle(color: AppColors.fg, fontSize: 21, fontWeight: FontWeight.w900, height: 1.4)),
                    const SizedBox(height: 14),
                    if (q.prompt != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.cardAlt,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.fg12),
                        ),
                        child: Text(q.prompt!,
                            textDirection: _dir(q.prompt!), style: TextStyle(fontSize: q.prompt!.length > 120 ? 16 : 18, height: 1.6, color: AppColors.fg)),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Appear(child: _body()),
                  ]),
                ),
              ),
            ),
            if (checked)
              FeedbackSheet(
                key: ValueKey('fb$i'),
                color: _stateColor,
                ok: ok,
                soft: verdict?.soft ?? false,
                title: ok ? tr(ui, 'دروستە!', 'Richtig!', 'Correct!') : tr(ui, 'بەرسڤا دروست', 'Richtige Antwort', 'Correct answer'),
                body: _feedbackBody(),
                buttonLabel: tr(ui, 'بەردەوام بە', 'Weiter', 'Continue'),
                onContinue: _next,
              )
            else
              Container(
                width: double.infinity,
                decoration: BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.fg10, width: 1.5))),
                padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + MediaQuery.paddingOf(context).bottom * 0.6),
                child: intro
                    ? BigButton(
                        label: tr(ui, 'دەستپێبکە', 'Los geht\'s', 'Start'),
                        onPressed: () {
                          setState(() => intro = false);
                          _autoPlay();
                        })
                    : BigButton(label: tr(ui, 'پشکنین', 'Prüfen', 'Check'), onPressed: _canCheck ? _check : null),
              ),
          ]),
        ),
      ),
    );
  }

  String _instruction() => switch (q.type) {
        QType.choice => tr(ui, 'بەرسڤا دروست هەلبژێرە', 'Wähle die richtige Antwort', 'Choose the right answer'),
        QType.truefalse => tr(ui, 'دروستە یان خەلەتە؟', 'Richtig oder falsch?', 'True or false?'),
        QType.picture => tr(ui, 'وێنەیێ دروست هەلبژێرە 🖼️', 'Wähle das richtige Bild 🖼️', 'Pick the right picture 🖼️'),
        QType.imgchoice => _phraseOptions
            ? tr(ui, 'کیژ رستە دگەل ڤی وێنەی دگونجیت؟ 🖼️', 'Welcher Satz passt zum Bild? 🖼️', 'Which sentence fits the picture? 🖼️')
            : en ? tr(ui, 'ئەڤ وێنەیە چییە ب ئینگلیزی؟', 'Was ist das auf Englisch?', 'What is this in English?') : tr(ui, 'ئەڤ وێنەیە چییە ب ئەلمانی؟', 'Was ist das auf Deutsch?', 'What is this in German?'),
        QType.listen => tr(ui, 'گوهداری بکە و هەلبژێرە 🎧', 'Hör zu und wähle 🎧', 'Listen and choose 🎧'),
        QType.type => en ? tr(ui, 'ب ئینگلیزی بنڤیسە ⌨️', 'Schreib auf Englisch ⌨️', 'Write in English ⌨️') : tr(ui, 'ب ئەلمانی بنڤیسە ⌨️', 'Schreib auf Deutsch ⌨️', 'Write in German ⌨️'),
        QType.order => tr(ui, 'رستێ رێک بێخە 🧩', 'Bilde den Satz 🧩', 'Put the sentence in order 🧩'),
      };

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.fg12, width: 2),
        ),
        child: child,
      );

  Widget _speaker({double size = 64}) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        SoundButton(size: size, onTap: _play),
        const SizedBox(width: 16),
        SizedBox(
          width: size * 0.72,
          height: size * 0.72 + 4,
          child: Pressable(
            onTap: () => _play(0.7),
            sound: false,
            face: AppColors.card,
            lip: AppColors.optionLip,
            border: AppColors.fg12,
            radius: size * 0.26,
            padding: EdgeInsets.zero,
            alignment: Alignment.center,
            child: EmojiPic('🐢', size: size * 0.44),
          ),
        ),
      ]);

  /// کارتا هەلبژارتنێ یا چوارگۆشە (وێنە / دروست–خەلەت)
  Widget _tile(int k, Widget child, {EdgeInsets padding = const EdgeInsets.all(8)}) {
    final st = _state(k);
    final c = st ?? (picked == k ? AppColors.accent : AppColors.fg12);
    final on = st != null || picked == k;
    return StateFx(
      state: st == AppColors.green ? 1 : (st == AppColors.red ? 2 : 0),
      child: Pressable(
        onTap: checked ? null : () => setState(() => picked = k),
        face: Color.alphaBlend(c.withValues(alpha: on ? 0.2 : 0), AppColors.card),
        lip: on ? lipOf(c, 0.12) : AppColors.optionLip,
        border: c,
        borderWidth: 2.5,
        radius: 20,
        padding: padding,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  Color? _state(int k) {
    if (!checked) return null;
    if (k == (q.answer as num).toInt()) return AppColors.green;
    if (k == picked) return ok ? AppColors.orange : AppColors.red;
    return null;
  }

  Widget _body() {
    switch (q.type) {
      case QType.picture:
        // پەیڤ ➔ وێنە: تۆڕا ٢ / ٣ / ٤ / ٦ وێنەیان
        final n = q.options.length;
        final cols = n <= 2 ? 2 : (n == 3 ? 3 : (n == 4 ? 2 : 3));
        return Column(children: [
          _card(Column(children: [
            if (q.q == '🎧')
              _speaker()
            else ...[
              Text(q.q, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              if (q.audio != null) ...[const SizedBox(height: 10), SoundButton(size: 44, onTap: _play)],
            ],
          ])),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: cols,
            childAspectRatio: cols == 3 ? 0.95 : 1.15,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (var k = 0; k < n; k++) Appear(index: k + 1, child: _tile(k, EmojiPic(q.options[k], size: cols == 3 ? 74 : 104))),
            ],
          ),
        ]);

      case QType.truefalse:
        return Column(children: [
          _card(Text(q.q, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, height: 1.5))),
          const SizedBox(height: 22),
          Row(children: [
            for (var k = 0; k < 2; k++) ...[
              if (k == 1) const SizedBox(width: 14),
              Expanded(
                child: _tile(
                  k,
                  Column(children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: k == 0 ? AppColors.green : AppColors.red, borderRadius: BorderRadius.circular(18)),
                      child: Icon(k == 0 ? Icons.check_rounded : Icons.close_rounded, color: Colors.white, size: 38),
                    ),
                    const SizedBox(height: 8),
                    Text(k == 0 ? tr(ui, 'دروستە', 'Richtig', 'True') : tr(ui, 'خەلەتە', 'Falsch', 'False'),
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
                  ]),
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ],
          ]),
        ]);

      case QType.imgchoice:
        return Column(children: [
          _card(Column(children: [
            Center(child: EmojiPic(q.q, size: 115)),
            if (!checked && q.explain.isNotEmpty) _hintEye(),
          ])),
          const SizedBox(height: 18),
          ..._textOptions(TextDirection.ltr, meanings: hintLevel >= 3 || checked),
        ]);

      case QType.listen:
        return Column(children: [
          _card(Column(children: [
            if (q.q.isNotEmpty && q.q != '🎧') ...[
              Text(q.q, textAlign: TextAlign.center, textDirection: _dir(q.q), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, height: 1.4)),
              const SizedBox(height: 12),
            ],
            _speaker(size: 78),
            if (checked && q.audio != null) ...[
              const SizedBox(height: 12),
              Text(q.audio!, textAlign: TextAlign.center, textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ])),
          const SizedBox(height: 18),
          ..._textOptions(null),
        ]);

      case QType.type:
        return Column(children: [
          _card(Column(children: [
            if (q.pic != null) ...[EmojiPic(q.pic!, size: 84), const SizedBox(height: 8)],
            Text(q.q, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, height: 1.5, fontWeight: FontWeight.w600)),
          ])),
          const SizedBox(height: 18),
          TextField(
            controller: typeCtrl,
            enabled: !checked,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            style: const TextStyle(fontSize: 20),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: en ? 'English …' : 'Deutsch …',
              filled: true,
              fillColor: AppColors.card,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: AppColors.fg12, width: 2)),
              disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: checked ? _stateColor : AppColors.fg12, width: 2)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide(color: AppColors.accent, width: 2.5)),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 6, children: [
            for (final ch in ['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'])
              ActionChip(
                label: Text(ch, style: const TextStyle(fontSize: 18)),
                onPressed: checked
                    ? null
                    : () {
                        typeCtrl.text += ch;
                        setState(() {});
                      },
              ),
          ]),
        ]);

      case QType.order:
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              constraints: const BoxConstraints(minHeight: 74),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.cardAlt,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: checked ? _stateColor : (order.isEmpty ? AppColors.fg12 : AppColors.accent.withValues(alpha: 0.5)), width: 2),
              ),
              child: ReorderWrap(
                spacing: 8,
                items: order,
                enabled: !checked,
                onMove: (f, t) => setState(() => moveItem(order, f, t)),
                itemBuilder: (k) => WordChip(tiles[k], state: checked ? _stateColor : null, onTap: checked ? null : () => _pickTile(k)),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              for (var k = 0; k < tiles.length; k++)
                order.contains(k)
                    ? WordChip(tiles[k], ghost: true)
                    : WordChip(tiles[k], onTap: checked ? null : () => _pickTile(k)),
            ]),
          ]),
        );

      case QType.choice:
        return Column(children: [
          _card(Text(q.q, textAlign: TextAlign.center, textDirection: _dir(q.q),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.4))),
          const SizedBox(height: 18),
          ..._textOptions(null),
        ]);
    }
  }

  void _pickTile(int k) {
    Sfx.pick();
    setState(() => order.contains(k) ? order.remove(k) : order.add(k));
  }

  static final _arabic = RegExp(r'[؀-ۿ]');
  TextDirection _dir(String s) => _arabic.hasMatch(s) ? TextDirection.rtl : TextDirection.ltr;

  List<Widget> _textOptions(TextDirection? dir, {bool meanings = false}) => [
        for (var k = 0; k < q.options.length; k++)
          Appear(
            index: k + 1,
            child: OptionTile(
              text: q.options[k],
              selected: picked == k,
              stateColor: _state(k),
              textDirection: dir ?? _dir(q.options[k]),
              subtitle: meanings ? _kuOf(q.options[k]) : null,
              onTap: checked ? null : () => setState(() => picked = k),
            ),
          ),
      ];

  /// هەلبژارتن رستە نە (نە ئێک پەیڤ) ➔ پرسیار ب «کیژ رستە …؟»
  bool get _phraseOptions => q.options.any((o) => o.trim().split(RegExp(r'\s+')).length >= 3);

  static Map<String, String>? _kuIndex;

  /// رامانا کوردی یا دەقەکێ ئەلمانی (ژ وانەیان)
  String _kuOf(String de) {
    _kuIndex ??= {for (final c in allConcepts) _norm(c.de): c.ku};
    return _kuIndex![_norm(de)] ?? '';
  }

  /// 👁️ چاڤێ هاریکاریێ: ٣ جاران — هەر جار پتر دیار دکەت
  /// ١) پشکەک ژ رامانێ · ٢) هەمی رامانا رستێ · ٣) رامانا هەمی هەلبژارتنان
  Widget _hintEye() {
    final ex = q.explain.trim();
    final words = ex.split(RegExp(r'\s+'));
    final half = words.length <= 2 ? ex : '${words.take((words.length / 2).ceil()).join(' ')} …';
    final text = switch (hintLevel) {
      1 => half,
      2 || 3 => ex,
      _ => '',
    };
    final left = 3 - hintLevel;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(children: [
        InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: left == 0 ? null : () => setState(() => hintLevel++),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: hintLevel > 0 ? AppColors.accent.withValues(alpha: 0.16) : AppColors.cardAlt,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: hintLevel > 0 ? AppColors.accent : AppColors.fg24, width: 1.5),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(hintLevel > 0 ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                  color: hintLevel > 0 ? AppColors.accent : AppColors.fg60, size: 22),
              const SizedBox(width: 8),
              Text(
                left == 0
                    ? tr(ui, 'هەمی هاریکاری هاتنە دیتن', 'Alle Hilfen genutzt', 'All hints used')
                    : tr(ui, 'هاریکاری · ${'●' * left}${'○' * hintLevel}', 'Hilfe · ${'●' * left}', 'Hint · ${'●' * left}'),
                style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.fg70, fontSize: 14),
              ),
            ]),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          child: text.isEmpty
              ? const SizedBox(width: double.infinity)
              : Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(color: AppColors.cardAlt, borderRadius: BorderRadius.circular(12)),
                  child: Column(children: [
                    Text('💬 $text',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.fg, height: 1.5)),
                    if (hintLevel == 3)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(tr(ui, '👇 رامانا هەر رستەکێ ل بن وێ یە', '👇 Bedeutung unter jeder Antwort', '👇 Meaning under each option'),
                            style: TextStyle(fontSize: 12.5, color: AppColors.fg54)),
                      ),
                  ]),
                ),
        ),
      ]),
    );
  }

  Widget? _feedbackBody() {
    final soft = ok && (verdict?.soft ?? false);
    final correct = switch (q.type) {
      QType.type || QType.order => q.answer.toString(),
      QType.truefalse => (q.answer as num).toInt() == 0 ? tr(ui, 'دروستە', 'Richtig', 'True') : tr(ui, 'خەلەتە', 'Falsch', 'False'),
      _ => q.options[(q.answer as num).toInt()],
    };
    final german = _dir(correct) == TextDirection.ltr && q.type != QType.truefalse && q.type != QType.picture;
    final line = ok && q.type == QType.choice && !german ? '' : correct;
    final full = _full;
    final btn = !ok || q.type != QType.type; // دوگما دەنگی ل رێزا ئێکێ هەیە؟
    final notes = <Widget>[
      if (!ok || (german && ok && q.type != QType.type))
        if (q.type == QType.picture)
          Align(alignment: AlignmentDirectional.centerStart, child: EmojiPic(correct, size: 56))
        else if (german)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              SoundButton(size: 40, color: _stateColor, onTap: () => voice.speakText(full ?? q.audio ?? correct, tl)),
              const SizedBox(width: 12),
              Expanded(
                child: KaraokeText(line,
                    lang: tl,
                    color: _stateColor,
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.4, color: AppColors.fg)),
              ),
            ]),
          )
        else if (!ok)
          Text(line, textDirection: _dir(line), style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.4)),
      if (soft || (!ok && (verdict?.note.isNotEmpty ?? false)))
        Text(verdict!.note, style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w600, fontSize: 15, height: 1.5)),
      // ✍️ پیت ب پیت: یا تە ➔ یا دروست
      if ((verdict?.fixes ?? const []).isNotEmpty)
        SpellDiff(verdict!.fixes)
      else if (!ok && q.type == QType.type && looksClose(typeCtrl.text, correct))
        SpellDiff([(typeCtrl.text.trim(), correct)]),
      if (full != null && (full != line || !btn))
        InkWell(
          onTap: () => voice.speakText(full, tl),
          borderRadius: BorderRadius.circular(12),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              if (!(german && btn)) SoundButton(size: 38, color: _stateColor, onTap: () => voice.speakText(full, tl)) else Icon(Icons.volume_up_rounded, size: 21, color: _stateColor),
              const SizedBox(width: 10),
              Expanded(child: KaraokeText(full, lang: tl, color: _stateColor, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.45, color: AppColors.fg))),
            ]),
          ),
        ),
      if (q.explain.isNotEmpty && q.explain != full)
        Text(q.type == QType.type ? '🔊 ${q.explain}' : q.explain, style: TextStyle(color: AppColors.fg70, fontSize: 15.5, height: 1.55, fontWeight: FontWeight.w600)),
    ];
    if (notes.isEmpty) return null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var k = 0; k < notes.length; k++) ...[if (k > 0) const SizedBox(height: 8), notes[k]],
    ]);
  }
}

/// ئەنجاما ئەزموونێ
class QuizResultScreen extends StatelessWidget {
  final String title;
  final int score, total;
  final String? extra;
  const QuizResultScreen({super.key, required this.title, required this.score, required this.total, this.extra});

  @override
  Widget build(BuildContext context) {
    final ui = ProgressService.instance.nativeLang;
    final pct = total == 0 ? 0 : (score * 100 / total).round();
    final pass = pct >= 60;
    return Directionality(
      textDirection: ui.direction,
      child: Scaffold(
        body: Stack(children: [
          SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              Appear(
                child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  if (pikoOn)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: Piko(clip: pass ? PikoClip.happy : PikoClip.coach, then: pass ? PikoClip.jump : PikoClip.idle, size: 170),
                    )
                  else
                    LiveChar(char: MascotChar.forUser(), pose: pass ? 'happy_full' : 'full', height: 190, loop: true, shadow: true),
                  EmojiPic(pct >= 90 ? '🏆' : (pass ? '🎉' : '💪'), size: 84),
                ]),
              ),
              const SizedBox(height: 10),
              Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 20, color: AppColors.fg70)),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: pct / 100),
                duration: const Duration(milliseconds: 1300),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => Text('\u2066${(v * 100).round()}%\u2069',
                    style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, height: 1.2, color: pass ? AppColors.green : AppColors.orange)),
              ),
              Text('$score / $total', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 14),
              Text(
                pass
                    ? tr(ui, 'تو سەرکەفتی! 👏', 'Bestanden! 👏', 'Passed! 👏')
                    : tr(ui, 'هێشتا نە. وانێ دووبارە بکە و جارەکا دی تاقی بکە.', 'Noch nicht. Wiederhole und versuch es nochmal.',
                        'Not yet. Review and try again.'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              if (extra != null) ...[
                const SizedBox(height: 12),
                Text(extra!, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppColors.goldText)),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: BigButton(
                  label: tr(ui, 'باشە', 'OK', 'OK'),
                  onPressed: () async {
                    if (!await maybeShowStreak(context, replace: true) && context.mounted) Navigator.pop(context);
                  },
                ),
              ),
            ]),
          ),
        ),
          if (pass) Positioned.fill(child: Confetti(count: pct >= 90 ? 130 : 70)),
        ]),
      ),
    );
  }
}
