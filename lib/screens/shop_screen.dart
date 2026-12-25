import 'package:flutter/material.dart';

import '../models.dart';
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/rewards_service.dart';
import '../royal.dart';
import '../ui.dart';
import 'pro_screen.dart';
import 'widgets/combo.dart' show kuNum;
import 'widgets/reward_fx.dart';

/// 🪙 دووکانا دیناران: بووست، پاراستنا Streak، ئارمانجا XP، و چاوا دینار کۆم بکەی
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final r = RewardsService.instance;
  AppLanguage get n => ProgressService.instance.nativeLang;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showPendingRewards(context);
    });
  }

  Future<void> _buy(Future<String?> Function() act) async {
    final err = await act();
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    } else {
      await showPendingRewards(context);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(n, '✅ کڕین سەرکەفت', '✅ Gekauft', '✅ Purchased'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: n.direction,
      child: ListenableBuilder(
        listenable: r,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(tr(n, '🪙 دووکانا دیناران', '🪙 Dinar-Laden', '🪙 Dinar shop'))),
          body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 40), children: [
            _balance(),
            const ProTile(),
            const SizedBox(height: 16),
            _section(tr(n, '🎯 ئەرکێن ئەڤرۆ', '🎯 Heutige Aufgaben', "🎯 Today's tasks")),
            const QuestList(),
            const SizedBox(height: 16),
            _section(tr(n, '⚡ بووستا XP', '⚡ XP-Boost', '⚡ XP boost')),
            if (r.boostActive)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                    tr(n, 'نوکە ×${r.xpMultiplier} یا چالاکە — ${r.boostLeft.inMinutes}:${(r.boostLeft.inSeconds % 60).toString().padLeft(2, '0')} ماوە',
                        'Aktiv ×${r.xpMultiplier} — noch ${r.boostLeft.inMinutes} Min.', 'Active ×${r.xpMultiplier} — ${r.boostLeft.inMinutes} min left'),
                    style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
              ),
            _item('boost_blue', tr(n, 'XP ×٢ بۆ ٥ خولەکان', 'XP ×2 für 5 Min.', 'XP ×2 for 5 min'),
                tr(n, 'هەر XPیەک دووجار دبیت', 'Jedes XP zählt doppelt', 'Every XP counts double'), RewardsService.priceBoost5,
                () => _buy(() => r.buyBoost(5, n))),
            _item('boost_gold', tr(n, 'XP ×٢ بۆ ١٠ خولەکان', 'XP ×2 für 10 Min.', 'XP ×2 for 10 min'),
                tr(n, 'دەمەکێ درێژتر بۆ وانەیێن زێدەتر', 'Mehr Zeit für mehr Lektionen', 'More time, more lessons'), RewardsService.priceBoost10,
                () => _buy(() => r.buyBoost(10, n))),
            _how([
              (Icons.check_circle_rounded, tr(n, 'هەر بەرسڤەکا دروست', 'Jede richtige Antwort', 'Every right answer'), '2 XP'),
              (Icons.bolt_rounded, tr(n, '١٠ ل دویڤ ئێک', 'ab 10 am Stück', '10 in a row'), '4 XP'),
              (Icons.bolt_rounded, tr(n, '٢٥ ل دویڤ ئێک', 'ab 25 am Stück', '25 in a row'), '5 XP'),
              (Icons.workspace_premium_rounded, tr(n, '٥٠ ل دویڤ ئێک', 'ab 50 am Stück', '50 in a row'), '7 XP'),
              (Icons.flag_rounded, tr(n, 'دووماهیا وانێ', 'Lektion geschafft', 'Lesson finished'), '+10 XP'),
              (Icons.rocket_launch_rounded, tr(n, 'دگەل بووستێ', 'mit Boost', 'with a boost'), '×2'),
            ]),
            const SizedBox(height: 10),
            _section(tr(n, '❤️ دل', '❤️ Herzen', '❤️ Hearts')),
            _how(Cfg.freeHearts
                ? [
                    (Icons.all_inclusive_rounded, tr(n, 'دلێن تە بێ سنۆرن', 'Deine Herzen sind endlos', 'Your hearts are endless'), '∞'),
                    for (final (k, v) in [(3, Cfg.i('hg3')), (5, Cfg.i('hg5')), (10, Cfg.i('hg10')), (20, Cfg.i('hg20')), (25, Cfg.i('hg25'))])
                      (Icons.card_giftcard_rounded, tr(n, '${kuNum(k)} دروست ل دویڤ ئێک', '$k richtige am Stück', '$k right in a row'), '+${v * Cfg.i('hg_xp')} XP'),
                  ]
                : [
                    (Icons.today_rounded, tr(n, 'هەر رۆژ دلێن نوو', 'Jeden Tag neu', 'New every day'), '${Cfg.i('hearts_day')}'),
                    (Icons.help_rounded, tr(n, 'هەر پرسیارەک د وانێ دا', 'Jede Frage in der Lektion', 'Every question in a lesson'), '−1'),
                    (Icons.card_giftcard_rounded, tr(n, '٣ دروست ل دویڤ ئێک', '3 richtige am Stück', '3 right in a row'), '+${Cfg.i('hg3')} / +${Cfg.i('hg3h')}'),
                    (Icons.card_giftcard_rounded, tr(n, '٥ ل دویڤ ئێک', '5 am Stück', '5 in a row'), '+${Cfg.i('hg5')}'),
                    (Icons.card_giftcard_rounded, tr(n, '١٠ ل دویڤ ئێک', '10 am Stück', '10 in a row'), '+${Cfg.i('hg10')} / +${Cfg.i('hg10h')}'),
                    (Icons.card_giftcard_rounded, tr(n, '٢٠ ل دویڤ ئێک', '20 am Stück', '20 in a row'), '+${Cfg.i('hg20')}'),
                    (Icons.card_giftcard_rounded, tr(n, '٢٥ ل دویڤ ئێک', '25 am Stück', '25 in a row'), '+${Cfg.i('hg25')}'),
                  ]),
            Text(
                tr(n, 'یاری، پەرتووک و ئەزموون دلان نابەن.${Cfg.freeHearts ? '' : ' ژمارا دووێ بۆ پرسیارێن زەحمەت (گوهداری + نڤیسین) یە.'}', 'Spiele, Buch und Prüfungen kosten keine Herzen.', 'Games, the book and exams cost no hearts.'),
                style: TextStyle(fontSize: 13, height: 1.6, color: AppColors.fg60)),
            const SizedBox(height: 10),
            _section(tr(n, '🧊 پاراستنا Streak', '🧊 Serienschutz', '🧊 Streak freeze')),
            if (!RewardsService.freezeOpen)
              ProMore(tr(n, 'قەشا ئاگرێ تە دپارێزیت دەمێ رۆژەکێ نەخوینی. تنێ ب Super ASP${r.freezes > 0 ? ' (تە ${r.freezes} یێن بەرێ هەنە، هەر کار دکەن)' : ''}', 'Der Serienschutz rettet deine Serie, wenn du einen Tag verpasst. Nur mit Super ASP.',
                  'A freeze saves your streak when you miss a day. Only with Super ASP.'))
            else
            _item(
                'freeze_cube',
                tr(n, 'قەشایا ئاگری', 'Feuer einfrieren', 'Freeze your fire'),
                tr(
                    n,
                    'ئەگەر رۆژەکێ نەخوینی، ئاگرێ تە ناڤەمریت · تە ${r.freezes} هەنە · ئەڤ حەفتی ${r.freezesBoughtThisWeek}/${RewardsService.freezesPerWeek} کڕین',
                    'Ein verpasster Tag bricht die Serie nicht · ${r.freezes} · Woche ${r.freezesBoughtThisWeek}/${RewardsService.freezesPerWeek}',
                    'Miss a day without losing your streak · ${r.freezes} · week ${r.freezesBoughtThisWeek}/${RewardsService.freezesPerWeek}'),
                RewardsService.priceFreeze,
                () => _buy(() => r.buyFreeze(n))),
            const SizedBox(height: 10),
            _section(tr(n, '🎯 ئارمانجا XP یا رۆژانە', '🎯 Tägliches XP-Ziel', '🎯 Daily XP goal')),
            Text(
                tr(n, 'ئارمانجەکێ هەلبژێرە — ئارمانجا مەزنتر، خەلاتا مەزنتر (×٢ / ×٣)', 'Größeres Ziel = größere Belohnung (×2 / ×3)',
                    'Bigger goal = bigger reward (×2 / ×3)'),
                style: TextStyle(color: AppColors.fg60)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final g in RewardsService.xpGoals)
                ChoiceChip(
                  selected: r.xpGoal == g,
                  onSelected: (_) => r.setXpGoal(r.xpGoal == g ? 0 : g),
                  label: Text('$g XP  ·  ${_goalReward(g)}', textDirection: TextDirection.ltr),
                ),
            ]),
            if (r.xpGoal > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (ProgressService.instance.todayXp / r.xpGoal).clamp(0.0, 1.0),
                minHeight: 10,
                borderRadius: BorderRadius.circular(6),
                color: AppColors.gold,
                backgroundColor: AppColors.fg10,
              ),
              const SizedBox(height: 4),
              Text('${ProgressService.instance.todayXp} / ${r.xpGoal} XP', style: TextStyle(color: AppColors.fg60)),
            ],
            if (r.log.any((l) => l.contains(' +'))) ...[
              const SizedBox(height: 18),
              _section(tr(n, '🏅 خەلاتێن تە وەرگرتین', '🏅 Deine Belohnungen', '🏅 Rewards you got')),
              for (final l in r.log.where((l) => l.contains(' +')).take(12)) _logRow(l, AppColors.green),
            ],
            if (r.log.any((l) => l.contains(' -'))) ...[
              const SizedBox(height: 14),
              _section(tr(n, '🛒 تشتێن تە کڕین', '🛒 Deine Käufe', '🛒 Your purchases')),
              for (final l in r.log.where((l) => l.contains(' -')).take(12)) _logRow(l, AppColors.red),
            ],
          ]),
        ),
      ),
    );
  }

  /// خشتەکا سادە: چ ➔ چەند
  Widget _how(List<(IconData, String, String)> l) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.fg12)),
        child: Column(children: [
          for (final (i, (ic, t, v)) in l.indexed) ...[
            if (i > 0) Divider(height: 1, color: AppColors.fg10),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Icon(ic, size: 21, color: AppColors.accent),
                const SizedBox(width: 10),
                Expanded(child: Text(t, style: TextStyle(fontSize: 14.5, height: 1.4, fontWeight: FontWeight.w700, color: AppColors.fg))),
                Text(v, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w900, color: AppColors.goldText)),
              ]),
            ),
          ],
        ]),
      );

  Widget _logRow(String l, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(l, style: TextStyle(color: AppColors.fg70))),
        ]),
      );

  String _goalReward(int g) => switch (g) {
        >= 750 => '${RewardsService.goalDinar(750)}🪙 + ×3',
        >= 500 => '${RewardsService.goalDinar(500)}🪙 + ×2',
        >= 400 => '${RewardsService.goalDinar(400)}🪙 + ×2',
        _ => '${RewardsService.goalDinar(250)}🪙',
      };

  Widget _balance() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF3A2A06), Color(0xFF1A1206)]),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: 1.5),
        ),
        child: Row(children: [
          Image.asset('assets/img/fx/chest.webp', width: 96, height: 96),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr(n, 'دینارێن تە', 'Deine Dinar', 'Your dinars'), style: const TextStyle(color: Colors.white70)),
              Row(children: [
                Image.asset('assets/img/fx/coin_s.webp', width: 34, height: 34),
                const SizedBox(width: 6),
                Text('${r.dinar}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFFFFD54F))),
              ]),
              Row(children: [
                Image.asset('assets/img/fx/freeze_cube.webp', width: 20, height: 20),
                Text(' ${r.freezes}   ', style: const TextStyle(color: Colors.white70)),
                if (r.boostActive) Text('⚡×${r.xpMultiplier}', style: const TextStyle(color: Color(0xFF7FD3FF))),
              ]),
            ]),
          ),
        ]),
      );

  Widget _section(String t) => Padding(
        padding: EdgeInsets.zero,
        child: GoldHeading(t, padding: const EdgeInsets.only(bottom: 10, top: 6)),
      );

  Widget _item(String img, String title, String sub, int price, VoidCallback onBuy) {
    final can = r.dinar >= price;
    return GlowCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.zero,
      glow: .6,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Image.asset('assets/img/fx/$img.webp', width: 58, height: 58),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text(sub, style: TextStyle(fontSize: 12, color: AppColors.fg60)),
            ]),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: can ? AppColors.gold : AppColors.fg12,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onPressed: onBuy,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Image.asset('assets/img/fx/coin_s.webp', width: 18, height: 18),
              const SizedBox(width: 4),
              Text('$price', style: const TextStyle(fontWeight: FontWeight.w900)),
            ]),
          ),
        ]),
      ),
    );
  }
}
