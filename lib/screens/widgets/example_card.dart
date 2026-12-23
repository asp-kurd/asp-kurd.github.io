import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../data/glossary.dart';
import '../../models.dart';
import '../../services/voice_service.dart';
import '../../ui.dart';
import 'tap_words.dart';

/// 🎤 رستەیەک کو پەیڤ ب پەیڤ رۆهن دبیت دەمێ دهێتە خواندن (وەکی کاریۆکێ)
/// [highlight]: پەیڤێن گرنگ (رەنگین) · هەر پەیڤەک دهێتە تبلکرن ➔ رامان
class KaraokeText extends StatefulWidget {
  final String text;
  final AppLanguage lang;
  final TextStyle style;
  final Set<String> highlight;
  final Color? color;
  final TextAlign align;
  final bool tappable;
  const KaraokeText(this.text,
      {super.key, required this.lang, required this.style, this.highlight = const {}, this.color, this.align = TextAlign.start, this.tappable = true});

  /// پەیڤا سەرەکی یا «der Tisch / Musik machen» ➔ {tisch} / {musik, machen}
  static Set<String> keysOf(String target) => {
        for (final m in Glossary.wordRe.allMatches(target))
          if (!const {'der', 'die', 'das', 'ein', 'eine', 'einen', 'the', 'a', 'an', 'to', 'um', 'am', 'in', 'im'}.contains(m.group(0)!.toLowerCase()))
            m.group(0)!.toLowerCase()
      };

  /// ئایا ئەڤ پەیڤە فۆرمەکا پەیڤا سەرەکی یە؟ (Tisch ⇄ Tische، kochen ⇄ koche)
  static bool matches(String w, Set<String> keys) {
    final a = w.toLowerCase();
    for (final k in keys) {
      if (a == k) return true;
      final n = k.length > 6 ? k.length - 3 : (k.length > 4 ? k.length - 2 : k.length);
      if (n >= 3 && a.length >= n && a.startsWith(k.substring(0, n)) && (a.length - k.length).abs() <= 3) return true;
    }
    return false;
  }

  @override
  State<KaraokeText> createState() => _KaraokeTextState();
}

class _KaraokeTextState extends State<KaraokeText> {
  final _rec = <GestureRecognizer>[];
  Timer? _t;
  int _on = -1; // پەیڤا نوکە دهێتە خواندن

  static String _n(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  void initState() {
    super.initState();
    VoiceService.instance.now.addListener(_sync);
  }

  @override
  void dispose() {
    VoiceService.instance.now.removeListener(_sync);
    _t?.cancel();
    _clear();
    super.dispose();
  }

  void _clear() {
    for (final r in _rec) {
      r.dispose();
    }
    _rec.clear();
  }

  void _sync() {
    final s = VoiceService.instance.now.value;
    _t?.cancel();
    if (s == null || _n(s.text) != _n(widget.text)) {
      if (_on != -1 && mounted) setState(() => _on = -1);
      return;
    }
    final ws = Glossary.wordRe.allMatches(widget.text).toList();
    // 🐢 پەیڤ ب پەیڤ: جهێ دروست دهێتە زانین
    if (s.offset != null) {
      final k = ws.indexWhere((m) => m.start <= s.offset! && s.offset! < m.end);
      if (k != _on && mounted) setState(() => _on = k);
      return;
    }
    // دەم ل دویف درێژیا پەیڤان دهێتە دابەشکرن (نێزیکی راستیێ یە)
    final w = [for (final m in ws) m.group(0)!.length + 2.0];
    final sum = w.fold<double>(0, (a, b) => a + b);
    if (sum == 0) return;
    const lead = 0.06, tail = 0.10; // بێدەنگیا سەر و دوماهیێ
    _t = Timer.periodic(const Duration(milliseconds: 40), (t) {
      final el = DateTime.now().difference(s.at).inMilliseconds / 1000 / s.seconds;
      if (!mounted || el >= 1) {
        t.cancel();
        if (mounted) setState(() => _on = -1);
        return;
      }
      final p = ((el - lead) / (1 - lead - tail)).clamp(0.0, 0.999) * sum;
      var acc = 0.0, k = 0;
      while (k < w.length - 1 && acc + w[k] < p) {
        acc += w[k++];
      }
      if (k != _on) setState(() => _on = k);
    });
  }

  @override
  Widget build(BuildContext context) {
    _clear();
    final c = widget.color ?? AppColors.accent;
    final base = widget.style.color ?? AppColors.fg;
    final spans = <InlineSpan>[];
    var last = 0, k = 0;
    for (final m in Glossary.wordRe.allMatches(widget.text)) {
      if (m.start > last) spans.add(TextSpan(text: widget.text.substring(last, m.start)));
      final w = m.group(0)!;
      final hot = KaraokeText.matches(w, widget.highlight);
      final on = k == _on;
      TapGestureRecognizer? r;
      final g = widget.tappable ? Glossary.lookup(w, widget.lang) : null;
      if (g != null) {
        r = TapGestureRecognizer()
          ..onTapUp = (d) => TapWords.showGloss(context, w, g, d.globalPosition, articles: widget.lang == AppLanguage.german);
        _rec.add(r);
      }
      spans.add(TextSpan(
        text: w,
        recognizer: r,
        // 🎤 یا هاتییە گۆتن رۆهن · یا نوکە رەنگین و هێل ل بن · یا مایی کال
        style: TextStyle(
          color: on ? c : (hot ? c : (_on >= 0 && k > _on ? base.withValues(alpha: 0.42) : null)),
          fontWeight: hot ? FontWeight.w900 : null,
          decoration: on ? TextDecoration.underline : null,
          decorationColor: c,
          decorationThickness: 2.4,
        ),
      ));
      last = m.end;
      k++;
    }
    if (last < widget.text.length) spans.add(TextSpan(text: widget.text.substring(last)));
    return Text.rich(TextSpan(children: spans), textDirection: widget.lang.direction, textAlign: widget.align, style: widget.style);
  }
}

/// ✨ کارتا نموونەیێ: دەنگ + رستە (پەیڤا گرنگ رەنگین) + وەرگێڕان — ل هەمی جهێن ئەپی ب ئێک شێوە
class ExampleCard extends StatelessWidget {
  final String text, meaning;
  final AppLanguage lang;
  final Set<String> highlight;
  final Color? color;
  final String? label; // «نموونە»
  final String emoji;
  final String? gender; // دەنگێ دیالۆگێ
  final bool slow, compact;
  final Widget? leading, trailing;
  const ExampleCard({
    super.key,
    required this.text,
    required this.meaning,
    this.lang = AppLanguage.german,
    this.highlight = const {},
    this.color,
    this.label,
    this.emoji = '',
    this.gender,
    this.slow = true,
    this.compact = false,
    this.leading,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.accent;
    final v = VoiceService.instance;
    void say([double r = 1]) => v.speakText(text, lang, rate: r, gender: gender);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Color.alphaBlend(c.withValues(alpha: AppColors.dark ? 0.09 : 0.06), AppColors.card),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.withValues(alpha: 0.30), width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: say,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, compact ? 10 : 12, 12, compact ? 10 : 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
                Column(mainAxisSize: MainAxisSize.min, children: [
                  _Speaker(text: text, color: c, onTap: say, size: compact ? 36 : 42),
                  if (slow && !compact) ...[
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => say(0.7),
                      child: const Padding(padding: EdgeInsets.all(3), child: EmojiPic('🐢', size: 24)),
                    ),
                  ],
                ]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (label != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(label!,
                            textDirection: TextDirection.rtl, style: TextStyle(fontSize: 12.5, color: c, fontWeight: FontWeight.w800)),
                      ),
                    KaraokeText(text,
                        lang: lang,
                        highlight: highlight,
                        color: c,
                        style: TextStyle(
                            fontSize: compact ? 17 : 19, fontWeight: FontWeight.w700, height: 1.4, color: AppColors.fg)),
                    if (meaning.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(meaning,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.start,
                          style: TextStyle(fontSize: compact ? 14.5 : 16, height: 1.55, color: AppColors.fg60, fontWeight: FontWeight.w600)),
                    ],
                  ]),
                ),
                if (emoji.isNotEmpty) ...[const SizedBox(width: 10), EmojiPic(emoji, size: 44)],
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// 🔊 دوگمەیا دەنگی کو دەمێ خواندنێ پێل ددەت
class _Speaker extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;
  final double size;
  const _Speaker({required this.text, required this.color, required this.onTap, required this.size});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<SpokenNow?>(
        valueListenable: VoiceService.instance.now,
        builder: (_, s, __) {
          final on = s != null && s.text == text;
          return SoundButton(onTap: onTap, size: size, color: color, icon: on ? Icons.graphic_eq_rounded : Icons.volume_up_rounded);
        },
      );
}
