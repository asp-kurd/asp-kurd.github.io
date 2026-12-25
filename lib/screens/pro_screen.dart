import 'package:flutter/material.dart';

import '../models.dart';
import '../royal.dart';
import '../services/app_settings.dart';
import '../services/backend.dart';
import '../services/progress_service.dart';
import '../services/push_stub.dart' if (dart.library.js_interop) '../services/push_web.dart' show openExternal;
import '../ui.dart';
import 'piko_wear_screen.dart';
import 'widgets/mascot.dart' show pikoOn;
import 'widgets/piko.dart';
import 'widgets/piko_wear.dart';

AppLanguage get _n => ProgressService.instance.nativeLang;
String _t(String ku, String de, String en) => tr(_n, ku, de, en);
String _ku(Object n) => _n != AppLanguage.badini ? '$n' :  '$n'.replaceAllMapped(RegExp(r'\d'), (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)));

/// 🔓 ئەگەر ڤەکری بیت true؛ دەنا پەڕێ Pro ڤەدکەت و false.
bool proGate(BuildContext context, bool allowed) {
  if (allowed) return true;
  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProScreen(locked: true)));
  return false;
}

/// 👑 تاجا Super ASP ل رەخ ناڤی
class SuperCrown extends StatelessWidget {
  final double size;
  const SuperCrown({super.key, this.size = 22});
  @override
  Widget build(BuildContext context) => Semantics(label: 'Super ASP', child: Image.asset('assets/piko/wear/crown.webp', width: size, height: size * .68, fit: BoxFit.contain, filterQuality: FilterQuality.medium));
}

/// 👑 نیشانا «Super ASP» (تاج + ناڤ)
class SuperChip extends StatelessWidget {
  final double size;
  const SuperChip({super.key, this.size = 13});
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: size * .7, vertical: size * .22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFE9A3), Color(0xFFFFB800)]),
          borderRadius: BorderRadius.circular(size * 1.2),
          boxShadow: const [BoxShadow(color: Color(0x55FFB800), blurRadius: 9, offset: Offset(0, 2))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, textDirection: TextDirection.ltr, children: [
          SuperCrown(size: size * 1.35),
          SizedBox(width: size * .35),
          Text('Super ASP', style: TextStyle(fontFamily: 'Roboto', fontSize: size, height: 1.35, fontWeight: FontWeight.w900, color: const Color(0xFF3A2600))),
        ]),
      );
}

/// ⭐ نیشانا بچویک: ئەڤە تنێ بۆ Super ASP یە
class ProBadge extends StatelessWidget {
  final double size;
  const ProBadge({super.key, this.size = 13});
  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: size * .6, vertical: size * .18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFE08A), Color(0xFFF2A900)]),
          borderRadius: BorderRadius.circular(size),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.lock_rounded, size: size, color: const Color(0xFF3A2600)),
          SizedBox(width: size * .25),
          Text('Super', style: TextStyle(fontSize: size, height: 1.35, fontWeight: FontWeight.w900, color: const Color(0xFF3A2600))),
        ]),
      );
}

/// ⭐ کارتا دووماهیا پشکا بێ پارە: «یا مای بۆ Pro یە»
class ProMore extends StatelessWidget {
  final String text;
  const ProMore(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: GlowCard(
          color: AppColors.gold,
          onTap: () => proGate(context, false),
          child: Row(children: [
            const SuperCrown(size: 46),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: TextStyle(fontSize: 15, height: 1.6, fontWeight: FontWeight.w800, color: AppColors.fg))),
            const SizedBox(width: 8),
            const ProBadge(),
          ]),
        ),
      );
}

/// ⭐ کارتا Pro ل دووکانێ — تنێ ئەگەر ئەدمینی ڤەکربیت، یان کەس Pro بیت
class ProTile extends StatelessWidget {
  const ProTile({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Cfg.instance,
        builder: (_, __) => !Pro.shown && !Pro.active && Pro.test == null
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GlowCard(
                  color: AppColors.gold,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProScreen())),
                  child: Row(children: [
                    const SuperCrown(size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Super ASP', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.fg)),
                        Text(Pro.crown ? _t('تو Super ی ✓', 'Du bist Super ✓', 'You are Super ✓') : _t('دل بێ سنۆر، هەمی وانە و کتێب', 'Endlose Herzen, alle Lektionen und Bücher', 'Endless hearts, all lessons and books'), style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.fg38),
                  ]),
                ),
              ),
      );
}

class ProScreen extends StatefulWidget {
  /// ژ تشتەکێ قفلکری هاتییە
  final bool locked;
  const ProScreen({super.key, this.locked = false});
  @override
  State<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends State<ProScreen> {
  bool sent = false, busy = false;

  String get _msg {
    final n = '${Backend.instance.profile?['name'] ?? ''}'.trim();
    return n.isEmpty ? 'سلاڤ، ئەز Super ASP دخوازم ⭐' : 'سلاڤ، ئەز Super ASP دخوازم ⭐\nناڤێ من د ئەپی دا: $n';
  }

  /// داخواز دهێتە تۆمارکرن ل ئەدمینی (دا بزانیت کی بوو)
  Future<String?> _record() async => Backend.instance.registered ? Backend.instance.sendChat('⭐ ئەز Super ASP دخوازم.') : null;

  /// 💬 ئێک کلیک ➔ واتساب ب نامەیا بەرهەڤ. (ڤەکرن ئێکسەر د کلیکێ دا، دا Safari رێ لێ نەگریت)
  void _whatsapp(String link) {
    openExternal(link);
    if (!sent) {
      _record();
      setState(() => sent = true);
    }
  }

  Future<void> _ask() async {
    setState(() => busy = true);
    final e = await _record();
    if (!mounted) return;
    setState(() {
      busy = false;
      sent = e == null;
    });
    if (e != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('نەهاتە هنارتن. پاشی تاقی بکە.', 'Nicht gesendet. Versuch es später.', 'Not sent. Try again later.'))));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Cfg.instance, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final price = Cfg.text('pro_price'), pay = Cfg.text('pro_pay'), m = Cfg.i('pro_mult');
    final link = Pro.waLink(Cfg.text('pro_wa'), _msg);
    Widget row(String e, String t, String s, {VoidCallback? tap}) => InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(children: [
            EmojiPic(e, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.fg)),
                Text(s, style: TextStyle(color: AppColors.fg60, height: 1.5)),
              ]),
            ),
            if (tap != null) Icon(Icons.chevron_right_rounded, color: AppColors.goldText),
          ])),
        );
    final me = Pro.crown;
    return Directionality(
      textDirection: _n.direction,
      child: Scaffold(
        appBar: AppBar(title: const Text('Super ASP')),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 30, 20, 30), children: [
          Center(child: pikoOn ? Piko(clip: PikoClip.happy, then: PikoClip.idle, size: 170, wear: PikoWear.of('crown')) : const SuperCrown(size: 130)),
          const SizedBox(height: 14),
          Text(
              me
                  ? _t('تو Super ASP ی!', 'Du bist Super ASP!', 'You are Super ASP!')
                  : widget.locked
                      ? _t('ئەڤە د Super ASP دا یە', 'Das gehört zu Super ASP', 'This is part of Super ASP')
                      : _t('هەمی ASP ڤەکە', 'Schalte alles frei', 'Unlock all of ASP'),
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: _n == AppLanguage.badini ? 'Sarchia' : null, fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.goldText)),
          if (Pro.active && Pro.until!.year < 2090)
            Text('${_t('هەتا', 'bis', 'until')} \u2066${Pro.until!.year}-${Pro.until!.month}-${Pro.until!.day}\u2069', textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60)),
          const SizedBox(height: 14),
          if (Cfg.flag('pro_hearts', true)) row('❤️', _t('دل ∞ بێ سنۆر', 'Herzen ∞ ohne Ende', 'Hearts ∞ without end'), _t('هندی تە بڤێت بخوینە. ل جهێ دیاریا دلان، XP وەردگری.', 'Lern, so viel du willst. Statt Herzen bekommst du Extra-XP.', 'Learn as much as you like. You get extra XP instead of hearts.')),
          row('🗺️', _t('هەمی وانە و قۆناغ', 'Alle Lektionen', 'All lessons'), _t('ژ سفرێ هەتا دووماهیێ، ب ئەزموونان ڤە.', 'Von null bis zum Ende, mit Prüfungen.', 'From zero to the end, with exams.')),
          row('📗', _t('هەمی کتێب A1 · A2 · B1', 'Alle Bücher A1 · A2 · B1', 'All books A1 · A2 · B1'), _t('خواندن د ئەپی دا، داگرتنا PDF، و هەمی ئیمەیل.', 'In der App lesen, als PDF laden, alle E-Mails.', 'Read in the app, download the PDF, all e-mails.')),
          row('🎭', _t('هەمی کاراکتەر', 'Alle Figuren', 'All characters'), _t('یێن قفلکری ژی ب دەست خۆ ڤە بینە.', 'Auch die gesperrten gehören dir.', 'The locked ones are yours too.')),
          row('🎩', _t('جلکێن پیکۆی', 'Outfits für Piko', 'Outfits for Piko'), _t('تاج، جەمەدانی، چاڤک، هێدفۆن …', 'Krone, Turban, Brille, Kopfhörer …', 'Crown, turban, shades, headphones …'),
              tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PikoWearScreen()))),
          row('🧊', _t('قەشایا ئاگری', 'Serienschutz', 'Streak freeze'), _t('رۆژەکێ نەخواند؟ ئاگرێ تە ناڤەمریت.', 'Ein verpasster Tag bricht deine Serie nicht.', 'Miss a day and your streak stays alive.')),
          row('👑', _t('ناڤ و تاجا Super', 'Name mit Krone', 'Your name with a crown'), _t('هەڤالێن تە تاجێ ل رەخ ناڤێ تە دبینن.', 'Deine Freunde sehen die Krone neben deinem Namen.', 'Your friends see the crown next to your name.')),
          row('🎮', _t('هەمی یاری و رێزمان', 'Alle Spiele, die ganze Grammatik', 'All games and grammar'), _t('هەمی قۆناغ، نموونە و راهێنان.', 'Alle Stufen, Beispiele und Übungen.', 'All levels, examples and exercises.')),
          row('🎓', _t('ئەزموونێن Goethe و ÖSD', 'Goethe- und ÖSD-Training', 'Goethe and ÖSD practice'), _t('و پەیڤ و هەڤپەیڤینێن ١٥ کاران.', 'Dazu Wörter und Gespräche für 15 Berufe.', 'Plus words and dialogues for 15 jobs.')),
          row('📥', _t('دەنگ ل سەر مۆبایلێ', 'Töne auf dem Handy', 'Sounds on your phone'), _t('دەنگێن هەمی وانەیان داگرە و بێ ئینتەرنێت بخوینە.', 'Lade alle Töne und lerne ohne Internet.', 'Download all sounds and learn offline.')),
          if (m > 100) row('🪙', m == 200 ? _t('دوجار دینار', 'Doppelte Dinar', 'Double dinars') : '${_ku(m)}٪ ${_t('دینار', 'Dinar', 'dinars')}', _t('ژ ئەرکێن رۆژانە.', 'aus den Tagesaufgaben.', 'from daily tasks.')),
          if (!me) ...[
            const SizedBox(height: 14),
            if (price.isNotEmpty || pay.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.gold, width: 2)),
                child: Column(children: [
                  if (price.isNotEmpty) Text(price, textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.fg)),
                  if (pay.isNotEmpty) ...[const SizedBox(height: 8), SelectableText(pay, textAlign: TextAlign.center, style: TextStyle(height: 1.7, color: AppColors.fg70))],
                ]),
              ),
            const SizedBox(height: 16),
            if (link.isNotEmpty)
              BigButton(label: _t('ل واتسابێ بخوازە', 'Auf WhatsApp anfragen', 'Ask on WhatsApp'), icon: Icons.chat_rounded, color: const Color(0xFF1FAF55), onPressed: () => _whatsapp(link))
            else
              BigButton(label: sent ? _t('داخوازا تە گەهشت ✓', 'Anfrage gesendet ✓', 'Request sent ✓') : _t('ئەز Super دخوازم', 'Ich möchte Super', 'I want Super'), color: AppColors.gold, onPressed: sent || busy ? null : _ask),
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(
                  link.isNotEmpty
                      ? _t('نامەیا تە بەرهەڤە: تنێ «هنارتن» بکە. مامۆستا دێ بەرسڤا تە دەت و Super بۆ تە ڤەکەت.', 'Deine Nachricht ist fertig: nur noch senden. Der Lehrer antwortet und schaltet Super frei.',
                          'Your message is ready: just send it. The teacher will answer and unlock Super.')
                      : sent
                          ? _t('مامۆستا دێ ل «گفتوگۆ» بەرسڤا تە دەت.', 'Der Lehrer antwortet dir im Chat.', 'The teacher will answer in the chat.')
                          : _t('مامۆستا دێ بەرسڤا تە دەت و Super بۆ تە ڤەکەت.', 'Der Lehrer antwortet und schaltet Super frei.', 'The teacher will answer and unlock Super.'),
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60, height: 1.7)),
            ),
          ],
        ]),
      ),
    );
  }
}
