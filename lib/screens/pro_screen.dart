import 'package:flutter/material.dart';

import '../royal.dart';
import '../services/app_settings.dart';
import '../services/backend.dart';
import '../services/push_stub.dart' if (dart.library.js_interop) '../services/push_web.dart' show openExternal;
import '../ui.dart';

String _ku(Object n) => '$n'.replaceAllMapped(RegExp(r'\d'), (m) => String.fromCharCode(0x0660 + int.parse(m[0]!)));

/// 🔓 ئەگەر ڤەکری بیت true؛ دەنا پەڕێ Pro ڤەدکەت و false.
bool proGate(BuildContext context, bool allowed) {
  if (allowed) return true;
  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProScreen(locked: true)));
  return false;
}

/// ⭐ نیشانا بچویک: ئەڤە تنێ بۆ Pro یە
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
          Text('Pro', style: TextStyle(fontSize: size, height: 1.35, fontWeight: FontWeight.w900, color: const Color(0xFF3A2600))),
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
            const EmojiPic('⭐', size: 40),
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
        builder: (_, __) => !Pro.shown && !Pro.active
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GlowCard(
                  color: AppColors.gold,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProScreen())),
                  child: Row(children: [
                    const EmojiPic('⭐', size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('ASP Pro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.fg)),
                        Text(Pro.active ? 'تو Pro یی ✓' : 'هەمی وانە، کتێب و یاری', style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.w700)),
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
    return n.isEmpty ? 'سلاڤ، ئەز ASP Pro دخوازم ⭐' : 'سلاڤ، ئەز ASP Pro دخوازم ⭐\nناڤێ من د ئەپی دا: $n';
  }

  /// داخواز دهێتە تۆمارکرن ل ئەدمینی (دا بزانیت کی بوو)
  Future<String?> _record() async => Backend.instance.registered ? Backend.instance.sendChat('⭐ ئەز ASP Pro دخوازم.') : null;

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
    if (e != null) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نەهاتە هنارتن. پاشی تاقی بکە.')));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: Cfg.instance, builder: (context, _) => _page(context));

  Widget _page(BuildContext context) {
    final price = Cfg.text('pro_price'), pay = Cfg.text('pro_pay'), m = Cfg.i('pro_mult');
    final link = Pro.waLink(Cfg.text('pro_wa'), _msg);
    Widget row(String e, String t, String s) => Padding(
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
          ]),
        );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('ASP Pro')),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 30), children: [
          const Center(child: EmojiPic('⭐', size: 96)),
          const SizedBox(height: 6),
          Text(Pro.active ? 'تو Pro یی!' : (widget.locked ? 'ئەڤە د Pro دا یە' : 'هەمی ASP ڤەکە'),
              textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.goldText)),
          if (Pro.active && Pro.until!.year < 2090)
            Text('هەتا \u2066${Pro.until!.year}-${Pro.until!.month}-${Pro.until!.day}\u2069', textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60)),
          const SizedBox(height: 14),
          row('🗺️', 'هەمی وانە و قۆناغ', 'ژ سفرێ هەتا دووماهیێ، ب ئەزموونان ڤە.'),
          row('📗', 'هەمی کتێب', 'خواندن د ئەپی دا و داگرتنا PDF.'),
          row('🎮', 'هەمی یاری و رێزمان', 'هەمی قۆناغ، نموونە و راهێنان.'),
          row('🎓', 'ئەزموونێن Goethe و ÖSD', 'و پەیڤ و هەڤپەیڤینێن ١٥ کاران.'),
          if (Cfg.flag('pro_hearts', true)) row('❤️', 'دل بێ سنۆر', 'چەند خەلەتیان بکەی، وانە ناراوەستیت.'),
          if (m > 100) row('🪙', m == 200 ? 'دوجار دینار' : '${_ku(m)}٪ دینار', 'ژ ئەرکێن رۆژانە.'),
          if (!Pro.active) ...[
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
              BigButton(label: 'ل واتسابێ بخوازە', icon: Icons.chat_rounded, color: const Color(0xFF1FAF55), onPressed: () => _whatsapp(link))
            else
              BigButton(label: sent ? 'داخوازا تە گەهشت ✓' : 'ئەز Pro دخوازم', color: AppColors.gold, onPressed: sent || busy ? null : _ask),
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Text(link.isNotEmpty ? 'نامەیا تە بەرهەڤە: تنێ «هنارتن» بکە. مامۆستا دێ بەرسڤا تە دەت و Pro بۆ تە ڤەکەت.' : (sent ? 'مامۆستا دێ ل «گفتوگۆ» بەرسڤا تە دەت.' : 'مامۆستا دێ بەرسڤا تە دەت و Pro بۆ تە ڤەکەت.'),
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60, height: 1.7)),
            ),
          ],
        ]),
      ),
    );
  }
}
