import '../models.dart';
import '../ui.dart' show tr;
import 'path.dart';

/// 🗺️ پلانا کۆرسان: هەر کۆرسەک ئێک ئارمانج هەیە — هەمان پەیڤ، شیانەکا جودا.
/// نوو ➔ گوهداری ➔ رستە و رێزمان ➔ ئاخفتن ➔ نڤیسین ➔ تێکەل
enum CourseFocus { words, listen, sentences, speak, write, mix }

const _byCount = <int, List<CourseFocus>>{
  3: [CourseFocus.words, CourseFocus.listen, CourseFocus.sentences],
  4: [CourseFocus.words, CourseFocus.listen, CourseFocus.sentences, CourseFocus.write],
  5: [CourseFocus.words, CourseFocus.listen, CourseFocus.sentences, CourseFocus.speak, CourseFocus.write],
  6: [CourseFocus.words, CourseFocus.listen, CourseFocus.sentences, CourseFocus.speak, CourseFocus.write, CourseFocus.mix],
};

List<CourseFocus> focusPlan(PathLesson l) => _byCount[l.courses] ?? [for (var i = 0; i < l.courses; i++) CourseFocus.mix];

CourseFocus focusOf(PathLesson l, int c) {
  final p = focusPlan(l);
  return c < 0 || c >= p.length ? CourseFocus.mix : p[c];
}

extension CourseFocusX on CourseFocus {
  String get emoji => switch (this) {
        CourseFocus.words => '✨',
        CourseFocus.listen => '🎧',
        CourseFocus.sentences => '🧩',
        CourseFocus.speak => '🎤',
        CourseFocus.write => '✍️',
        CourseFocus.mix => '🏆',
      };
  String title(AppLanguage n) => switch (this) {
        CourseFocus.words => tr(n, 'پەیڤێن نوو', 'Neue Wörter', 'New words'),
        CourseFocus.listen => tr(n, 'گوهداری', 'Hören', 'Listening'),
        CourseFocus.sentences => tr(n, 'رستە و رێزمان', 'Sätze & Grammatik', 'Sentences & grammar'),
        CourseFocus.speak => tr(n, 'ئاخفتن', 'Sprechen', 'Speaking'),
        CourseFocus.write => tr(n, 'نڤیسین', 'Schreiben', 'Writing'),
        CourseFocus.mix => tr(n, 'تێکەل', 'Gemischt', 'Mixed'),
      };

  /// جۆرێن پرسیاران بۆ ڤێ ئارمانجێ — ژ ساناهی بۆ زەحمەت
  List<ExerciseType> get types => switch (this) {
        CourseFocus.words => const [
            ExerciseType.pickPicture,
            ExerciseType.reverse,
            ExerciseType.listenPic,
            ExerciseType.audioPick,
            ExerciseType.trueFalse,
            ExerciseType.article,
            ExerciseType.translate,
            ExerciseType.spell,
          ],
        CourseFocus.listen => const [
            ExerciseType.listenPic,
            ExerciseType.listen,
            ExerciseType.audioPick,
            ExerciseType.listenBank,
            ExerciseType.dictation,
          ],
        CourseFocus.sentences => const [
            ExerciseType.article,
            ExerciseType.cloze,
            ExerciseType.wordBank,
            ExerciseType.translate,
            ExerciseType.listenBank,
          ],
        CourseFocus.speak => const [
            ExerciseType.listen,
            ExerciseType.speak,
            ExerciseType.audioPick,
            ExerciseType.wordBank,
            ExerciseType.translate,
          ],
        CourseFocus.write => const [
            ExerciseType.spell,
            ExerciseType.cloze,
            ExerciseType.wordBank,
            ExerciseType.write,
            ExerciseType.dictation,
          ],
        CourseFocus.mix => const [
            ExerciseType.pickPicture,
            ExerciseType.listen,
            ExerciseType.article,
            ExerciseType.audioPick,
            ExerciseType.spell,
            ExerciseType.translate,
            ExerciseType.cloze,
            ExerciseType.wordBank,
            ExerciseType.listenBank,
            ExerciseType.speak,
            ExerciseType.write,
          ],
      };
}

/// 🏅 زێڕ / ئەزموون: تنێ یێن ب زەحمەت
const hardTypes = <ExerciseType>[
  ExerciseType.translate,
  ExerciseType.article,
  ExerciseType.audioPick,
  ExerciseType.spell,
  ExerciseType.cloze,
  ExerciseType.wordBank,
  ExerciseType.listenBank,
  ExerciseType.speak,
  ExerciseType.write,
  ExerciseType.dictation,
];

/// 📈 زەحمەتیا جۆران: ناسین ➔ وەرگێڕان ➔ بکارئینان ➔ نڤیسین
double exerciseRank(ExerciseType t) => switch (t) {
      ExerciseType.intro => 0,
      ExerciseType.pickPicture => 1.0,
      ExerciseType.listenPic => 1.2,
      ExerciseType.reverse => 1.3,
      ExerciseType.listen || ExerciseType.trueFalse => 1.5,
      ExerciseType.audioPick => 1.9,
      ExerciseType.article => 2.0,
      ExerciseType.match => 2.4,
      ExerciseType.translate => 2.6,
      ExerciseType.cloze || ExerciseType.reply => 2.8,
      ExerciseType.wordBank || ExerciseType.spell => 3.0,
      ExerciseType.listenBank || ExerciseType.speak => 3.2,
      ExerciseType.write => 3.6,
      ExerciseType.dictation => 3.8,
    };

/// 🎲 جۆرێ بهێت هەلبژێرە: یێ گونجای و یێ کێمترین هاتییە بکارئینان (دا پرسیار وەکی ئێک نەبن)
ExerciseType? pickVaried(Iterable<ExerciseType> pool, bool Function(ExerciseType) ok, Map<ExerciseType, int> used, double Function() rnd,
    {Set<ExerciseType> avoid = const {}}) {
  ExerciseType? best;
  var bestScore = double.infinity;
  for (final t in pool) {
    if (avoid.contains(t) || !ok(t)) continue;
    final s = (used[t] ?? 0) * 10 + rnd() * 4;
    if (s < bestScore) {
      bestScore = s;
      best = t;
    }
  }
  return best;
}
