import 'dart:math';

import 'package:flutter/material.dart';

import '../../models.dart';
import '../../services/app_settings.dart';
import '../../services/backend.dart';
import '../../services/progress_service.dart';
import '../../services/rewards_service.dart';
import '../../ui.dart';
import 'combo.dart' show kuNum;
import 'mascot.dart' show pikoOn;
import 'piko.dart';

/// 🌤️ «ئەرکێن ئەڤرۆ» — پەنجەرەیا ئێکێ یا هەر رۆژێ: نەرم و تازە، پیکۆ ل سەری دانیشتی
Future<void> showDailyTasks(BuildContext context) => showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'tasks',
      barrierColor: const Color(0xB3071633),
      transitionDuration: const Duration(milliseconds: 460),
      transitionBuilder: (_, a, __, child) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: SlideTransition(position: Tween(begin: const Offset(0, .12), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)), child: child),
      ),
      pageBuilder: (_, __, ___) => const DailyTasksCard(),
    );

/// رەنگێن نەرم بۆ ٣ ئەرکان
const _tones = [Color(0xFF3FA9F5), Color(0xFFFF9F43), Color(0xFF2EC48D), Color(0xFFB07CFF)];

IconData _icon(String k) => switch (k) {
      'min' || 'bmin' => Icons.timelapse_rounded,
      'les' => Icons.auto_stories_rounded,
      'cmb' => Icons.bolt_rounded,
      'xp' => Icons.star_rounded,
      'acc' => Icons.track_changes_rounded,
      _ => Icons.diamond_rounded,
    };

class DailyTasksCard extends StatelessWidget {
  const DailyTasksCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance, r = RewardsService.instance, n = p.nativeLang, ku = n == AppLanguage.badini;
    String d(int x) => ku ? kuNum(x) : '$x';
    final dark = AppColors.dark;
    final h = DateTime.now().hour;
    final hi = h < 11
        ? tr(n, 'سپێدە باش', 'Guten Morgen', 'Good morning')
        : h < 17
            ? tr(n, 'رۆژ باش', 'Guten Tag', 'Hello')
            : tr(n, 'ئێڤار باش', 'Guten Abend', 'Good evening');
    final name = Backend.instance.registered ? Backend.instance.name.trim().split(' ').first : '';
    final ink = dark ? Colors.white : const Color(0xFF17305E), soft = dark ? const Color(0xFFA9C2F2) : const Color(0xFF6C82AB);
    Widget chip(IconData i, Color c, String t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: c.withValues(alpha: dark ? .18 : .13), borderRadius: BorderRadius.circular(16)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 19, color: c),
            const SizedBox(width: 5),
            Text(t, style: TextStyle(fontSize: 15, height: 1.2, fontWeight: FontWeight.w900, color: ink)),
          ]),
        );
    return Directionality(
      textDirection: n.direction,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: min(MediaQuery.sizeOf(context).width - 34, 400),
              child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
                Container(
                  margin: const EdgeInsets.only(top: 112),
                  padding: const EdgeInsets.fromLTRB(18, 44, 18, 18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(34),
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: dark ? const [Color(0xFF1D3F86), Color(0xFF0D1F4A)] : const [Color(0xFFFFFFFF), Color(0xFFE6F2FF)]),
                    boxShadow: const [BoxShadow(color: Color(0x40000C2A), blurRadius: 40, offset: Offset(0, 18))],
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(name.isEmpty ? hi : '$hi، $name', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: soft)),
                    const SizedBox(height: 1),
                    Text(tr(n, 'ئەرکێن ئەڤرۆ', 'Heutige Aufgaben', 'Today’s tasks'), style: TextStyle(fontFamily: 'Sarchia', fontSize: 28, height: 1.35, fontWeight: FontWeight.w900, color: ink)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                      chip(Icons.favorite_rounded, const Color(0xFFFF5C74), Cfg.freeHearts ? '∞' : d(p.hearts)),
                      chip(Icons.local_fire_department_rounded, const Color(0xFFFF9330), d(p.streak)),
                      chip(Icons.monetization_on_rounded, const Color(0xFFE5A100), d(r.dinar)),
                    ]),
                    const SizedBox(height: 16),
                    for (final (i, q) in r.quests.indexed) Appear(index: i * 2 + 1, child: _task(q, _tones[i % _tones.length], n, d, ink, soft, dark)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: BigButton(label: tr(n, 'دەست پێ بکەین', 'Los geht’s', 'Let’s go'), color: const Color(0xFF2EC48D), onPressed: () => Navigator.pop(context)),
                    ),
                  ]),
                ),
                if (pikoOn)
                  const Positioned(top: 0, child: Piko(clip: PikoClip.wave, size: 148, shadow: false))
                else
                  const Positioned(top: 34, child: Icon(Icons.wb_sunny_rounded, size: 92, color: Color(0xFFFFC64B))),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _task(DailyQuest q, Color c, AppLanguage n, String Function(int) d, Color ink, Color soft, bool dark) {
    final r = RewardsService.instance;
    final v = q.done ? q.target : min(q.kind == 'bmin' ? max(0, r.questValue('min') - (q.target - 10)) : r.questValue(q.kind), q.target);
    final of = q.kind == 'bmin' ? 10 : q.target, k = q.done ? 1.0 : (v / of).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        color: dark ? Colors.white.withValues(alpha: .07) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: dark ? null : const [BoxShadow(color: Color(0x141B4B91), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Row(children: [
        SizedBox(
          width: 50,
          height: 50,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: 50,
              height: 50,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: k),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                builder: (_, x, __) => CircularProgressIndicator(value: x, strokeWidth: 5, strokeCap: StrokeCap.round, color: c, backgroundColor: c.withValues(alpha: .18)),
              ),
            ),
            Icon(q.done ? Icons.check_rounded : _icon(q.kind), size: 25, color: c),
          ]),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(q.title(n), style: TextStyle(fontSize: 15.5, height: 1.4, fontWeight: FontWeight.w800, color: ink)),
            const SizedBox(height: 2),
            if (q.done)
              Text(tr(n, 'تەمام! خەلات هاتە وەرگرتن', 'Geschafft! Belohnung erhalten', 'Done! Reward received'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c))
            else
              Text(tr(n, 'خەلات: ${q.surprise ? 'دیاریەکا ڤەشارتی' : q.reward.label(n)}', 'Belohnung: ${q.surprise ? 'Überraschung' : q.reward.label(n)}', 'Reward: ${q.surprise ? 'a surprise' : q.reward.label(n)}'),
                  style: TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w700, color: soft)),
          ]),
        ),
        const SizedBox(width: 8),
        Image.asset(
            'assets/img/fx/${q.surprise && !q.done ? 'gift' : switch (q.reward.kind) {
                RewardKind.dinar => 'coin_s',
                RewardKind.freeze => 'freeze_cube',
                _ => q.reward.amount >= 3 ? 'boost_gold' : 'boost_blue',
              }}.webp',
            width: 34,
            height: 34),
      ]),
    );
  }
}
