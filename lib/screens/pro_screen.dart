import 'package:flutter/material.dart';

import '../royal.dart';
import '../services/app_settings.dart';
import '../services/backend.dart';
import '../ui.dart';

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
                        Text(Pro.active ? 'تو Pro یی ✓' : 'دل بێ سنۆر و پتر خەلات', style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    Icon(Icons.chevron_right_rounded, color: AppColors.fg38),
                  ]),
                ),
              ),
      );
}

class ProScreen extends StatefulWidget {
  const ProScreen({super.key});
  @override
  State<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends State<ProScreen> {
  bool sent = false, busy = false;

  Future<void> _ask() async {
    setState(() => busy = true);
    final e = await Backend.instance.sendChat('⭐ ئەز ASP Pro دخوازم.');
    if (!mounted) return;
    setState(() {
      busy = false;
      sent = e == null;
    });
    if (e != null) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نەهاتە هنارتن. پاشی تاقی بکە.')));
  }

  @override
  Widget build(BuildContext context) {
    final price = Cfg.text('pro_price'), pay = Cfg.text('pro_pay'), m = Cfg.i('pro_mult');
    Widget row(String e, String t, String s) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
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
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
          const Center(child: EmojiPic('⭐', size: 110)),
          const SizedBox(height: 8),
          Text(Pro.active ? 'تو Pro یی!' : 'زووتر و خۆشتر فێر ببە',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: AppColors.goldText)),
          if (Pro.active && Pro.until!.year < 2090)
            Text('هەتا \u2066${Pro.until!.year}-${Pro.until!.month}-${Pro.until!.day}\u2069', textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60)),
          const SizedBox(height: 16),
          if (Cfg.flag('pro_hearts', true)) row('❤️', 'دل بێ سنۆر', 'چەند خەلەتیان بکەی، وانە ناراوەستیت.'),
          if (m > 100) row('🪙', m == 200 ? 'دوجار دینار' : '$m٪ دینار', 'ژ ئەرکێن رۆژانە.'),
          row('🏅', 'نیشانا ⭐', 'ل تەنشت ناڤێ تە د لیستا هەڤالان دا.'),
          const SizedBox(height: 6),
          Text('هەمی وانە، کتێب و ئەزموون بۆ هەمییان بێ پارە دمینن.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg70, height: 1.6)),
          if (!Pro.active) ...[
            const SizedBox(height: 18),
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
            SizedBox(
              width: double.infinity,
              child: BigButton(label: sent ? 'داخوازا تە گەهشت ✓' : 'ئەز Pro دخوازم', color: AppColors.gold, onPressed: sent || busy ? null : _ask),
            ),
            if (sent)
              Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('مامۆستا دێ ل «گفتوگۆ» بەرسڤا تە دەت.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.fg60))),
          ],
        ]),
      ),
    );
  }
}
