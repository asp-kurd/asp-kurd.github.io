import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/kurs.dart';
import '../../data/pics.dart';
import '../../models.dart';
import '../../services/progress_service.dart';
import '../../services/voice_service.dart';
import '../../ui.dart';
import '../kurs_screen.dart' show kursPage;
import 'combo.dart' show kuNum;

/// 📖 تێبینییا وانێ وەکی لاپەڕەکێ کتێبێ (assets/notes/<زمان>.json ➔ کلیل = id یا پشکێ)
class LessonNote {
  final String unit;
  final Map<String, dynamic> j;
  const LessonNote(this.unit, this.j);
  String get title => '${j['title']}';
  String get de => '${j['de']}';
  String? why(String id) => (j['why'] as Map?)?[id] as String?;
  int get page => ((j['book'] as Map)['page'] as num).toInt();
  int get lesson => ((j['book'] as Map)['n'] as num).toInt();
  KursBook get book => kursBooks.firstWhere((b) => b.id == (j['book'] as Map)['id']);

  static final Map<String, Map<String, dynamic>> _all = {};
  static Future<void> load() async {
    for (final l in const ['de']) {
      try {
        _all[l] = jsonDecode(await rootBundle.loadString('assets/notes/$l.json')) as Map<String, dynamic>;
      } catch (_) {}
    }
  }

  static LessonNote? of(LessonUnit? u) {
    final p = ProgressService.instance;
    if (u == null || p.nativeLang != AppLanguage.badini) return null;
    final m = _all[p.targetLang.code]?[u.id];
    return m is Map<String, dynamic> ? LessonNote(u.id, m) : null;
  }
}

// 🎨 رەنگێن کتێبا چاپکری (لاپەڕ هەردەم سپییە، د دۆخێ تاری دا ژی)
const _ink = Color(0xFF12284D), _navy = Color(0xFF0B2A5B), _soft = Color(0xFF5A6B88), _line = Color(0xFFD5E0F2), _gold = Color(0xFFE0A11B);

Widget _rich(String t, {double size = 15.5, FontWeight w = FontWeight.w600, Color c = _ink}) => Text(t, style: TextStyle(fontSize: size, height: 1.75, fontWeight: w, color: c));

/// لاپەڕێ کتێبێ: سەرناڤ ➔ پەیڤ ➔ خشتە ➔ یاسا ➔ نموونە ➔ تێبینیێن من
class NotePaper extends StatefulWidget {
  final LessonNote note;
  final List<WordConcept> words;
  const NotePaper(this.note, this.words, {super.key});
  @override
  State<NotePaper> createState() => _NotePaperState();
}

class _NotePaperState extends State<NotePaper> {
  final v = VoiceService.instance, target = ProgressService.instance.targetLang;
  final _mine = TextEditingController();
  int _run = 0;
  int? at;
  LessonNote get n => widget.note;
  String get _key => 'my_note_${target.code}_${n.unit}';

  @override
  void initState() {
    super.initState();
    v.kuLesson = true;
    SharedPreferences.getInstance().then((p) {
      if (mounted) _mine.text = p.getString(_key) ?? '';
    });
  }

  @override
  void dispose() {
    _run++;
    v.kuLesson = false;
    v.stopPlayback();
    _mine.dispose();
    super.dispose();
  }

  Future<void> _wait(bool Function() ok) async {
    await Future.delayed(const Duration(milliseconds: 220));
    while (ok() && v.speaking.value) {
      await Future.delayed(const Duration(milliseconds: 70));
    }
  }

  /// ▶ هەمی پەیڤان: زمانێ نوی ➔ رامان ➔ دیسا
  Future<void> _all() async {
    if (at != null) {
      _run++;
      v.stopPlayback();
      return setState(() => at = null);
    }
    final me = ++_run;
    bool ok() => mounted && me == _run;
    for (var i = 0; i < widget.words.length && ok(); i++) {
      setState(() => at = i);
      final w = widget.words[i];
      await v.speak(w, target);
      await _wait(ok);
      if (!ok()) return;
      if (v.kuOn && v.hasKu(w.ku)) {
        await v.speakKu(w.ku);
        await _wait(ok);
        if (!ok()) return;
        await v.speak(w, target);
        await _wait(ok);
      }
      await Future.delayed(const Duration(milliseconds: 550));
    }
    if (ok()) setState(() => at = null);
  }

  void _one(VoidCallback f) {
    _run++;
    if (at != null) setState(() => at = null);
    f();
  }

  Widget _box(String tag, Color c, String t) => Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(color: c.withValues(alpha: .10), borderRadius: BorderRadius.circular(12), border: BorderDirectional(start: BorderSide(color: c, width: 4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(9)),
            child: Text(tag, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white)),
          ),
          const SizedBox(height: 4),
          _rich(t),
        ]),
      );

  Widget _head(String t) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Row(children: [
          Container(width: 9, height: 9, decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(t, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: _navy))),
        ]),
      );

  Widget _word(int i) {
    final w = widget.words[i], on = at == i;
    return GestureDetector(
      onTap: () => _one(() => v.speak(w, target)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
        decoration: BoxDecoration(color: on ? const Color(0xFFFFF1CC) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: on ? _gold : _line, width: on ? 2 : 1.3)),
        child: Row(children: [
          ConceptPic(w, size: 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(w.text(target), textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 18, height: 1.35, fontWeight: FontWeight.w900, color: _ink)),
              Text(w.ku, style: const TextStyle(fontSize: 15, height: 1.5, fontWeight: FontWeight.w600, color: _soft)),
            ]),
          ),
          const Icon(Icons.volume_up_rounded, color: Color(0xFF1C7ED6), size: 24),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = n.j['table'] as Map?;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6))]),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // ── سەرناڤ وەکی کتێبێ ──
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF16418A), _navy]), border: Border(bottom: BorderSide(color: _gold, width: 4))),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n.title, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 23, height: 1.45, fontWeight: FontWeight.w900, color: Colors.white)),
                  Text(n.de, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFFFFD675))),
                ]),
              ),
              const EmojiPic('📖', size: 42),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _rich('${n.j['lead']}'),
              Row(children: [
                Expanded(child: _head('پەیڤێن ڤێ وانێ')),
                Pressable(
                  onTap: _all,
                  sound: false,
                  face: const Color(0xFF1C7ED6),
                  lip: const Color(0xFF125A9E),
                  radius: 13,
                  depth: 3,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(at == null ? Icons.play_arrow_rounded : Icons.stop_rounded, color: Colors.white, size: 21),
                    const SizedBox(width: 4),
                    Text(at == null ? 'بۆ من بخوینە' : 'راوەستینە', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: Colors.white)),
                  ]),
                ),
              ]),
              for (var i = 0; i < widget.words.length; i++) _word(i),
              if (t != null) ...[
                _head('${(t['head'] as List)[1]}'),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Table(
                    columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1.25)},
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      TableRow(decoration: const BoxDecoration(color: _navy), children: [
                        for (final h in t['head'] as List) Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), child: Text('$h', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white))),
                      ]),
                      for (final (k, r) in (t['rows'] as List).indexed)
                        TableRow(decoration: BoxDecoration(color: k.isEven ? const Color(0xFFF3F8FF) : Colors.white), children: [
                          GestureDetector(
                            onTap: () => _one(() => v.speakText('${r[0]}', target)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                              child: Text('${r[0]}', textDirection: TextDirection.ltr, textAlign: TextAlign.right, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: Color(0xFF1450B4))),
                            ),
                          ),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), child: Text('${r[1]}', style: const TextStyle(fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w600, color: _ink))),
                        ]),
                    ],
                  ),
                ),
              ],
              if (n.j['rule'] != null) _box('یاسا', const Color(0xFF1C7ED6), '${n.j['rule']}'),
              if (n.j['warn'] != null) _box('هشیار بە', const Color(0xFFD6335C), '${n.j['warn']}'),
              _head('نموونە'),
              for (final x in n.j['ex'] as List)
                GestureDetector(
                  onTap: () => _one(() => v.speakText('${x[0]}', target)),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
                    decoration: const BoxDecoration(color: Color(0xFFF3F8FF), border: BorderDirectional(start: BorderSide(color: Color(0xFF1C7ED6), width: 3))),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('${x[0]}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 16, height: 1.4, fontWeight: FontWeight.w900, color: _ink)),
                      Text('${x[1]}', style: const TextStyle(fontSize: 14.5, height: 1.55, fontWeight: FontWeight.w600, color: _soft)),
                    ]),
                  ),
                ),
              // ── ✏️ تێبینیێن من ──
              _head('تێبینیێن من'),
              TextField(
                controller: _mine,
                minLines: 2,
                maxLines: 6,
                maxLength: 600,
                onChanged: (x) => SharedPreferences.getInstance().then((p) => p.setString(_key, x)),
                style: const TextStyle(fontSize: 15.5, height: 1.8, color: _ink, fontWeight: FontWeight.w600),
                cursorColor: _navy,
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: const Color(0xFFFFFBEF),
                  hintText: 'تشتێ تە دڤێت ژ بیر نەکەی، ل ڤێرێ بنڤیسە …',
                  hintStyle: const TextStyle(fontSize: 14.5, color: Color(0xFF9AA6BA), fontWeight: FontWeight.w600),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE8D9A8), width: 1.4)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _gold, width: 2)),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  _one(v.stopPlayback);
                  Kurs.book = n.book;
                  Navigator.push(context, MaterialPageRoute(builder: (_) => kursPage(n.lesson)));
                },
                child: Row(children: [
                  const EmojiPic('📕', size: 26),
                  const SizedBox(width: 8),
                  Expanded(child: Text('د کتێبا ${n.lesson <= 20 ? '١' : '٢'} (\u2066${n.book.level}\u2069) دا: وانە ${kuNum(n.lesson)}، لاپەڕێ ${kuNum(n.page)}', style: const TextStyle(fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w800, color: Color(0xFF1450B4)))),
                  const Icon(Icons.chevron_right_rounded, color: Color(0xFF1450B4)),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// 📖 بەری پرسیاران: لاپەڕەکێ کورت، پاشی «تێگەهشتم، دەستپێبکە»
class LessonNoteScreen extends StatelessWidget {
  final LessonNote note;
  final List<WordConcept> words;
  final Widget lesson;
  const LessonNoteScreen({super.key, required this.note, required this.words, required this.lesson});

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(icon: Icon(Icons.close_rounded, color: AppColors.fg70, size: 28), onPressed: () => Navigator.pop(context)),
            title: const Text('پێشی فێر ببە', style: TextStyle(fontFamily: 'Sarchia', fontSize: 20, fontWeight: FontWeight.w900)),
          ),
          body: SafeArea(
            bottom: false,
            child: Column(children: [
              Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 18), child: NotePaper(note, words))),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.fg10, width: 1.5))),
                padding: EdgeInsets.fromLTRB(20, 12, 20, 14 + MediaQuery.paddingOf(context).bottom * 0.6),
                child: BigButton(
                  label: 'تێگەهشتم، دەستپێبکە',
                  color: AppColors.green,
                  onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => lesson)),
                ),
              ),
            ]),
          ),
        ),
      );
}

/// 💡 د دەمێ پرسیاران دا: هەمان لاپەڕ بێ دەرکەفتن ژ وانێ
Future<void> showLessonNote(BuildContext context, LessonNote note, List<WordConcept> words) {
  VoiceService.instance.stopPlayback();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(ctx).height * .86,
        child: Column(children: [
          Container(margin: const EdgeInsets.symmetric(vertical: 10), width: 46, height: 5, decoration: BoxDecoration(color: AppColors.fg12, borderRadius: BorderRadius.circular(4))),
          Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 20), child: NotePaper(note, words))),
        ]),
      ),
    ),
  );
}

/// ❌ پشتی خەلەتیێ: بۆچی؟
class WhyBox extends StatelessWidget {
  final String text;
  const WhyBox(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
        decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .15), borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.gold.withValues(alpha: .6), width: 1.3)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const EmojiPic('💡', size: 22),
          const SizedBox(width: 9),
          Expanded(child: Text(text, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 15, height: 1.65, fontWeight: FontWeight.w700, color: AppColors.fg))),
        ]),
      );
}

/// 📝 ل دووماهیا وانێ: تشتێن دڤێت دووبارە ببینی
class NoteRecap extends StatelessWidget {
  final LessonNote note;
  final List<WordConcept> words, missed;
  const NoteRecap(this.note, this.words, this.missed, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = ProgressService.instance.targetLang, xs = missed.take(3).toList();
    return Pressable(
      onTap: () => showLessonNote(context, note, words),
      face: AppColors.card,
      lip: AppColors.optionLip,
      border: AppColors.fg12,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const EmojiPic('📝', size: 25),
          const SizedBox(width: 9),
          Expanded(
            child: Text(xs.isEmpty ? 'کورتییا وانێ ببینە' : 'ڤان دیسا ببینە:', style: TextStyle(fontFamily: 'Sarchia', fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.goldText)),
          ),
          Icon(Icons.chevron_right_rounded, color: AppColors.fg54),
        ]),
        for (final w in xs)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [
              Expanded(child: Text(w.ku, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14.5, color: AppColors.fg70, fontWeight: FontWeight.w600))),
              const SizedBox(width: 8),
              Text(w.text(t), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: AppColors.fg)),
            ]),
          ),
      ]),
    );
  }
}
