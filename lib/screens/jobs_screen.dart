import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/exams.dart';
import '../data/tr_fixes.dart';
import '../models.dart';
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/sfx.dart';
import '../services/speech_stub.dart' if (dart.library.js_interop) '../services/speech_web.dart' show speechSupported;
import '../services/voice_service.dart';
import '../royal.dart';
import '../ui.dart';
import 'pro_screen.dart';
import 'quiz_screen.dart';
import 'widgets/example_card.dart';
import 'widgets/mascot.dart';
import 'widgets/speak_check.dart';
import 'lesson_screen.dart';

/// 💼 پەیڤێن کاری (A1): هەر کارەک ٧ قۆناغ + تاقیکرن ➔ نیشانا 🏅
///   ١ 📚 پەیڤێن سەرەکی (١٥) · ٢ ⚡ کار و ڕەنگدان (١٠) · ٣ 💬 رستە (١٢) · ٤ 🗣️ دیالۆگ
///   ٥ 📖 رۆژەکا کاری (خواندن + پرسیار) · ٦ 💡 چ دبێژی؟ (بارودۆخ) · ٧ 🎤 هەڤپەیڤینا کاری · 🏆 تاقیکرن (٢٠ پرسیار، ٨٠٪)
class DialogLine {
  final String who;
  final WordConcept c;
  const DialogLine(this.who, this.c);
}

/// 📖 فێربوونا کوور یا کارەکی: دەق، پرسیار، بارودۆخ، رێزمان، هەڤپەیڤین
class JobLearn {
  final List<(String de, String ku)> text;
  final List<ExamQuestion> read, say, gap;
  final List<({String qDe, String aDe, String qKu, String aKu})> talk;
  JobLearn(Map<String, dynamic> j)
      : text = [for (final t in j['text'] as List) ('${t[0]}', '${t[1]}')],
        read = [for (final q in j['q'] as List) _q(q as Map)],
        say = [
          for (final q in j['say'] as List)
            _q(q as Map, audio: '${(q['options'] as List)[q['answer'] as int]}', explain: '${(q['options'] as List)[q['answer'] as int]}\n${q['ku']}'),
        ],
        gap = [for (final q in j['gap'] as List) _q(q as Map, audio: '${q['q']}'.replaceFirst('___', '${(q['options'] as List)[q['answer'] as int]}'))],
        talk = [for (final t in j['talk'] as List) (qDe: '${t[0]}', aDe: '${t[1]}', qKu: '${t[2]}', aKu: '${t[3]}')];

  static ExamQuestion _q(Map q, {String? audio, String explain = ''}) =>
      ExamQuestion(type: QType.choice, q: '${q['q']}', options: [...(q['options'] as List).cast<String>()], answer: q['answer'], audio: audio, explain: explain);

  /// 🧩 بەرسڤێن هەڤپەیڤینێ: پەیڤان رێک بێخە
  List<ExamQuestion> get talkQuiz => [
        for (final t in talk)
          ExamQuestion(
              type: QType.order, q: t.aDe.replaceAll(RegExp(r'[.!?]$'), '').split(' ').join('|'), options: const [], answer: t.aDe, prompt: '${t.qDe}\n${t.aKu}', audio: t.aDe),
      ];
}

class JobInfo {
  final String id, emoji, ku, de, en;
  final List<WordConcept> words, phrases;
  final List<DialogLine> dialog;
  final JobLearn? learn;
  const JobInfo(this.id, this.emoji, this.ku, this.de, this.en, this.words, this.phrases, this.dialog, [this.learn]);

  List<WordConcept> get basics => words.take(15).toList();
  List<WordConcept> get actions => words.skip(15).toList();
  List<WordConcept> get all => [...words, ...phrases];

  String title(AppLanguage n) => switch (n) {
        AppLanguage.badini => ku,
        AppLanguage.german => de,
        AppLanguage.english => en,
      };
}

List<JobInfo>? _jobs;

Future<List<JobInfo>> loadJobs() async {
  if (_jobs != null) return _jobs!;
  final d = jsonDecode(await rootBundle.loadString('assets/jobs.json')) as Map<String, dynamic>;
  WordConcept wc(Map it) => WordConcept(
        '${it['id']}',
        emoji: '${it['emoji'] ?? ''}',
        ku: TrFixes.apply('${it['id']}', '${it['ku']}'),
        kuLat: '${it['kuLat'] ?? ''}',
        de: '${it['de']}',
        deHint: '${it['deHint'] ?? ''}',
        en: '${it['en'] ?? ''}'.isEmpty ? '${it['de']}' : '${it['en']}',
        enHint: '',
      );
  return _jobs = [
    for (final j in d['jobs'] as List)
      JobInfo(
        '${j['id']}',
        '${j['emoji']}',
        '${j['ku']}',
        '${j['de']}',
        '${j['en']}',
        [for (final it in j['items'] as List) if (it['phrase'] != true && it['dialog'] != true) wc(it as Map)],
        [for (final it in j['items'] as List) if (it['phrase'] == true) wc(it as Map)],
        [for (final it in j['items'] as List) if (it['dialog'] == true) DialogLine('${it['who']}', wc(it as Map))],
        j['learn'] == null ? null : JobLearn(j['learn'] as Map<String, dynamic>),
      ),
  ];
}

// ───────── پێشکەفتن (ل سەر مۆبایلێ) ─────────
/// ٤ قۆناغێن بنەڕەت + ٣ قۆناغێن فێربوونا کوور (تنێ بۆ کوردی)
int get _stageCount => ProgressService.instance.nativeLang == AppLanguage.badini ? 7 : 4;

Future<SharedPreferences> get _p => SharedPreferences.getInstance();
Future<int> jobStageBest(String id, int stage) async => (await _p).getInt('job_best_${id}_$stage') ?? 0;
Future<int> jobTestBest(String id) async => (await _p).getInt('job_test_$id') ?? 0;
Future<bool> jobBadge(String id) async => (await jobTestBest(id)) >= 80;

Future<void> _saveStage(String id, int stage, int pc) async {
  final p = await _p;
  if (pc > (p.getInt('job_best_${id}_$stage') ?? 0)) await p.setInt('job_best_${id}_$stage', pc);
}

/// 🏅 هەمی نیشانێن کاری یێن فێرخوازی (بۆ پرۆفایلێ)
Future<List<JobInfo>> earnedJobBadges() async {
  final all = await loadJobs();
  return [
    for (final j in all)
      if (await jobBadge(j.id)) j,
  ];
}

const _jobColors = [
  [Color(0xFF58CC02), Color(0xFF3A9A00)],
  [Color(0xFF1CB0F6), Color(0xFF1480C0)],
  [Color(0xFFFF9600), Color(0xFFE07000)],
  [Color(0xFFCE82FF), Color(0xFF9A4FE0)],
  [Color(0xFFFF4B4B), Color(0xFFD63030)],
  [Color(0xFF00C2A8), Color(0xFF00917E)],
  [Color(0xFFFFC800), Color(0xFFE0A800)],
];

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  List<JobInfo>? jobs;
  Map<String, int> stagesDone = {};
  Map<String, bool> badges = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final j = await loadJobs();
    final sd = <String, int>{}, bd = <String, bool>{};
    for (final x in j) {
      var n = 0;
      for (var s = 0; s < _stageCount; s++) {
        if (await jobStageBest(x.id, s) > 0) n++;
      }
      sd[x.id] = n;
      bd[x.id] = await jobBadge(x.id);
    }
    if (!mounted) return;
    setState(() {
      jobs = j;
      stagesDone = sd;
      badges = bd;
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    return Directionality(
      textDirection: n.direction,
      child: Scaffold(
        appBar: AppBar(title: Text(tr(n, '💼 پەیڤێن کاری', '💼 Deutsch für den Beruf', '💼 Words for work'))),
        body: jobs == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(14, 6, 14, 30), children: [
                Text(
                  tr(n, 'کارێ خۆ هەلبژێرە: هەر کارەک ٧ قۆناغ و تاقیکرنەک هەیە: پەیڤ، رستە، رۆژەکا کاری، و هەڤپەیڤینا کاری. ب ٨٠٪ ل تاقیکرنێ، نیشانا وی کاری 🏅 وەردگری.',
                      'Wähle deinen Beruf: 4 Stufen und ein Test. Mit 80 % im Test bekommst du das Abzeichen 🏅.',
                      'Pick your job: 4 stages and a test. Score 80% in the test to earn its badge 🏅.'),
                  style: TextStyle(color: AppColors.fg60, fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                  children: [
                    for (var i = 0; i < jobs!.length; i++) _tile(jobs![i], _jobColors[i % _jobColors.length], n, Pro.free('free_jobs', i + 1)),
                  ],
                ),
              ]),
      ),
    );
  }

  Widget _tile(JobInfo j, List<Color> c, AppLanguage n, bool free) {
    final done = stagesDone[j.id] ?? 0;
    final badge = badges[j.id] ?? false;
    return GlowCard(
      color: badge ? const Color(0xFFF2B630) : c.first,
      radius: 22,
      onTap: () => proGate(context, free)
          ? Navigator.push(context, MaterialPageRoute(builder: (_) => JobDetailScreen(job: j, colors: c))).then((_) => _load())
          : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            EmojiPic(j.emoji, size: 62),
            const Spacer(),
            if (!free)
              const ProBadge()
            else if (badge)
              const EmojiPic('🏅', size: 31)
            else if (done > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: c.first, borderRadius: BorderRadius.circular(10)),
                child: Text('$done/$_stageCount', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
          ]),
          const Spacer(),
          Text(j.title(n),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.fg, fontWeight: FontWeight.w900, fontSize: 16.5, height: 1.35)),
          if (n != AppLanguage.german)
            Text(j.de,
                textDirection: TextDirection.ltr,
                style: TextStyle(color: AppColors.dark ? Color.lerp(c.first, Colors.white, .35) : lipOf(c.first, .2), fontSize: 13.5, fontWeight: FontWeight.w800)),
        ]),
    );
  }
}

class JobDetailScreen extends StatefulWidget {
  final JobInfo job;
  final List<Color> colors;
  const JobDetailScreen({super.key, required this.job, required this.colors});

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  List<int> best = List.filled(7, 0);
  int testBest = 0;

  JobInfo get job => widget.job;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = [for (var s = 0; s < 7; s++) await jobStageBest(job.id, s)];
    final t = await jobTestBest(job.id);
    if (mounted) {
      setState(() {
        best = b;
        testBest = t;
      });
    }
  }

  void _practice(int stage, List<WordConcept> concepts) {
    final list = [...concepts]..shuffle();
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => InteractiveLessonScreen(unit: null, concepts: list, onDone: (pc) => _saveStage(job.id, stage, pc))),
    ).then((_) => _load());
  }

  /// 🧠 پرسیارێن قۆناغەکێ ➔ ئەنجام دهێتە پاراستن
  void _quiz(int stage, String title, List<ExamQuestion> qs, [BuildContext? from]) {
    final route = MaterialPageRoute<void>(
      builder: (_) => QuizScreen(
        examId: 'job_${job.id}_$stage',
        title: title,
        questions: qs,
        onDone: (ctx, res) async {
          final ok = res.where((r) => r).length;
          await _saveStage(job.id, stage, (ok * 100 / res.length).round().clamp(1, 100));
          if (ctx.mounted) {
            Navigator.pushReplacement(ctx, MaterialPageRoute(builder: (_) => QuizResultScreen(title: title, score: ok, total: res.length)));
          }
        },
      ),
    );
    (from == null ? Navigator.push(context, route) : Navigator.pushReplacement(from, route)).then((_) => _load());
  }

  /// 🏆 ٢٠ پرسیارێن تێکەل: پەیڤ، گوهداری، رێزمان، خواندن، بارودۆخ، هەڤپەیڤین
  List<ExamQuestion> _testQuestions(JobLearn l) {
    final rnd = Random();
    List<T> some<T>(List<T> x, int k) => ([...x]..shuffle(rnd)).take(k).toList();
    final words = some(job.words, 9);
    ExamQuestion pick(WordConcept w, List<WordConcept> pool, {required bool toDe, bool listen = false}) {
      String f(WordConcept c) => toDe ? c.de : c.ku;
      final o = <String>[f(w)];
      for (final c in some(pool, pool.length)) {
        if (o.length < 4 && !o.contains(f(c)) && c.ku != w.ku) o.add(f(c));
      }
      o.shuffle(rnd);
      return ExamQuestion(
          type: listen ? QType.listen : QType.choice, q: listen ? '🎧' : (toDe ? w.ku : w.de), options: o, answer: o.indexOf(f(w)), audio: w.de, explain: '${w.de} = ${w.ku}');
    }

    final text = l.text.map((t) => t.$1).join(' ');
    return [
      for (final w in words.take(3)) pick(w, job.words, toDe: false),
      for (final w in words.skip(3).take(3)) pick(w, job.words, toDe: true),
      for (final w in words.skip(6).take(1)) pick(w, job.words, toDe: true, listen: true),
      for (final w in some(job.phrases, 2)) pick(w, job.phrases, toDe: false, listen: true),
      ...some(l.gap, 3),
      ...some(l.say, 4),
      for (final q in some(l.read, 2)) ExamQuestion(type: q.type, q: q.q, options: q.options, answer: q.answer, prompt: text),
      ...some(l.talkQuiz, 2),
    ];
  }

  void _test() {
    final n = ProgressService.instance.nativeLang;
    final l = job.learn;
    final before = testBest;
    final list = [...job.all, ...job.dialog.map((d) => d.c)]..shuffle();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => l != null && n == AppLanguage.badini ? QuizScreen(
          examId: 'job_${job.id}_test',
          title: '🏆 تاقیکرنا کاری · ${job.ku}',
          questions: _testQuestions(l),
          onDone: (ctx, res) async {
            final ok = res.where((r) => r).length, pc = (ok * 100 / res.length).round();
            final p = await SharedPreferences.getInstance();
            if (pc > (p.getInt('job_test_${job.id}') ?? 0)) await p.setInt('job_test_${job.id}', pc);
            if (ctx.mounted) {
              Navigator.pushReplacement(ctx, MaterialPageRoute(builder: (_) => QuizResultScreen(title: 'تاقیکرنا کاری', score: ok, total: res.length)));
            }
          },
        ) : InteractiveLessonScreen(
          unit: null,
          concepts: list.take(15).toList(),
          maxQuestions: 15,
          onDone: (pc) async {
            final p = await SharedPreferences.getInstance();
            if (pc > (p.getInt('job_test_${job.id}') ?? 0)) await p.setInt('job_test_${job.id}', pc);
          },
        ),
      ),
    ).then((_) async {
      await _load();
      if (!mounted) return;
      if (testBest >= 80 && before < 80) {
        Sfx.star();
        showDialog<void>(
          context: context,
          builder: (ctx) => Directionality(
            textDirection: n.direction,
            child: AlertDialog(
              title: Text('🏅 ${tr(n, 'نیشانا کاری!', 'Abzeichen!', 'Badge earned!')}', textAlign: TextAlign.center),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                EmojiPic(job.emoji, size: 77),
                const SizedBox(height: 8),
                Text(
                  tr(n, 'دەستخۆش! تە نیشانا «${job.ku}» وەرگرت. ل سەر پرۆفایلا تە دیار دبیت.',
                      'Super! Du hast das Abzeichen „${job.de}“. Es erscheint in deinem Profil.',
                      'Great! You earned the “${job.en}” badge. It shows on your profile.'),
                  textAlign: TextAlign.center,
                ),
              ]),
              actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(tr(n, 'باشە', 'OK', 'OK')))],
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    final colors = widget.colors;
    final stages = <(String, String, List<WordConcept>, String)>[
      ('📚', tr(n, 'پەیڤێن سەرەکی', 'Grundwörter', 'Key words'), job.basics, tr(n, '١٥ پەیڤ', '15 Wörter', '15 words')),
      ('⚡', tr(n, 'کار و ڕەنگدان', 'Verben & Adjektive', 'Verbs & adjectives'), job.actions, tr(n, '١٠ پەیڤ', '10 Wörter', '10 words')),
      ('💬', tr(n, 'رستێن کاری', 'Sätze', 'Phrases'), job.phrases, tr(n, '١٢ رستە', '12 Sätze', '12 phrases')),
      ('🗣️', tr(n, 'دیالۆگ', 'Dialog', 'Dialogue'), job.dialog.map((d) => d.c).toList(),
          tr(n, '${job.dialog.length == 7 ? '٧' : job.dialog.length == 8 ? '٨' : '٦'} ڕێز', '${job.dialog.length} Zeilen', '${job.dialog.length} lines')),
    ];
    return Directionality(
      textDirection: n.direction,
      child: Scaffold(
        body: CustomScrollView(slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 170,
            backgroundColor: colors[1],
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(job.title(n), style: const TextStyle(fontWeight: FontWeight.w900)),
              background: Container(
                decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsetsDirectional.only(end: 24, top: 20),
                child: EmojiPic(job.emoji, size: 86),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
            sliver: SliverList.list(children: [
              for (var s = 0; s < stages.length; s++)
                _stageCard(
                  s,
                  stages[s].$1,
                  stages[s].$2,
                  stages[s].$4,
                  colors[0],
                  onTap: s == 3
                      ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => JobDialogScreen(job: job, color: colors[0])))
                          .then((_) => _load())
                      : () => _practice(s, stages[s].$3),
                ),
              if (job.learn case final l? when n == AppLanguage.badini) ...[
                _stageCard(4, '📖', 'رۆژەکا کاری', 'خواندن ب دەنگ · ٧ پرسیار', colors[0],
                    onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => JobReadScreen(
                                    job: job, color: colors[0], onQuiz: (ctx) => _quiz(4, '📖 رۆژەکا کاری', [...l.read, ...l.gap], ctx))))
                        .then((_) => _load())),
                _stageCard(5, '💡', 'چ دبێژی؟', '٥ بارودۆخێن راستەقینە ل سەر کاری', colors[0], onTap: () => _quiz(5, '💡 چ دبێژی؟', [...l.say]..shuffle())),
                _stageCard(6, '🎤', 'هەڤپەیڤینا کاری', 'رێڤەبەر دپرسیت، تو بەرسڤێ ددەی', colors[0],
                    onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => JobTalkScreen(job: job, color: colors[0], onQuiz: (ctx) => _quiz(6, '🎤 هەڤپەیڤینا کاری', l.talkQuiz, ctx))))
                        .then((_) => _load())),
              ],
              const SizedBox(height: 6),
              _testCard(n),
              const SizedBox(height: 22),
              _head(tr(n, '📚 هەمی پەیڤ', '📚 Alle Wörter', '📚 All words')),
              for (final w in job.words) _row(w, n),
              const SizedBox(height: 16),
              _head(tr(n, '💬 هەمی رستە', '💬 Alle Sätze', '💬 All phrases')),
              for (final w in job.phrases) _row(w, n),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _stageCard(int s, String emo, String title, String sub, Color color, {required VoidCallback onTap}) {
    final b = best[s];
    final done = b > 0;
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18), side: BorderSide(color: done ? color : AppColors.fg12, width: done ? 2 : 1)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withValues(alpha: 0.18),
          child: EmojiPic(emo, size: 32),
        ),
        title: Text('${s + 1}. $title', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        subtitle: Text(sub, style: TextStyle(color: AppColors.fg60)),
        trailing: done
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(10)),
                child: Text(b >= 90 ? '⭐ $b%' : '$b%', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              )
            : Icon(Icons.play_circle_fill_rounded, color: color, size: 34),
      ),
    );
  }

  Widget _testCard(AppLanguage n) {
    final badge = testBest >= 80;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: _test,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: badge ? const [Color(0xFFFFD54F), Color(0xFFFFA000)] : const [Color(0xFF3B4A55), Color(0xFF2A363F)]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          EmojiPic(badge ? '🏅' : '🏆', size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(n, 'تاقیکرنا کاری', 'Berufstest', 'Job test'),
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: badge ? Colors.black87 : Colors.white)),
              Text(
                badge
                    ? tr(n, 'نیشان وەرگرت ✅ · $testBest%', 'Abzeichen ✅ · $testBest%', 'Badge earned ✅ · $testBest%')
                    : tr(n, '${job.learn == null ? '١٥' : '٢٠'} پرسیار · ب ٨٠٪ نیشانا 🏅 وەردگری', '15 Fragen · ab 80 % gibt es 🏅', '15 questions · 80% earns 🏅'),
                style: TextStyle(color: badge ? Colors.black54 : Colors.white70),
              ),
            ]),
          ),
          Icon(Icons.chevron_right_rounded, color: badge ? Colors.black54 : Colors.white70),
        ]),
      ),
    );
  }

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      );

  Widget _row(WordConcept w, AppLanguage n) => ExampleCard(
        text: w.de,
        meaning: n == AppLanguage.english ? w.en : w.ku,
        color: articleTint(w.de) ?? widget.colors[0],
        emoji: w.emoji,
        compact: true,
      );
}

/// 🗣️ دیالۆگا کاری: ڕێز ب ڕێز (گوهداری + وەرگێڕان) پاشان راهێنان
class JobDialogScreen extends StatefulWidget {
  final JobInfo job;
  final Color color;
  const JobDialogScreen({super.key, required this.job, required this.color});

  @override
  State<JobDialogScreen> createState() => _JobDialogScreenState();
}

class _JobDialogScreenState extends State<JobDialogScreen> {
  int shown = 1; // ڕێز ب ڕێز دیار دبن
  bool showKu = true;
  int? playing;

  List<DialogLine> get lines => widget.job.dialog;

  Future<void> _play(int k) async {
    setState(() => playing = k);
    await VoiceService.instance.speakText(lines[k].c.de, AppLanguage.german, gender: k.isEven ? 'f' : 'm');
    if (mounted) setState(() => playing = null);
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _play(0);
    });
  }

  @override
  void dispose() {
    VoiceService.instance.stopPlayback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    final first = lines.first.who;
    final done = shown >= lines.length;
    return Directionality(
      textDirection: n.direction,
      child: Scaffold(
        appBar: AppBar(
          title: Text('🗣️ ${tr(n, 'دیالۆگ', 'Dialog', 'Dialogue')} · ${widget.job.title(n)}'),
          actions: [
            IconButton(
              tooltip: tr(n, 'وەرگێڕان', 'Übersetzung', 'Translation'),
              icon: Icon(showKu ? Icons.visibility_rounded : Icons.visibility_off_rounded),
              onPressed: () => setState(() => showKu = !showKu),
            ),
          ],
        ),
        body: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              for (var k = 0; k < shown && k < lines.length; k++) _bubble(k, lines[k].who == first),
            ]),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: done
                ? BigButton(
                    label: tr(n, 'راهێنان ل سەر دیالۆگێ', 'Dialog üben', 'Practise the dialogue'),
                    icon: Icons.fitness_center_rounded,
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InteractiveLessonScreen(
                          unit: null,
                          concepts: [for (final l in lines) l.c],
                          onDone: (pc) => _saveStage(widget.job.id, 3, pc),
                        ),
                      ),
                    ),
                  )
                : BigButton(
                    label: tr(n, 'ڕێزا دی ➜', 'Weiter ➜', 'Next line ➜'),
                    onPressed: () {
                      setState(() => shown++);
                      _play(shown - 1);
                    },
                  ),
          ),
        ]),
      ),
    );
  }

  Widget _bubble(int k, bool left) {
    final l = lines[k];
    final active = playing == k;
    final cast = MascotChar.castFor(lines.map((x) => x.who).toSet().toList());
    final face = MascotAvatar(
        char: cast[l.who] ?? MascotChar.forSpeaker(l.who), talking: active, size: 50, ring: active ? AppColors.gold : (left ? AppColors.accent : widget.color));
    return Appear(
      child: Row(
        textDirection: left ? TextDirection.ltr : TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Padding(padding: const EdgeInsets.only(bottom: 14), child: face),
          const SizedBox(width: 8),
          Flexible(
      child: GestureDetector(
        onTap: () => _play(k),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(maxWidth: 320),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: left ? AppColors.card : widget.color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: active ? widget.color : AppColors.fg12, width: active ? 2.4 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.who, textDirection: TextDirection.ltr, style: TextStyle(color: widget.color, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            KaraokeText(l.c.de, lang: AppLanguage.german, color: widget.color, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.fg, height: 1.4)),
            if (showKu) ...[
              const SizedBox(height: 6),
              Text(l.c.ku, textDirection: TextDirection.rtl, style: TextStyle(color: AppColors.fg70, fontSize: 15.5, height: 1.5)),
            ],
          ]),
        ),
      ),
          ),
        ],
      ),
    );
  }
}

/// 📖 رۆژەکا کاری: دەق رستە ب رستە (دەنگ + وەرگێڕان) ➔ پرسیار
class JobReadScreen extends StatefulWidget {
  final JobInfo job;
  final Color color;
  final void Function(BuildContext) onQuiz;
  const JobReadScreen({super.key, required this.job, required this.color, required this.onQuiz});

  @override
  State<JobReadScreen> createState() => _JobReadScreenState();
}

class _JobReadScreenState extends State<JobReadScreen> {
  int? now;
  int run = 0;
  bool showKu = true;
  List<(String, String)> get text => widget.job.learn!.text;

  Future<void> _play(int k, {bool on = false}) async {
    final r = ++run;
    for (var i = k; i < text.length; i++) {
      setState(() => now = i);
      await VoiceService.instance.speakText(text[i].$1, AppLanguage.german);
      if (!mounted || r != run) return;
      if (!on) break;
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted || r != run) return;
    }
    setState(() => now = null);
  }

  void _stop() {
    run++;
    VoiceService.instance.stopPlayback();
    setState(() => now = null);
  }

  @override
  void dispose() {
    run++;
    VoiceService.instance.stopPlayback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('📖 رۆژەکا کاری'), actions: [
          IconButton(
            tooltip: 'وەرگێڕان',
            icon: Icon(showKu ? Icons.visibility_rounded : Icons.visibility_off_rounded),
            onPressed: () => setState(() => showKu = !showKu),
          ),
        ]),
        body: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
              Center(child: EmojiPic(widget.job.emoji, size: 92)),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () => now == null ? _play(0, on: true) : _stop(),
                  icon: Icon(now == null ? Icons.play_circle_fill_rounded : Icons.stop_circle_rounded, size: 30),
                  label: Text(now == null ? 'گوهداریا هەمی دەقی بکە' : 'راوەستە', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 8),
              for (var k = 0; k < text.length; k++)
                GestureDetector(
                  onTap: () => _play(k),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: now == k ? widget.color.withValues(alpha: .16) : AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: now == k ? widget.color : AppColors.fg12, width: now == k ? 2.4 : 1),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      KaraokeText(text[k].$1,
                          lang: AppLanguage.german, color: widget.color, style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.fg, height: 1.45)),
                      if (showKu) ...[
                        const SizedBox(height: 6),
                        Text(text[k].$2, style: TextStyle(color: AppColors.fg70, fontSize: 16, height: 1.6)),
                      ],
                    ]),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: SizedBox(width: double.infinity, child: BigButton(label: 'تێگەهشتم، پرسیاران بکە', onPressed: () => widget.onQuiz(context))),
          ),
        ]),
      ),
    );
  }
}

/// 🎤 هەڤپەیڤینا کاری: رێڤەبەر دپرسیت (دەنگ) ➔ تو ب دەنگێ بلند بەرسڤێ ددەی ➔ رستان رێک بێخە
class JobTalkScreen extends StatefulWidget {
  final JobInfo job;
  final Color color;
  final void Function(BuildContext) onQuiz;
  const JobTalkScreen({super.key, required this.job, required this.color, required this.onQuiz});

  @override
  State<JobTalkScreen> createState() => _JobTalkScreenState();
}

class _JobTalkScreenState extends State<JobTalkScreen> {
  int k = 0;
  bool help = false, asking = false;
  ({String qDe, String aDe, String qKu, String aKu}) get _t => widget.job.learn!.talk[k];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 400), _ask);
  }

  @override
  void dispose() {
    VoiceService.instance.stopPlayback();
    super.dispose();
  }

  Future<void> _ask() async {
    if (!mounted) return;
    setState(() => asking = true);
    await VoiceService.instance.speakText(_t.qDe, AppLanguage.german);
    if (mounted) setState(() => asking = false);
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.job.learn!.talk, t = list[k];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text('🎤 هەڤپەیڤینا کاری · \u2066${k + 1}/${list.length}\u2069')),
        body: Column(children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
              Center(child: MascotAvatar(char: MascotChar.forSpeaker('Chef'), talking: asking, size: 118, ring: asking ? AppColors.gold : widget.color)),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: _ask,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: widget.color, width: 2)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    KaraokeText(t.qDe, lang: AppLanguage.german, color: widget.color, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.fg, height: 1.4)),
                    const SizedBox(height: 6),
                    Text(t.qKu, style: TextStyle(color: AppColors.fg70, fontSize: 16, height: 1.6)),
                  ]),
                ),
              ),
              const SizedBox(height: 18),
              Text('نۆرا تە: ب ئەلمانی بەرسڤێ بدە', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.goldText)),
              const SizedBox(height: 4),
              Text('رامان: ${t.aKu}', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.6, color: AppColors.fg70)),
              const SizedBox(height: 12),
              if (!help)
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() => help = true);
                      VoiceService.instance.speakText(t.aDe, AppLanguage.german);
                    },
                    icon: const Icon(Icons.lightbulb_rounded),
                    label: const Text('بەرسڤەکا باش نیشا من بدە', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                )
              else
                GestureDetector(
                  onTap: () => VoiceService.instance.speakText(t.aDe, AppLanguage.german),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(color: AppColors.green.withValues(alpha: .13), borderRadius: BorderRadius.circular(18)),
                    child: KaraokeText(t.aDe, lang: AppLanguage.german, color: AppColors.green, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.45)),
                  ),
                ),
              if (help && speechSupported) SpeakCheck(key: ValueKey('t$k'), target: t.aDe, lang: AppLanguage.german),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: SizedBox(width: double.infinity, child: BigButton(
              label: k + 1 < list.length ? 'پرسیارا دی' : 'رستان رێک بێخە',
              onPressed: () {
                VoiceService.instance.stopPlayback();
                if (k + 1 == list.length) return widget.onQuiz(context);
                setState(() {
                  k++;
                  help = false;
                });
                _ask();
              },
            )),
          ),
        ]),
      ),
    );
  }
}

/// 🏅 ریزا نیشانێن کاری (بۆ پرۆفایلێ)
class JobBadgesRow extends StatelessWidget {
  const JobBadgesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    return FutureBuilder<List<JobInfo>>(
      future: earnedJobBadges(),
      builder: (_, s) {
        final list = s.data ?? const <JobInfo>[];
        if (list.isEmpty) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(n, '🏅 نیشانێن کاری', '🏅 Berufs-Abzeichen', '🏅 Job badges'), style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final j in list)
                Tooltip(
                  message: j.title(n),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [Color(0xFFFFE082), Color(0xFFFFA000)]),
                      boxShadow: [BoxShadow(color: const Color(0xFFFFA000).withValues(alpha: 0.4), blurRadius: 8)],
                    ),
                    child: EmojiPic(j.emoji, size: 31),
                  ),
                ),
            ]),
          ]),
        );
      },
    );
  }
}
