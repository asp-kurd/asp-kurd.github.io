import 'package:flutter/material.dart';

import 'jobs_screen.dart' show JobBadgesRow;
import 'chat_screen.dart';

import '../data/curriculum.dart';
import '../models.dart';
import '../services/app_settings.dart';
import '../services/progress_service.dart';
import '../services/voice_service.dart';
import '../services/backend.dart';
import '../royal.dart';
import '../ui.dart';
import 'account_screens.dart';
import 'character_screen.dart';
import 'widgets/mascot.dart';
import 'onboarding_screen.dart';
import 'settings_screen.dart';
import 'social_links.dart';
import 'path_view.dart' show FinishedSectionScreen;
import 'piko_wear_screen.dart';
import 'pro_screen.dart';
import 'widgets/piko_wear.dart';
import 'stats_section.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ProgressService.instance;
    final v = VoiceService.instance;
    final n = p.nativeLang;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (Backend.instance.registered) ...[
            ListenableBuilder(
              listenable: Backend.instance,
              builder: (_, __) {
                final nm = Backend.instance.name;
                // 👑 سەر: ناڤ ل ناڤەڕاستێ، کاراکتەر د بازنەکێ زێڕی دا
                return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  GestureDetector(
                    onTap: () => _editName(context),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Container(
                        width: 104,
                        height: 104,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(shape: BoxShape.circle, gradient: goldGrad, boxShadow: [BoxShadow(color: goldDeep.withValues(alpha: .5), blurRadius: 18, spreadRadius: -2)]),
                        child: CircleAvatar(backgroundColor: AppColors.chip, backgroundImage: MascotChar.forUser().img('base')),
                      ),
                      PositionedDirectional(
                        end: -4,
                        bottom: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF0A1430), border: Border.all(color: AppColors.gold, width: 1.8)),
                          child: const Icon(Icons.edit_rounded, size: 18, color: AppColors.gold),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(children: [
                      if (Pro.crown) const Padding(padding: EdgeInsets.only(bottom: 4), child: SuperChip(size: 14)) else const EmojiPic('👑', size: 34),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(nm, style: TextStyle(fontFamily: 'Sarchia', fontSize: 30, height: 1.25, fontWeight: FontWeight.bold, color: AppColors.fg)),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.goldText, width: 1.6),
                        ),
                        child: Text(aspHandle(nm), maxLines: 1, style: TextStyle(color: AppColors.goldText, fontWeight: FontWeight.w900, fontSize: 15.5)),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  Align(
                    alignment: Alignment.topCenter,
                    child: SettingsOrb(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
                  ),
                ]);
              },
            ),
            const SizedBox(height: 14),
            // 💬 پەیوەندی ب ئەدمینی (گفتوگۆیا راستەوخۆ)
            ListenableBuilder(
              listenable: Backend.instance,
              builder: (_, __) => GlowCard(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
                color: const Color(0xFF1C8CFF),
                color2: const Color(0xFF0B49D0),
                vivid: true,
                radius: 24,
                padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Badge(
                      isLabelVisible: Backend.instance.chatUnread > 0,
                      label: Text('${Backend.instance.chatUnread}'),
                      child: const AdminAvatar(size: 74),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('پەیوەندی ب ئەدمینی', style: TextStyle(color: Colors.white, fontSize: 19.5, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 2),
                        Text(
                          Backend.instance.chatUnread > 0
                              ? '${Backend.instance.chatUnread} بەرسڤێن نوو 📩'
                              : 'پرسیار یان پێشنیارەکا تە هەیە؟ راستەوخۆ بنڤیسە 🔒',
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 32),
                  ]),
              ),
            ),
            // 🔗 لینکێن ASP (Facebook، TikTok … — ئەدمین ددانیت)
            const SocialLinksRow(),
            const JobBadgesRow(), // 🏅 نیشانێن کاری
            const SizedBox(height: 12),
            RowCard(
              leading: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.accent, width: 2)),
                child: CircleAvatar(radius: 26, backgroundColor: AppColors.chip, backgroundImage: MascotChar.forUser().img('base')),
              ),
              title: 'کاراکتەرێ من: ${MascotChar.forUser().name}',
              subtitle: 'بگوهۆڕە',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CharacterPickerScreen())),
            ),
            const SizedBox(height: 12),
            RowCard(
              leading: Image.asset('assets/piko/wear/${PikoWear.current?.id ?? 'crown'}.webp', width: 54, height: 54, fit: BoxFit.contain),
              title: tr(n, 'جلکێن پیکۆی', 'Outfits für Piko', 'Piko’s outfits'),
              subtitle: tr(n, 'تاج، جەمەدانی، چاڤک …', 'Krone, Turban, Brille …', 'Crown, turban, shades …'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PikoWearScreen())),
            ),
            // 📚 بەشێن تەمامکری (ژ رێکێ هاتنە ڤێرێ)
            ListenableBuilder(
              listenable: ProgressService.instance,
              builder: (_, __) => Column(children: [
                for (final sec in ProgressService.instance.finishedSections)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: RowCard(
                      color: const Color(0xFF2FA84A),
                      leading: EmojiPic(switch (sec.n) { 0 => '🔤', 1 => '🌱', 2 => '🌿', _ => '🌳' }, size: 46),
                      title: sec.title(ProgressService.instance.nativeLang),
                      subtitle: 'تەمام بوو — دووبارە بکە و زێڕ بکە',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FinishedSectionScreen(sec))),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
            // 📬 نامە (ژ سەرێ مالێ هاتنە ڤێرێ)
            ListenableBuilder(
              listenable: Backend.instance,
              builder: (_, __) => RowCard(
                leading: Badge(
                  isLabelVisible: Backend.instance.unread > 0,
                  label: Text('${Backend.instance.unread}', style: const TextStyle(fontWeight: FontWeight.w900)),
                  child: const EmojiPic('📬', size: 46),
                ),
                title: 'نامەیێن من',
                subtitle: Backend.instance.unread > 0 ? '${Backend.instance.unread} نامەیێن نوو' : 'هەمی نامە ژ ASP',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InboxScreen())),
              ),
            ),
            const SizedBox(height: 12),
            // 🌍 زمانێن دی — زوو
            GlowCard(
              padding: const EdgeInsets.all(16),
              radius: 24,
              color: const Color(0xFF2FB344),
              color2: const Color(0xFF7ED321),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  EmojiPic('🌍', size: 48),
                  SizedBox(width: 10),
                  Expanded(child: Text('زمانێن دی ژی دێ زوو بەردەست بن!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                ]),
                const SizedBox(height: 6),
                Text('نوکە: 🇩🇪 ئەلمانی و 🇬🇧 ئینگلیزی. ل نێزیک: زمانێن دی ب هەمان رێک — ب کوردیا بادینی.',
                    style: TextStyle(color: AppColors.fg70, height: 1.5)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final l in const ['🇫🇷 Français', '🇹🇷 Türkçe', '🇸🇦 العربية', '🇪🇸 Español', '🇳🇱 Nederlands', '🇸🇪 Svenska'])
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.royal ? const Color(0xB3071632) : AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.royal ? const Color(0xFF2C5A8F) : AppColors.fg12, width: 1.3)),
                      child: Text('$l · زوو', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.fg)),
                    ),
                ]),
              ]),
            ),
            const SizedBox(height: 12),
            const AccountCard(),
            const SizedBox(height: 12),
            const NotifyCard(),
          ],
          if (!Backend.instance.registered)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SettingsOrb(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
            ),
          GoldHeading(tr(n, 'ئامار', 'Statistik', 'Statistics')),
          const StatsSection(),
          GoldHeading(tr(n, 'دەستکەفت', 'Erfolge', 'Achievements')),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: p.achievements
                .map((a) => Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: a.unlocked ? AppColors.gold.withValues(alpha: 0.15) : AppColors.card.withValues(alpha: .7),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: a.unlocked ? AppColors.gold : AppColors.fg12, width: 1.6),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Opacity(opacity: a.unlocked ? 1 : 0.25, child: EmojiPic(a.emoji, size: 36)),
                        const SizedBox(height: 6),
                        Text(tr(n, a.ku, a.de, a.en),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(fontSize: 12, color: a.unlocked ? AppColors.fg : AppColors.fg38)),
                      ]),
                    ))
                .toList(),
          ),
          GoldHeading(tr(n, 'ئارمانجا رۆژانە', 'Tagesziel', 'Daily goal')),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: p,
            builder: (_, __) => SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 20, label: Text('20')),
                ButtonSegment(value: 30, label: Text('30')),
                ButtonSegment(value: 50, label: Text('50')),
                ButtonSegment(value: 80, label: Text('80')),
              ],
              selected: {p.dailyGoal},
              onSelectionChanged: (s) => p.setDailyGoal(s.first),
            ),
          ),
          GoldHeading(tr(n, 'تۆمارێن دەنگێ من', 'Meine Aufnahmen', 'My recordings')),
          const SizedBox(height: 8),
          ...AppLanguage.values.map((l) {
            final c = v.countMyVoice(l, allConcepts); // تۆمار + کلۆن
            return ListTile(
              leading: Text(l.flag, style: const TextStyle(fontSize: 24)),
              title: Text(l.title),
              trailing: Text('$c / ${allConcepts.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
            );
          }),
          const SizedBox(height: 16),
          ListTile(
            tileColor: AppColors.card.withValues(alpha: .8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AppColors.fg12, width: 1.5)),
            leading: const Icon(Icons.translate_rounded),
            title: Text(tr(n, 'گوهۆڕینا زمانان', 'Sprachen ändern', 'Change languages')),
            subtitle: Text('${p.nativeLang.title} ➔ ${p.targetLang.title}'),
            onTap: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LanguageOnboardingScreen())),
          ),
          const SizedBox(height: 10),
          ListTile(
            tileColor: AppColors.card.withValues(alpha: .8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AppColors.fg12, width: 1.5)),
            leading: const Icon(Icons.restart_alt_rounded, color: AppColors.red),
            title: Text(tr(n, 'پێشکەفتنێ ژ نوو دەستپێبکە', 'Fortschritt zurücksetzen', 'Reset progress')),
            subtitle: Text(tr(n, 'تۆمارێن دەنگی ناهێنە ژێبرن', 'Aufnahmen bleiben erhalten', 'Recordings are kept')),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(tr(n, 'تو پشتڕاستی؟', 'Bist du sicher?', 'Are you sure?')),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('✕')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('✓')),
                  ],
                ),
              );
              if (ok == true) await p.resetAll();
            },
          ),
          const SizedBox(height: 26),
          // 🏷️ ڤێرژنا ئەپێ
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(20)),
              child: Text('asp 3', textDirection: TextDirection.ltr,
                  style: TextStyle(color: AppColors.fg60, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            ),
          ),
          const SizedBox(height: 18),
          // 🛡️ ئەدمین ل ڤێرێ نینە: تنێ ب لینکێ تایبەت (?admin=...) ڤەدبیت
        ],
      ),
    );
  }
}


/// ✍️ گوهۆڕینا ناڤی: دڤێت ٢ ناڤ بن
Future<void> _editName(BuildContext context) async {
  final c = TextEditingController(text: Backend.instance.name);
  String? err;
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('✏️ ناڤێ تە'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              controller: c,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setS(() => err = null),
              decoration: InputDecoration(errorText: err),
            ),
            const SizedBox(height: 8),
            Text('ل ئەپێ دێ وەکی «${aspHandle(c.text)}» دیار بیت.',
                style: TextStyle(fontSize: 12, color: AppColors.fg60)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('نە')),
            FilledButton(
              onPressed: () async {
                if (!fullNameOk(c.text)) {
                  setS(() => err = 'ناڤێ خۆ بنڤیسە');
                  return;
                }
                await Backend.instance.updateName(c.text);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('پاشەکەفت بکە'),
            ),
          ],
        ),
      ),
    ),
  );
}
