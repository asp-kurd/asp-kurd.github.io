import 'package:flutter/material.dart';

import '../data/course_plan.dart';
import '../data/curriculum.dart';
import '../data/path.dart';
import '../models.dart';
import '../services/progress_service.dart';
import '../ui.dart';
import 'course_screens.dart';
import 'widgets/combo.dart' show kuNum;

/// 🗺️ پلانا فێربوونێ: ژ سفرێ هەتا A2 — چ بابەت، چ رێزمان، چەند پەیڤ، و تو ل کیڤەی
class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final n = p.nativeLang;
    final secs = pathSections.where((s) => !s.comingSoon).toList();
    final all = pathStages;
    final lessons = [for (final s in all) ...s.lessons];
    final steps = lessons.fold<int>(0, (a, l) => a + l.courses);
    final doneSteps = lessons.fold<int>(0, (a, l) => a + p.coursesDone(l));
    final words = {for (final l in lessons) for (final c in l.concepts) c.id};
    final known = words.where((id) => (p.srs[id]?.$1 ?? 0) >= 2).length;
    final cur = all.where((s) => !p.stageDone(s)).firstOrNull;
    final pct = steps == 0 ? 0.0 : doneSteps / steps;
    final german = p.targetLang == AppLanguage.german;

    return Directionality(
      textDirection: n.direction,
      child: Scaffold(
        appBar: AppBar(title: Text(tr(n, 'پلانا فێربوونێ', 'Lernplan', 'Learning plan'), style: const TextStyle(fontWeight: FontWeight.w900))),
        body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 40), children: [
          Appear(child: _summary(n, pct, known, words.length, doneSteps, steps, german)),
          const SizedBox(height: 14),
          Appear(index: 1, child: _howCard(n)),
          for (final sec in secs) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 24, 4, 10),
              child: Row(children: [
                Expanded(
                  child: Text(sec.title(n), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.fg)),
                ),
                _pill(_levels(sec, german), AppColors.accent),
              ]),
            ),
            for (final st in sec.stages) _stage(context, n, st, st == cur, st == sec.stages.last),
          ],
          const SizedBox(height: 18),
          _goal(n, german, cur == null),
        ]),
      ),
    );
  }

  static String _levels(PathSection s, bool german) => switch (s.n) { 0 => 'ABC', 1 => 'A1.1', 2 => german ? 'A1.2' : 'A1', _ => 'A2' };

  Widget _pill(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: c.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12), border: Border.all(color: c.withValues(alpha: 0.6), width: 1.5)),
        child: Text(t, textDirection: TextDirection.ltr, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: c)),
      );

  Widget _summary(AppLanguage n, double pct, int known, int words, int done, int steps, bool german) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF3E6FC2), Color(0xFF6B4FB8)]),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0xFF2B3F7E), offset: Offset(0, 5))],
        ),
        child: Row(children: [
          SizedBox(
            width: 92,
            height: 92,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(
                width: 88,
                height: 88,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: pct),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, __) => CircularProgressIndicator(
                      value: v, strokeWidth: 10, strokeCap: StrokeCap.round, color: const Color(0xFFFFD54F), backgroundColor: Colors.white24),
                ),
              ),
              Text(tr(n, '٪${kuNum((pct * 100).round())}', '${(pct * 100).round()} %', '${(pct * 100).round()}%'),
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
            ]),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                  german
                      ? tr(n, 'ژ سفرێ هەتا A2', 'Von null bis A2', 'From zero to A2')
                      : tr(n, 'ژ سفرێ هەتا A1', 'Von null bis A1', 'From zero to A1'),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              _stat('📘', tr(n, '${kuNum(known)} ژ ${kuNum(words)} پەیڤ و رستەیان', '$known von $words Wörtern & Sätzen', '$known of $words words & phrases')),
              const SizedBox(height: 5),
              _stat('✅', tr(n, '${kuNum(done)} ژ ${kuNum(steps)} کۆرسان', '$done von $steps Kursen', '$done of $steps courses')),
            ]),
          ),
        ]),
      );

  Widget _stat(String e, String t) => Row(children: [
        EmojiPic(e, size: 20),
        const SizedBox(width: 7),
        Expanded(child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700))),
      ]);

  /// هەر وانەیەک چاوا دهێتە خواندن
  Widget _howCard(AppLanguage n) => Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.fg12, width: 2)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(tr(n, 'هەر وانەیەک پێنگاڤ ب پێنگاڤ', 'Jede Lektion Schritt für Schritt', 'Every lesson, step by step'),
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: AppColors.fg)),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.spaceBetween, spacing: 6, runSpacing: 12, children: [
            for (final f in CourseFocus.values)
              SizedBox(
                width: 92,
                child: Column(children: [
                  EmojiPic(f.emoji, size: 36),
                  const SizedBox(height: 4),
                  Text(f.title(n), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w700, color: AppColors.fg70)),
                ]),
              ),
          ]),
        ]),
      );

  Widget _stage(BuildContext context, AppLanguage n, PathStage st, bool current, bool last) {
    final p = ProgressService.instance;
    final done = p.stageDone(st);
    final nDone = st.lessons.where(p.lessonDone).length;
    final cs = [for (final l in st.lessons) ...l.concepts];
    final g = st.grammarUnit;
    final col = done ? AppColors.green : (current ? st.color : AppColors.fg24);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 38,
          child: Stack(alignment: Alignment.topCenter, children: [
            if (!last) Positioned(top: 34, bottom: 0, child: Container(width: 4, color: done ? AppColors.green.withValues(alpha: 0.6) : AppColors.fg12)),
            Positioned(
              top: 10,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: done || current ? col : AppColors.cardAlt, shape: BoxShape.circle, border: Border.all(color: col, width: 2.5)),
                child: done
                    ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
                    : Text(kuNum(st.no), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: current ? Colors.white : AppColors.fg54)),
              ),
            ),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
            decoration: BoxDecoration(
              color: current ? Color.alphaBlend(st.color.withValues(alpha: 0.14), AppColors.card) : AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: current ? st.color : AppColors.fg12, width: current ? 2.5 : 1.5),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(st.title(n), style: TextStyle(fontSize: 16.5, height: 1.4, fontWeight: FontWeight.w900, color: AppColors.fg)),
              const SizedBox(height: 4),
              Text(
                  tr(n, '${kuNum(st.lessons.length)} وانە · ${kuNum(cs.length)} پەیڤ و رستە${nDone > 0 && !done ? ' · ${kuNum(nDone)} تەمام' : ''}',
                      '${st.lessons.length} Lektionen · ${cs.length} Wörter & Sätze', '${st.lessons.length} lessons · ${cs.length} words & phrases'),
                  style: TextStyle(fontSize: 13.5, color: AppColors.fg60, fontWeight: FontWeight.w600)),
              if (g?.grammar != null) ...[
                const SizedBox(height: 7),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => showGrammarCard(context, g!),
                  child: Row(children: [
                    const EmojiPic('📘', size: 19),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(tr(n, g!.grammar!.titleKu, g.grammar!.titleDe, g.grammar!.titleDe),
                          style: TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w700, color: AppColors.goldText)),
                    ),
                  ]),
                ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _goal(AppLanguage n, bool german, bool done) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Color.alphaBlend(AppColors.gold.withValues(alpha: 0.14), AppColors.card),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.gold, width: 2),
        ),
        child: Row(children: [
          const EmojiPic('🏆', size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
                german
                    ? tr(n, 'ل ڤێرێ تو دشێی ل ژیانا رۆژانە ب ئەلمانی بئاخڤی و بنڤیسی: ئاستێ A2.', 'Hier kannst du dich im Alltag verständigen: Niveau A2.',
                        'Here you can handle everyday German: level A2.')
                    : tr(n, 'ل ڤێرێ بنگەهێ ئینگلیزی (A1) تەمام دبیت. A2 یا ئینگلیزی زوو دێ هێت.', 'Hier ist A1 geschafft.', 'Here you finish A1. English A2 is coming.'),
                style: TextStyle(fontSize: 15.5, height: 1.6, fontWeight: FontWeight.w700, color: AppColors.fg)),
          ),
        ]),
      );
}
