import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../services/backend.dart';
import '../services/progress_service.dart';
import '../services/social_service.dart';
import '../ui.dart';

/// 🎆 پیرۆزباهیا سالا نوو: ژ ٣١ی ١٢ هەتا ٧ی ١، و لینک بۆ هەڤالان
class NewYearCard extends StatefulWidget {
  const NewYearCard({super.key});

  /// سالا نوو (null = نە دەمێ وێ یە). [now] بۆ تاقیکرنێ
  static int? year([DateTime? now]) {
    if (Uri.base.queryParameters['ny'] == '1') return 2027;
    final d = now ?? DateTime.now();
    if (d.month == 12 && d.day == 31) return d.year + 1;
    if (d.month == 1 && d.day <= 7) return d.year;
    return null;
  }

  @override
  State<NewYearCard> createState() => _NewYearCardState();
}

class _NewYearCardState extends State<NewYearCard> {
  @override
  Widget build(BuildContext context) {
    final y = NewYearCard.year();
    final b = Backend.instance;
    if (y == null || b.flag('ny_$y')) return const SizedBox.shrink();
    final n = ProgressService.instance.nativeLang;
    final ku = '$y'.split('').map((c) => '٠١٢٣٤٥٦٧٨٩'[int.parse(c)]).join();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF4A1E9E), Color(0xFF1B2F8F), Color(0xFF0A1A4A)]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD34D), width: 2),
        boxShadow: [BoxShadow(color: const Color(0xFFFFC72E).withValues(alpha: .28), blurRadius: 18)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const EmojiPic('🎆', size: 46),
          Expanded(
            child: Text(n == AppLanguage.badini ? ku : '$y',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 44, height: 1.25, fontWeight: FontWeight.w900, color: Color(0xFFFFD95A), shadows: [Shadow(color: Color(0x88000000), blurRadius: 8, offset: Offset(0, 3))])),
          ),
          IconButton(
            tooltip: tr(n, 'داخستن', 'Schließen', 'Close'),
            onPressed: () {
              b.setFlag('ny_$y');
              setState(() {});
            },
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
          ),
        ]),
        Text(tr(n, 'سالا نوو ل تە پیرۆز بیت!', 'Frohes neues Jahr!', 'Happy New Year!'),
            textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Sarchia', fontSize: 23, height: 1.5, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        Text(
            tr(n, 'ئەڤ سالە دێ پێکڤە زمانەکێ نوو فێر بین. هەڤالێن خۆ ژی داخواز بکە!', 'Dieses Jahr lernen wir zusammen eine neue Sprache. Lade deine Freunde ein!',
                'This year we learn a new language together. Invite your friends!'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.7, color: Color(0xE6FFFFFF))),
        const SizedBox(height: 14),
        BigButton(
          label: tr(n, 'بۆ هەڤالان بهنێرە', 'Freunden schicken', 'Send to friends'),
          icon: Icons.ios_share_rounded,
          color: const Color(0xFFE9A21B),
          onPressed: () {
            final s = SocialService.instance;
            final link = s.available == true && (s.code ?? '').isNotEmpty ? s.friendLink : SocialService.site;
            Share.share(tr(n, '🎆 سالا نوو ل تە پیرۆز بیت!\nوەرە دا پێکڤە ئەلمانی و ئینگلیزی ب کوردی فێر ببین:\n$link', '🎆 Frohes neues Jahr!\nLerne mit mir Deutsch und Englisch auf Kurdisch:\n$link',
                '🎆 Happy New Year!\nLearn German and English in Kurdish with me:\n$link'));
          },
        ),
      ]),
    );
  }
}
