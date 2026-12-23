import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/answer_check.dart';
import '../data/cloze_bank.dart';
import '../data/curriculum.dart';
import '../data/distractors.dart';
import '../data/examples.dart';
import '../data/lesson_resume.dart';
import '../data/pics.dart';
import '../data/pronouns.dart';
import '../models.dart';
import '../services/progress_service.dart';
import '../services/sfx.dart';
import '../services/voice_service.dart';
import '../ui.dart';
import 'streak_screen.dart';
import 'widgets/combo.dart';
import 'widgets/confetti.dart';
import 'widgets/example_card.dart';
import 'widgets/feedback_sheet.dart';
import 'widgets/reward_fx.dart';
import 'widgets/mascot.dart';
import 'widgets/record_button.dart';
import 'widgets/speak_check.dart';
import 'widgets/spell_diff.dart';
import 'widgets/tap_words.dart';
import '../data/glossary.dart';

/// شاشەیا وانەیێ: ٤ جۆرێن ڕاهێنانان
/// - وەرگێڕان (دایک ➔ فێربوون)
/// - وەرگێڕانا بەروڤاژی (فێربوون ➔ دایک)
/// - گوهداری (دەنگێ تە یان TTS)
/// - ئاخفتن (ب دەنگێ خۆ بێژە و بەراورد بکە)
/// - جووتکرن (٤ جووت)
/// - ئاڤاکرنا رستێ ژ پارچەیان
class InteractiveLessonScreen extends StatefulWidget {
  /// ئەگەر null بیت، ئەڤە وانەیا دووبارەکرنا خەلەتیانە
  final LessonUnit? unit;
  final List<WordConcept> concepts;

  /// بۆ تاقیکرنێ: هەمی پرسیار ژ ئێک جۆری
  final ExerciseType? onlyType;

  /// 📌 بۆ کارێن مامۆستای (ئەزموونا دیاری / دووبارەکرن): ڕێژا ٪ پشتی تەمامبوونێ
  final void Function(int percent)? onDone;

  /// 🛤️ رێکا نوو: false ➔ قۆناغا کەڤن ب خۆ تەمام نابیت (وانە ب کۆرسان دهێتە هەژمارتن)
  final bool countUnit;

  /// 🏅 دووبارەکرنا زێڕ: پرسیارێن ب زەحمەتتر و تێکەل
  final bool hard;

  /// 🔁 وانەیەکا تەمامکری دووبارە دبیت ➔ XP ١ بۆ هەر بەرسڤەکا دروست
  final bool redo;

  /// 👤 پرسیارێن جهێناڤان (ئاست ٠–٥) و چەند پرسیار
  final int pronounTier, pronounCount;

  /// 🏅 زێڕ: هەژمارا پرسیاران (٠ = بێ سنوور) — سێگۆشە ١٥ … شەشگۆشە ٢٢–٢٥
  final int maxQuestions;

  /// ⏯️ کلیلا پاراستنا جهـی (null = ناهێتە پاراستن) و [resume] = ژ جهێ پاراستی بەردەوام بە
  final String? resumeKey;
  final bool resume;
  const InteractiveLessonScreen({
    super.key,
    required this.unit,
    required this.concepts,
    this.onlyType,
    this.onDone,
    this.countUnit = true,
    this.hard = false,
    this.redo = false,
    this.pronounTier = -1,
    this.pronounCount = 0,
    this.maxQuestions = 0,
    this.resumeKey,
    this.resume = false,
  });

  @override
  State<InteractiveLessonScreen> createState() => _InteractiveLessonScreenState();
}

class _InteractiveLessonScreenState extends State<InteractiveLessonScreen> {
  final progress = ProgressService.instance;
  final voice = VoiceService.instance;
  final _rng = Random();
  final Set<String> _recentPics = <String>{}; // وێنەیێن پرسیارێن داوی — دا دووبارە نەبن
  final Map<String, WordConcept> _picConcepts = {};
  final _watch = Stopwatch()..start();

  late final AppLanguage native = progress.nativeLang;
  late final AppLanguage target = progress.targetLang;

  late List<Exercise> queue;
  final Set<String> _requeued = {};
  int index = 0;
  int correctCount = 0;
  int firstCorrect = 0;
  int answerXp = 0; // XP ژ بەرسڤان (ل دویف کۆمبۆیێ) // بەرسڤێن دروست ژ جارا ئێکێ (بۆ ڕێژا ٪)
  int totalInitial = 0; // پرسیارێن ب پلە (بێ کارتێن «پەیڤا نوو»)
  int _firstRound = 0; // درێژیا لیستێ بەری دووبارەکرنا خەلەتیان
  ClozeInfo? cz; // 📝 بۆ پرسیارا جهێ ڤالا

  String? selected;
  bool checked = false;
  bool isCorrect = false;
  bool hasPracticeRecording = false;
  late List<String> options;

  /// 👁️ رامانا رستێ: یا گرتییە هەتا فێرخواز چاڤی ڤەدکەت (یان بەرسڤێ ددەت)
  bool _showMeaning = false;

  /// ✅ دروست بەلێ ب تێبینی (شێوازەکێ دی / پەیڤەکا نێزیک)
  AnswerResult? _verdict;

  /// ✨ پەیڤێن نوو: ئەوێن فێرخوازی بەری ڤێ وانێ نەدیتین؛ تنێ جارا ئێکێ نیشانا «نوو» وەردگرن
  Set<String> _newIds = {};
  final Set<String> _markedNew = {};
  Set<String> _chipWords = {};
  final List<GestureRecognizer> _tapRec = [];
  void _clearTaps() {
    for (final r in _tapRec) {
      r.dispose();
    }
    _tapRec.clear();
  }

  // wordBank
  List<String> bankTiles = [];
  List<int> bankPicked = [];

  // match
  List<WordConcept> matchLeft = [], matchRight = [];
  String? matchSelLeft, matchSelRight;
  final Set<String> matched = {};
  final Set<String> matchWrong = {}; // 'L<id>' / 'R<id>' ➔ سۆر
  final Set<String> matchGreen = {}; // جووتێن دروست ➔ جارەکێ کەسک
  int matchMistakes = 0; // ٣ خەلەتی ➔ پرسیار دبۆریت
  final Set<String> matchMissed = {}; // پەیڤێن خەلەت ➔ ل دویماهیێ دزڤڕن
  bool get matchHadMistake => matchMistakes > 0;

  // trueFalse
  WordConcept? tfCandidate;

  Exercise get current => queue[index];

  @override
  void initState() {
    super.initState();
    queue = _buildQueue();
    // 👤 جهێناڤ: د ناڤ کۆرسێ دا بەلاڤ دبن (نە هەمی ل دوماهیێ)
    if (widget.pronounTier >= 0 && widget.pronounCount > 0 && widget.onlyType == null) {
      for (final q in pronounQuestions(target, widget.pronounTier, widget.pronounCount)) {
        queue.insert(1 + _rng.nextInt(queue.length), Exercise(q.concept, ExerciseType.cloze, cloze: q.cloze));
      }
    }
    if (widget.maxQuestions > 0) _trimTo(widget.maxQuestions);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) MascotChar.precache(context, MascotChar.forUser());
    });
    _newIds = {
      for (final e in queue)
        for (final c in [e.concept, ...e.group])
          if (!c.id.startsWith('pr_') && !progress.srs.containsKey(c.id)) c.id,
    };
    totalInitial = queue.where((e) => e.type != ExerciseType.intro).length;
    _firstRound = queue.length;
    final pend = LessonResume.pending;
    LessonResume.pending = null;
    if (widget.resumeKey != null && widget.resume && pend != null) _applyRestore(pend);
    _prepare();
    _pickNewChips();
  }

  // ───────── ⏯️ بەردەوامی ─────────
  void _applyRestore(Map<String, dynamic> m) {
    final q = [for (final x in m['q'] as List) LessonResume.exFromJson(x)];
    if (q.isEmpty || q.any((e) => e == null)) return;
    queue = q.cast<Exercise>();
    index = (m['i'] as num).toInt().clamp(0, queue.length - 1);
    correctCount = (m['cc'] as num?)?.toInt() ?? 0;
    firstCorrect = (m['fc'] as num?)?.toInt() ?? 0;
    answerXp = (m['xp'] as num?)?.toInt() ?? 0;
    totalInitial = (m['ti'] as num?)?.toInt() ?? queue.length;
    _firstRound = (m['fr'] as num?)?.toInt() ?? totalInitial;
    _requeued.addAll([for (final x in (m['rq'] as List? ?? const [])) '$x']);
  }

  void _saveResume() {
    final k = widget.resumeKey;
    if (k == null) return;
    LessonResume.save(k, {
      'q': [for (final e in queue) LessonResume.exToJson(e)],
      'i': index,
      'cc': correctCount,
      'fc': firstCorrect,
      'xp': answerXp,
      'ti': totalInitial,
      'fr': _firstRound,
      'rq': _requeued.toList(),
    });
  }

  @override
  void dispose() {
    voice.stopPlayback();
    progress.addStudyTime(_watch.elapsed);
    _clearTaps();
    TapWords.hide();
    _writeCtrl.dispose();
    _writeFocus.dispose();
    super.dispose();
  }

  static List<String> _words(String s) => s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  /// ✍️ نڤیسین تنێ بۆ پەیڤ/رستێن کورت (نە پیتێن ئەلفوبێیێ و نە رستێن درێژ)
  bool _canWrite(WordConcept c) {
    final t = c.text(target).trim();
    return t.length >= 3 && t.length <= 40 && _words(t).length <= 5 && RegExp(r'[A-Za-zÄÖÜäöüß]{2}').hasMatch(t);
  }

  final TextEditingController _writeCtrl = TextEditingController();
  final FocusNode _writeFocus = FocusNode();

  /// ریزبەندیا قۆناغێ د لیستێ دا (بۆ «ژ قۆناغا ٢٠ ڤە ٢ جهێن ڤالا»)
  int get _unitNo => widget.unit == null ? 99 : appCurriculum.indexWhere((u) => u.id == widget.unit!.id) + 1;

  /// ئایا ئەڤ جۆرە بۆ ڤێ پەیڤێ دگونجیت؟ ئەگەر نە ➔ نێزیکترین جۆر
  ExerciseType _fit(WordConcept c, ExerciseType type) {
    if (type == ExerciseType.listen && (!voice.canSpeak(c, target) || progress.listenPaused)) type = ExerciseType.reverse;
    if (type == ExerciseType.speak && progress.speakPaused) type = ExerciseType.translate;
    // 🖼️ پرسیارا وێنەیی تنێ بۆ پەیڤێن بەرچاڤ کو وێنەیێ وان هەیە
    if (type == ExerciseType.pickPicture && !hasPic(c)) type = ExerciseType.reverse;
    if (type == ExerciseType.cloze && _clozeFor(c) == null) type = ExerciseType.translate;
    if (type == ExerciseType.write && !_canWrite(c)) type = ExerciseType.translate;
    // رستەیێن ٣+ پەیڤی ➔ ئاڤاکرنا رستێ
    if (type == ExerciseType.translate && _words(c.text(target)).length >= 3) type = ExerciseType.wordBank;
    return type;
  }

  /// 📈 زەحمەتیا جۆرێن پرسیاران: ناسین ➔ وەرگێڕان ➔ بکارئینان ➔ نڤیسین
  static double _rank(ExerciseType t) => switch (t) {
        ExerciseType.intro => 0,
        ExerciseType.pickPicture => 1.0,
        ExerciseType.reverse => 1.3,
        ExerciseType.listen || ExerciseType.trueFalse => 1.5,
        ExerciseType.match => 2.5,
        ExerciseType.translate => 2.6,
        ExerciseType.cloze => 2.8,
        ExerciseType.wordBank => 3.0,
        ExerciseType.speak => 3.2,
        ExerciseType.write => 3.6,
      };

  /// 🧠 ریزبەندیا وانێ (٢.٢٣): پەیڤا نوو ➔ کارتا وێ (وێنە، دەنگ، نموونە) ➔ ناسین ➔ بکارئینان ➔ نڤیسین.
  /// هەر پەیڤەکا نوو دوو جاران دهێتە تاقیکرن: جارا ئێکێ ب ساناهی، جارا دووێ ب زەحمەتتر.
  List<Exercise> _buildQueue() {
    final concepts = [...widget.concepts]..shuffle(_rng);
    if (widget.onlyType == ExerciseType.match && concepts.length >= 2) {
      return [Exercise(concepts.first, ExerciseType.match, group: concepts.take(4).toList())];
    }
    if (widget.onlyType == ExerciseType.cloze && widget.unit != null && clozeBankFor(widget.unit!.id, target).isNotEmpty) {
      return [
        for (final e in clozeBankFor(widget.unit!.id, target))
          Exercise(concepts.firstWhere((x) => x.id == e.conceptId, orElse: () => concepts.first), ExerciseType.cloze, cloze: e.info),
      ];
    }
    if (widget.onlyType != null) return [for (final c in concepts) Exercise(c, widget.onlyType!)];
    if (widget.hard) return _hardQueue(concepts);

    const recognize = [ExerciseType.pickPicture, ExerciseType.reverse, ExerciseType.listen, ExerciseType.trueFalse];
    const produce = [ExerciseType.cloze, ExerciseType.translate, ExerciseType.write, ExerciseType.speak];
    const mixed = [
      ExerciseType.listen,
      ExerciseType.translate,
      ExerciseType.cloze,
      ExerciseType.pickPicture,
      ExerciseType.write,
      ExerciseType.reverse,
      ExerciseType.cloze,
      ExerciseType.speak,
      ExerciseType.trueFalse,
    ];
    bool isNew(WordConcept c) => !c.id.startsWith('pr_') && !progress.srs.containsKey(c.id);
    final fresh = concepts.where(isNew).toList();
    final o1 = _rng.nextInt(9), o2 = _rng.nextInt(9);
    final list = <Exercise>[];
    for (var i = 0; i < concepts.length; i++) {
      final c = concepts[i];
      final k = fresh.indexOf(c);
      if (k >= 0) {
        list.add(Exercise(c, _fit(c, recognize[(k + o1) % recognize.length])));
        if (fresh.length <= 5) list.add(Exercise(c, _fit(c, produce[(k + o2) % produce.length])));
      } else {
        list.add(Exercise(c, _fit(c, mixed[(i + o1) % mixed.length])));
      }
    }
    // ئەگەر وێنە هەبن و چ پرسیارا وێنەیی نەبیت، ئێکێ زێدە بکە
    final withPic = concepts.where(hasPic).toList();
    if (withPic.isNotEmpty && !list.any((e) => e.type == ExerciseType.pickPicture)) {
      list.add(Exercise(withPic[_rng.nextInt(withPic.length)], ExerciseType.pickPicture));
    }
    // 📝 رستەیێن جهێ ڤالا یێن زێدە ژ بانکێ — ژ قۆناغا ٢٠ ڤە ب ٢+ جهێن ڤالا ژی
    if (widget.unit != null) {
      final multiOk = _unitNo >= 20;
      final bank = clozeBankFor(widget.unit!.id, target).where((e) => multiOk || !e.multi).toList()..shuffle(_rng);
      if (multiOk) bank.sort((a, b) => (b.multi ? 1 : 0) - (a.multi ? 1 : 0)); // ئێک ب ٢ جهان ل پێشیێ
      for (final e in bank.take(list.length >= 9 ? 2 : 3)) {
        final c = concepts.firstWhere((x) => x.id == e.conceptId, orElse: () => concepts[_rng.nextInt(concepts.length)]);
        list.add(Exercise(c, ExerciseType.cloze, cloze: e.info));
      }
    }
    if (concepts.length >= 4) {
      list.add(Exercise(concepts.first, ExerciseType.match, group: (concepts.toList()..shuffle(_rng)).take(4).toList()));
    }
    // 📈 ژ ساناهی بۆ زەحمەت (ب هندەک هەڕەمەکی دا هەر جار یا جودا بیت)
    final keyed = [for (final e in list) (e, _rank(e.type) + _rng.nextDouble() * 0.9)]..sort((a, b) => a.$2.compareTo(b.$2));
    final out = [for (final k in keyed) k.$1];
    _spread(out);
    // ✨ کارتێن پەیڤێن نوو: دوو ب دوو، بەری ئێکەم پرسیارا وان
    final order = <WordConcept>[];
    for (final e in out) {
      if (e.type != ExerciseType.match && fresh.contains(e.concept) && !order.contains(e.concept)) order.add(e.concept);
    }
    for (var k = 0; k < order.length && k < 6; k += 2) {
      final at = out.indexWhere((e) => e.type != ExerciseType.match && e.type != ExerciseType.intro && e.concept.id == order[k].id);
      out.insertAll(at, [for (final c in order.skip(k).take(2)) Exercise(c, ExerciseType.intro)]);
    }
    return out;
  }

  /// هەمان پەیڤ دوو جاران ل دویف ئێک نەهێت (ئەگەر بشێت)
  void _spread(List<Exercise> q) {
    for (var i = 1; i < q.length; i++) {
      if (q[i].concept.id != q[i - 1].concept.id && !(i > 1 && q[i].type == q[i - 1].type && q[i].type == q[i - 2].type)) continue;
      for (var j = i + 1; j < q.length; j++) {
        if (q[j].concept.id != q[i - 1].concept.id && q[j].type != q[i - 1].type) {
          q.insert(i, q.removeAt(j));
          break;
        }
      }
    }
  }

  /// 🏅 زێڕ: هەر پەیڤەک دوو جاران ب شێوازێن ب زەحمەت (ئاڤاکرنا رستێ، گوهداری، جهێ ڤالا، ئاخفتن)
  List<Exercise> _hardQueue(List<WordConcept> concepts) {
    const hardCycle = [
      ExerciseType.translate,
      ExerciseType.listen,
      ExerciseType.cloze,
      ExerciseType.reverse,
      ExerciseType.write,
      ExerciseType.speak,
      ExerciseType.cloze,
    ];
    final list = <Exercise>[];
    final off = _rng.nextInt(hardCycle.length);
    for (var pass = 0; pass < 2; pass++) {
      final cs = [...concepts]..shuffle(_rng);
      for (var i = 0; i < cs.length; i++) {
        final c = cs[i];
        var type = hardCycle[(i + off + pass * 3) % hardCycle.length];
        if (type == ExerciseType.listen && (!voice.canSpeak(c, target) || progress.listenPaused)) type = ExerciseType.translate;
        if (type == ExerciseType.speak && progress.speakPaused) type = ExerciseType.translate;
        if (type == ExerciseType.cloze && _clozeFor(c) == null) type = ExerciseType.translate;
        if (type == ExerciseType.write && !_canWrite(c)) type = ExerciseType.translate;
        if (type == ExerciseType.translate && _words(c.text(target)).length >= 3) type = ExerciseType.wordBank;
        list.add(Exercise(c, type));
      }
    }
    if (widget.unit != null) {
      final bank = clozeBankFor(widget.unit!.id, target).toList()..shuffle(_rng);
      bank.sort((a, b) => (b.multi ? 1 : 0) - (a.multi ? 1 : 0)); // ٢ جهێن ڤالا ل پێشیێ
      for (final e in bank.take(3)) {
        final c = concepts.firstWhere((x) => x.id == e.conceptId, orElse: () => concepts[_rng.nextInt(concepts.length)]);
        list.insert(1 + _rng.nextInt(list.length), Exercise(c, ExerciseType.cloze, cloze: e.info));
      }
    }
    if (concepts.length >= 4) {
      list.insert(list.length ~/ 2, Exercise(concepts.first, ExerciseType.match, group: (concepts.toList()..shuffle(_rng)).take(5).toList()));
    }
    _spread(list);
    return list;
  }

  /// ✂️ هەژمارا پرسیاران بکە [n]: پێشی دووبارەیێن هەمان پەیڤێ دچن (هەر پەیڤەک ئێک جار دمینیت)
  void _trimTo(int n) {
    while (queue.length > n) {
      final seen = <String, int>{};
      for (final e in queue) {
        seen[e.concept.id] = (seen[e.concept.id] ?? 0) + 1;
      }
      var k = -1;
      for (var i = queue.length - 1; i > 0; i--) {
        final e = queue[i];
        if (e.type != ExerciseType.match && (seen[e.concept.id] ?? 0) > 1) {
          k = i;
          break;
        }
      }
      if (k < 0) {
        for (var i = queue.length - 1; i > 0; i--) {
          if (queue[i].type != ExerciseType.match) {
            k = i;
            break;
          }
        }
      }
      if (k < 0) break;
      queue.removeAt(k);
    }
  }

  /// 📝 رستەکا ب جهێ ڤالا: ژ داتایێ (ئەلمانی)، یان ب خۆ ژ رستەیێن ٣+ پەیڤی
  ClozeInfo? _clozeFor(WordConcept c) {
    if (target == AppLanguage.german && c.cloze != null) return c.cloze;
    final fromBank = clozeForConcept(c.id, target);
    if (fromBank != null && (!fromBank.multi || _unitNo >= 20)) return fromBank.info;
    final text = c.text(target);
    final words = _words(text);
    if (words.length < 3) return null;
    String strip(String w) => w.replaceAll(RegExp(r'[^\p{L}\-]', unicode: true), '');
    final cands = words.map(strip).where((w) => w.length >= 3).toList()..sort((a, b) => b.length.compareTo(a.length));
    if (cands.isEmpty) return null;
    final answer = cands.first;
    final cap = answer[0] == answer[0].toUpperCase();
    final pool = <String>{
      for (final o in [...widget.concepts, ...allConcepts])
        if (o.id != c.id)
          for (final w in _words(o.text(target)).map(strip))
            if (w.length >= 3 && w != answer && !words.map(strip).contains(w) && (w[0] == w[0].toUpperCase()) == cap) w,
    }.toList();
    if (pool.length < 2) return null;
    // پێشی پەیڤێن نێزیکی درێژیێ (زەحمەتتر)
    pool.sort((a, b) => (a.length - answer.length).abs().compareTo((b.length - answer.length).abs()));
    final ds = pool.take(6).toList()..shuffle(_rng);
    final idx = text.indexOf(answer);
    final sentence = text.replaceRange(idx, idx + answer.length, '___');
    return ClozeInfo(sentence, answer, ds.take(2).toList(), c.text(native));
  }

  /// 🔇 هەر پرسیارەکا نوو ژمارەکا نوو: دەنگێ پرسیارا بەرێ ل سەر یا نوو لێنادەت
  int _qToken = 0;

  /// پەیڤا سەرەکی یا پەیڤەکێ (بێ ئارتیکل): «der Tisch» ➔ «tisch»
  static final _art = RegExp(r'^(der|die|das|the|a|an|to)\s+', caseSensitive: false);
  String? _core(WordConcept c) {
    final t = c.text(target).replaceAll(RegExp(r'[!?.,]'), '').trim().replaceFirst(_art, '');
    if (t.isEmpty || t.contains(' ') || t.contains('/')) return null;
    return t.toLowerCase();
  }

  /// ✨ کیژ پەیڤێن نوو د ڤێ پرسیارێ دا ب نیشان دیار دبن (ئێک جار بۆ هەر پەیڤەکێ)
  void _pickNewChips() {
    _chipWords = {};
    final ex = current;
    final texts = <String>[
      if (cz != null) cz!.sentence,
      if (ex.type == ExerciseType.reverse || ex.type == ExerciseType.trueFalse) ex.concept.text(target),
    ];
    if (texts.isEmpty) return;
    final tokens = {for (final t in texts) ...Glossary.wordRe.allMatches(t).map((m) => m.group(0)!.toLowerCase())};
    for (final id in _newIds) {
      if (_markedNew.contains(id)) continue;
      final c = conceptById(id) ?? (ex.concept.id == id ? ex.concept : null);
      final w = c == null ? null : _core(c);
      if (w != null && tokens.contains(w)) {
        _chipWords.add(w);
        _markedNew.add(id);
      }
    }
  }

  void _prepare() {
    _qToken++;
    voice.stopPlayback();
    TapWords.hide();
    _showMeaning = false;
    _verdict = null;
    selected = null;
    _writeCtrl.clear();
    cz = null;
    checked = false;
    isCorrect = false;
    hasPracticeRecording = false;
    _speechPct = null;
    _preloadNext();
    final ex = current;
    if (ex.type == ExerciseType.intro) {
      options = [];
      final tok = _qToken;
      Future.delayed(const Duration(milliseconds: 380), () {
        if (mounted && tok == _qToken) voice.speak(ex.concept, target);
      });
      return;
    }
    if (ex.type == ExerciseType.match) {
      matchLeft = [...ex.group]..shuffle(_rng);
      matchRight = [...ex.group]..shuffle(_rng);
      matchSelLeft = matchSelRight = null;
      matchWrong.clear();
      matchGreen.clear();
      matched.clear();
      matchMistakes = 0;
      options = [];
      return;
    }
    if (ex.type == ExerciseType.wordBank) {
      final correctWords = [for (final w in _words(ex.concept.text(target))) cleanTile(w).isEmpty ? w : cleanTile(w)];
      bankTiles = [...correctWords, ...bankDistractors(ex.concept, correctWords.toSet(), correctWords.length <= 3 ? 2 : 3, target, _rng)]
        ..shuffle(_rng);
      bankPicked = [];
      options = [];
      return;
    }
    if (ex.type == ExerciseType.pickPicture) {
      // ٢، ٣، ٤ یان ٦ وێنەیێن 3D — تنێ پەیڤێن بەرچاڤ؛ هەلبژارتن = id یێن پەیڤان
      const counts = [2, 3, 4, 4, 6];
      final n = counts[_rng.nextInt(counts.length)];
      final usedPics = <String>{picName(ex.concept) ?? ''};
      final ids = <String>[ex.concept.id];
      final pool = <WordConcept>{
        ...widget.concepts.where(hasPic).toList()..shuffle(_rng),
        ...allConcepts.where(hasPic).toList()..shuffle(_rng),
        ...allUnitsRaw.expand((u) => u.concepts).where(hasPic).toList()..shuffle(_rng),
      };
      for (final pass in [0, 1]) {
        for (final d in pool) {
          if (ids.length >= n) break;
          final pn = picName(d)!;
          if (usedPics.contains(pn) || (pass == 0 && _recentPics.contains(pn))) continue;
          usedPics.add(pn);
          ids.add(d.id);
          _picConcepts[d.id] = d;
        }
      }
      _picConcepts[ex.concept.id] = ex.concept;
      options = ids..shuffle(_rng);
      _recentPics.addAll(usedPics.where((p) => p != picName(ex.concept)));
      while (_recentPics.length > 14) {
        _recentPics.remove(_recentPics.first);
      }
      return;
    }
    if (ex.type == ExerciseType.cloze) {
      final z = ex.cloze ?? _clozeFor(ex.concept) ?? ex.concept.cloze;
      if (z == null) {
        // نابیت ئەڤ پرسیارە ب جهێ ڤالا بیت ➔ وەرگێڕان
        queue[index] = Exercise(ex.concept, ExerciseType.translate);
        _prepare();
        return;
      }
      cz = z;
      options = [z.answer, ...z.distractors]..shuffle(_rng);
      return;
    }
    if (ex.type == ExerciseType.trueFalse) {
      // نیڤا جاران دروستە، نیڤا جاران پەیڤەکا دی
      final wrong = smartDistractors(ex.concept, 1, target, native, rng: _rng, prefer: widget.concepts).firstOrNull;
      tfCandidate = (_rng.nextBool() || wrong == null) ? ex.concept : wrong;
      options = ['yes', 'no'];
      return;
    }
    // زمانێ بەرسڤان
    final answerLang = ex.type == ExerciseType.translate ? target : native;
    final correct = ex.concept.text(answerLang);
    // 🎯 هەلبژارتنێن زیرەک: ژ هەمان جۆر و بابەتی (٣ ل دەستپێکا پەیڤا نوو، پاشان ٤)
    final n = _newIds.contains(ex.concept.id) && ex.type == ExerciseType.reverse ? 2 : 3;
    options = <String>{
      correct,
      for (final d in smartDistractors(ex.concept, n, target, native, rng: _rng, prefer: widget.concepts)) d.text(answerLang),
    }.toList()
      ..shuffle(_rng);

    if (ex.type == ExerciseType.listen) {
      final tok = _qToken;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && tok == _qToken) voice.speak(ex.concept, target);
      });
    }
  }

  /// ⚡ دەنگێ ٢ پرسیارێن بهێت ژ نوکە بار بکە ➔ بێ چاڤەڕێبوون
  void _preloadNext() {
    for (final e in queue.skip(index).take(3)) {
      voice.preload(e.concept.text(target), target);
      if (e.type == ExerciseType.intro) {
        for (final x in examplesFor(e.concept, target).take(2)) {
          voice.preload(x.text, target);
        }
      }
      final z = e.cloze;
      if (z != null) voice.preload(clozeSpeech(z), target);
    }
  }

  /// 🙊 / 🔇 — ئەڤ پرسیارە و یێن وەکی وێ بۆ ٥ خولەکان ب جۆرەکێ دی دهێنە گوهۆڕین
  void _skipVoice(ExerciseType kind) {
    if (kind == ExerciseType.speak) {
      progress.pauseSpeak();
    } else {
      progress.pauseListen();
    }
    voice.stopPlayback();
    final replacement = kind == ExerciseType.speak ? ExerciseType.reverse : ExerciseType.translate;
    for (var k = index; k < queue.length; k++) {
      if (queue[k].type == kind) queue[k] = Exercise(queue[k].concept, replacement);
    }
    setState(_prepare);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(tr(
          native,
          kind == ExerciseType.speak ? 'باشە 👍 بۆ ٥ خولەکان پرسیارێن ئاخفتنێ نائێن.' : 'باشە 👍 بۆ ٥ خولەکان پرسیارێن گوهداریێ نائێن.',
          'Okay 👍 5 Minuten lang keine ${kind == ExerciseType.speak ? 'Sprech' : 'Hör'}übungen.',
          'Okay 👍 no ${kind == ExerciseType.speak ? 'speaking' : 'listening'} exercises for 5 minutes.')),
    ));
  }

  Widget _skipButton(ExerciseType kind) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Center(
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.fg70, side: BorderSide(color: AppColors.fg24),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)),
            onPressed: checked ? null : () => _skipVoice(kind),
            icon: Text(kind == ExerciseType.speak ? '🙊' : '🔇', style: const TextStyle(fontSize: 18)),
            label: Text(kind == ExerciseType.speak
                ? tr(native, 'نوکە نەشێم باخڤم', 'Kann gerade nicht sprechen', "Can't speak now")
                : tr(native, 'نوکە نەشێم گوهداریێ بکەم', 'Kann gerade nicht hören', "Can't listen now")),
          ),
        ),
      );

  String get _correctAnswer => switch (current.type) {
        ExerciseType.pickPicture => current.concept.id,
        ExerciseType.trueFalse => tfCandidate?.id == current.concept.id ? 'yes' : 'no',
        ExerciseType.cloze => cz?.answer ?? '',
        _ => current.concept.text(
            current.type == ExerciseType.translate || current.type == ExerciseType.wordBank || current.type == ExerciseType.write
                ? target
                : native),
      };

  String _praiseText = '', _comfortText = '';

  Future<void> _check() async {
    final ex = current;
    _praiseText = native == AppLanguage.badini ? randomPraise() : tr(native, '', 'Super! 🎉', 'Great! 🎉');
    _comfortText = native == AppLanguage.badini ? randomComfort() : tr(native, '', 'Fast! 💪', 'Almost! 💪');
    AnswerResult? v;
    // 🇩🇪 بەرسڤ ب زمانێ فێربوونێ: شێوازەکێ دی یێ هەمان رامانێ ژی دروستە (دگەل تێبینیێ)
    if ((ex.type == ExerciseType.translate || ex.type == ExerciseType.cloze) && selected != null && selected != _correctAnswer) {
      v = judgeAnswer(selected!, _correctAnswer, target, ui: native);
    }
    // ✍️ نڤیسین: پیت ب پیت + پیتا مەزن (ناڤ) + خەلەتیێن بچووک ب نیشاندانا راستکرنێ
    if (ex.type == ExerciseType.write) {
      _writeFocus.unfocus();
      v = judgeAnswer(selected ?? '', _correctAnswer, target, typed: true, ui: native);
    }
    if (ex.type == ExerciseType.wordBank) {
      final built = bankPicked.map((i) => bankTiles[i]).join(' ');
      if (built != ex.concept.text(target)) {
        final j = judgeAnswer(built, ex.concept.text(target), target, ui: native);
        if (j.verdict == Verdict.exact) v = j; // تنێ خالبەندی جودا بوو
      }
    }
    final ok = switch (ex.type) {
      ExerciseType.speak => true, // 🗣️ ناسینا دەنگی ١٠٠٪ نینە: دل ناچن
      ExerciseType.match => matched.length == ex.group.length,
      ExerciseType.wordBank => bankPicked.map((i) => bankTiles[i]).join(' ') == ex.concept.text(target) || (v?.accepted ?? false),
      ExerciseType.write => v?.accepted ?? false,
      _ => selected == _correctAnswer || (v?.accepted ?? false),
    };
    setState(() {
      checked = true;
      isCorrect = ok;
      _verdict = v;
    });
    if (ok) {
      Sfx.correct();
    } else if (ex.type != ExerciseType.match) {
      Sfx.wrong();
    }
    // ⚡ کۆمبۆ + XP بۆ ڤێ بەرسڤێ
    var gained = ex.type == ExerciseType.speak ? ((_speechPct ?? 100) >= 50 ? 2 : 0) : progress.registerAnswer(ok);
    if (widget.redo && gained > 0) gained = 1; // 🔁 دووبارەکرن: XP ١ بۆ هەر بەرسڤەکێ
    answerXp += gained;
    if (gained > 0) showXpPop(context, gained, combo: progress.combo);
    if (ok && ex.type != ExerciseType.speak && progress.combo > 0 && progress.combo % 5 == 0) {
      Sfx.star();
      showComboToast(context, progress.combo, native);
    }
    if (ok && index < _firstRound && ex.type != ExerciseType.speak) firstCorrect++;
    if (ex.type == ExerciseType.speak && index < _firstRound) firstCorrect++;
    // پشتی پشکنینێ دەنگێ دروست لێدە
    // (تنێ ئەگەر بکارهێنەر هێشتا ل سەر هەمان پرسیارێ بیت)
    final tok = _qToken;
    bool still() => mounted && tok == _qToken;
    if (ex.type == ExerciseType.cloze && cz != null) {
      final full = clozeSpeech(cz!);
      Future.delayed(const Duration(milliseconds: 450), () {
        if (still()) voice.speakText(full, target);
      });
    } else if (ex.type != ExerciseType.listen && ex.type != ExerciseType.match) {
      Future.delayed(const Duration(milliseconds: 450), () {
        if (still()) voice.speak(ex.concept, target);
      });
    }

    if (ex.type == ExerciseType.match) {
      // جووتکرن: دل ناچن؛ پەیڤێن خەلەت ل دویماهیا قۆناغێ دزڤڕن (هەلبژارتن + د رستێ دا)
      if (ok) correctCount++;
      for (final id in matchMissed) {
        final c = ex.group.firstWhere((g) => g.id == id);
        await progress.recordMistake(id);
        final room = widget.maxQuestions <= 0 || queue.length < widget.maxQuestions + 2;
        if (room && _requeued.add(id)) {
          queue.add(Exercise(c, _rng.nextBool() ? ExerciseType.translate : ExerciseType.reverse));
          if (widget.maxQuestions <= 0 && _clozeFor(c) != null) queue.add(Exercise(c, ExerciseType.cloze));
        }
      }
      return;
    }
    if (ex.type != ExerciseType.speak) await progress.recordAnswer(ex.concept.id, ok);
    if (ok) {
      correctCount++;
      await progress.clearMistake(ex.concept.id);
    } else {
      await progress.loseHeart();
      await progress.recordMistake(ex.concept.id);
      // 🏅 زێڕ: پتر ژ ٢ پرسیارێن زێدە نا (دا هەژمار درێژ نەبیت)
      final room = widget.maxQuestions <= 0 || queue.length < widget.maxQuestions + 2;
      if (room && !_requeued.contains(ex.concept.id)) {
        _requeued.add(ex.concept.id);
        queue.add(Exercise(ex.concept, ExerciseType.translate));
      }
    }
  }

  Future<void> _continue() async {
    if (progress.hearts <= 0) {
      await _outOfHearts();
      return;
    }
    if (index + 1 < queue.length) {
      setState(() {
        index++;
        _prepare();
        _pickNewChips();
      });
      _saveResume(); // ⏯️ ئەگەر نوکە دەرکەڤیت، ژ ڤێرێ بەردەوام دبیت
    } else {
      if (widget.resumeKey != null) await LessonResume.clear(widget.resumeKey!);
      await _finish();
    }
  }

  Future<void> _outOfHearts() async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(tr(native, 'دلێن تە نەمان 💔', 'Keine Herzen mehr 💔', 'Out of hearts 💔')),
        content: Text(tr(native, 'هەر خولەکەکێ دلەک ب خۆ دزڤڕیت ❤️ هندەکێ بێهنا خۆ ڤەدە و بزڤڕە!',
            'Jede Minute kommt ein Herz zurück ❤️', 'A heart comes back every minute ❤️')),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _finish() async {
    final xp = (widget.redo ? 0 : 10) + answerXp;
    final percent = totalInitial == 0 ? 100 : (firstCorrect * 100 / totalInitial).round().clamp(0, 100);
    final perfect = percent >= 100;
    await progress.completeLesson(unitId: widget.countUnit ? widget.unit?.id : null, earnedXp: xp, perfect: perfect, percent: percent);
    widget.onDone?.call(percent);
    perfect ? Sfx.perfect() : Sfx.done();
    if (!mounted) return;
    final unit = widget.unit, concepts = widget.concepts;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _ResultScreen(
          xp: xp,
          perfect: perfect,
          lang: native,
          percent: percent,
          correct: firstCorrect.clamp(0, totalInitial),
          total: totalInitial,
          time: _watch.elapsed,
          onRetry: (ctx) => Navigator.pushReplacement(
              ctx,
              MaterialPageRoute(
                  builder: (_) => InteractiveLessonScreen(
                      unit: unit,
                      concepts: concepts,
                      countUnit: widget.countUnit,
                      hard: widget.hard,
                      redo: widget.redo || !widget.countUnit, // 🛤️ دووبارەکرنا هەمان کۆرسێ ➔ XP ١
                      pronounTier: widget.pronounTier,
                      pronounCount: widget.pronounCount,
                      onDone: widget.countUnit ? widget.onDone : null))),
        ),
      ),
    );
  }

  // ───────────────────────── UI ─────────────────────────

  Color get _stateColor => isCorrect ? ((_verdict?.soft ?? false) ? AppColors.orange : AppColors.green) : AppColors.red;

  @override
  Widget build(BuildContext context) {
    final ex = current;
    final intro = ex.type == ExerciseType.intro;
    final canContinue = switch (ex.type) {
      ExerciseType.intro => true,
      ExerciseType.speak => hasPracticeRecording,
      ExerciseType.match => checked,
      ExerciseType.wordBank => bankPicked.isNotEmpty,
      ExerciseType.write => (selected ?? '').trim().isNotEmpty,
      _ => selected != null,
    };
    final short = MediaQuery.sizeOf(context).height < 740;

    return Directionality(
      textDirection: native.direction,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: Icon(Icons.close_rounded, color: AppColors.fg70, size: 28), onPressed: () => Navigator.pop(context)),
          titleSpacing: 0,
          title: ListenableBuilder(
            listenable: progress,
            builder: (_, __) => Row(children: [
              Expanded(child: ComboBar(value: (index + (checked ? 1 : 0)) / queue.length, combo: progress.combo, height: 15)),
              ComboBadge(combo: progress.combo),
            ]),
          ),
          actions: [
            const SizedBox(width: 12),
            ListenableBuilder(listenable: progress, builder: (_, __) => _HeartCount(progress.hearts)),
            const SizedBox(width: 14),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                // 🎬 هەر پرسیارەکا نوو ب نەرمی دهێتە ژوور
                child: KeyedSubtree(
                  key: ValueKey('q$index'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (intro)
                        _introArea(ex)
                      else ...[
                        MascotSays(
                          mood: !checked
                              ? switch (ex.type) {
                                  ExerciseType.listen => MascotMood.listen,
                                  ExerciseType.speak => MascotMood.speak,
                                  _ => MascotMood.ask,
                                }
                              : (isCorrect ? MascotMood.happy : MascotMood.sad),
                          text: !checked ? _instruction(ex.type) : (isCorrect ? _praiseText : _comfortText),
                          height: short ? 96 : 122,
                          textDirection: native.direction,
                        ),
                        const SizedBox(height: 8),
                        if (ex.type == ExerciseType.match)
                          Appear(child: _matchArea(ex))
                        else ...[
                          Appear(child: _promptCard(ex)),
                          const SizedBox(height: 16),
                          if (ex.type == ExerciseType.speak) ...[
                            _speakArea(ex),
                            _skipButton(ExerciseType.speak),
                          ] else if (ex.type == ExerciseType.pickPicture)
                            _pictureGrid()
                          else if (ex.type == ExerciseType.trueFalse)
                            Appear(index: 1, child: _trueFalseButtons())
                          else if (ex.type == ExerciseType.wordBank)
                            Appear(index: 1, child: _wordBankArea(ex))
                          else if (ex.type == ExerciseType.write)
                            Appear(index: 1, child: _writeArea(ex))
                          else
                            ..._optionTiles(),
                          if (ex.type == ExerciseType.listen) _skipButton(ExerciseType.listen),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (checked)
              FeedbackSheet(key: ValueKey('fb$index'), color: _stateColor, ok: isCorrect, soft: _verdict?.soft ?? false, title: _feedbackTitle(ex), body: _feedbackBody(ex), buttonLabel: tr(native, 'بەردەوام بە', 'Weiter', 'CONTINUE'), onContinue: _continue)
            else
              Container(
                decoration: BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.fg10, width: 1.5))),
                padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + MediaQuery.paddingOf(context).bottom * 0.6),
                width: double.infinity,
                child: BigButton(
                  label: intro ? tr(native, 'تێگەهشتم 👍', 'Verstanden 👍', 'GOT IT 👍') : tr(native, 'پشکنین', 'Prüfen', 'CHECK'),
                  color: intro ? AppColors.accent : AppColors.green,
                  onPressed: !canContinue ? null : (intro ? _continue : _check),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  // ───────── ✨ پەیڤا نوو ─────────
  Widget _introArea(Exercise ex) {
    final c = ex.concept;
    final t = c.text(target);
    final art = target == AppLanguage.german ? articleTint(t) : null;
    final col = art ?? AppColors.accent;
    final exs = examplesFor(c, target).take(2).toList();
    final keys = KaraokeText.keysOf(t);
    final long = t.length > 18;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Appear(
        child: Row(children: [
          const EmojiPic('✨', size: 26),
          const SizedBox(width: 8),
          Text(
              kindOf(c, target) == WordKind.sentence
                  ? tr(native, 'رستەیەکا نوو', 'Neuer Satz', 'New sentence')
                  : tr(native, 'پەیڤەکا نوو', 'Neues Wort', 'New word'),
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: col)),
        ]),
      ),
      const SizedBox(height: 12),
      Appear(
        index: 1,
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [
              Color.alphaBlend(col.withValues(alpha: AppColors.dark ? 0.26 : 0.16), AppColors.card),
              AppColors.card,
            ]),
            border: Border.all(color: col.withValues(alpha: 0.45), width: 2),
            boxShadow: [BoxShadow(color: Color.alphaBlend(col.withValues(alpha: 0.35), AppColors.optionLip), offset: const Offset(0, 5))],
          ),
          child: Column(children: [
            if (c.emoji.isNotEmpty || hasPic(c)) _Floating(child: ConceptPic(c, size: long ? 104 : 136)),
            const SizedBox(height: 12),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 8, children: [
                if (art != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: art, borderRadius: BorderRadius.circular(12)),
                    child: Text(t.split(' ').first, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                  ),
                KaraokeText(art != null ? t.substring(4) : t,
                    lang: target,
                    color: col,
                    align: TextAlign.center,
                    tappable: kindOf(c, target) != WordKind.noun,
                    style: TextStyle(fontSize: long ? 25 : 34, fontWeight: FontWeight.w900, color: AppColors.fg, height: 1.3)),
              ]),
            ),
            const SizedBox(height: 6),
            Text(c.text(native),
                textDirection: native.direction,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: long ? 20 : 25, fontWeight: FontWeight.bold, color: AppColors.goldText, height: 1.5)),
            if (c.hint(target).trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(c.hint(target), textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: AppColors.fg60, height: 1.5)),
              ),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SoundButton(size: 60, color: col, onTap: () => voice.speak(c, target)),
              const SizedBox(width: 14),
              _turtle(() => voice.speak(c, target, rate: 0.7), 46),
            ]),
          ]),
        ),
      ),
      if (exs.isNotEmpty) ...[
        const SizedBox(height: 18),
        Appear(
          index: 3,
          child: Text(tr(native, 'د رستێ دا', 'Im Satz', 'In a sentence'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.fg70)),
        ),
        const SizedBox(height: 8),
        for (var k = 0; k < exs.length; k++)
          Appear(index: 4 + k * 2, child: ExampleCard(text: exs[k].text, meaning: exs[k].ku, lang: target, highlight: keys, color: col)),
      ],
    ]);
  }

  Widget _turtle(VoidCallback onTap, double size) => SizedBox(
        width: size,
        height: size + 4,
        child: Pressable(
          onTap: onTap,
          sound: false,
          face: AppColors.card,
          lip: AppColors.optionLip,
          border: AppColors.fg12,
          radius: size * 0.36,
          padding: EdgeInsets.zero,
          alignment: Alignment.center,
          child: EmojiPic('🐢', size: size * 0.62),
        ),
      );

  String _instruction(ExerciseType t) => switch (t) {
        ExerciseType.intro => '',
        ExerciseType.translate => tr(native, 'ب ${target == AppLanguage.german ? 'ئەلمانی' : 'ئینگلیزی'} چەوا دهێتە گۆتن؟', 'Übersetze:', 'Translate this:'),
        ExerciseType.reverse => tr(native, 'رامانا ڤێ چییە؟', 'Was bedeutet das?', 'What does this mean?'),
        ExerciseType.listen => tr(native, 'گوهداری بکە و رامانێ هەلبژێرە', 'Hör zu und wähle die Bedeutung', 'Listen and pick the meaning'),
        ExerciseType.speak => tr(native, 'ب دەنگێ خۆ بێژە', 'Sprich es laut aus', 'Say it out loud'),
        ExerciseType.match => tr(native, 'جووتان پێکڤە گرێبدە', 'Finde die Paare', 'Match the pairs'),
        ExerciseType.wordBank => tr(native, 'رستێ ئاڤا بکە', 'Bilde den Satz', 'Build the sentence'),
        ExerciseType.pickPicture => tr(native, 'وێنەیێ دروست هەلبژێرە', 'Wähle das richtige Bild', 'Pick the right picture'),
        ExerciseType.trueFalse => tr(native, 'ئەڤە دروستە یان خەلەتە؟', 'Richtig oder falsch?', 'True or false?'),
        ExerciseType.cloze => tr(native, 'جهێ ڤالا پڕ بکە', 'Ergänze die Lücke', 'Fill in the blank'),
        ExerciseType.write => tr(native, 'ب ${target == AppLanguage.german ? 'ئەلمانی' : 'ئینگلیزی'} بنڤیسە', 'Schreib es auf ${target.title}', 'Type it in ${target.title}'),
      };

  BoxDecoration get _cardBox => BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.fg12, width: 2),
      );

  Widget _promptCard(Exercise ex) {
    final c = ex.concept;
    if (ex.type == ExerciseType.cloze && cz != null) return _clozeCard(c, cz!);
    if (ex.type == ExerciseType.pickPicture || ex.type == ExerciseType.trueFalse) {
      final shown = ex.type == ExerciseType.trueFalse ? (tfCandidate ?? c) : c;
      final tf = ex.type == ExerciseType.trueFalse;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: _cardBox,
        child: Column(children: [
          if (tf) ...[
            if (c.emoji.isNotEmpty || hasPic(c)) ...[ConceptPic(c, size: 84), const SizedBox(height: 6)],
            Text(c.text(native),
                textDirection: native.direction, textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: AppColors.fg70)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Icon(Icons.swap_vert_rounded, size: 28, color: AppColors.goldText),
            ),
          ],
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              SoundButton(onTap: () => voice.speak(shown, target), size: 44),
              const SizedBox(width: 14),
              Flexible(
                child: KaraokeText(shown.text(target),
                    lang: target, align: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.35)),
              ),
            ]),
          ),
          if (checked && !tf) ...[
            const SizedBox(height: 6),
            Text(c.text(native), textDirection: native.direction, style: TextStyle(color: AppColors.fg60, fontSize: 17)),
          ],
        ]),
      );
    }
    final showNative = ex.type == ExerciseType.translate || ex.type == ExerciseType.wordBank || ex.type == ExerciseType.write;
    final isListen = ex.type == ExerciseType.listen;
    final pic = c.emoji.isNotEmpty || hasPic(c);

    if (isListen) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: _cardBox,
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _PulseSound(onTap: () => voice.speak(c, target), size: 84),
            const SizedBox(width: 18),
            _turtle(() => voice.speak(c, target, rate: 0.7), 54),
          ]),
          if (checked) ...[
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (pic) ...[ConceptPic(c, size: 44), const SizedBox(width: 10)],
              Flexible(
                child: Text(c.text(target),
                    textDirection: target.direction, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ),
            ]),
          ],
        ]),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: _cardBox,
      child: Column(
        children: [
          if (pic) ...[ConceptPic(c, size: ex.type == ExerciseType.write || ex.type == ExerciseType.wordBank ? 84 : 100), const SizedBox(height: 8)],
          if (showNative)
            Text(
              c.text(native),
              textDirection: native.direction,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: AppColors.fg, height: 1.4),
            )
          else ...[
            // 👆 پەیڤێن زمانێ فێربوونێ دهێنە تبلکرن ➔ رامان + ئارتیکل
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (voice.canSpeak(c, target)) ...[SoundButton(onTap: () => voice.speak(c, target), size: 44), const SizedBox(width: 14)],
                Flexible(
                  child: TapWords(c.text(target),
                      lang: target, chips: _chipWords, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.35)),
                ),
              ]),
            ),
            if (ex.type == ExerciseType.speak) ...[
              const SizedBox(height: 6),
              Text(c.text(native), textDirection: native.direction, style: TextStyle(color: AppColors.fg60, fontSize: 17)),
            ],
          ],
          // 💡 خواندن: ل پرسیارێن نڤیسین/ئاڤاکرنێ/وەرگێڕانێ تنێ پشتی بەرسڤێ (دا بەرسڤێ ئاشکرا نەکەت)
          if ((!showNative || checked) && c.hint(target).trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(c.hint(target), textAlign: TextAlign.center, style: TextStyle(fontSize: 14.5, color: AppColors.accent, height: 1.45)),
            ),
        ],
      ),
    );
  }

  /// 📝 رستە ب جهێ ڤالا: «Ich esse einen [____].» + وەرگێڕان
  Widget _clozeCard(WordConcept c, ClozeInfo z) {
    final fill = checked ? z.answer : selected;
    final parts = z.sentence.split('___');
    final fills = (fill ?? '').split(' … ');
    final spans = <InlineSpan>[];
    _clearTaps();
    final open = checked || _showMeaning;
    for (var k = 0; k < parts.length; k++) {
      // 👆 هەر پەیڤەک دهێتە تبلکرن ➔ رامان + ئارتیکل
      spans.addAll(TapWords.spans(context, parts[k], target, _tapRec,
          chips: _chipWords, base: TextStyle(fontSize: 25, fontWeight: FontWeight.w600, height: 1.7, color: AppColors.fg)));
      if (k < parts.length - 1) {
        final word = fill == null ? null : (k < fills.length ? fills[k] : fills.last);
        final color = !checked ? AppColors.accent : (isCorrect ? ((_verdict?.soft ?? false) ? AppColors.orange : AppColors.green) : AppColors.red);
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            constraints: const BoxConstraints(minWidth: 70),
            decoration: BoxDecoration(
              color: word == null ? Colors.transparent : color.withValues(alpha: 0.18),
              border: Border.all(color: word == null ? AppColors.fg38 : color, width: 2.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(word ?? ' ', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: word == null ? null : color)),
          ),
        ));
      }
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardBox,
      child: Column(children: [
        if (current.cloze == null && (c.emoji.isNotEmpty || hasPic(c))) ConceptPic(c, size: 80),
        const SizedBox(height: 8),
        Text.rich(TextSpan(children: spans),
            textDirection: target.direction,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600, height: 1.7, color: AppColors.fg)),
        const SizedBox(height: 6),
        // 👁️ چاڤێ گرتی ل زاویێ: ڤەکە ➔ رامانا هەمی رستێ ل بنی دیار دبیت
        if (!checked)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _showMeaning = !_showMeaning),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _showMeaning ? AppColors.accent.withValues(alpha: 0.16) : AppColors.cardAlt,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _showMeaning ? AppColors.accent : AppColors.fg12, width: 1.5),
                  ),
                  child: Icon(_showMeaning ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      size: 22, color: _showMeaning ? AppColors.accent : AppColors.fg54),
                ),
              ),
              const Spacer(),
              Text(tr(native, '👆 تبلا خۆ ل پەیڤێ بدە', '👆 Wort antippen', '👆 Tap a word'),
                  textDirection: native.direction, style: TextStyle(fontSize: 12.5, color: AppColors.fg38)),
            ]),
          ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: !open
              ? const SizedBox(width: double.infinity)
              : Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.cardAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.4), width: 1.5),
                  ),
                  child: Text('💬 ${z.ku}',
                      textDirection: native.direction,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w600, height: 1.6, color: AppColors.fg)),
                ),
        ),
      ]),
    );
  }

  List<Widget> _optionTiles() {
    final answerLang = current.type == ExerciseType.translate || current.type == ExerciseType.cloze ? target : native;
    return [
      for (var k = 0; k < options.length; k++)
        Appear(
          index: k + 1,
          child: OptionTile(
            text: options[k],
            selected: selected == options[k],
            stateColor: !checked
                ? null
                : (options[k] == _correctAnswer
                    ? AppColors.green
                    : (options[k] == selected ? (isCorrect ? AppColors.orange : AppColors.red) : null)),
            textDirection: answerLang.direction,
            onTap: checked ? null : () => setState(() => selected = options[k]),
          ),
        ),
    ];
  }

  /// 🖼️ تۆڕا وێنەیان (٢ / ٣ / ٤ / ٦)
  Widget _pictureGrid() {
    final n = options.length;
    final cols = n == 3 || n == 6 ? 3 : 2;
    return GridView.count(
      crossAxisCount: cols,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 12,
      childAspectRatio: cols == 3 ? 0.95 : 1.12,
      children: [
        for (var k = 0; k < n; k++)
          Appear(
            index: k + 1,
            child: StateFx(
              state: !checked ? 0 : (options[k] == _correctAnswer ? 1 : (options[k] == selected ? 2 : 0)),
              child: Pressable(
                onTap: checked ? null : () => setState(() => selected = options[k]),
                face: Color.alphaBlend(
                    _pickColor(options[k]).withValues(alpha: selected == options[k] || (checked && options[k] == _correctAnswer) ? 0.2 : 0),
                    AppColors.card),
                lip: selected == options[k] || (checked && options[k] == _correctAnswer) ? lipOf(_pickColor(options[k]), 0.12) : AppColors.optionLip,
                border: _pickColor(options[k]),
                borderWidth: 2.5,
                radius: 20,
                padding: const EdgeInsets.all(8),
                alignment: Alignment.center,
                child: _picConcepts[options[k]] == null ? const SizedBox() : ConceptPic(_picConcepts[options[k]]!, size: cols == 3 ? 84 : 122),
              ),
            ),
          ),
      ],
    );
  }

  Color _pickColor(String o) {
    if (checked && o == _correctAnswer) return AppColors.green;
    if (checked && o == selected) return AppColors.red;
    return selected == o ? AppColors.accent : AppColors.fg12;
  }

  /// ✅ / ❌
  Widget _trueFalseButtons() {
    Widget btn(String v, IconData icon, Color col, String label) => Expanded(
          child: StateFx(
            state: !checked ? 0 : (v == _correctAnswer ? 1 : (v == selected ? 2 : 0)),
            child: Pressable(
              onTap: checked ? null : () => setState(() => selected = v),
              face: Color.alphaBlend(_pickColor(v).withValues(alpha: selected == v || (checked && v == _correctAnswer) ? 0.2 : 0), AppColors.card),
              lip: selected == v || (checked && v == _correctAnswer) ? lipOf(_pickColor(v), 0.12) : AppColors.optionLip,
              border: _pickColor(v),
              borderWidth: 2.5,
              radius: 20,
              depth: 5,
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(18)),
                  child: Icon(icon, color: Colors.white, size: 38),
                ),
                const SizedBox(height: 8),
                Text(label, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.fg)),
              ]),
            ),
          ),
        );
    return Row(children: [
      btn('yes', Icons.check_rounded, AppColors.green, tr(native, 'دروستە', 'Richtig', 'True')),
      const SizedBox(width: 14),
      btn('no', Icons.close_rounded, AppColors.red, tr(native, 'خەلەتە', 'Falsch', 'False')),
    ]);
  }

  int? _speechPct; // 🗣️ ئەنجاما ناسینا گۆتنێ

  Widget _speakArea(Exercise ex) {
    if (speechSupported && target.ttsCode != null) {
      return SpeakCheck(
        key: ValueKey('speak_$index'),
        target: ex.concept.text(target),
        lang: target,
        onResult: (sc) => setState(() {
          _speechPct = sc.percent;
          hasPracticeRecording = true;
        }),
      );
    }
    final practice = voice.practiceRecording;
    return Column(
      children: [
        RecordButton(
          size: 96,
          onStart: () => voice.startRecording(practice: true),
          onStop: () async {
            final p = await voice.stopRecording();
            if (p != null) {
              setState(() => hasPracticeRecording = true);
              await voice.playFile(p);
            }
          },
          hintText: tr(native, 'دەست ب سەر دا بگرە و باخڤە', 'Gedrückt halten und sprechen', 'Hold and speak'),
        ),
        const SizedBox(height: 16),
        if (hasPracticeRecording && practice != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => voice.playFile(practice),
                icon: const Icon(Icons.person_rounded),
                label: Text(tr(native, 'دەنگێ من', 'Meine', 'Mine')),
              ),
              const SizedBox(width: 12),
              if (voice.canSpeak(ex.concept, target))
                OutlinedButton.icon(
                  onPressed: () => voice.speak(ex.concept, target),
                  icon: const Icon(Icons.record_voice_over_rounded),
                  label: Text(tr(native, 'نموونە', 'Vorlage', 'Model')),
                ),
            ],
          ),
      ],
    );
  }

  // ───────── 🔗 جووتکرن ─────────
  Widget _matchArea(Exercise ex) {
    Widget tile(WordConcept c, AppLanguage lang, bool left, int k) {
      final id = c.id;
      final isMatched = matched.contains(id);
      final isSel = left ? matchSelLeft == id : matchSelRight == id;
      final isWrong = matchWrong.contains('${left ? 'L' : 'R'}$id');
      final isGreen = matchGreen.contains(id);
      return Appear(
        index: k,
        child: OptionTile(
          text: c.text(lang),
          minHeight: 64,
          selected: isSel,
          dim: isMatched && !isGreen,
          textDirection: lang.direction,
          stateColor: isGreen ? AppColors.green : (isWrong ? AppColors.red : null),
          onTap: isMatched || checked || matchWrong.isNotEmpty
              ? null
              : () {
                  if (!left) voice.speak(c, target);
                  setState(() {
                    if (left) {
                      matchSelLeft = id;
                    } else {
                      matchSelRight = id;
                    }
                  });
                  _tryMatch();
                },
        ),
      );
    }

    // هەر رێزەک ب هەمان بلنداهی (نڤیسینا درێژ ل لایەکی لایێ دی ژی مەزن دکەت)
    return Column(children: [
      const SizedBox(height: 6),
      for (var k = 0; k < matchLeft.length; k++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: tile(matchLeft[k], native, true, k)),
            const SizedBox(width: 14),
            Expanded(child: tile(matchRight[k], target, false, k)),
          ]),
        ),
    ]);
  }

  /// ✅ جووتێ دروست: جارەکێ کەسک دبیت · ❌ خەلەت: هەردوو سۆر دبن (١ و ٢ چ نابیت)،
  /// جارا ٣ێ پرسیار دبۆریت و پەیڤێن خەلەت ل دویماهیا قۆناغێ دزڤڕن
  Future<void> _tryMatch() async {
    final l = matchSelLeft, r = matchSelRight;
    if (l == null || r == null) return;
    if (l == r) {
      Sfx.pair(matched.length);
      setState(() {
        matched.add(l);
        matchGreen.add(l);
        matchSelLeft = matchSelRight = null;
      });
      Future.delayed(const Duration(milliseconds: 650), () {
        if (mounted) setState(() => matchGreen.remove(l));
      });
      if (matched.length == current.group.length) await _check();
    } else {
      Sfx.wrong();
      setState(() {
        matchWrong
          ..add('L$l')
          ..add('R$r');
        matchMistakes++;
        matchMissed
          ..add(l)
          ..add(r);
      });
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      setState(() {
        matchWrong.clear();
        matchSelLeft = matchSelRight = null;
      });
      if (matchMistakes >= 3 && !checked) await _check();
    }
  }

  // ───────── 🧩 ئاڤاکرنا رستێ ─────────
  /// ✍️ خانەیا نڤیسینێ + پیتێن تایبەت یێن ئەلمانی
  Widget _writeArea(Exercise ex) {
    void insert(String ch) {
      final sel = _writeCtrl.selection;
      final t = _writeCtrl.text;
      final start = sel.isValid ? sel.start : t.length, end = sel.isValid ? sel.end : t.length;
      final nt = t.replaceRange(start, end, ch);
      _writeCtrl.value = TextEditingValue(text: nt, selection: TextSelection.collapsed(offset: start + ch.length));
      setState(() => selected = nt);
      _writeFocus.requestFocus();
    }

    final border = !checked
        ? AppColors.accent
        : (isCorrect ? ((_verdict?.soft ?? false) ? AppColors.orange : AppColors.green) : AppColors.red);
    return Directionality(
      textDirection: target.direction,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _writeCtrl,
          focusNode: _writeFocus,
          readOnly: checked,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          minLines: 1,
          maxLines: 3,
          onChanged: (t) => setState(() => selected = t),
          onSubmitted: (_) {
            if (!checked && (selected ?? '').trim().isNotEmpty) _check();
          },
          decoration: InputDecoration(
            hintText: tr(native, 'ل ڤێرێ بنڤیسە…', 'Hier schreiben…', 'Type here…'),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border, width: 2)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border, width: 2.5)),
          ),
        ),
        if (target == AppLanguage.german && !checked) ...[
          const SizedBox(height: 10),
          Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (final ch in const ['ä', 'ö', 'ü', 'ß', 'Ä', 'Ö', 'Ü'])
              ActionChip(
                label: Text(ch, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                backgroundColor: AppColors.card,
                side: BorderSide(color: AppColors.fg24, width: 1.5),
                onPressed: () => insert(ch),
              ),
          ]),
        ],
      ]),
    );
  }

  /// ↔️ پەیڤەکا د ریزا بەرسڤێ دا: بکێشە و ل سەر پەیڤەکا دی بهێلە ➔ دچیتە جهێ وێ
  Widget _dragChip(int k, Widget child) {
    if (checked) return child;
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != k,
      onAcceptWithDetails: (d) => setState(() {
        final item = bankPicked.removeAt(d.data);
        bankPicked.insert(k, item);
      }),
      builder: (_, cand, __) => Draggable<int>(
        data: k,
        feedback: Material(color: Colors.transparent, child: Opacity(opacity: 0.9, child: child)),
        childWhenDragging: Opacity(opacity: 0.25, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: cand.isEmpty
              ? null
              : BoxDecoration(border: Border(left: BorderSide(color: AppColors.accent, width: 3), right: BorderSide(color: AppColors.accent, width: 3))),
          child: child,
        ),
      ),
    );
  }

  Widget _wordBankArea(Exercise ex) {
    Widget chip(int i, {required bool inAnswer}) => Padding(
          padding: const EdgeInsets.all(4),
          child: WordChip(
            bankTiles[i],
            state: !checked || !inAnswer ? null : _stateColor,
            onTap: checked
                ? null
                : () {
                    Sfx.pick();
                    setState(() {
                      if (inAnswer) {
                        bankPicked.remove(i);
                      } else {
                        bankPicked.add(i);
                      }
                    });
                  },
          ),
        );

    return Directionality(
      textDirection: target.direction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // خەتێ بەرسڤێ
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 74),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.cardAlt,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: checked ? _stateColor : (bankPicked.isEmpty ? AppColors.fg12 : AppColors.accent.withValues(alpha: 0.5)), width: 2),
            ),
            // ↔️ پەیڤان بکێشە دا جهێ وان د ریزێ دا بگوهۆڕی (پێدڤی نینە هەمیان راکەی)
            child: bankPicked.isEmpty
                ? Center(
                    child: Text(tr(native, 'ل پەیڤان بدە دا رستێ چێکەی', 'Tippe die Wörter an', 'Tap the words'),
                        textDirection: native.direction, style: TextStyle(color: AppColors.fg38, fontSize: 15)))
                : Wrap(children: [
                    for (var k = 0; k < bankPicked.length; k++) _dragChip(k, chip(bankPicked[k], inAnswer: true)),
                    if (!checked)
                      DragTarget<int>(
                        onWillAcceptWithDetails: (d) => d.data != bankPicked.length - 1,
                        onAcceptWithDetails: (d) => setState(() => bankPicked.add(bankPicked.removeAt(d.data))),
                        builder: (_, cand, __) => Container(
                          width: cand.isEmpty ? 26 : 56,
                          height: 44,
                          margin: const EdgeInsets.all(4),
                          decoration: cand.isEmpty
                              ? null
                              : BoxDecoration(border: Border.all(color: AppColors.accent, width: 2), borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                  ]),
          ),
          if (bankPicked.length >= 2 && !checked)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(tr(native, '↔️ دشێی پەیڤەکێ بکێشی دا جهێ وێ بگوهۆڕی', '↔️ Ziehe ein Wort, um es zu verschieben', '↔️ Drag a word to move it'),
                  textAlign: TextAlign.center, textDirection: native.direction, style: TextStyle(color: AppColors.fg54, fontSize: 12)),
            ),
          const SizedBox(height: 18),
          // پارچە
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < bankTiles.length; i++)
                if (!bankPicked.contains(i))
                  chip(i, inAnswer: false)
                else
                  Padding(padding: const EdgeInsets.all(4), child: WordChip(bankTiles[i], ghost: true)),
            ],
          ),
        ],
      ),
    );
  }

  // ───────── 💬 پەنجەرەیا ئەنجامێ ─────────
  String _feedbackTitle(Exercise ex) {
    if (ex.type == ExerciseType.match) {
      return isCorrect
          ? (matchHadMistake ? tr(native, 'تەمام بوو!', 'Geschafft!', 'Done!') : tr(native, 'هەمی جووت دروستن!', 'Alle Paare richtig!', 'All pairs correct!'))
          : tr(native, '٣ خەلەتی', '3 Fehler', '3 mistakes');
    }
    if (!isCorrect) return tr(native, 'بەرسڤا دروست', 'Richtige Antwort', 'Correct answer');
    if (ex.type == ExerciseType.speak) return tr(native, 'دەستخۆش!', 'Super!', 'Nice!');
    return (_verdict?.soft ?? false) ? tr(native, 'دروستە — بەلێ…', 'Richtig – aber…', 'Correct – but…') : tr(native, 'دروستە!', 'Richtig!', 'Correct!');
  }

  /// رامانا وێ هەلبژارتنێ یا تە کری (دا بزانی تە چ گۆت) — «der Tisch = مێز»
  (String, String)? get _chosenInfo {
    final sel = selected;
    if (sel == null || isCorrect) return null;
    switch (current.type) {
      case ExerciseType.pickPicture:
        final c = _picConcepts[sel];
        return c == null ? null : (c.text(target), c.text(native));
      case ExerciseType.translate:
        final c = allConcepts.where((x) => x.text(target) == sel).firstOrNull;
        return c == null ? null : (sel, c.text(native));
      case ExerciseType.reverse || ExerciseType.listen:
        final c = [...widget.concepts, ...allConcepts].where((x) => x.text(native) == sel).firstOrNull;
        return c == null ? null : (c.text(target), sel);
      default:
        return null;
    }
  }

  Widget? _feedbackBody(Exercise ex) {
    final soft = isCorrect && (_verdict?.soft ?? false);
    if (ex.type == ExerciseType.match) {
      if (isCorrect && !matchHadMistake) return null;
      return Text(
          tr(native, 'ئەو پەیڤێن تە خەلەت کرین ل دویماهیێ دێ زڤڕن 💪', 'Deine Fehler kommen am Ende wieder 💪', 'The ones you missed come back at the end 💪'),
          style: TextStyle(fontSize: 16, height: 1.5, color: AppColors.fg));
    }
    final c = ex.concept;
    final z = ex.type == ExerciseType.cloze ? cz : null;
    final line = z == null ? c.text(target) : z.filled(z.answer);
    final mean = z == null ? c.text(native) : z.ku;
    final info = _chosenInfo;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          SoundButton(
              size: 42,
              color: _stateColor,
              onTap: () => z == null ? voice.speak(c, target) : voice.speakText(clozeSpeech(z), target)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KaraokeText(z == null ? line : clozeSpeech(z),
                  lang: target,
                  color: _stateColor,
                  highlight: z == null ? const {} : {for (final a in z.answer.split(' … ')) a.toLowerCase()},
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.4, color: AppColors.fg)),
              Text(mean,
                  textDirection: native.direction,
                  style: TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600, color: AppColors.fg70)),
            ]),
          ),
        ]),
      ),
      if (soft || (!isCorrect && (_verdict?.note.isNotEmpty ?? false))) ...[
        const SizedBox(height: 8),
        Text(_verdict!.note, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.5, color: AppColors.fg)),
      ],
      // ✍️ پیت ب پیت: یا تە ➔ یا دروست
      if ((_verdict?.fixes ?? const []).isNotEmpty) ...[
        const SizedBox(height: 8),
        SpellDiff(_verdict!.fixes),
      ] else if (!isCorrect && ex.type == ExerciseType.write && looksClose(selected ?? '', _correctAnswer)) ...[
        const SizedBox(height: 8),
        SpellDiff([(selected!.trim(), _correctAnswer)]),
      ],
      if (info != null) ...[
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: tr(native, 'یا تە هەلبژارتی: ', 'Deine Wahl: ', 'You chose: ')),
            TextSpan(text: '\u2066${info.$1}\u2069', style: const TextStyle(fontWeight: FontWeight.w800)),
            TextSpan(text: ' = ${info.$2}'),
          ]),
          style: TextStyle(fontSize: 14.5, height: 1.5, color: AppColors.fg60),
        ),
      ],
    ]);
  }
}

/// ❤️ ژمارا دلان — دەمێ دلەک دچیت، لێددەت
class _HeartCount extends StatelessWidget {
  final int n;
  const _HeartCount(this.n);
  @override
  Widget build(BuildContext context) => Row(children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(n),
          tween: Tween(begin: 1.5, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: const Icon(Icons.favorite_rounded, color: AppColors.red, size: 26),
        ),
        const SizedBox(width: 5),
        Text('$n', style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w900, fontSize: 18)),
      ]);
}

/// 🪶 وێنەیێ پەیڤا نوو ب نەرمی دلڤیت + سێبەر
class _Floating extends StatefulWidget {
  final Widget child;
  const _Floating({required this.child});
  @override
  State<_Floating> createState() => _FloatingState();
}

class _FloatingState extends State<_Floating> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.4, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: AnimatedBuilder(
          animation: _c,
          child: widget.child,
          builder: (_, child) {
            final t = Curves.easeInOut.transform(_c.value);
            return Column(mainAxisSize: MainAxisSize.min, children: [
              Transform.translate(offset: Offset(0, -6 * t), child: child),
              Container(
                width: 74 - 14 * t,
                height: 9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: RadialGradient(colors: [Colors.black.withValues(alpha: 0.28 - 0.08 * t), Colors.transparent]),
                ),
              ),
            ]);
          },
        ),
      );
}

/// 🎧 دوگمەیا گوهداریێ کو دەمێ دەنگ دهێت پێل ددەت
class _PulseSound extends StatefulWidget {
  final VoidCallback onTap;
  final double size;
  const _PulseSound({required this.onTap, required this.size});
  @override
  State<_PulseSound> createState() => _PulseSoundState();
}

class _PulseSoundState extends State<_PulseSound> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  final _sp = VoiceService.instance.speaking;

  void _sync() {
    if (!mounted) return;
    _sp.value ? _c.repeat() : _c.reset();
  }

  @override
  void initState() {
    super.initState();
    _sp.addListener(_sync);
    if (_sp.value) _c.repeat();
  }

  @override
  void dispose() {
    _sp.removeListener(_sync);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        AnimatedBuilder(
          animation: _c,
          builder: (_, __) => SizedBox(
            width: widget.size,
            height: widget.size,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              if (_c.isAnimating)
                for (final k in const [0.0, 0.5])
                  Builder(builder: (_) {
                    final t = (_c.value + k) % 1;
                    return Transform.scale(
                      scale: 1 + 0.42 * t,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(widget.size * 0.38),
                          border: Border.all(color: AppColors.accent.withValues(alpha: 0.7 * (1 - t)), width: 3),
                        ),
                      ),
                    );
                  }),
            ]),
          ),
        ),
        SoundButton(onTap: widget.onTap, size: widget.size),
      ]);
}

/// شاشەیا ئەنجامێ: کاراکتەر + کۆنفێتی 🎊 + سێ کارت (XP · دروستی · دەم)
class _ResultScreen extends StatefulWidget {
  final int xp;
  final bool perfect;
  final AppLanguage lang;
  final int percent, correct, total;
  final Duration time;
  final void Function(BuildContext context) onRetry;
  const _ResultScreen({
    required this.xp,
    required this.perfect,
    required this.lang,
    required this.percent,
    required this.correct,
    required this.total,
    required this.time,
    required this.onRetry,
  });

  @override
  State<_ResultScreen> createState() => _ResultScreenState();
}

/// 🧪 ?demo=result&p=1
class LessonResultDemo extends StatelessWidget {
  final bool perfect;
  const LessonResultDemo({super.key, this.perfect = false});
  @override
  Widget build(BuildContext context) => _ResultScreen(
      xp: perfect ? 46 : 31,
      perfect: perfect,
      lang: AppLanguage.badini,
      percent: perfect ? 100 : 79,
      correct: perfect ? 14 : 11,
      total: 14,
      time: const Duration(minutes: 3, seconds: 7),
      onRetry: (_) {});
}

class _ResultScreenState extends State<_ResultScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  final _rng = Random();

  static const _perfectKu = [
    'تە هەمی بەرسڤ بێ خەلەتی دان!',
    'نایاب! ئێک خەلەتی ژی نەبوو',
    'تو قارەمانی! ١٠٠٪ دروست',
    'دەستخۆش! مامۆستا شانازیێ ب تە دبەت',
    'سەد ژ سەدی! تو دبیە پرۆفیشناڵ',
  ];
  static const _doneKu = [
    'وانە تەمام بوو! هەر وەسا بەردەوام بە',
    'دەستخۆش! هندەک خەلەتی هەبوون — جارا بێت بێ خەلەتی',
    'باشە! ب دووبارەکرنێ دێ بێ خەلەتی بی',
  ];
  late final String _msg = widget.perfect
      ? (widget.lang == AppLanguage.badini ? _perfectKu[_rng.nextInt(_perfectKu.length)] : tr(widget.lang, '', 'Fehlerfrei!', 'Perfect — no mistakes!'))
      : (widget.lang == AppLanguage.badini ? _doneKu[_rng.nextInt(_doneKu.length)] : tr(widget.lang, '', 'Lektion geschafft!', 'Lesson complete!'));

  @override
  void initState() {
    super.initState();
    // 🪙 خەلاتێن ڤێ وانێ (پشتی ئەنیمەیشنا ئەنجامێ)
    Future.delayed(const Duration(milliseconds: 2300), () {
      if (mounted) showPendingRewards(context);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _n(int n) => widget.lang == AppLanguage.badini ? kuNum(n) : '$n';

  /// کارتەکا ئەنجامێ: ناڤ ل سەری ب رەنگ، ژمار د ناڤ دا دهێتە هەژمارتن
  Widget _stat(int k, Color color, String label, IconData icon, String Function(double) value) {
    final a = CurvedAnimation(parent: _c, curve: Interval(0.22 + k * 0.12, 0.50 + k * 0.12, curve: Curves.easeOutBack));
    final count = CurvedAnimation(parent: _c, curve: Interval(0.32 + k * 0.12, 0.72 + k * 0.12, curve: Curves.easeOutCubic));
    return Expanded(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Transform.scale(
          scale: a.value.clamp(0.0, 1.3),
          child: Container(
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: lipOf(color), offset: const Offset(0, 4))]),
            padding: const EdgeInsets.fromLTRB(2.5, 0, 2.5, 2.5),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
              Container(
                height: 62,
                width: double.infinity,
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(15.5)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(icon, color: color, size: 23),
                  const SizedBox(width: 4),
                  Text(value(count.value), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final p = widget.percent;
    final pc = p >= 90 ? AppColors.green : (p >= 60 ? AppColors.orange : AppColors.red);
    final secs = widget.time.inSeconds;
    return Directionality(
      textDirection: lang.direction,
      child: Scaffold(
        body: Stack(children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 18),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  ScaleTransition(
                    scale: CurvedAnimation(parent: _c, curve: const Interval(0, 0.35, curve: Curves.elasticOut)),
                    child: _PerfectHero(char: MascotChar.forUser(), gold: widget.perfect),
                  ),
                  const SizedBox(height: 22),
                  Appear(
                    index: 3,
                    child: Text(
                      _msg,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Sarchia',
                          height: 1.45,
                          color: widget.perfect ? AppColors.goldText : AppColors.fg),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Appear(
                    index: 5,
                    child: Text(
                      tr(lang, '${_n(widget.correct)} ژ ${_n(widget.total)} بەرسڤ دروست بوون', '${widget.correct} von ${widget.total} richtig',
                          '${widget.correct} of ${widget.total} correct'),
                      style: TextStyle(fontSize: 16, color: AppColors.fg60),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(children: [
                    _stat(0, const Color(0xFFF5B400), tr(lang, 'خال', 'XP', 'XP'), Icons.bolt_rounded, (v) => '+${_n((widget.xp * v).round())}'),
                    const SizedBox(width: 10),
                    _stat(1, pc, tr(lang, 'دروستی', 'Genau', 'Accuracy'), Icons.track_changes_rounded, (v) => '${_n((p * v).round())}٪'),
                    const SizedBox(width: 10),
                    _stat(2, AppColors.blue, tr(lang, 'دەم', 'Zeit', 'Time'), Icons.timer_rounded, (v) {
                      final x = (secs * v).round();
                      return '${_n(x ~/ 60)}:${x % 60 < 10 ? _n(0) : ''}${_n(x % 60)}';
                    }),
                  ]),
                  const Spacer(flex: 3),
                  SizedBox(
                    width: double.infinity,
                    child: BigButton(
                      label: tr(lang, 'بەردەوام بە', 'Weiter', 'CONTINUE'),
                      onPressed: () async {
                        if (!await maybeShowStreak(context, replace: true) && context.mounted) Navigator.pop(context);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: Pressable(
                      onTap: () => widget.onRetry(context),
                      face: AppColors.card,
                      lip: AppColors.optionLip,
                      border: AppColors.fg12,
                      radius: 18,
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.replay_rounded, color: AppColors.accent),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            widget.perfect ? tr(lang, 'جارەکا دی بکە', 'Nochmal üben', 'Practice again') : tr(lang, 'دووبارە بکە دا بگەهییە ١٠٠٪', 'Wiederholen für 100%', 'Retry for 100%'),
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.accent),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(child: Confetti(count: widget.perfect ? 130 : 60)),
        ]),
      ),
    );
  }
}

/// 🏆 وانەیا بێ خەلەتی: کاراکتەر ب کەیف بازددەت (هەمی لەش)
class _PerfectHero extends StatefulWidget {
  final MascotChar char;
  final bool gold;
  const _PerfectHero({required this.char, this.gold = true});
  @override
  State<_PerfectHero> createState() => _PerfectHeroState();
}

class _PerfectHeroState extends State<_PerfectHero> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final j = sin(_c.value * pi);
          return Transform.translate(
            offset: Offset(0, (widget.gold ? -30 : -14) * j),
            child: Transform.scale(scaleY: 1 + 0.04 * j, scaleX: 1 - 0.03 * j, alignment: Alignment.bottomCenter, child: child),
          );
        },
        child: Container(
          decoration: BoxDecoration(
              gradient: RadialGradient(colors: [(widget.gold ? AppColors.gold : AppColors.accent).withValues(alpha: 0.30), Colors.transparent])),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Image(image: widget.char.img('happy_full'), height: 220),
        ),
      );
}

// ═════════════════════════ 🔤 وانا پیتان ═════════════════════════
/// پرسیارێن تایبەت بۆ فێربوونا پیتان:
/// - پیت + خواندنا وێ (C = «تسێ») سەرەکییە؛ نموونە (Computer) پشتی بەرسڤێ ل بن هەمییان دیار دبیت.
/// - هەلبژارتنا خەلەت ➔ سۆر دبیت و «دیسا هەول بدە» — دل و XP ناچن.
/// - ئەگەر ٣ ژ ٤ هەلبژارتنان خەلەت بن ➔ چ XP نینە و ئەو پیت ل دوماهیا قۆناغێ دووبارە دبیت.
enum _LetterQ { nameToLetter, listenToLetter, letterToName, wordToLetter }

class LetterLessonScreen extends StatefulWidget {
  final LessonUnit unit;
  final bool countUnit;
  final void Function(int percent)? onDone;
  const LetterLessonScreen({super.key, required this.unit, this.countUnit = true, this.onDone});

  @override
  State<LetterLessonScreen> createState() => _LetterLessonScreenState();
}

class _LetterLessonScreenState extends State<LetterLessonScreen> {
  final progress = ProgressService.instance;
  final voice = VoiceService.instance;
  final _rng = Random();
  final _watch = Stopwatch()..start();
  late final AppLanguage native = progress.nativeLang;
  late final AppLanguage target = progress.targetLang;

  late final List<WordConcept> letters = widget.unit.concepts.where((c) => c.letter != null).toList();
  late final List<WordConcept> pool = {
    ...letters,
    ...allConcepts.where((c) => c.letter != null && c.id.startsWith('${letters.first.id.split('_').first}_')),
  }.toList();

  late List<(WordConcept, _LetterQ)> queue;
  int index = 0, firstTry = 0, total = 0, answerXp = 0;
  final Set<String> _requeued = {};
  final Set<String> _recent = <String>{}; // وێنەیێن پرسیارێن داوی

  List<WordConcept> options = [];
  final Set<String> wrong = {};
  bool solved = false;
  int _tok = 0;

  (WordConcept, _LetterQ) get cur => queue[index];

  @override
  void initState() {
    super.initState();
    final ls = [...letters]..shuffle(_rng);
    const types = _LetterQ.values;
    queue = [for (var k = 0; k < ls.length; k++) (ls[k], types[k % types.length])];
    total = queue.length;
    _prepare();
  }

  @override
  void dispose() {
    voice.stopPlayback();
    progress.addStudyTime(_watch.elapsed);
    super.dispose();
  }

  void _prepare() {
    _tok++;
    voice.stopPlayback();
    wrong.clear();
    solved = false;
    final c = cur.$1;
    final others = pool.where((o) => o.id != c.id && o.letter!.upper != c.letter!.upper).toList()..shuffle(_rng);
    // نە هەمان ٤ وێنە د پرسیارێن ل دویف ئێک دا: پێشی ئەوێن نوکە نەهاتین
    others.sort((a, b) => (_recent.contains(a.id) ? 1 : 0) - (_recent.contains(b.id) ? 1 : 0));
    options = [c, ...others.take(3)]..shuffle(_rng);
    _recent.addAll(options.map((o) => o.id));
    while (_recent.length > (pool.length - 4).clamp(4, 12)) {
      _recent.remove(_recent.first);
    }
    if (cur.$2 == _LetterQ.listenToLetter || cur.$2 == _LetterQ.nameToLetter) {
      final t = _tok;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && t == _tok) _sayLetter(c);
      });
    }
  }

  void _sayLetter(WordConcept c, [double rate = 1.0]) => voice.speakText(c.letter!.upper, target, rate: rate);
  void _sayWord(WordConcept c) => voice.speak(c, target);

  Future<void> _pick(WordConcept o) async {
    if (solved || wrong.contains(o.id)) return;
    final c = cur.$1;
    if (o.id != c.id) {
      Sfx.wrong();
      setState(() => wrong.add(o.id));
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          duration: const Duration(milliseconds: 1400),
          backgroundColor: AppColors.red,
          content: Text(tr(native, '❌ خەلەتە — دیسا هەول بدە', '❌ Falsch – versuch es nochmal', '❌ Wrong – try again'),
              textDirection: native.direction, style: const TextStyle(fontWeight: FontWeight.bold)),
        ));
      if (wrong.length >= 3) {
        // ٣ ژ ٤ خەلەت: چ XP نینە، و ل دوماهیێ دووبارە دبیت
        setState(() => solved = true);
        progress.registerAnswer(false);
        if (!_requeued.contains(c.id)) {
          _requeued.add(c.id);
          final next = _LetterQ.values[(cur.$2.index + 1) % _LetterQ.values.length];
          queue.add((c, next));
        }
        final t = _tok;
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted && t == _tok) _sayWord(c);
        });
      }
      return;
    }
    Sfx.correct();
    setState(() => solved = true);
    int gained;
    if (wrong.isEmpty) {
      gained = progress.registerAnswer(true);
      if (index < total) firstTry++;
    } else {
      progress.registerAnswer(false); // کۆمبۆ ب دوماهی دهێت، بەلێ XP ناچیت
      gained = 1;
    }
    answerXp += gained;
    if (gained > 0) showXpPop(context, gained, combo: progress.combo);
    final t = _tok;
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted && t == _tok) _sayWord(c);
    });
  }

  Future<void> _continue() async {
    if (index + 1 < queue.length) {
      setState(() {
        index++;
        _prepare();
      });
      return;
    }
    final xp = 10 + answerXp;
    final percent = total == 0 ? 100 : (firstTry * 100 / total).round().clamp(0, 100);
    await progress.completeLesson(unitId: widget.countUnit ? widget.unit.id : null, earnedXp: xp, perfect: percent >= 100, percent: percent);
    widget.onDone?.call(percent);
    percent >= 100 ? Sfx.perfect() : Sfx.done();
    if (!mounted) return;
    final unit = widget.unit;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => _ResultScreen(
          xp: xp,
          perfect: percent >= 100,
          lang: native,
          percent: percent,
          correct: firstTry.clamp(0, total),
          total: total,
          time: _watch.elapsed,
          onRetry: (ctx) => Navigator.pushReplacement(
              ctx, MaterialPageRoute(builder: (_) => LetterLessonScreen(unit: unit, countUnit: widget.countUnit))),
        ),
      ),
    );
  }

  String get _instruction => switch (cur.$2) {
        _LetterQ.nameToLetter => tr(native, 'کیژ پیت ب ڤی رەنگی دهێتە خواندن؟', 'Welcher Buchstabe ist das?', 'Which letter is this?'),
        _LetterQ.listenToLetter => tr(native, 'گوهداری بکە 🎧 — کیژ پیتە؟', 'Hör zu 🎧 – welcher Buchstabe?', 'Listen 🎧 – which letter?'),
        _LetterQ.letterToName => tr(native, 'ئەڤ پیتە چەوا دهێتە خواندن؟', 'Wie spricht man den Buchstaben?', 'How do you say this letter?'),
        _LetterQ.wordToLetter => tr(native, 'ئەڤ پەیڤە ب کیژ پیتێ دەستپێدکەت؟', 'Mit welchem Buchstaben beginnt das Wort?', 'Which letter does it start with?'),
      };

  @override
  Widget build(BuildContext context) {
    final c = cur.$1, q = cur.$2;
    final l = c.letter!;
    final color = widget.unit.color;
    return Directionality(
      textDirection: native.direction,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: Icon(Icons.close, color: AppColors.fg70), onPressed: () => Navigator.pop(context)),
          title: ListenableBuilder(
            listenable: progress,
            builder: (_, __) => Row(children: [
              Expanded(child: ComboBar(value: (index + (solved ? 1 : 0)) / queue.length, combo: progress.combo)),
              ComboBadge(combo: progress.combo),
            ]),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              MascotSays(
                mood: !solved ? (wrong.isEmpty ? MascotMood.ask : MascotMood.think) : (wrong.length >= 3 ? MascotMood.sad : MascotMood.happy),
                text: !solved
                    ? (wrong.isEmpty ? _instruction : tr(native, 'نێزیکە! دیسا هەول بدە 💪', 'Fast! Nochmal 💪', 'Close! Try again 💪'))
                    : (wrong.length >= 3
                        ? tr(native, 'ئەڤ پیتە دێ ل دوماهیێ دووبارە بیت 🔁', 'Kommt am Ende nochmal 🔁', 'This one comes back at the end 🔁')
                        : (native == AppLanguage.badini ? randomPraise() : 'Super! 🎉')),
                height: 120,
                textDirection: native.direction,
              ),
              const SizedBox(height: 10),
              // ───── پرسیار ─────
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.fg12, width: 2)),
                child: Column(children: [
                  if (q == _LetterQ.nameToLetter) ...[
                    Text('«${l.name}»', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                    const SizedBox(height: 8),
                    _sound(() => _sayLetter(c), 46),
                  ],
                  if (q == _LetterQ.listenToLetter)
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      _sound(() => _sayLetter(c), 72),
                      const SizedBox(width: 14),
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _sayLetter(c, 0.7),
                        child: Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.2), shape: BoxShape.circle),
                          child: const Center(child: EmojiPic('🐢', size: 32)),
                        ),
                      ),
                    ]),
                  if (q == _LetterQ.letterToName) ...[
                    Text('${l.upper} ${l.lower}', textDirection: TextDirection.ltr,
                        style: const TextStyle(fontFamily: 'Roboto', fontSize: 64, fontWeight: FontWeight.w900, height: 1.1)),
                  ],
                  if (q == _LetterQ.wordToLetter) ...[
                    ConceptPic(c, size: 84),
                    Text(l.word, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'Roboto', fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    _sound(() => _sayWord(c), 44),
                  ],
                ]),
              ),
              const SizedBox(height: 14),
              // ───── هەلبژارتن ─────
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: solved ? 1.05 : 1.35,
                  children: [for (final o in options) _option(o, q, color)],
                ),
              ),
              if (solved)
                BigButton(
                  label: tr(native, 'بەردەوام بە', 'Weiter', 'CONTINUE'),
                  color: wrong.length >= 3 ? AppColors.red : AppColors.green,
                  onPressed: _continue,
                ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _sound(VoidCallback onTap, double size) => SoundButton(onTap: onTap, size: size);

  Widget _option(WordConcept o, _LetterQ q, Color accent) {
    final l = o.letter!;
    final isAnswer = o.id == cur.$1.id;
    final isWrong = wrong.contains(o.id);
    final Color border = isWrong ? AppColors.red : (solved && isAnswer ? AppColors.green : AppColors.fg24);
    final main = q == _LetterQ.letterToName ? '«${l.name}»' : '${l.upper} ${l.lower}';
    final marked = isWrong || (solved && isAnswer);
    return StateFx(
      state: isWrong ? 2 : (solved && isAnswer ? 1 : 0),
      child: Pressable(
        sound: solved,
        onTap: () {
          if (solved) {
            _sayWord(o); // پشتی بەرسڤێ: گوهداریا نموونەیا هەر پیتەکێ
          } else {
            _pick(o);
          }
        },
        padding: const EdgeInsets.all(8),
        radius: 20,
        depth: 5,
        borderWidth: 2.5,
        face: marked ? Color.alphaBlend(border.withValues(alpha: 0.2), AppColors.card) : AppColors.card,
        lip: marked ? lipOf(border, 0.12) : AppColors.optionLip,
        border: marked ? border : AppColors.fg12,
        alignment: Alignment.center,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(main,
              textDirection: q == _LetterQ.letterToName ? TextDirection.rtl : TextDirection.ltr,
              style: TextStyle(
                  fontFamily: q == _LetterQ.letterToName ? null : 'Roboto',
                  fontSize: q == _LetterQ.letterToName ? 26 : 38,
                  fontWeight: FontWeight.w900,
                  color: isWrong ? AppColors.red : (solved && isAnswer ? AppColors.green : AppColors.fg))),
          // پشتی بەرسڤێ: نموونە ل بن هەمی هەلبژارتنان
          if (solved) ...[
            const SizedBox(height: 4),
            Text(q == _LetterQ.letterToName ? '${l.upper} ${l.lower}' : '«${l.name}»',
                textDirection: q == _LetterQ.letterToName ? TextDirection.ltr : TextDirection.rtl,
                style: TextStyle(fontSize: 15, color: AppColors.goldText, fontWeight: FontWeight.bold)),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                EmojiPic(o.pic, size: 26),
                const SizedBox(width: 6),
                Flexible(child: Text(l.word, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.fg70))),
              ]),
            ),
          ],
        ]),
      ),
    );
  }
}
