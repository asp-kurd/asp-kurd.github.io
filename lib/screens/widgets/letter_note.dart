import 'package:flutter/material.dart';

import '../../models.dart';
import '../../ui.dart';

/// 💡 د وانەیێن پیتان دا: «B wie Ball» ➔ wie = وەکی (دا فێرخواز بزانیت پەیڤا ناڤەڕاستێ چیە)
class LetterNote extends StatelessWidget {
  final AppLanguage target;
  const LetterNote(this.target, {super.key});

  @override
  Widget build(BuildContext context) {
    final de = target == AppLanguage.german;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.goldText.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.goldText.withValues(alpha: 0.45), width: 1.4),
        ),
        child: Text.rich(
          TextSpan(children: [
            const TextSpan(text: '💡 '),
            TextSpan(text: '\u2066${de ? 'wie' : 'is for'}\u2069', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldText)),
            const TextSpan(text: ' ئانکو '),
            TextSpan(text: '«وەکی»', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.goldText)),
          ]),
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16.5, height: 1.5, color: AppColors.fg),
        ),
      ),
    );
  }
}
