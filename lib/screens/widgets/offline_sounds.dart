import 'dart:math';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/examples.dart';
import '../../data/path.dart';
import '../../models.dart';
import '../../services/app_settings.dart';
import '../../services/progress_service.dart';
import '../../services/sfx.dart';
import '../../services/voice_service.dart';
import '../../ui.dart';
import '../pro_screen.dart';
import 'combo.dart' show kuNum;

/// 📥 دەنگ ل سەر مۆبایلێ (Super ASP): دەنگێن بەشەکی هەمی پێکڤە دهێنە داگرتن.
/// (بێ Super ژی هەر دەنگەک کو تە جارەکێ گوه لێ بوویە، ل سەر مۆبایلێ دمینیت.)
class OfflineSounds extends StatefulWidget {
  const OfflineSounds({super.key});
  @override
  State<OfflineSounds> createState() => _OfflineSoundsState();
}

class _OfflineSoundsState extends State<OfflineSounds> {
  final p = ProgressService.instance, v = VoiceService.instance;
  final Map<int, Set<String>> files = {};
  Set<int> done = {};
  int? now;
  int got = 0, total = 0, bad = 0;
  bool stop = false;

  AppLanguage get n => p.nativeLang;
  String get _key => 'asp_off_${p.targetLang.code}_${v.aiGender}';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final d = (await SharedPreferences.getInstance()).getStringList(_key) ?? const [];
    await v.init();
    for (final s in pathSections) {
      if (s.stages.isEmpty) continue;
      files[s.n] = v.filesFor([
        for (final st in s.stages)
          for (final l in st.lessons)
            for (final c in l.concepts) ...[c.text(p.targetLang), for (final e in examplesFor(c, p.targetLang).take(2)) e.text],
      ], p.targetLang);
    }
    if (mounted) setState(() => done = {for (final x in d) int.tryParse(x) ?? -1});
  }

  @override
  void dispose() {
    stop = true;
    super.dispose();
  }

  Future<void> _get(int s) async {
    if (!proGate(context, Pro.open) || now != null) return;
    final l = files[s]!.toList();
    setState(() {
      now = s;
      got = 0;
      bad = 0;
      total = l.length;
      stop = false;
    });
    var i = 0;
    Future<void> worker() async {
      while (i < l.length && !stop && bad < 12) {
        final ok = await v.keep(l[i++]);
        if (!mounted) return;
        ok ? got++ : bad++;
        if (got % 5 == 0 || got + bad == total) setState(() {});
      }
    }

    await Future.wait([for (var k = 0; k < 5; k++) worker()]);
    if (!mounted) return;
    if (got >= total * .98) {
      done.add(s);
      await (await SharedPreferences.getInstance()).setStringList(_key, [for (final x in done) '$x']);
      Sfx.star();
    } else if (!stop) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr(n, 'ئینتەرنێت لاوازە. پاشی تاقی بکە، یێن هاتینە داگرتن دمینن.', 'Schwaches Internet. Versuch es später, das Geladene bleibt.', 'Weak connection. Try later, what is loaded stays.'))));
    }
    if (mounted) setState(() => now = null);
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || files.isEmpty) return const SizedBox.shrink();
    String d(int x) => n == AppLanguage.badini ? kuNum(x) : '$x';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(
          tr(n, 'هەر دەنگەک کو تە گوه لێ بووی ل سەر مۆبایلێ دمینیت. ل ڤێرێ دشێی دەنگێن بەشەکی هەمی پێکڤە داگری و بێ ئینتەرنێت بخوینی.',
              'Jeder gehörte Ton bleibt auf dem Handy. Hier lädst du alle Töne eines Abschnitts und lernst ohne Internet.', 'Every sound you hear stays on your phone. Here you can load all sounds of a section and learn offline.'),
          style: TextStyle(fontSize: 13.5, height: 1.6, color: AppColors.fg60)),
      const SizedBox(height: 10),
      for (final s in pathSections)
        if ((files[s.n]?.length ?? 0) > 0)
          Container(
            margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.title(n), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.fg)),
                  Text('${d(files[s.n]!.length)} ${tr(n, 'دەنگ', 'Töne', 'sounds')} · ${d(max(1, (files[s.n]!.length * 13.5 / 1024).round()))} MB', style: TextStyle(fontSize: 13, color: AppColors.fg60)),
                  if (now == s.n) ...[
                    const SizedBox(height: 7),
                    ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: total == 0 ? 0 : got / total, minHeight: 8, color: AppColors.green, backgroundColor: AppColors.fg10)),
                  ],
                ]),
              ),
              const SizedBox(width: 10),
              if (now == s.n)
                IconButton(onPressed: () => setState(() => stop = true), icon: const Icon(Icons.stop_circle_rounded, size: 32, color: AppColors.red))
              else if (done.contains(s.n))
                const Padding(padding: EdgeInsets.all(9), child: Icon(Icons.offline_pin_rounded, size: 31, color: AppColors.green))
              else if (!Pro.open)
                InkWell(onTap: () => proGate(context, false), child: const Padding(padding: EdgeInsets.all(8), child: ProBadge()))
              else
                IconButton(onPressed: now != null ? null : () => _get(s.n), icon: Icon(Icons.download_for_offline_rounded, size: 33, color: now != null ? AppColors.fg24 : AppColors.accent)),
            ]),
          ),
    ]);
  }
}
