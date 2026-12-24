import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/book.dart';
import '../data/book_practice.dart';
import 'quiz_screen.dart';
import 'widgets/combo.dart' show kuNum;
import '../models.dart';
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/voice_service.dart';
import '../royal.dart';
import '../ui.dart';
import 'widgets/example_card.dart';
import 'grammar_screen.dart';
import 'kurs_screen.dart';
import 'pro_screen.dart';
import 'summary_screen.dart';

/// 📖 پەرتووکا رێزمانێ: «Deutsch mit Poya» — ٢٠ بەش، ژ ئەلفوبێ هەتا Perfekt
/// ناڤەرۆک هەردەم ب بادینییە (پەرتووکا ئەلمانی ب بادینی)، لەوما RTL دمینیت.

// ───────── پێشکەفتنا خواندنێ ─────────
class BookProgress extends ChangeNotifier {
  BookProgress._();
  static final instance = BookProgress._();
  static const _key = 'book_read_v1';
  Set<String> read = {};
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    final p = await SharedPreferences.getInstance();
    read = (p.getStringList(_key) ?? []).toSet();
    _loaded = true;
    notifyListeners();
  }

  Future<void> markRead(String id) async {
    if (!read.add(id)) return;
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, read.toList());
    notifyListeners();
  }
}

// ───────── هاریکار: ئاراستەیا دەقی، bold، دەنگ ─────────
final _latin = RegExp(r'[A-Za-zÄÖÜäöüß]');
final _arabic = RegExp(r'[؀-ۿ]');

/// ئاراستە ل دویڤ ئێکەم پیتا ب هێز (وەکی dir="auto")
TextDirection dirOf(String s) {
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    if (_latin.hasMatch(ch)) return TextDirection.ltr;
    if (_arabic.hasMatch(ch)) return TextDirection.rtl;
  }
  return TextDirection.rtl;
}

bool isGermanOnly(String s) => _latin.hasMatch(s) && !_arabic.hasMatch(s);

String plain(String s) => s.replaceAll('**', '').trim();

/// «**bold**» ➔ TextSpan
TextSpan richSpan(String s, TextStyle base, {Color? boldColor}) {
  final parts = s.split('**');
  return TextSpan(
    style: base,
    children: [
      for (var i = 0; i < parts.length; i++)
        if (parts[i].isNotEmpty)
          TextSpan(
            text: parts[i],
            style: i.isOdd ? TextStyle(fontWeight: FontWeight.bold, color: boldColor ?? AppColors.goldText) : null,
          ),
    ],
  );
}

Widget rich(String s, {double size = 16, Color? color, TextAlign? align, Color? boldColor}) {
  color ??= AppColors.fg;
  return Text.rich(
    richSpan(s, TextStyle(fontSize: size, color: color, height: 1.6), boldColor: boldColor),
    textDirection: dirOf(s),
    textAlign: align ?? TextAlign.start,
  );
}

Future<void> sayGerman(String text) => VoiceService.instance.speakText(plain(text), AppLanguage.german);

Color genderColor(String g) => switch (g) {
      'der' => AppColors.blue,
      'die' => AppColors.red,
      'das' => AppColors.green,
      _ => AppColors.fg,
    };

// ───────── لیستا بەشان ─────────
class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  final bp = BookProgress.instance;

  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    bp.load();
    if (bookChapters.isEmpty) _retry();
  }

  Future<void> _retry() async {
    setState(() => _retrying = true);
    await loadBook();
    if (mounted) setState(() => _retrying = false);
  }

  /// 📘 + ⚡ هەردەم دیار دبن، هەتا ئەگەر پەرتووک هێشتا بار نەبوو بیت
  List<Widget> get _banners => const [KursBanner(), SizedBox(height: 12), GrammarBanner(), SizedBox(height: 12), SummaryBanner(), SizedBox(height: 12)];

  @override
  Widget build(BuildContext context) {
    final n = ProgressService.instance.nativeLang;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListenableBuilder(
        listenable: Listenable.merge([bp, Cfg.instance]),
        builder: (context, _) {
          // 🇬🇧 بۆ ئینگلیزی: رێزمانا ئینگلیزی (پەرتووک و پوختە یێن ئەلمانینە)
          if (ProgressService.instance.targetLang == AppLanguage.english) {
            return const GrammarListScreen(embedded: true, top: KursBanner());
          }
          if (bookChapters.isEmpty) {
            return SafeArea(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 40), children: [
                ..._banners,
                const SizedBox(height: 30),
                if (_retrying)
                  const Center(child: CircularProgressIndicator())
                else
                  Center(
                    child: Column(children: [
                      const Text('📖 پەرتووکا Deutsch mit Poya بار نەبوو', style: TextStyle(fontSize: 16)),
                      if (bookError != null)
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: Text(bookError!, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11, color: AppColors.fg38)),
                        ),
                      const SizedBox(height: 10),
                      FilledButton.icon(onPressed: _retry, icon: const Icon(Icons.refresh_rounded), label: const Text('دووبارە تاقی بکە')),
                    ]),
                  ),
              ]),
            );
          }
          final done = bookChapters.where((c) => bp.read.contains(c.id)).length;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              children: [
                ..._banners,
                _cover(done, n),
                const SizedBox(height: 8),
                for (final part in bookParts) ...[
                  _partHeader(part.title(n)),
                  for (var i = 0; i < bookChapters.length; i++)
                    if (bookChapters[i].part == part.id) _chapterTile(context, i),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cover(int done, AppLanguage n) {
    final total = bookChapters.length;
    return GlowCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      radius: 24,
      vivid: true,
      color: const Color(0xFFFF7A12),
      color2: const Color(0xFFC23A05),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const EmojiPic('📖', size: 66),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _PoyaTitle(size: 26),
              const SizedBox(height: 4),
              Text(tr(n, 'رێبەرا ئەلمانی ب بادینی — ژ سفرێ هەتا A2', 'Deutsch-Grammatik auf Badini — von 0 bis A2', 'German grammar in Badini — from zero to A2'),
                  style: const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 12,
            backgroundColor: Colors.black.withValues(alpha: .35),
            valueColor: const AlwaysStoppedAnimation(Color(0xFFFFD23B)),
          ),
        ),
        const SizedBox(height: 7),
        Text(tr(n, '${kuNum(done)} ژ ${kuNum(total)} بەشان هاتنە خواندن', '$done von $total Kapiteln gelesen', '$done of $total chapters read'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _partHeader(String t) => GoldHeading(t);

  Widget _chapterTile(BuildContext context, int i) {
    final c = bookChapters[i];
    final (no, name) = c.split;
    final read = bp.read.contains(c.id);
    return GlowCard(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      color: read ? const Color(0xFF2FA84A) : const Color(0xFF2B66D9),
      glow: .6,
      onTap: () => proGate(context, Pro.free('free_book', i + 1)) ? Navigator.push(context, MaterialPageRoute(builder: (_) => ChapterScreen(index: i))) : null,
      child: Row(children: [
        GlowOrb(color: c.color, size: 50, child: Icon(read ? Icons.check_rounded : c.icon, color: Colors.white, size: 26)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, height: 1.5, color: AppColors.fg)),
            if (no.isNotEmpty) Text(no, style: TextStyle(color: AppColors.fg60, fontSize: 13.5)),
          ]),
        ),
        const SizedBox(width: 8),
        Pro.free('free_book', i + 1) ? Icon(Icons.chevron_right_rounded, color: AppColors.fg70, size: 28) : const ProBadge(),
      ]),
    );
  }
}

/// «Deutsch mit Poya» — ناڤ ب زەردێ گەش
class _PoyaTitle extends StatelessWidget {
  final double size;
  const _PoyaTitle({required this.size});
  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text.rich(
          const TextSpan(children: [TextSpan(text: 'Deutsch mit '), TextSpan(text: 'Poya', style: TextStyle(color: Color(0xFFFFE23D)))]),
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: size, fontWeight: FontWeight.w900, color: Colors.white),
        ),
      );
}

// ───────── خواندنا بەشەکێ ─────────
class ChapterScreen extends StatelessWidget {
  final int index;
  const ChapterScreen({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final c = bookChapters[index];
    final (no, name) = c.split;
    final hasNext = index + 1 < bookChapters.length;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: c.color,
          foregroundColor: Colors.white,
          toolbarHeight: 76,
          title: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (no.isNotEmpty) Text(no, style: TextStyle(fontSize: 13, color: AppColors.fg70)),
            Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            for (final b in c.blocks) Padding(padding: const EdgeInsets.only(bottom: 14), child: _block(b, c.color)),
            // 🏋️ راهێنان ل سەر ڤی بەشی
            if (bookPractice(c, seed: 1).length >= 3) ...[
              _PracticeCard(chapter: c),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 8),
            BigButton(
              label: hasNext ? 'خواند ✓ — بەشێ دی' : 'خواند ✓',
              icon: hasNext ? Icons.arrow_forward_rounded : Icons.check_rounded,
              color: c.color,
              onPressed: () async {
                await BookProgress.instance.markRead(c.id);
                if (!context.mounted) return;
                if (hasNext) {
                  if (proGate(context, Pro.free('free_book', index + 2))) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ChapterScreen(index: index + 1)));
                } else {
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _block(BookBlock b, Color accent) {
    switch (b.type) {
      case 'h':
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(children: [
            Container(width: 5, height: 24, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 10),
            Expanded(child: rich(b.text, size: 19, color: AppColors.fg)),
          ]),
        );
      case 'p':
        final isNote = b.text.startsWith('**');
        if (!isNote) return rich(b.text);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: const Border(right: BorderSide(color: AppColors.gold, width: 4)),
          ),
          child: rich(b.text),
        );
      case 'ul':
      case 'ol':
        return Column(children: [
          for (var i = 0; i < b.items.length; i++) _listItem(b.items[i], b.type == 'ol' ? '${i + 1}' : '•', accent),
        ]);
      case 'table':
        return BookTable(head: b.head, rows: b.rows, accent: accent);
      case 'vocab':
        return _VocabGrid(gender: b.gender, items: b.rows);
      case 'quiz':
        return _QuizBlock(items: b.quiz, why: b.text, accent: accent);
      default:
        return const SizedBox.shrink();
    }
  }

  /// بۆ رستێن «German — کوردی» دوگمەیا دەنگی زێدە دبیت
  Widget _listItem(String s, String marker, Color accent) {
    String? german;
    var who = '';
    final dash = s.indexOf(' — ');
    if (dash > 0) {
      final raw = plain(s.substring(0, dash));
      final left = raw.replaceFirst(RegExp(r'^[^:]{1,20}:\s*'), '');
      if (isGermanOnly(left)) {
        german = left;
        who = raw.substring(0, raw.length - left.length).replaceAll(':', '').trim();
      }
    }
    // ✨ رستە + وەرگێڕان ➔ کارتا نموونەیێ (ناڤێ کەسی ژ دیالۆگێ ل سەری)
    if (german != null && german.trim().split(RegExp(r'\s+')).length >= 2) {
      return ExampleCard(text: german, meaning: plain(s.substring(dash + 3)), color: accent, label: who.isEmpty ? null : who, compact: true);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 24,
          child: Text(marker, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 16, height: 1.6)),
        ),
        Expanded(child: rich(s)),
        if (german != null)
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.volume_up_rounded, color: accent, size: 22),
            onPressed: () => sayGerman(german!),
          ),
      ]),
    );
  }
}

/// راکێشانا ئاسۆیی تنێ ئەگەر پێدڤی بیت
class _ScrollIf extends StatelessWidget {
  final bool on;
  final Widget child;
  const _ScrollIf({required this.on, required this.child});
  @override
  Widget build(BuildContext context) => !on
      ? child
      : Column(children: [
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: child),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.swipe_rounded, size: 18, color: AppColors.fg38),
              const SizedBox(width: 6),
              Text('خشتەی بۆ لایان بکێشە', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 12.5, color: AppColors.fg38)),
            ]),
          ),
        ]);
}

// ───────── خشتە (ب ستوونێن ئەلمانی یێن ب دەنگ) ─────────
class BookTable extends StatelessWidget {
  final List<String> head;
  final List<List<String>> rows;
  final Color accent;
  const BookTable({required this.head, required this.rows, required this.accent});

  @override
  Widget build(BuildContext context) {
    final maxCell = head.length <= 3 ? 260.0 : 190.0;
    Widget cell(String s, {bool header = false}) {
      final german = !header && isGermanOnly(s);
      final child = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxCell, minWidth: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Text.rich(
            richSpan(
              s,
              TextStyle(
                fontSize: header ? 14 : 15,
                height: 1.45,
                fontWeight: header ? FontWeight.bold : FontWeight.normal,
                color: header ? Colors.white : (german ? AppColors.germanText : AppColors.fg),
              ),
            ),
            textDirection: dirOf(s),
          ),
        ),
      );
      if (!german) return child;
      return InkWell(onTap: () => sayGerman(s), child: child);
    }

    // 📐 خشتەیێن بچووک د ناڤ پانیا شاشێ دا جهێ خۆ دگرن (بێ راکێشان)؛ یێن مەزن ب لایەکی دهێنە راکێشان
    final longest = [
      for (var k = 0; k < head.length; k++)
        [plain(head[k]).length, for (final r in rows) k < r.length ? plain(r[k]).length : 0].fold<int>(0, (a, b) => a > b ? a : b)
    ];
    final fits = head.length <= 3 || longest.fold<int>(0, (a, b) => a + b) + head.length * 3 <= 52;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: _ScrollIf(
        on: !fits,
        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          columnWidths: fits ? {for (var k = 0; k < head.length; k++) k: FlexColumnWidth(longest[k].clamp(7, 24).toDouble())} : null,
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder.symmetric(inside: BorderSide(color: AppColors.fg10)),
          children: [
            TableRow(
              decoration: BoxDecoration(color: accent.withValues(alpha: 0.85)),
              children: [for (final h in head) cell(h, header: true)],
            ),
            for (var r = 0; r < rows.length; r++)
              TableRow(
                decoration: BoxDecoration(color: r.isEven ? AppColors.card : AppColors.cardAlt),
                children: [
                  for (var c = 0; c < head.length; c++) cell(c < rows[r].length ? rows[r][c] : ''),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// ───────── فەرهەنگۆک: کارتێن رەنگکری + خۆ تاقیکرن ─────────
class _VocabGrid extends StatefulWidget {
  final String gender;
  final List<List<String>> items;
  const _VocabGrid({required this.gender, required this.items});

  @override
  State<_VocabGrid> createState() => _VocabGridState();
}

class _VocabGridState extends State<_VocabGrid> {
  bool quizMode = false;
  final shown = <int>{};

  @override
  Widget build(BuildContext context) {
    final col = genderColor(widget.gender);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        activeTrackColor: col,
        title: const Text('خۆ تاقی بکە (رامان ڤەشێرە)'),
        value: quizMode,
        onChanged: (v) => setState(() {
          quizMode = v;
          shown.clear();
        }),
      ),
      LayoutBuilder(builder: (context, box) {
        final w = (box.maxWidth - 10) / 2;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (var i = 0; i < widget.items.length; i++)
            SizedBox(
              width: w,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  sayGerman(widget.items[i][0]);
                  if (quizMode) setState(() => shown.add(i));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border(right: BorderSide(color: col, width: 4)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(widget.items[i][0],
                        textDirection: TextDirection.ltr,
                        style: TextStyle(color: col, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(
                      quizMode && !shown.contains(i) ? '؟ ؟ ؟' : widget.items[i][1],
                      style: TextStyle(color: AppColors.fg, fontSize: 15),
                    ),
                  ]),
                ),
              ),
            ),
        ]);
      }),
    ]);
  }
}

// ───────── راهێنان: بەرسڤا ڤەشارتی ─────────
class _QuizBlock extends StatefulWidget {
  final List<QuizItem> items;
  final String why;
  final Color accent;
  const _QuizBlock({required this.items, required this.why, required this.accent});

  @override
  State<_QuizBlock> createState() => _QuizBlockState();
}

class _QuizBlockState extends State<_QuizBlock> {
  final shown = <int>{};

  /// رستا تەمام ب بەرسڤێ: ______ ➔ بەرسڤ، (habe / bin) ➔ bin، (der) ➔ نامینیت
  static String filled(QuizItem it) {
    var q = it.q;
    final arrow = q.indexOf('→');
    if (arrow >= 0) q = q.substring(arrow + 1).trim();
    final answers = it.a.split(' / ');
    var k = 0;
    q = q.replaceAllMapped(RegExp(r'_{3,}'), (_) => k < answers.length ? answers[k++] : '…');
    if (k == 0) q = q.replaceFirst(RegExp(r'\([^)]*/[^)]*\)'), it.a);
    q = q.replaceAll(RegExp(r'\s*\([^)]*\)'), '');
    return q.replaceAllMapped(RegExp(r'\s+([.?!,])'), (m) => m[1]!);
  }

  @override
  Widget build(BuildContext context) {
    final all = shown.length == widget.items.length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < widget.items.length; i++) _item(i),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => setState(() => all ? shown.clear() : shown.addAll(List.generate(widget.items.length, (i) => i))),
          icon: Icon(all ? Icons.visibility_off_rounded : Icons.visibility_rounded),
          label: Text(all ? 'هەمیان ڤەشێرە' : 'هەمی بەرسڤان نیشان بدە'),
        ),
      ),
      if (shown.isNotEmpty && widget.why.isNotEmpty)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.green.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
          child: rich('💡 ${widget.why}', size: 15),
        ),
    ]);
  }

  Widget _item(int i) {
    final it = widget.items[i];
    final open = shown.contains(i);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: open ? AppColors.green : AppColors.fg12, width: 1.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${i + 1}. ${it.q}', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 8),
        if (!open)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              onPressed: () => setState(() => shown.add(i)),
              child: const Text('بەرسڤ'),
            ),
          )
        else
          Row(children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(filled(it),
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            IconButton(
              icon: const Icon(Icons.volume_up_rounded, color: AppColors.green),
              onPressed: () => sayGerman(filled(it)),
            ),
          ]),
      ]),
    );
  }
}


/// 🏋️ کارتا راهێنانێ ل دوماهیا بەشی
class _PracticeCard extends StatelessWidget {
  final BookChapter chapter;
  const _PracticeCard({required this.chapter});

  @override
  Widget build(BuildContext context) {
    final c = chapter;
    final best = ProgressService.instance.examBest('book_${c.id}');
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        final qs = bookPractice(c);
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => QuizScreen(examId: 'book_${c.id}', title: '🏋️ ${c.split.$2}', questions: qs)));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [c.color.withValues(alpha: 0.22), c.color.withValues(alpha: 0.08)]),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.color, width: 2),
        ),
        child: Row(children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: c.color, shape: BoxShape.circle),
            child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('خۆ تاقی بکە', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.fg)),
              const SizedBox(height: 2),
              Text(best == null ? '٨ پرسیارێن کورت ل سەر ڤی بەشی' : 'باشترین ئەنجام: ${kuNum(best)}٪ — دیسا تاقی بکە',
                  style: TextStyle(color: AppColors.fg60, fontSize: 13.5)),
            ]),
          ),
          Icon(Icons.chevron_left_rounded, color: c.color, size: 30),
        ]),
      ),
    );
  }
}
