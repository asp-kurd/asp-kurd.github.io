import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../models.dart';
import '../services/progress_service.dart';
import '../services/sfx.dart';
import '../services/theme_service.dart';
import '../services/voice_service.dart';
import '../royal.dart';
import '../ui.dart';
import 'widgets/offline_sounds.dart';

/// ⚙️ رێکخستن: دەنگ، دەنگێ زەلال، پیتێن کال
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final p = ProgressService.instance;
  final v = VoiceService.instance;
  List<Map<String, String>> voices = [];
  bool loadingVoices = true;

  AppLanguage get ttsLang => p.targetLang.ttsCode != null ? p.targetLang : AppLanguage.german;

  @override
  void initState() {
    super.initState();
    _loadVoices();
  }

  Future<void> _loadVoices() async {
    await v.init();
    var list = await v.voicesFor(ttsLang);
    if (list.isEmpty) {
      // ل وێبێ دەنگ ب درەنگی بار دبن
      await Future.delayed(const Duration(milliseconds: 800));
      list = await v.voicesFor(ttsLang);
    }
    if (mounted) {
      setState(() {
        voices = list.take(15).toList();
        loadingVoices = false;
      });
    }
  }

  String get _sample => switch (ttsLang) {
        AppLanguage.english => 'Hello! How are you today?',
        _ => 'Hallo! Wie geht es dir heute?',
      };

  /// 🎙️ نموونەیەک ژ وانەیان کو دەنگێ AI هەی
  void _playAiSample() {
    for (final c in allConcepts) {
      final t = c.text(ttsLang);
      if (t.contains(' ') && v.hasAi(t, ttsLang)) {
        v.speakText(t, ttsLang);
        return;
      }
    }
    v.speakText(_sample, ttsLang);
  }

  /// 👨 دەنگێ زەلامی · 👩 دەنگێ ئافرەتی (دەنگێ AI یێ وانەیان)
  Widget _aiVoicePicker(AppLanguage n) {
    Widget opt(String g, String emoji, String label) {
      final sel = v.aiGender == g;
      final ok = v.hasGender(ttsLang, g);
      return Expanded(
        child: GestureDetector(
          onTap: () async {
            await v.setAiGender(g);
            setState(() {});
            _playAiSample();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: sel ? AppColors.accent.withValues(alpha: 0.15) : AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? AppColors.accent : AppColors.fg12, width: sel ? 2.5 : 1.5),
            ),
            child: Column(children: [
              EmojiPic(emoji, size: 41),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: sel ? AppColors.accent : AppColors.fg)),
              if (!ok)
                Text(tr(n, 'زوو دێ هێت', 'bald verfügbar', 'coming soon'), style: TextStyle(fontSize: 11, color: AppColors.fg54)),
            ]),
          ),
        ),
      );
    }

    return Row(children: [
      opt('m', '👨', tr(n, 'دەنگێ زەلامی', 'Männerstimme', 'Male voice')),
      const SizedBox(width: 10),
      opt('f', '👩', tr(n, 'دەنگێ ئافرەتی', 'Frauenstimme', 'Female voice')),
    ]);
  }

  /// 🌙 تاری · ☀️ رۆهن · 📱 وەکی مۆبایلێ · 🌹 سۆر · 🌸 پەمبەیی
  Widget _themePicker(AppLanguage n) {
    final tc = ThemeController.instance;
    Widget opt(String m, String emoji, String label) {
      final sel = tc.mode == m;
      return Expanded(
        child: GestureDetector(
          onTap: () async {
            await tc.setMode(m);
            if (mounted) setState(() {});
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: sel ? AppColors.accent.withValues(alpha: 0.18) : AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: sel ? AppColors.accent : AppColors.fg12, width: sel ? 2.5 : 1.5),
            ),
            child: Column(children: [
              EmojiPic(emoji, size: 34),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: sel ? AppColors.accent : AppColors.fg)),
            ]),
          ),
        ),
      );
    }

    return Column(children: [
      Row(children: [
        opt('dark', '🌙', tr(n, 'تاری', 'Dunkel', 'Dark')),
        opt('light', '☀️', tr(n, 'رۆهن', 'Hell', 'Light')),
        opt('system', '📱', tr(n, 'وەکی مۆبایلێ', 'Wie Gerät', 'System')),
      ]),
      const SizedBox(height: 8),
      Row(children: [
        opt('red', '🌹', tr(n, 'سۆر', 'Rot', 'Red')),
        opt('pink', '🌸', tr(n, 'پەمبەیی', 'Rosa', 'Pink')),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final n = p.nativeLang;
    return Directionality(
      textDirection: n.direction,
      child: Scaffold(
        appBar: AppBar(title: Text(tr(n, 'رێکخستن', 'Einstellungen', 'Settings'))),
        body: ListenableBuilder(
          listenable: p,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              _header(tr(n, 'رووکار', 'Design', 'Appearance')),
              _themePicker(n),
              const SizedBox(height: 18),
              _header(tr(n, 'دەنگ و شێوە', 'Ton & Aussehen', 'Sound & look')),
              _switch('🔊', tr(n, 'دەنگێن یاریێ', 'Spielgeräusche', 'Game sounds'),
                  tr(n, 'دەنگێ دروست و خەلەت د یاریان دا', 'Töne für richtig und falsch', 'Sounds for right and wrong'), p.gameSounds, (x) {
                p.setGameSounds(x);
                if (x) Sfx.correct();
              }),
              _switch('😄', tr(n, 'دەنگێن کەنی', 'Lustige Töne', 'Funny sounds'),
                  tr(n, 'جار جار دەنگەکێ کەنی پشتی خەلەتیێ', 'Ab und zu ein lustiger Ton nach einem Fehler',
                      'A funny sound now and then after a mistake'),
                  p.funnySounds, p.setFunnySounds),
              _switch('🦜', tr(n, 'پیکۆ د وانان دا', 'Piko in den Lektionen', 'Piko in lessons'),
                  tr(n, 'ئەگەر بگری، کاراکتەرێ تە یێ هەلبژارتی دێ هێت', 'Aus: deine gewählte Figur erscheint', 'Off: your chosen character appears'),
                  p.piko, p.setPiko),
              _switch('👁️', tr(n, 'پیتێن کال', 'Blasse Buchstaben', 'Pale letters'),
                  tr(n, 'د «پەیڤێ بنڤیسە» دا پەیڤ ب کالی دیار دبیت', 'Zeigt das Wort blass beim Tippen', 'Show the word pale while typing'),
                  p.paleLetters, p.setPaleLetters),
              const SizedBox(height: 18),
              _header(tr(n, '🎙️ دەنگێ مامۆستای', '🎙️ Stimme der Lektionen', '🎙️ Lesson voice')),
              _aiVoicePicker(n),
              const SizedBox(height: 6),
              Text(
                  tr(n, 'د دیالۆگان دا ئافرەت هەردەم ب دەنگێ ئافرەتی و زەلام ب دەنگێ زەلامی دئاخڤن.',
                      'In Dialogen sprechen Frauen immer mit Frauen- und Männer mit Männerstimme.',
                      'In dialogs, women always speak with a female voice and men with a male voice.'),
                  style: TextStyle(color: AppColors.fg54, fontSize: 13)),
              if (n == AppLanguage.badini) ...[
                const SizedBox(height: 12),
                _switch('🎙️', 'مامۆستا ب کوردی', '«دەستخۆش!» پشتی بەرسڤا دروست، و شرۆڤەکرنا وانان ب دەنگێ کوردی', v.kuOn, (x) async {
                  await v.setKu(x);
                  if (x) v.cheer('دەستخۆش!');
                  if (mounted) setState(() {});
                }),
              ],
              const SizedBox(height: 18),
              _header(tr(n, 'دەنگ ل سەر مۆبایلێ', 'Töne auf dem Handy', 'Sounds on your phone')),
              const OfflineSounds(),
              const SizedBox(height: 18),
              _header(tr(n, 'دەنگێ مۆبایلێ (ئەگەر دەنگێ AI نەبیت)', 'Gerätestimme (Ersatz)', 'Device voice (fallback)')),
              Text(
                  tr(n, 'لەزا دەنگی', 'Sprechtempo', 'Speaking speed'),
                  style: TextStyle(color: AppColors.fg70)),
              const SizedBox(height: 8),
              SegmentedButton<double>(
                segments: [
                  ButtonSegment(value: 0.32, label: Text(tr(n, '🐢 هێدی', '🐢 Langsam', '🐢 Slow'))),
                  ButtonSegment(value: 0.42, label: Text(tr(n, 'ئاسایی', 'Normal', 'Normal'))),
                  ButtonSegment(value: 0.52, label: Text(tr(n, '🐇 ب لەز', '🐇 Schnell', '🐇 Fast'))),
                ],
                selected: {_nearestRate(v.ttsRate)},
                onSelectionChanged: (s) async {
                  await v.setRate(s.first);
                  setState(() {});
                  v.speakText(_sample, ttsLang);
                },
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: Text('${ttsLang.flag}  ${tr(n, 'هەلبژارتنا دەنگی', 'Stimme wählen', 'Choose a voice')}',
                      style: TextStyle(color: AppColors.fg70)),
                ),
                TextButton.icon(
                  onPressed: () => v.speakText(_sample, ttsLang),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(tr(n, 'گوهداری بکە', 'Anhören', 'Listen')),
                ),
              ]),
              if (loadingVoices)
                const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
              else ...[
                _voiceTile(null, tr(n, '✨ ئۆتۆماتیک (باشترین دەنگ)', '✨ Automatisch (beste Stimme)', '✨ Automatic (best voice)'), ''),
                for (final x in voices) _voiceTile(x['name'], x['name'] ?? '', x['locale'] ?? ''),
                if (voices.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                        tr(n, 'ل سەر iPhone: رێکخستن ➔ Accessibility ➔ Spoken Content ➔ Voices ➔ German، دەنگەکێ «Enhanced» یان «Premium» دابەزینە.',
                            'iPhone: Einstellungen ➔ Bedienungshilfen ➔ Gesprochene Inhalte ➔ Stimmen ➔ Deutsch: eine „Premium“-Stimme laden.',
                            'iPhone: Settings ➔ Accessibility ➔ Spoken Content ➔ Voices ➔ German: download an Enhanced/Premium voice.'),
                        style: TextStyle(color: AppColors.fg54)),
                  ),
              ],
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                child: Text(
                    tr(n, '💡 بۆ دەنگەکێ هەرە زەلال ل iPhone: Settings ➔ Accessibility ➔ Spoken Content ➔ Voices ➔ German ➔ «Anna (Premium)» یان «Helena (Enhanced)» دابەزینە، پاشی ل ڤێرێ هەلبژێرە.',
                        '💡 Für die klarste Stimme auf dem iPhone eine Premium-/Enhanced-Stimme herunterladen und hier wählen.',
                        '💡 For the clearest voice on iPhone, download a Premium/Enhanced German voice in Spoken Content and pick it here.'),
                    style: TextStyle(color: AppColors.fg70, height: 1.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _nearestRate(double r) {
    const opts = [0.32, 0.42, 0.52];
    return opts.reduce((a, b) => (a - r).abs() <= (b - r).abs() ? a : b);
  }

  Widget _header(String t) => GoldHeading(t, padding: const EdgeInsets.only(top: 6, bottom: 12));

  Widget _switch(String emoji, String title, String sub, bool value, void Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
      child: SwitchListTile(
        secondary: EmojiPic(emoji, size: 34),
        title: Text(title, style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 17)),
        subtitle: Text(sub, style: TextStyle(color: AppColors.fg60)),
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _voiceTile(String? name, String title, String locale) {
    final current = v.preferredVoice(ttsLang);
    final selected = current == name;
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? AppColors.accent : Colors.transparent, width: 1.5),
      ),
      child: ListTile(
        leading: Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
            color: selected ? AppColors.accent : AppColors.fg38),
        title: Text(title, textDirection: name == null ? null : TextDirection.ltr),
        subtitle: locale.isEmpty ? null : Text(locale, textDirection: TextDirection.ltr, style: TextStyle(color: AppColors.fg54)),
        onTap: () async {
          await v.setPreferredVoice(ttsLang, name);
          setState(() {});
          v.speakText(_sample, ttsLang);
        },
      ),
    );
  }
}
