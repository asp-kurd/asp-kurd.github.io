import 'package:flutter/material.dart';

import '../models.dart';
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/sfx.dart';
import '../ui.dart';
import 'pro_screen.dart';
import 'widgets/piko.dart';
import 'widgets/piko_wear.dart';

/// 🎩 جلکێن پیکۆی (Super ASP)
class PikoWearScreen extends StatefulWidget {
  const PikoWearScreen({super.key});
  @override
  State<PikoWearScreen> createState() => _PikoWearScreenState();
}

class _PikoWearScreenState extends State<PikoWearScreen> {
  final p = ProgressService.instance;
  late String? sel = p.pikoWear;
  int seq = 0;
  AppLanguage get n => p.nativeLang;

  Future<void> _pick(String? id) async {
    setState(() {
      sel = id;
      seq++;
    });
    Sfx.star();
    if (Pro.open) await p.setPikoWear(id);
  }

  Widget _tile(PikoWear? w) {
    final on = sel == w?.id, lock = !Pro.open && w != null;
    return Pressable(
      onTap: () => _pick(w?.id),
      face: on ? Color.alphaBlend(AppColors.gold.withValues(alpha: .2), AppColors.card) : AppColors.card,
      lip: AppColors.optionLip,
      border: on ? AppColors.gold : AppColors.fg12,
      radius: 22,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(children: [
        Expanded(
          child: Stack(alignment: Alignment.center, children: [
            w == null
                ? Icon(Icons.do_not_disturb_alt_rounded, size: 46, color: AppColors.fg38)
                : Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: Image.asset('assets/piko/wear/${w.id}.webp', fit: BoxFit.contain, filterQuality: FilterQuality.medium)),
            if (lock) const PositionedDirectional(top: 0, end: 0, child: ProBadge(size: 10)),
          ]),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(w == null ? tr(n, 'بێ جلک', 'Ohne', 'None') : tr(n, w.ku, w.de, w.en),
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: on ? AppColors.goldText : AppColors.fg)),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Cfg.instance,
        builder: (context, _) => Directionality(
          textDirection: n.direction,
          child: Scaffold(
            appBar: AppBar(title: Text(tr(n, 'جلکێن پیکۆی', 'Outfits für Piko', 'Piko’s outfits'))),
            body: SafeArea(
              child: Column(children: [
                Container(
                  height: 250,
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  alignment: const Alignment(0, .7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: RadialGradient(center: const Alignment(0, -.1), radius: .95, colors: AppColors.dark ? const [Color(0xFF2A5BB8), Color(0xFF0C1E47)] : const [Color(0xFFFFF6D6), Color(0xFFBFE3FF)]),
                  ),
                  child: Piko(key: ValueKey('w$sel'), clip: seq == 0 ? PikoClip.wave : PikoClip.happy, seq: seq, size: 190, wear: PikoWear.of(sel) ?? PikoWear.none),
                ),
                Expanded(
                  child: GridView.count(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: .92,
                    children: [_tile(null), for (final w in PikoWear.all) _tile(w)],
                  ),
                ),
                if (!Pro.open && sel != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: SizedBox(width: double.infinity, child: BigButton(label: tr(n, 'ب Super ASP بکە بەر پیکۆی', 'Mit Super ASP anziehen', 'Wear it with Super ASP'), color: AppColors.gold, onPressed: () => proGate(context, false))),
                  ),
              ]),
            ),
          ),
        ),
      );
}
