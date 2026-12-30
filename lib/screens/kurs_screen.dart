import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart' show TapGestureRecognizer;
import 'package:flutter/material.dart';

import '../data/check/check.dart';
import '../data/check/explain.dart';
import '../data/exams.dart';
import '../data/kurs.dart';
import '../data/pics.dart' show picAsset;
import '../models.dart';
import '../royal.dart';
import '../services/app_settings.dart';
import '../services/backend.dart';
import '../services/progress_service.dart';
import '../services/push_stub.dart' if (dart.library.js_interop) '../services/push_web.dart' show downloadFile, loadLockedBook, saveLockedBook, scanBook, canScan, canPromptInstall, promptInstall, carryToHomeScreen, openExternal, platformKind;
import '../services/sfx.dart';
import '../services/voice_service.dart';
import '../ui.dart';
import 'account_screens.dart' show RegisterScreen, SetupScreen, authDec, validateEmailPass;
import 'home_screen.dart' show HomeScreen;
import 'install_gate.dart';
import 'pro_screen.dart';
import 'quiz_screen.dart';
import 'streak_screen.dart' show maybeShowStreak;
import 'widgets/combo.dart' show showXpPop;
import 'widgets/confetti.dart';
import 'widgets/hearts_ui.dart' show payLesson;
import 'widgets/mascot.dart';
import 'widgets/piko.dart';
import 'widgets/speak_check.dart';

part 'kurs_teacher.dart';
part 'kurs_mail.dart';
part 'kurs_buy.dart';
part 'kurs_reader.dart';

/// 📗 کتێب: پەرتووکا «Deutsch mit ASP» — ٤٠ وانە، ٣ پلان، ئەزموونێن حەفتیێ، ئەزموونا دووماهیێ و باوەرنامە.
/// QR ـێن پەرتووکێ (?b=<وانە>) ئێکسەر وانێ ڤەدکەن.
bool get _en => Kurs.book.en;

/// «It's …» / «Es ist …»
String _clk(String t) => _en ? "It's $t." : 'Es ist $t.';

AppLanguage get _ui => ProgressService.instance.nativeLang;
String _ar(Object n) => _ui == AppLanguage.badini
    ? '$n'.replaceAllMapped(RegExp(r'\d'), (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)))
    : '$n';
Future<void> _say(String t, {double rate = 1, String? gender}) => VoiceService.instance.speakText(_plain(t), Kurs.book.lang, rate: rate, gender: gender);

/// 🎙️ ئەڤ دەقێ کوردی دەنگ هەیە و دەنگێ مامۆستای ڤەکریە؟ (بتنێ دەمێ زمانێ ئەپی بادینی بیت)
bool _kuCan(String t) => _ui == AppLanguage.badini && VoiceService.instance.kuOn && VoiceService.instance.hasKu(_plain(t));

/// 🎙️ چەند وانەیێن هەر کتێبەکێ ب دەنگێ کوردی تەمامن
const _kuReady = {'de-a1': 2};
void _kuOpen(KursLesson l) => VoiceService.instance.kuLesson = l.n <= (_kuReady[Kurs.book.id] ?? 0);

/// «وانە ٣» یان «رێزمان ٥»
String _name(KursLesson l) => l.gram > 0 ? '${tr(_ui, 'رێزمان', 'Grammatik', 'Grammar')} ${_ar(l.gram)}' : '${tr(_ui, 'وانە', 'Lektion', 'Lesson')} ${_ar(l.n)}';

/// 🎙️ ناڤونیشانێ وانێ وەکی مامۆستا دبێژیت
String _kuTitle(KursLesson l) => 'وانە ${_ar(l.n)}: ${l.ku}';

/// 🎙️ ب کوردی بێژە و ل هیڤیێ بە هەتا خلاس دبیت
Future<void> _kuSay(String t, bool Function() ok) async {
  if (!ok() || !_kuCan(t)) return;
  final v = VoiceService.instance;
  await v.speakKu(_plain(t));
  await Future.delayed(const Duration(milliseconds: 200));
  while (ok() && v.speaking.value) {
    await Future.delayed(const Duration(milliseconds: 70));
  }
  if (ok()) await Future.delayed(const Duration(milliseconds: 260));
}

/// دەقێ خواندنێ: بێ **ستوور** و نیشانێن ئاراستەیێ (هەمان plain د make_ai_voices.py دا)
String _plain(String t) => t.replaceAll(RegExp('[\u2066\u2069]|\\*\\*'), '').trim();

/// «der Tisch, -e» ➔ «der Tisch» (هەمان رێک د make_ai_voices.py: kurs_texts)
String _base(String w) => _en ? w : w.replaceAll(RegExp(r' \(Pl\.\)'), '').replaceAll(RegExp(r', (¨?-\S*|-)'), '');

final _arRe = RegExp('[\u0620-\u06d5]');
final _latRe = RegExp('[A-Za-zÄÖÜäöüß]');
bool _isKu(String s) => _arRe.hasMatch(s);

/// «zu + Dativ»، «be-، ver-»: ناهێنە خواندن (هەمان NO_SAY د make_ai_voices.py دا)
final _noSay = RegExp(r'✗|→|[+=]|… -|-(?=,|$| /)|^-');

/// نڤیسین ب **ستوور** و ئاراستەیا دروست
Widget _tx(String s, {double size = 16, Color? color, FontWeight? w, TextAlign? align, double h = 1.6}) {
  final ps = s.split('**');
  return Text.rich(
    TextSpan(children: [
      for (var i = 0; i < ps.length; i++)
        if (ps[i].isNotEmpty) TextSpan(text: ps[i], style: i.isOdd ? TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldText) : null),
    ]),
    textDirection: _isKu(s) ? TextDirection.rtl : TextDirection.ltr,
    textAlign: align,
    style: TextStyle(fontSize: size, height: h, color: color ?? AppColors.fg, fontWeight: w),
  );
}

Color _gen(String w) => _en ? AppColors.fg12 : w.startsWith('der ')
    ? const Color(0xFF4A90FF)
    : w.startsWith('die ')
        ? const Color(0xFFFF4B7D)
        : w.startsWith('das ')
            ? const Color(0xFF3DBE5B)
            : AppColors.fg12;

// ═════════════════════════ 📷 سکانکرن ═════════════════════════
/// QR ـا پەرتووکێ ب کامیرا ئەپی ➔ ئێکسەر وانە. بێ کامیرا: ژمارا وانێ هەلبژێرە.
Future<void> scanKurs(BuildContext context) async {
  VoiceService.instance.stopPlayback();
  Kurs.useTarget();
  await Kurs.load();
  var r = canScan
      ? await scanBook(const {
          'title': 'پەرتووکێ سکان بکە',
          'hint': 'کامیرا بەردە سەر چوارگۆشەیا QR ل سەرێ وانێ',
          'manual': 'ژمارا وانێ هەلبژێرە',
          'photo': 'وێنە بگرە',
          'denied': 'کامیرا نەهاتە ڤەکرن. «وێنە بگرە» یان ژمارا وانێ هەلبژێرە.',
          'wrong': 'ئەڤ QR ـە یێ پەرتووکا مە نینە، یان نە رۆهنە. دیسا تاقی بکە.',
        })
      : 'manual';
  if (!context.mounted || r.isEmpty) return;
  if (r == 'manual') {
    r = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: AppColors.bg,
          isScrollControlled: true,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
          builder: (ctx) => Directionality(
            textDirection: TextDirection.rtl,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('تو ل کیژ وانێ یی؟', style: TextStyle(fontFamily: 'Sarchia', fontSize: 21, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 14),
                  Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                    for (var n = 1; n <= 40; n++)
                      SizedBox(
                        width: 48,
                        child: Pressable(
                          onTap: () => Navigator.pop(ctx, '${Kurs.book.code}$n'),
                          face: Kurs.done(n) ? AppColors.green : AppColors.card,
                          lip: Kurs.done(n) ? lipOf(AppColors.green) : AppColors.optionLip,
                          border: Kurs.done(n) ? null : AppColors.fg12,
                          radius: 14,
                          depth: 3,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          alignment: Alignment.center,
                          child: Text(_ar(n), style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: Kurs.done(n) ? Colors.white : AppColors.fg)),
                        ),
                      ),
                  ]),
                ]),
              ),
            ),
          ),
        ) ??
        '';
  }
  final hit = Kurs.parse(r);
  if (hit == null || !context.mounted) return;
  Sfx.correct();
  Kurs.book = hit.$1; // 📚 QR دبێژیت کیژ کتێبە
  await Navigator.push(context, MaterialPageRoute(builder: (_) => kursPage(hit.$2, quiz: Kurs.wantsQuiz(r))));
}

/// 📷 دوگمەیا زێڕی یا سکانکرنێ
class ScanButton extends StatelessWidget {
  final VoidCallback? after;
  const ScanButton({super.key, this.after});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: () async {
          await scanKurs(context);
          after?.call();
        },
        face: const Color(0xFFFFC531),
        lip: const Color(0xFFB87A06),
        gloss: true,
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.qr_code_scanner_rounded, color: Color(0xFF2A1C00), size: 27),
            const SizedBox(width: 10),
            Text(tr(_ui, 'پەرتووک ل بەر تە یە؟ سکان بکە', 'Buch offen? QR scannen', 'Book open? Scan the QR'),
                style: const TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2A1C00))),
          ]),
        ),
      );
}

// ═════════════════════════ 🎫 کارت ل سەرەکی و رێزمانێ ═════════════════════════
class KursBanner extends StatefulWidget {
  const KursBanner({super.key});
  @override
  State<KursBanner> createState() => _KursBannerState();
}

class _KursBannerState extends State<KursBanner> {
  @override
  void initState() {
    super.initState();
    Kurs.useTarget();
    Kurs.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    Kurs.useTarget();
    if (Kurs.lessons.isEmpty) {
      Kurs.load().then((_) {
        if (mounted && Kurs.lessons.isNotEmpty) setState(() {});
      });
    }
    final done = Kurs.doneCount, p = Kurs.plan, bk = Kurs.book;
    return GlowCard(
      color: bk.en ? const Color(0xFF1D4FB8) : const Color(0xFF0F7A4F),
      color2: bk.en ? const Color(0xFF0A1F52) : const Color(0xFF063B27),
      vivid: true,
      radius: 24,
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const KursScreen()));
        if (mounted) setState(() {});
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(bk.cover, width: 62, height: 88, fit: BoxFit.cover)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(_ui, 'کتێب: \u2066${bk.title}\u2069', 'Buch: ${bk.title}', 'Book: ${bk.title}'),
                style: const TextStyle(fontFamily: 'Sarchia', fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 4),
            Text(
                p == null
                    ? tr(_ui, '٤٠ وانە · ئاستا ${bk.level} · پلانا خۆ هەلبژێرە', '40 Lektionen · ${bk.level} · wähle deinen Plan', '40 lessons · ${bk.level} · choose your plan')
                    : tr(_ui, '${_ar(done)} ژ ${_ar(40)} وانان تەمامن', '$done von 40 Lektionen fertig', '$done of 40 lessons done'),
                style: const TextStyle(color: Color(0xEEFFFFFF), fontSize: 14.5, height: 1.5, fontWeight: FontWeight.w700)),
            if (p != null) ...[
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: done / 40, minHeight: 8, color: AppColors.gold, backgroundColor: Colors.white24),
              ),
            ],
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 34),
        ]),
        const SizedBox(height: 11),
        ScanButton(after: () => mounted ? setState(() {}) : null),
      ]),
    );
  }
}

// ═════════════════════════ 📗 پەڕێ سەرەکی یێ پەرتووکێ ═════════════════════════
class KursScreen extends StatefulWidget {
  /// کڕیارێ کتێبێ د براوزەری دا (بێی ئەپ): ئەڤە پەڕێ ئێکێ یە
  final bool home;
  const KursScreen({super.key, this.home = false});
  @override
  State<KursScreen> createState() => _KursScreenState();
}

class _KursScreenState extends State<KursScreen> {
  bool ready = Kurs.lessons.isNotEmpty;
  Future<void> _open2(KursBook b) async {
    setState(() {
      Kurs.book = b;
      pick = false;
      ready = Kurs.lessons.isNotEmpty;
    });
    await _load();
  }
  bool pick = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    Kurs.fitOwned(pick: widget.home);
    await Kurs.load();
    if (mounted) setState(() => ready = true);
  }

  Future<void> _open(KursLesson l) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => KursLessonScreen(n: l.n)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: _ui.direction,
        child: ListenableBuilder(listenable: Cfg.instance, builder: (_, __) => Scaffold(
          appBar: AppBar(title: Text(tr(_ui, 'کتێب', 'Buch', 'Book'), style: const TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900))),
          body: !ready
              ? const Center(child: CircularProgressIndicator())
              : Kurs.lessons.isEmpty
                  ? Center(child: BigButton(label: tr(_ui, 'دووبارە تاقی بکە', 'Nochmal', 'Try again'), onPressed: _load))
                  : ListView(padding: const EdgeInsets.fromLTRB(18, 6, 18, 40), children: [
                      if (widget.home) const InstallHint(),
                      _head(),
                      const SizedBox(height: 14),
                      if (Books.gated && !Books.open(Kurs.book.lock)) const BuyCard(),
                      ScanButton(after: () => mounted ? setState(() {}) : null),
                      const SizedBox(height: 14),
                      if (Kurs.book.en) _editions(),
                      _levels(),
                      const SizedBox(height: 14),
                      if (Kurs.plan == null || pick) _plans() else _today(Kurs.plan!),
                      const SizedBox(height: 18),
                      if (Kurs.mails.isNotEmpty) _mailCard(),
                      ..._list(),
                    ]),
        )),
      );

  Widget _head() => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.asset(Kurs.book.cover, width: 118, height: 168, fit: BoxFit.cover)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(Kurs.book.title, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
                tr(_ui, 'پەرتووکێ بخوینە، ل ڤێرێ گوهداری بکە و خۆ تاقی بکە. QR ـێن پەرتووکێ وانێ ل ڤێرێ ڤەدکەن.',
                    'Lies das Buch, hör hier zu und teste dich. Die QR-Codes im Buch öffnen die Lektion.',
                    'Read the book, listen here and test yourself. The QR codes in the book open the lesson.'),
                style: TextStyle(fontSize: 14.5, height: 1.6, color: AppColors.fg70)),
            const SizedBox(height: 10),
            BookDownload(key: ValueKey(Kurs.book.lock)),
            if (Books.open(Kurs.book.lock)) ...[const SizedBox(height: 8), BookDownload(key: ValueKey('${Kurs.book.lock}-5'), n: 21)],
          ]),
        ),
      ]);

  /// 📶 ئاست: هەر ئاستەک کتێبەکا جودا یە
  Widget _levels() {
    final mine = [for (final b in kursBooks) if (b.lang == Kurs.book.lang) b];
    return Row(children: [
      for (final (i, l) in const ['A1', 'A2', 'B1', 'B2'].indexed) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: () {
            final b = mine.where((x) => x.level == l).firstOrNull, on = b != null && b.id == Kurs.book.id;
            return Pressable(
              onTap: b == null || on ? null : () => _open2(b),
              face: on ? Color.alphaBlend(AppColors.gold.withValues(alpha: .18), AppColors.card) : AppColors.card,
              lip: AppColors.optionLip,
              border: on ? AppColors.gold : AppColors.fg12,
              radius: 16,
              depth: 3,
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 9),
              alignment: Alignment.center,
              child: Column(children: [
                Text(l, style: TextStyle(fontSize: 19, height: 1.3, fontWeight: FontWeight.w900, color: on ? AppColors.goldText : (b == null ? AppColors.fg38 : AppColors.fg))),
                Text(b == null ? tr(_ui, 'زوو دێ هێت', 'Kommt bald', 'Coming soon') : (on ? tr(_ui, 'ئەڤ کتێبە', 'Dieses Buch', 'This book') : tr(_ui, 'ڤەکە', 'Öffnen', 'Open')),
                    style: TextStyle(fontSize: 12.5, color: AppColors.fg60)),
              ]),
            );
          }(),
        ),
      ],
    ]);
  }

  /// 🇬🇧 / 🇺🇸 کیژ ئینگلیزی؟
  Widget _editions() => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          for (final (i, (id, flag, ku, en)) in const [('uk', '🇬🇧', 'بریتانی', 'British'), ('us', '🇺🇸', 'ئەمریکی', 'American')].indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Pressable(
                onTap: () async {
                  await Kurs.setEdition(id);
                  await _open2(Kurs.book);
                },
                face: Kurs.edition == id ? Color.alphaBlend(AppColors.accent.withValues(alpha: .22), AppColors.card) : AppColors.card,
                lip: AppColors.optionLip,
                border: Kurs.edition == id ? AppColors.accent : AppColors.fg12,
                radius: 16,
                depth: 3,
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  FlagPic(id, size: 26),
                  const SizedBox(width: 9),
                  Text(tr(_ui, ku, en, en), style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: Kurs.edition == id ? AppColors.fg : AppColors.fg60)),
                ]),
              ),
            ),
          ],
        ]),
      );

  Widget _plans() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(_ui, 'رۆژێ چەند دەم هەیە؟', 'Wie viel Zeit hast du am Tag?', 'How much time a day?'), style: const TextStyle(fontFamily: 'Sarchia', fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        for (var i = 0; i < Kurs.book.plans.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              for (final (k, p) in Kurs.book.plans.skip(i).take(2).indexed) ...[
                if (k > 0) const SizedBox(width: 10),
                Expanded(
                  child: GlowCard(
                    vivid: true,
                    color: Color(p.color),
                    color2: Color(p.color2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
                    onTap: () async {
                      await Kurs.setPlan(p);
                      if (mounted) setState(() => pick = false);
                    },
                    child: Column(children: [
                      FittedBox(
                          child: Text(tr(_ui, 'رۆژێ ${_ar(p.minutes)} خولەک', '${p.minutes} Min. am Tag', '${p.minutes} min a day'),
                              style: const TextStyle(fontFamily: 'Sarchia', color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900))),
                      const SizedBox(height: 2),
                      Text(tr(_ui, 'ب ${p.titleKu} تەمام دبیت', 'fertig in ${p.titleDe}', 'done in ${p.titleEn}'),
                          textAlign: TextAlign.center, style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 14, height: 1.5, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        Text(
            tr(_ui, 'ئەڤ ئاستە ب کێمی ${_ar(Kurs.book.hours)} سەعەتێن خواندنێ دخوازیت. ئەگەر پتر پێ بچیت، ئاساییە.', '${Kurs.book.level} braucht mindestens rund ${Kurs.book.hours} Lernstunden. Mehr ist völlig normal.',
                '${Kurs.book.level} takes at least about ${Kurs.book.hours} hours. Needing more is perfectly normal.'),
            style: TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.fg60)),
      ]);

  Widget _today(KursPlan p) {
    final next = Kurs.next, done = Kurs.doneCount, diff = done - Kurs.planned;
    final pct = Kurs.best(40);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.gold.withValues(alpha: .5), width: 1.6)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Text(tr(_ui, 'پلانا ${p.titleKu} · رۆژا ${_ar(Kurs.day)}', '${p.titleDe} · Tag ${Kurs.day}', '${p.titleEn} · day ${Kurs.day}'),
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.goldText)),
          ),
          TextButton(onPressed: () => setState(() => pick = true), child: Text(tr(_ui, 'گوهۆڕین', 'Ändern', 'Change'))),
        ]),
        ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: done / 40, minHeight: 11, color: AppColors.green, backgroundColor: AppColors.fg12)),
        const SizedBox(height: 8),
        Text(
            '${tr(_ui, '${_ar(done)} ژ ${_ar(40)} وانان', '$done von 40 Lektionen', '$done of 40 lessons')} · ${diff >= 0 ? tr(_ui, 'تو ل سەر پلانێ یی 👏', 'du liegst im Plan 👏', 'you are on track 👏') : tr(_ui, '${_ar(-diff)} وانە ماینە دا بگەهییە پلانێ', 'noch ${-diff} bis zum Plan', '${-diff} to catch up')}',
            style: TextStyle(fontSize: 14, color: AppColors.fg70)),
        const SizedBox(height: 12),
        if (next != null)
          BigButton(
              label: '${tr(_ui, 'وانە', 'Lektion', 'Lesson')} ${_ar(next.n)}: ${_ui == AppLanguage.badini ? next.ku.split(':').first : next.de}',
              icon: Icons.play_arrow_rounded,
              onPressed: () => _open(next)),
        if (pct != null && pct >= Kurs.pass) ...[
          const SizedBox(height: 10),
          BigButton(
              label: tr(_ui, 'باوەرنامەیا من', 'Mein Zertifikat', 'My certificate'),
              color: AppColors.gold,
              icon: Icons.workspace_premium_rounded,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => KursCertScreen(percent: pct)))),
        ],
      ]),
    );
  }

  /// ✉️ ئیمەیل بۆ ئەزموونێ
  Widget _mailCard() {
    final n = Kurs.mails.length, d = [for (var i = 0; i < n; i++) if (Kurs.mailDone(i)) i].length;
    return GlowCard(
      vivid: true,
      color: const Color(0xFF7A3CC8),
      color2: const Color(0xFF34135F),
      radius: 20,
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => const KursMailScreen()));
        if (mounted) setState(() {});
      },
      child: Row(children: [
        const EmojiPic('✉️', size: 44),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(_ui, 'ئیمەیل بۆ ئەزموونێ', 'E-Mails für die Prüfung', 'E-mails for the exam'), style: const TextStyle(fontFamily: 'Sarchia', fontSize: 19, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 2),
            Text(d == 0 ? tr(_ui, '${_ar(n)} ئەرک: بنڤیسە و بەراورد بکە', '$n Aufgaben: schreiben und vergleichen', '$n tasks: write and compare') : tr(_ui, '${_ar(d)} ژ ${_ar(n)} ئەرکان تەمامن', '$d von $n fertig', '$d of $n done'),
                style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 14, height: 1.5, fontWeight: FontWeight.w700)),
          ]),
        ),
        const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 32),
      ]),
    );
  }

  /// 📚 سەرێ هەر کتێبەکێ: A1 (وانە ١–٢٠) · A1.5 (وانە ٢١–٤٠)
  Widget _half(int n) => Container(
        margin: const EdgeInsets.only(top: 16, bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: .13), borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold, width: 1.4)),
        child: Row(children: [
          ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset(Kurs.book.halfCover(n), width: 46, height: 65, fit: BoxFit.cover)),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(_ui, 'کتێبا \u2066${Kurs.book.half(n)}\u2069', 'Buch ${Kurs.book.half(n)}', 'Book ${Kurs.book.half(n)}'), style: TextStyle(fontFamily: 'Sarchia', fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.goldText)),
              Text(n == 1 ? tr(_ui, 'وانە ١–٢٠', 'Lektionen 1–20', 'Lessons 1–20') : tr(_ui, 'وانە ٢١–٤٠', 'Lektionen 21–40', 'Lessons 21–40'), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.fg70)),
            ]),
          ),
        ]),
      );

  List<Widget> _list() {
    final p = Kurs.plan, today = Kurs.day;
    return [
      for (final l in Kurs.lessons) ...[
        if (l.n == 1 || l.n == 21) _half(l.n),
        if (l.n == 1 || (Kurs.lessons[l.n - 2].review))
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Text(tr(_ui, 'پشکا ${_ar((l.n - 1) ~/ 7 + 1)}', 'Teil ${(l.n - 1) ~/ 7 + 1}', 'Part ${(l.n - 1) ~/ 7 + 1}'),
                style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldText)),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Pressable(
            onTap: () => _open(l),
            face: Color.alphaBlend((l.isFinal ? AppColors.gold : l.review ? AppColors.green : AppColors.accent).withValues(alpha: l.isFinal || l.review ? .14 : 0), AppColors.card),
            lip: AppColors.optionLip,
            border: Kurs.done(l.n) ? AppColors.green : (l.isFinal ? AppColors.gold : AppColors.fg12),
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Kurs.done(l.n) ? AppColors.green : AppColors.cardAlt),
                child: Kurs.done(l.n)
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 26)
                    : Text(_ar(l.n), style: TextStyle(fontFamily: 'Sarchia', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.goldText)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.ku, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.4)),
                  Text(l.de, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, color: AppColors.fg60)),
                ]),
              ),
              if (!Books.free(Kurs.book.lock, l.n))
                const BookLock()
              else if (Kurs.best(l.n) != null)
                Text('\u2066${Kurs.best(l.n)}%\u2069', style: TextStyle(fontWeight: FontWeight.w900, color: Kurs.done(l.n) ? AppColors.green : AppColors.orange))
              else if (p != null)
                Text(tr(_ui, 'رۆژا ${_ar(p.dayOf(l.n))}', 'Tag ${p.dayOf(l.n)}', 'day ${p.dayOf(l.n)}'),
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.dayOf(l.n) <= today ? AppColors.goldText : AppColors.fg38)),
            ]),
          ),
        ),
        for (final g in Kurs.grammar) if (g.after == l.n) _gramTile(g),
      ],
    ];
  }

  /// 📖 «رێزمان ٥: Akkusativ» د ناڤ لیستا وانەیان دا
  Widget _gramTile(KursLesson g) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 22, bottom: 9),
        child: Pressable(
          onTap: () => _open(g),
          face: Color.alphaBlend(AppColors.gold.withValues(alpha: .15), AppColors.card),
          lip: AppColors.optionLip,
          border: Kurs.done(g.n) ? AppColors.green : AppColors.gold,
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(children: [
            Kurs.done(g.n) ? const Icon(Icons.check_circle_rounded, color: AppColors.green, size: 32) : const EmojiPic('📖', size: 32),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_name(g), style: TextStyle(fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                Text(g.ku, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppColors.fg, height: 1.45)),
              ]),
            ),
            if (!Books.free(Kurs.book.lock, g.n))
              const BookLock()
            else if (Kurs.best(g.n) != null)
              Text('\u2066${Kurs.best(g.n)}%\u2069', style: TextStyle(fontWeight: FontWeight.w900, color: Kurs.done(g.n) ? AppColors.green : AppColors.orange)),
          ]),
        ),
      );
}

/// ⬇️ PDF: بۆ Pro کتێبا تەمام (کلیل ژ سێرڤەری)، بۆ هەمییان نموونەیا بێ پارە
class BookDownload extends StatefulWidget {
  /// وانەیەک ژ وێ کتێبێ: ١ ➔ A1، ٢١ ➔ A1.5
  final int n;
  const BookDownload({super.key, this.n = 1});
  static final fertig = ValueNotifier<String>(''); // کیژ PDF نوکە بەرهەڤە (تنێ ئێک)
  @override
  State<BookDownload> createState() => _BookDownloadState();
}

class _BookDownloadState extends State<BookDownload> {
  int? pct; // null = راوەستیای
  String get id => Kurs.book.bin(widget.n);
  bool get ready => BookDownload.fertig.value == id;

  Future<void> _get() async {
    if (pct != null) return;
    if (ready) return saveLockedBook();
    BookDownload.fertig.value = '';
    setState(() => pct = 0);
    final (key, err) = await Backend.instance.bookKey(Kurs.book.lock);
    var r = err ?? 'net';
    if (key != null) r = await loadLockedBook(id, key, Kurs.book.pdfName(widget.n), (p) => mounted ? setState(() => pct = p) : null);
    if (!mounted) return;
    if (r == 'ok') BookDownload.fertig.value = id;
    setState(() => pct = null);
    if (r == 'ok') return;
    if (r == 'pro') {
      bookGate(context, false);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(r == 'login'
            ? tr(_ui, 'پێشی د ASP دا بچە ژوور، پاشی داگرە.', 'Bitte zuerst in ASP anmelden.', 'Please sign in to ASP first.')
            : tr(_ui, 'داگرتن نەبوو. ئینتەرنێتێ بپشکنە و دیسا تاقی بکە.', 'Download fehlgeschlagen. Bitte nochmal.', 'Download failed. Please try again.'))));
  }

  Widget _btn(IconData ic, String t, VoidCallback f, {bool gold = true}) => Pressable(
        onTap: f,
        face: AppColors.card,
        lip: AppColors.optionLip,
        border: gold ? AppColors.gold : AppColors.fg12,
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          pct != null && gold
              ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(value: pct == 0 ? null : pct! / 100, strokeWidth: 3, color: AppColors.goldText))
              : Icon(ic, color: gold ? AppColors.goldText : AppColors.fg70, size: 22),
          const SizedBox(width: 8),
          Flexible(child: Text(t, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: gold ? AppColors.goldText : AppColors.fg70))),
        ]),
      );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(valueListenable: BookDownload.fertig, builder: (context, _, __) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (Books.open(Kurs.book.lock))
          _btn(ready ? Icons.save_alt_rounded : Icons.download_rounded,
              ready ? tr(_ui, 'بەرهەڤە: پاشەکەفت بکە', 'Fertig: jetzt sichern', 'Ready: save it') : tr(_ui, 'کتێبا \u2066${Kurs.book.half(widget.n)}\u2069 داگرە (PDF)', '${Kurs.book.half(widget.n)} laden (PDF)', 'Download ${Kurs.book.half(widget.n)} (PDF)'), _get)
        else ...[
          _btn(Icons.lock_rounded, tr(_ui, 'کتێبا تەمام', 'Ganzes Buch', 'Full book'), () => bookGate(context, false)),
          const SizedBox(height: 8),
          _btn(Icons.menu_book_rounded, tr(_ui, 'نموونەیا بێ پارە (PDF)', 'Gratis-Probe (PDF)', 'Free sample (PDF)'), () => downloadFile(Kurs.book.probe, Kurs.book.probe.substring(1)), gold: false),
        ],
      ]));
}

// ═════════════════════════ 📖 ئێک وانە ═════════════════════════
class KursLessonScreen extends StatefulWidget {
  final int n;

  /// دەمێ ژ QR ـێ ڤەدبیت (نە د ناڤ ئەپی دا): دوگمەیا داخستنێ دچیتە ڤێ پەڕێ
  final WidgetBuilder? exit;

  /// QR ـا «نۆرا تە یە»: ئێکسەر راهێنان ڤەدبن
  final bool quiz;
  const KursLessonScreen({super.key, required this.n, this.exit, this.quiz = false});
  @override
  State<KursLessonScreen> createState() => _KursLessonScreenState();
}

class _KursLessonScreenState extends State<KursLessonScreen> {
  KursLesson? l;
  KursReader? rd; // 🔊 هەمی وانێ دخوینیت
  bool failed = false, _quizOpened = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    Kurs.fitOwned();
    await Kurs.load();
    if (!mounted) return;
    setState(() {
      l = Kurs.find(widget.n);
      if (l != null) _kuOpen(l!);
      if (l != null && rd == null && !l!.isFinal) rd = KursReader(readList(l!.blocks, title: l!.say ? l!.de : null))..addListener(_tick);
      failed = l == null;
    });
    if (l != null && Books.free(Kurs.book.lock, widget.n)) unawaited(KursSounds.fetch(l!));
    if (widget.quiz && l != null && !_quizOpened && Books.free(Kurs.book.lock, widget.n)) {
      _quizOpened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _quiz() : null);
    }
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    rd?.dispose();
    VoiceService.instance.stopPlayback();
    VoiceService.instance.kuLesson = false;
    super.dispose();
  }

  void _close() {
    if (widget.exit != null) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: widget.exit!));
    } else {
      Navigator.pop(context);
    }
  }

  /// 👨‍🏫 مامۆستا: پێنگاڤ ب پێنگاڤ دگەل پەرتووکێ
  Future<void> _teach() async {
    var quiz = false;
    rd?.close();
    VoiceService.instance.stopPlayback();
    await Navigator.push(context, MaterialPageRoute(builder: (_) => KursTeacherScreen(lesson: l!, onQuiz: () => quiz = true)));
    if (!mounted) return;
    setState(() {});
    if (quiz) await _quiz();
  }

  /// Safari / Chrome: ئەپ ل سەر مۆبایلێ هەیە؟ ➔ ژ ناڤ ئەپی سکان بکە
  Widget _inApp(KursLesson x) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
        decoration: BoxDecoration(color: Color.alphaBlend(goldDeep.withValues(alpha: .12), AppColors.card), borderRadius: BorderRadius.circular(16), border: Border.all(color: goldDeep.withValues(alpha: .6), width: 1.4)),
        child: Row(children: [
          const EmojiPic('📲', size: 30),
          const SizedBox(width: 11),
          Expanded(child: Text('ASP ل سەر شاشا تە هەیە؟ ئەپی ڤەکە و ل «📷 سکان بکە» بدە، دا پێشکەفتنا تە ل وێرێ بمینیت.', style: TextStyle(fontSize: 14, height: 1.65, fontWeight: FontWeight.w700, color: AppColors.fg))),
        ]),
      );

  Future<void> _quiz() async {
    final x = l!;
    rd?.close();
    VoiceService.instance.stopPlayback();
    final fin = x.isFinal;
    final qs = fin ? Kurs.finalExam() : x.quiz;
    final (parts, notes) = fin ? Kurs.finalParts(qs.length) : (const <String>[], const <String, (String, String)>{});
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => QuizScreen(
                  examId: Kurs.exam(x.n),
                  lang: Kurs.book.lang,
                  title: fin
                      ? tr(_ui, 'ئەزموونا دووماهیێ', 'Abschlusstest', 'Final exam')
                      : x.review
                          ? tr(_ui, 'ئەزموونا حەفتیێ', 'Wochentest', 'Weekly test')
                          : _name(x),
                  questions: qs,
                  partTitles: parts,
                  partNotes: notes,
                  onDone: !fin
                      ? (ctx, res) => Navigator.pushReplacement(ctx, MaterialPageRoute(builder: (_) => KursReportScreen(lesson: x, results: res)))
                      : (ctx, res) {
                          final ok = res.where((r) => r).length, pct = (ok * 100 / res.length).round();
                          Navigator.pushReplacement(
                              ctx,
                              MaterialPageRoute(
                                  builder: (_) => pct >= Kurs.pass
                                      ? KursCertScreen(percent: pct, fresh: true)
                                      : QuizResultScreen(title: tr(_ui, 'ئەزموونا دووماهیێ', 'Abschlusstest', 'Final exam'), score: ok, total: res.length, extra: QuizScreen.partReport(parts, res))));
                        },
                )));
    if (!mounted) return;
    if (needsInstall && platformKind == 'ios' && Kurs.carry().isNotEmpty) carryToHomeScreen(Kurs.carry()); // 📲 دا بەرزە نەبیت
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Cfg.instance, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final x = l, free = Books.free(Kurs.book.lock, widget.n);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: Icon(widget.exit == null ? Icons.arrow_back_rounded : Icons.close_rounded), onPressed: _close),
          title: Text(x == null ? '' : _name(x), style: const TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900)),
          actions: [
            if (x != null && Kurs.best(x.n) != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(child: Text('\u2066${Kurs.best(x.n)}%\u2069', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldText, fontSize: 16))),
              ),
          ],
        ),
        body: failed
            ? Center(child: Padding(padding: const EdgeInsets.all(30), child: BigButton(label: 'دووبارە تاقی بکە', onPressed: _load)))
            : x == null
                ? const Center(child: CircularProgressIndicator())
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Expanded(
                      child: ListView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 26), cacheExtent: rd?.open ?? false ? 40000 : null, children: [
                        if (widget.exit != null && needsInstall && !Books.any) _inApp(x),
                        if (free && widget.exit != null && !Backend.instance.registered) BuyCard(n: widget.n, exit: widget.exit, slim: true),
                        _title(x),
                        const SizedBox(height: 12),
                        if (free && rd != null && !rd!.open) ReadAllCard(rd!),
                        // ⭐ بێ Pro: دەستپێکا وانێ دهێتە دیتن، یا مای د Pro دا یە
                        for (final (i, b) in (free ? x.blocks : x.blocks.take(x.blocks.length > 3 && x.blocks[2]['k'] == 'h' ? 2 : 3)).indexed) KursBlock(b, id: i),
                        if (!free) BuyCard(n: widget.n, exit: widget.exit),
                      ]),
                    ),
                    if (free && (rd?.open ?? false)) ReadBar(rd!),
                    if (free)
                    Container(
                      padding: EdgeInsets.fromLTRB(18, 10, 18, 12 + MediaQuery.paddingOf(context).bottom * .6),
                      decoration: BoxDecoration(color: AppColors.bg, border: Border(top: BorderSide(color: AppColors.fg10, width: 1.5))),
                      child: Row(children: [
                        Expanded(
                          flex: 3,
                          child: BigButton(
                              label: Kurs.step(x.n) > 0 ? '👨‍🏫 بەردەوام بە' : '👨‍🏫 دگەل مامۆستای',
                              onPressed: _teach),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: BigButton(label: x.isFinal || x.review ? 'ئەزموون' : 'راهێنان', color: AppColors.accent, onPressed: _quiz),
                        ),
                      ]),
                    ),
                  ]),
      ),
    );
  }

  Widget _title(KursLesson x) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gold.withValues(alpha: .6), width: 1.6),
          gradient: LinearGradient(
              begin: Alignment.topRight, end: Alignment.bottomLeft, colors: x.gram > 0 ? const [Color(0xFF7A5200), Color(0xFF2B1A00)] : x.review ? const [Color(0xFF0F6B46), Color(0xFF06301F)] : const [Color(0xFF14468F), Color(0xFF061230)]),
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.ku, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 23, height: 1.45, fontWeight: FontWeight.w900, color: Colors.white)),
                _Lit(
                  id: -2,
                  t: _plain(x.de),
                  r: 8,
                  child: InkWell(
                    onTap: x.say ? () => _tap(x.de) : null,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (x.say) const Padding(padding: EdgeInsets.only(left: 6), child: Icon(Icons.volume_up_rounded, size: 18, color: Color(0xFFFFD97A))),
                      Flexible(child: Text(x.de, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFFFFD97A)))),
                    ]),
                  ),
                ),
              ]),
            ),
            if (pikoOn) Piko(clip: PikoClip.values.asNameMap()[x.pose] ?? PikoClip.wave, size: 96),
          ]),
          const SizedBox(height: 10),
          for (final g in x.goal)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(padding: EdgeInsets.only(top: 4), child: Icon(Icons.check_circle_rounded, size: 17, color: Color(0xFF7BE495))),
                const SizedBox(width: 8),
                Expanded(child: _tx(g, size: 14.5, color: const Color(0xFFDCE7FF), h: 1.55)),
              ]),
            ),
        ]),
      );
}

/// ئێک پارچە ژ وانێ
class KursBlock extends StatelessWidget {
  final Map<String, dynamic> b;
  /// ژمارا پارچێ (بۆ خواندنا هەمی وانێ: کیژ پارچە نوکە دهێتە خواندن)
  final int id;
  const KursBlock(this.b, {super.key, this.id = -1});

  Widget _lit(String t, Widget w, {double r = 16}) => _Lit(id: id, t: _plain(t), r: r, child: w);
  Widget _boxText(String s, {double size = 16, double h = 1.75}) => _SayText(s, says: {for (final x in (b['say'] as List?) ?? const []) x is List ? '${x[0]}' : '$x': x is List ? '${x[1]}' : '$x'}, id: id, size: size, h: h);

  List<List<dynamic>> _rows(String k) => [for (final x in b[k] as List) x as List];

  Widget _pic(String p, double s) => pic(p, s);
  static Widget pic(String p, double s) {
    if (p == '-' || !p.contains(':')) return const SizedBox.shrink();
    final i = p.indexOf(':'), v = p.substring(i + 1);
    return p.startsWith('v:') ? Image.asset(picAsset(v), width: s, height: s, errorBuilder: (_, __, ___) => SizedBox(width: s, height: s)) : EmojiPic(v, size: s);
  }

  Widget _card(Widget child, {String? lit, VoidCallback? onTap, Color? border, EdgeInsets pad = const EdgeInsets.all(10)}) => lit != null ? _lit(lit, _card(child, onTap: onTap, border: border, pad: pad)) : Pressable(
        onTap: onTap,
        sound: false,
        face: AppColors.card,
        lip: AppColors.optionLip,
        border: border ?? AppColors.fg12,
        depth: 3,
        radius: 16,
        padding: pad,
        child: child,
      );

  /// تۆڕ ب بلندیا وەکهەڤ د هەر رێزەکێ دا
  Widget _grid(int cols, List<Widget> xs) => Column(children: [
        for (var i = 0; i < xs.length; i += cols)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var k = 0; k < cols; k++) ...[
                  if (k > 0) const SizedBox(width: 8),
                  Expanded(child: i + k < xs.length ? xs[i + k] : const SizedBox.shrink()),
                ],
              ]),
            ),
          ),
      ]);

  Widget _deT(String s, {double size = 16, TextAlign? align, Color? color}) =>
      Text(s, textDirection: TextDirection.ltr, textAlign: align, style: TextStyle(fontSize: size, fontWeight: FontWeight.w800, height: 1.35, color: color ?? AppColors.germanText));
  Widget _pr(String s) => s.isEmpty ? const SizedBox.shrink() : Text(s, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.goldText));

  /// ➕ ئەرێ (کەسک) · ➖ نەرێ (سۆر)
  Widget _pm(String de, String ku, bool yes) {
    final c = yes ? const Color(0xFF2E9E44) : const Color(0xFFE8395B);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: _lit(
        de,
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _tap(de),
          child: Container(
            padding: const EdgeInsets.fromLTRB(11, 7, 11, 8),
            decoration: BoxDecoration(color: Color.alphaBlend(c.withValues(alpha: .15), AppColors.card), borderRadius: BorderRadius.circular(14), border: Border.all(color: c.withValues(alpha: .5), width: 1.3)),
            child: Row(children: [
              Container(width: 25, height: 25, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, color: c), child: Icon(yes ? Icons.add_rounded : Icons.remove_rounded, size: 20, color: Colors.white)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _tx(de, size: 16, h: 1.4, w: FontWeight.w800, color: AppColors.germanText),
                  _tx(ku, size: 14, color: AppColors.fg70, h: 1.5),
                ]),
              ),
              Icon(Icons.volume_up_rounded, size: 19, color: AppColors.accent),
            ]),
          ),
        ),
        r: 14,
      ),
    );
  }

  /// 🎨 رستە ب رەنگێن حالەتان: کی؟ (شین) · Akkusativ (پرتەقالی) · Dativ (مۆر) · کار (زەر)
  Widget _case(List<(String, String)> ps, String ku) {
    final all = ps.map((p) => p.$2).join(' ');
    (String, Color, Color) look(String r) => switch (r) {
          'N' => ('کی؟ چ؟', const Color(0xFF1E63D0), Colors.white),
          'A' => (_en ? 'بەرکار' : 'Akkusativ', const Color(0xFFD96A00), Colors.white),
          'D' => (_en ? 'بۆ کێ؟' : 'Dativ', const Color(0xFF7A3FC4), Colors.white),
          'V' => ('کار', const Color(0xFFFFC531), const Color(0xFF2A1C00)),
          _ => ('', AppColors.cardAlt, AppColors.fg),
        };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        _lit(
          all,
          GestureDetector(
            onTap: () => _tap(all),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
                for (final p in ps)
                  Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(look(p.$1).$1, style: TextStyle(fontSize: 11, height: 1.5, fontWeight: FontWeight.w800, color: AppColors.fg60)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: look(p.$1).$2),
                      child: Text(p.$2, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: look(p.$1).$3)),
                    ),
                  ]),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 5),
        _tx(ku, size: 14.5, color: AppColors.fg70, align: TextAlign.center),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(padding: EdgeInsets.only(bottom: b['k'] == 'h' ? 8 : 12, top: b['k'] == 'h' ? 10 : 0), child: _body(context));

  Widget _box(String label, Color c, String text) => Container(
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.withValues(alpha: .13), AppColors.card),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.withValues(alpha: .55), width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(label, style: TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900, fontSize: 14.5, color: c)),
          const SizedBox(height: 3),
          _boxText(text, size: 15.5, h: 1.7),
        ]),
      );

  Widget _body(BuildContext context) {
    switch (b['k']) {
      case 'h':
        return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Container(width: 9, height: 9, margin: const EdgeInsets.only(left: 9, bottom: 9), decoration: const BoxDecoration(shape: BoxShape.circle, color: goldDeep)),
          Expanded(child: Text('${b['ku']}', style: const TextStyle(fontFamily: 'Sarchia', fontSize: 20, height: 1.4, fontWeight: FontWeight.w900))),
          const SizedBox(width: 8),
          _lit(
              '${b['de']}',
              InkWell(
                onTap: b['say'] == null ? null : () => _tap('${b['de']}'),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (b['say'] != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Icon(Icons.volume_up_rounded, size: 16, color: AppColors.accent)),
                  Text('${b['de']}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.fg54)),
                ]),
              ),
              r: 8),
        ]);
      case 'p':
        return _boxText('${b['text']}');
      case 'r':
        return _box('بیرانین', goldDeep, '${b['text']}');
      case 'info':
        return _box('دزانی؟', const Color(0xFF1E88E5), '${b['text']}');
      case 'warn':
        return _box('هشیار بە', const Color(0xFFE8395B), '${b['text']}');
      case 'w':
        final xs = _rows('items'), plain = xs.every((x) => x[2] == '-');
        return _grid(plain ? 2 : 3, [
          for (final x in xs)
            _card(
              Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (!plain) ...[_pic('${x[2]}', 54), const SizedBox(height: 5)],
                _deT('${x[0]}', size: 14.5, align: TextAlign.center, color: _gen('${x[0]}') == AppColors.fg12 ? null : _gen('${x[0]}')),
                _pr('${x[3]}'),
                _tx('${x[1]}', size: 14, align: TextAlign.center, h: 1.45),
              ]),
              lit: _base('${x[0]}'),
              onTap: () => _tap(_base('${x[0]}')),
              border: _gen('${x[0]}') == AppColors.fg12 ? null : _gen('${x[0]}').withValues(alpha: .55),
            ),
        ]);
      case 'abc':
        return _grid(4, [
          for (final x in _rows('items'))
            _card(
              Column(children: [
                _lit('${x[0]}', InkWell(
                  onTap: () => _tap('${x[0]}'),
                  child: Column(children: [
                    FittedBox(child: _deT('${x[0]} ${'${x[0]}'.toLowerCase()}', size: 22, color: AppColors.fg)),
                    _pr('${x[1]}'),
                  ]),
                )),
                _pic('${x[4]}', 40),
                FittedBox(child: _deT('${x[2]}', size: 13, color: _gen('${x[2]}'))),
                _tx('${x[3]}', size: 12.5, align: TextAlign.center, h: 1.4),
              ]),
              lit: '${x[2]}',
              onTap: () => _tap('${x[2]}'),
              pad: const EdgeInsets.all(6),
            ),
        ]);
      case 'n':
        return _grid(4, [
          for (final x in _rows('items'))
            _card(
              Column(children: [
                Text('${x[0]}', style: TextStyle(fontSize: 21, height: 1.2, fontWeight: FontWeight.w900, color: AppColors.goldText)),
                FittedBox(child: _deT('${x[1]}', size: 14)),
                _pr('${x[3]}'),
                _tx('${x[2]}', size: 13, h: 1.4),
              ]),
              lit: '${x[1]}',
              onTap: () => _tap('${x[1]}'),
              pad: const EdgeInsets.all(7),
            ),
        ]);
      case 'col':
        return _grid(4, [
          for (final x in _rows('items'))
            _card(
              Column(children: [
                Container(
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.fg24),
                    color: '${x[2]}' == 'bunt' ? null : Color(0xFF000000 | int.parse('${x[2]}'.substring(1), radix: 16)),
                    gradient: '${x[2]}' == 'bunt' ? const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFFBC02D), Color(0xFF2E9E44), Color(0xFF1E63D0)]) : null,
                  ),
                ),
                const SizedBox(height: 4),
                _deT('${x[0]}', size: 14),
                _pr('${x[3]}'),
                _tx('${x[1]}', size: 13, h: 1.4),
              ]),
              lit: '${x[0]}',
              onTap: () => _tap('${x[0]}'),
              pad: const EdgeInsets.all(7),
            ),
        ]);
      case 'clk':
        return _grid(3, [
          for (final x in _rows('items'))
            _card(
              Column(children: [
                SizedBox(width: 58, height: 58, child: CustomPaint(painter: _Clock('${x[0]}'))),
                const SizedBox(height: 5),
                _deT(_clk('${x[1]}'), size: 13.5, align: TextAlign.center),
                _tx('${x[2]}', size: 13, align: TextAlign.center, h: 1.4),
              ]),
              lit: _clk('${x[1]}'),
              onTap: () => _tap(_clk('${x[1]}')),
            ),
        ]);
      case 'art':
        return _grid(2, [
          for (final x in _rows('items'))
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color.alphaBlend((x[1] == 'کۆ' ? goldDeep : _gen('${x[0]} ')).withValues(alpha: .13), AppColors.card),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(children: [
                Text('\u2066${x[0]}\u2069 ${x[1]}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: x[1] == 'کۆ' ? goldDeep : _gen('${x[0]} '))),
                for (final y in x[2] as List)
                  _lit('${y[0]}', r: 8, InkWell(
                    onTap: () => _tap('${y[0]}'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(children: [
                        Expanded(child: _tx('${y[1]}', size: 13.5, h: 1.4)),
                        _deT('${y[0]}', size: 14),
                      ]),
                    )),
                  ),
              ]),
            ),
        ]);
      case 's':
        return Column(children: [
          for (final x in _rows('items'))
            Padding(padding: const EdgeInsets.only(bottom: 7), child: _line('${x[0]}', '${x[1]}', pr: '${x[2]}')),
        ]);
      case 'v7':
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(color: AppColors.cardAlt, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('ئێک رستە، چەند شێوە', style: TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900, fontSize: 15.5, color: AppColors.fg)),
            for (final x in _rows('items'))
              _lit('${x[1]}', r: 10, InkWell(
                onTap: () => _tap('${x[1]}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 62, child: Text('${x[0]}', style: TextStyle(fontSize: 13, height: 1.7, fontWeight: FontWeight.w900, color: AppColors.goldText))),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_deT('${x[1]}', size: 15.5), _tx('${x[2]}', size: 14, color: AppColors.fg70, h: 1.45)])),
                    Icon(Icons.volume_up_rounded, size: 19, color: AppColors.accent),
                  ]),
                ),
              )),
          ]),
        );
      case 'tea':
        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (pikoOn) const Piko(clip: PikoClip.coach, size: 74),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              decoration: BoxDecoration(
                color: Color.alphaBlend(AppColors.accent.withValues(alpha: .13), AppColors.card),
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(18), topRight: Radius.circular(4)),
                border: Border.all(color: AppColors.accent.withValues(alpha: .5), width: 1.5),
              ),
              child: _boxText('${b['text']}', size: 15.5, h: 1.8),
            ),
          ),
        ]);
      case 'st':
        return Column(children: [
          for (final (i, x) in (b['items'] as List).indexed)
            Container(
              margin: const EdgeInsets.only(bottom: 7),
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
              decoration: BoxDecoration(color: AppColors.cardAlt, borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: goldDeep),
                  child: Text(_ar(i + 1), style: const TextStyle(fontFamily: 'Sarchia', fontSize: 15, height: 1.2, fontWeight: FontWeight.w900, color: Color(0xFF2A1C00))),
                ),
                const SizedBox(width: 10),
                Expanded(child: _tx('$x', size: 15, h: 1.7)),
              ]),
            ),
        ]);
      case 'pm':
        return Column(children: [
          for (final x in _rows('items')) ...[
            _pm('${x[0]}', '${x[1]}', true),
            _pm('${x[2]}', '${x[3]}', false),
            const SizedBox(height: 7),
          ],
        ]);
      case 'cs':
        return Column(children: [for (final x in _rows('items')) _case([for (final p in x[0] as List) ('${p[0]}', '${p[1]}')], '${x[1]}')]);
      case 'ref':
        return Pressable(
          onTap: () {
            KursReader.active?.pause();
            Navigator.push(context, MaterialPageRoute(builder: (_) => kursPage((b['n'] as num).toInt())));
          },
          face: Color.alphaBlend(AppColors.gold.withValues(alpha: .16), AppColors.card),
          lip: AppColors.optionLip,
          border: AppColors.gold,
          radius: 16,
          depth: 3,
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
          child: Row(children: [
            const EmojiPic('📖', size: 30),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('شرۆڤەیا تەمام · رێزمان ${_ar((b['gram'] as num).toInt())} · لاپەڕێ ${_ar((b['page'] as num).toInt())}', style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w800, color: AppColors.goldText)),
                _tx('${b['ku']}', size: 15.5, h: 1.5, w: FontWeight.w800),
              ]),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.goldText),
          ]),
        );
      case 't':
        return _table();
      case 'b':
        return _map();
      case 'd':
        final who = <String>[];
        for (final x in _rows('lines')) {
          if (!who.contains(x[0])) who.add('${x[0]}');
        }
        return Column(children: [
          for (final x in _rows('lines'))
            Align(
              alignment: who.indexOf('${x[0]}').isEven ? Alignment.centerRight : Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 330),
                  child: _card(
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${x[0]}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.fg54)),
                      _deT('${x[1]}', size: 15.5),
                      _tx('${x[2]}', size: 14, color: AppColors.fg70, h: 1.5),
                    ]),
                    lit: '${x[1]}',
                    onTap: () => _tap('${x[1]}', gender: voice(who, x)),
                    border: (who.indexOf('${x[0]}').isEven ? AppColors.accent : goldDeep).withValues(alpha: .5),
                    pad: const EdgeInsets.fromLTRB(13, 7, 13, 9),
                  ),
                ),
              ),
            ),
        ]);
      case 'z':
        final ss = '${b['de']}'.split(RegExp(r'(?<=[.?!])(?<!\d\.) +'));
        return Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.fg12, width: 1.5)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Wrap(children: [
                for (final s in ss) _lit(s, r: 8, InkWell(onTap: () => _tap(s), child: Padding(padding: const EdgeInsets.only(right: 5, bottom: 3), child: _deT(s, size: 16.5)))),
              ]),
            ),
            if ('${b['ku'] ?? ''}'.isNotEmpty) ...[Divider(color: AppColors.fg12, height: 22), _tx('${b['ku']}', size: 14.5, color: AppColors.fg70, h: 1.75)],
          ]),
        );
      case 'mail':
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.fg12, width: 1.5)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              color: const Color(0xFF0B2A5B),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text('${b['to']}\n${b['sub']}', textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final p in b['body'] as List)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Wrap(children: [
                      for (final s in '$p'.split(RegExp(r'(?<=[.?!])(?<!\d\.) +')))
                        _lit(s, r: 8, InkWell(onTap: () => _tap(s), child: Padding(padding: const EdgeInsets.only(right: 5, bottom: 4), child: _deT(s, size: 15.5)))),
                    ]),
                  ),
                Divider(color: AppColors.fg12, height: 22),
                _tx('${b['ku']}', size: 14.5, color: AppColors.fg70, h: 1.7),
              ]),
            ),
          ]),
        );
      case 'rev':
        return Column(children: [
          for (final x in _rows('items'))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Icon(Kurs.done(int.tryParse('${x[0]}') ?? 0) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: AppColors.green, size: 22),
                const SizedBox(width: 10),
                Expanded(child: _tx('${_ar(x[0])}. ${x[1]}', size: 15.5)),
              ]),
            ),
        ]);
      case 'sign':
        final ls = b['lines'] as List;
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.green, width: 2), color: AppColors.card),
          child: Column(children: [for (final (i, s) in ls.indexed) _deT('$s', align: TextAlign.center, size: i == 0 ? 18 : 15, color: i == 0 ? AppColors.green : AppColors.fg)]),
        );
      case 'listen':
        return Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (final (i, s) in (b['items'] as List).indexed)
            SizedBox(
              width: 96,
              child: _card(
                Column(children: [Icon(Icons.volume_up_rounded, color: AppColors.accent, size: 28), Text('دەنگێ ${_ar(i + 1)}', style: const TextStyle(fontWeight: FontWeight.w800))]),
                lit: '$s',
                onTap: () => _tap('$s'),
              ),
            ),
        ]);
    }
    return const SizedBox.shrink();
  }

  /// 🎭 دەنگێ ئاخفتنکەری: f · m · f2 · m2 (ژ کتێبێ دهێت)
  static String voice(List<String> who, List<dynamic> x) => x.length > 3 ? '${x[3]}' : (female(who, '${x[0]}') ? 'f' : 'm');

  static bool female(List<String> who, String w) {
    if (RegExp(r'^(Frau|Mrs|Ms|Woman|Shop assistant|Assistant|Bnar|Avin|Dilin|Dilhin|Huda|Ärztin|Kellnerin|Verkäuferin|Chefin|Praxis|Rezeption|Lana)').hasMatch(w)) return true;
    return w == 'B';
  }

  Widget _line(String de, String ku, {String pr = ''}) => _card(
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _deT(de, size: 16),
              if (pr.isNotEmpty) Text(pr, style: TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.goldText)),
              _tx(ku, size: 14.5, color: AppColors.fg70, h: 1.5),
            ]),
          ),
          const SizedBox(width: 8),
          Icon(Icons.volume_up_rounded, size: 22, color: AppColors.accent),
        ]),
        lit: de,
        onTap: () => _tap(de),
        pad: const EdgeInsets.fromLTRB(13, 8, 13, 9),
      );

  Widget _table() {
    final head = [for (final h in b['head'] as List) '$h'];
    final rows = _rows('rows');
    final n = head.length, small = n >= 6;
    final fs = small ? 13.0 : (n >= 4 ? 13.0 : 14.0);
    Widget cell(String s, {bool top = false}) {
      final de = !_isKu(s) && _latRe.hasMatch(s);
      final w = Padding(
        padding: EdgeInsets.symmetric(horizontal: small ? 9 : (n >= 4 ? 5 : 8), vertical: 8),
        child: _tx(s, size: fs, h: 1.45, w: top || de ? FontWeight.w800 : null, color: top ? Colors.white : (de ? AppColors.germanText : null)),
      );
      return top || !de || _noSay.hasMatch(s) ? w : _lit(s, r: 6, InkWell(onTap: () => _tap(s), child: w));
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.fg12, width: 1.4), color: AppColors.card),
      child: _wide(small, Table(
        columnWidths: small ? null : {for (var c = 0; c < n; c++) c: FlexColumnWidth(_weight([head[c], for (final r in rows) if (c < r.length) '${r[c]}']))},
        defaultColumnWidth: small ? const IntrinsicColumnWidth() : const FlexColumnWidth(),
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(horizontalInside: BorderSide(color: AppColors.fg12)),
        children: [
          TableRow(decoration: const BoxDecoration(color: Color(0xFF0B2A5B)), children: [for (final h in head) cell(h, top: true)]),
          for (final r in rows) TableRow(children: [for (var c = 0; c < head.length; c++) cell(c < r.length ? '${r[c]}' : '')]),
        ],
      )),
    );
  }

  /// خشتێن ٦–٧ ستوونی ب لایەکی دهێنە راکێشان (نە نڤیسینەکا هوور)
  Widget _wide(bool scroll, Widget t) => scroll ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: t) : t;

  /// پانیا ستوونێ ل دویف درێژیا نڤیسینێ — دا پەیڤ ژ ناڤەڕاستێ نەهێنە بڕین
  static double _weight(List<String> xs) {
    var word = 0, all = 0;
    for (final x in xs) {
      final t = x.replaceAll(RegExp('[*\u2066\u2069]'), '');
      if (t.length > all) all = t.length;
      for (final w in t.split(RegExp(r'[ -]'))) {
        if (w.length > word) word = w.length;
      }
    }
    return (word * 1.0 + all * 0.22 + 2.5).clamp(5.0, 26.0);
  }

  /// نەخشێ رستێ: کار ب زەر
  Widget _map() {
    final ps = [for (final p in b['parts'] as List) '$p'];
    String text(String p) => p.replaceAll('*', '').replaceFirst(RegExp(r'^\d+ '), '');
    return Column(children: [
      _lit(ps.map(text).join(' '), GestureDetector(
        onTap: () => _tap(ps.map(text).join(' ')),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
            for (final p in ps)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: p.contains('*') ? const Color(0xFFFFC531) : AppColors.cardAlt,
                ),
                child: Text(text(p), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: p.contains('*') ? const Color(0xFF2A1C00) : AppColors.fg)),
              ),
          ]),
        ),
      )),
      const SizedBox(height: 6),
      _tx('${b['ku']}', size: 14.5, color: AppColors.fg70, align: TextAlign.center),
    ]);
  }
}

class _Clock extends CustomPainter {
  final String t;
  const _Clock(this.t);
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero), r = s.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = goldDeep);
    canvas.drawCircle(c, r * .88, Paint()..color = Colors.white);
    final hm = t.split(':').map(int.parse).toList();
    void hand(double turn, double len, double w, Color col) => canvas.drawLine(
        c,
        c + Offset.fromDirection(turn * 2 * 3.1415926535 - 1.5707963268, r * len),
        Paint()
          ..color = col
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round);
    for (var k = 0; k < 12; k++) {
      final a = Offset.fromDirection(k * 3.1415926535 / 6);
      canvas.drawLine(c + a * (r * .72), c + a * (r * .80), Paint()..color = const Color(0xFF0B2A5B)..strokeWidth = 1.6);
    }
    hand((hm[0] % 12 + hm[1] / 60) / 12, .45, 4, const Color(0xFF061230));
    hand(hm[1] / 60, .66, 2.6, const Color(0xFFD81B60));
    canvas.drawCircle(c, 3, Paint()..color = const Color(0xFF061230));
  }

  @override
  bool shouldRepaint(_Clock old) => old.t != t;
}

// ═════════════════════════ 🏅 باوەرنامە ═════════════════════════
class KursCertScreen extends StatelessWidget {
  final int percent;
  final bool fresh;
  const KursCertScreen({super.key, required this.percent, this.fresh = false});

  @override
  Widget build(BuildContext context) {
    final d = DateTime.now(), name = Backend.instance.name.trim();
    return Directionality(
      textDirection: _ui.direction,
      child: Scaffold(
        appBar: AppBar(title: Text(tr(_ui, 'باوەرنامە', 'Zertifikat', 'Certificate'), style: const TextStyle(fontFamily: 'Sarchia', fontWeight: FontWeight.w900))),
        body: Stack(children: [
          ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 30), children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), gradient: goldGrad),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20), gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF123A7D), Color(0xFF050E26)])),
                child: Column(children: [
                  Image.asset('assets/img/ui/hero.webp', height: 74),
                  const SizedBox(height: 8),
                  const Text('باوەرنامە', style: TextStyle(fontFamily: 'Sarchia', fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFFFFD97A))),
                  Text(Kurs.book.en ? 'Certificate · ${Kurs.book.title} · ${Kurs.book.level}' : 'Zertifikat · ${Kurs.book.title} · ${Kurs.book.level}', textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB9C9EE), fontSize: 15)),
                  const SizedBox(height: 20),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(name.isEmpty ? '________________' : name, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  Text('ب سەرکەفتیانە ئەزموونا دووماهیێ یا پەرتووکا \u2066${Kurs.book.title} ${Kurs.book.level}\u2069 دەرباز کر.',
                      textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 16, height: 1.8, color: Colors.white)),
                  const SizedBox(height: 14),
                  Text('$percent / 100', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFFFFC531))),
                  if (pikoOn) const Piko(clip: PikoClip.jump, then: PikoClip.fire, size: 130),
                  const SizedBox(height: 8),
                  Text('${d.day}.${d.month}.${d.year}', textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFFB9C9EE), fontSize: 14)),
                  const SizedBox(height: 6),
                  const Text('ئەڤە باوەرنامەیا خۆفێربوونێ یە، نە باوەرنامەیەکا فەرمی.',
                      textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: TextStyle(color: Color(0xFF8FA5D6), fontSize: 11.5)),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Text(tr(_ui, '📸 وێنەیێ شاشێ بگرە و بۆ هەڤالێن خۆ بهنێرە', '📸 Mach einen Screenshot und teile ihn', '📸 Take a screenshot and share it'),
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg70)),
          ]),
          if (fresh) const Positioned.fill(child: IgnorePointer(child: Confetti(count: 130))),
        ]),
      ),
    );
  }
}

/// 🇬🇧 🇺🇸 ئالا (بێ فۆنتێ ئیمۆجیان: ل هەمی مۆبایلان وەکی ئێک)
class FlagPic extends StatelessWidget {
  final String id;
  final double size;
  const FlagPic(this.id, {super.key, this.size = 26});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * .16),
        child: CustomPaint(size: Size(size * 1.45, size), painter: _FlagPainter(id == 'us')),
      );
}

class _FlagPainter extends CustomPainter {
  final bool us;
  const _FlagPainter(this.us);
  static const red = Color(0xFFC8102E), blue = Color(0xFF012169), white = Colors.white;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s, w = s.width, h = s.height;
    canvas.clipRect(r);
    Paint p(Color c, [double sw = 0]) => Paint()
      ..color = c
      ..strokeWidth = sw
      ..style = sw > 0 ? PaintingStyle.stroke : PaintingStyle.fill;
    if (us) {
      for (var i = 0; i < 13; i++) {
        canvas.drawRect(Rect.fromLTWH(0, h * i / 13, w, h / 13 + .3), p(i.isEven ? red : white));
      }
      final c = Rect.fromLTWH(0, 0, w * .42, h * 7 / 13);
      canvas.drawRect(c, p(const Color(0xFF3C3B6E)));
      for (var y = 0; y < 4; y++) {
        for (var x = 0; x < 5; x++) {
          canvas.drawCircle(Offset(c.width * (x + .5) / 5, c.height * (y + .5) / 4), h * .028, p(white));
        }
      }
      return;
    }
    canvas.drawRect(r, p(blue));
    void x(Color c, double sw) {
      canvas.drawLine(Offset.zero, Offset(w, h), p(c, sw));
      canvas.drawLine(Offset(w, 0), Offset(0, h), p(c, sw));
    }

    void plus(Color c, double sw) {
      canvas.drawLine(Offset(w / 2, 0), Offset(w / 2, h), p(c, sw));
      canvas.drawLine(Offset(0, h / 2), Offset(w, h / 2), p(c, sw));
    }

    x(white, h * .2);
    x(red, h * .07);
    plus(white, h * .34);
    plus(red, h * .2);
  }

  @override
  bool shouldRepaint(_FlagPainter o) => o.us != us;
}
