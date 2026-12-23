import 'package:flutter/material.dart';

/// ١. زمانێن ئەپی
enum AppLanguage {
  badini('کوردی (بادینی)', '☀️', TextDirection.rtl, 'ku', null),
  german('Deutsch (ئەلمانی)', '🇩🇪', TextDirection.ltr, 'de', 'de-DE'),
  english('English (ئینگلیزی)', '🇬🇧', TextDirection.ltr, 'en', 'en-US');

  final String title;
  final String flag;
  final TextDirection direction;
  final String code;

  /// کۆدێ TTS. بۆ بادینی TTS نینە، لەوما دەنگێ تە یێ تۆمارکری سەرەکییە.
  final String? ttsCode;

  const AppLanguage(this.title, this.flag, this.direction, this.code, this.ttsCode);

  static AppLanguage fromCode(String? code, AppLanguage fallback) =>
      AppLanguage.values.firstWhere((l) => l.code == code, orElse: () => fallback);
}

/// ٢. پەیڤ / رستە ب هەرسێ زمانان
class WordConcept {
  final String id;
  final String ku, kuLat; // بادینی + خوێندنا لاتینی
  final String de, deHint; // ئەلمانی + خوێندن ب کوردی / تێبینیا رێزمانێ
  final String en, enHint; // ئینگلیزی + خوێندن ب کوردی
  final String emoji; // وێنەیێ پەیڤێ (ئیمۆجی)
  final LetterInfo? letter; // تنێ بۆ قۆناغێن ئەلفوبێ
  final ClozeInfo? cloze; // رستەکا نموونە بۆ پڕکرنا جهێ ڤالا (ئەلمانی)

  const WordConcept(
    this.id, {
    this.emoji = '',
    this.letter,
    this.cloze,
    required this.ku,
    required this.kuLat,
    required this.de,
    required this.deHint,
    required this.en,
    required this.enHint,
  });

  String text(AppLanguage l) => switch (l) {
        AppLanguage.badini => ku,
        AppLanguage.german => de,
        AppLanguage.english => en,
      };

  /// وێنە بۆ یاریان؛ ئەگەر نەبیت 💬
  String get pic => emoji.isEmpty ? '💬' : emoji;

  String hint(AppLanguage l) => switch (l) {
        AppLanguage.badini => kuLat,
        AppLanguage.german => deHint,
        AppLanguage.english => enHint,
      };
}

/// 📝 رستەکا ب جهەکێ ڤالا: «Ich esse einen ___.» ➔ Apfel
class ClozeInfo {
  final String sentence; // ب ___
  final String answer; // «stehe … auf» بۆ دوو جهێن ڤالا
  final List<String> distractors;
  final String ku; // وەرگێڕانا رستێ
  const ClozeInfo(this.sentence, this.answer, this.distractors, this.ku);

  /// رستا تەمام ب بەرسڤەکێ
  String filled(String option) {
    var s = sentence;
    for (final part in option.split(' … ')) {
      s = s.replaceFirst('___', part);
    }
    return s;
  }
}

/// 🔤 زانیاریێن پیتەکێ: ناڤ، دەنگ، پەیڤا نموونە
class LetterInfo {
  final String upper, lower, name, sound, word, read;
  const LetterInfo({required this.upper, required this.lower, required this.name, required this.sound, required this.word, required this.read});
}

/// ٣. پێنگاڤ (Unit)
class LessonUnit {
  final String id;
  final String titleKu, titleDe, titleEn;
  final IconData icon;
  final Color color;
  final List<WordConcept> concepts;
  final int section; // 1, 2, 3 ...
  final GrammarCard? grammar; // کارتا رێزمانێ بەری وانێ
  final String? only; // تنێ بۆ ئەڤی زمانی (de / en / ku)؛ null = بۆ هەمییان

  const LessonUnit({
    this.section = 1,
    this.grammar,
    this.only,
    required this.id,
    required this.titleKu,
    required this.titleDe,
    required this.titleEn,
    required this.icon,
    required this.color,
    required this.concepts,
  });

  String title(AppLanguage l) => switch (l) {
        AppLanguage.badini => titleKu,
        AppLanguage.german => titleDe,
        AppLanguage.english => titleEn,
      };

  bool get isAlphabet => concepts.any((c) => c.letter != null);

  /// کۆپیەک ب ژمارا قۆناغێ ل پێشیێ
  LessonUnit numbered(int n) {
    const ku = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    final kn = n.toString().split('').map((d) => ku[int.parse(d)]).join();
    return LessonUnit(
      id: id,
      section: section,
      grammar: grammar,
      only: only,
      icon: icon,
      color: color,
      concepts: concepts,
      titleKu: 'قۆناغا $kn: $titleKu',
      titleDe: 'Einheit $n: $titleDe',
      titleEn: 'Unit $n: $titleEn',
    );
  }
}

/// کارتا رێزمانێ
class GrammarCard {
  final String titleKu, titleDe;
  final List<String> lines;
  final List<List<String>>? table;
  const GrammarCard({required this.titleKu, required this.titleDe, required this.lines, this.table});
}

/// دیالۆگ
class DialogLine {
  final String id, who, de, ku;
  const DialogLine(this.id, this.who, this.de, this.ku);
}

/// زانیاریێن وانەیەکا پەرتووکێ (Lektion)
class LektionInfo {
  final int n;
  final String titleKu, titleDe, titleEn;
  final Color color;
  final String dialogTitleKu;
  final List<DialogLine> dialog;
  const LektionInfo({
    required this.n,
    required this.titleKu,
    required this.titleDe,
    required this.titleEn,
    required this.color,
    required this.dialogTitleKu,
    required this.dialog,
  });

  /// section د curriculum.json دا: Lektion n = section n + 1
  int get section => n + 1;
}

/// ٤. جۆرێن ڕاهێنانان
enum ExerciseType {
  translate, // زمانێ دایکێ ➔ زمانێ فێربوونێ
  reverse, // زمانێ فێربوونێ ➔ زمانێ دایکێ
  listen, // گوهداری بکە و رامانێ هەلبژێرە
  speak, // ب دەنگێ خۆ بێژە و بەراورد بکە
  match, // جووتکرنا پەیڤان (٤ جووت)
  wordBank, // ئاڤاکرنا رستێ ژ پارچەیان
  pickPicture, // وێنەیێ دروست هەلبژێرە (٢–٦ وێنە)
  trueFalse, // ئەڤە دروستە یان نە؟
  cloze, // 📝 جهێ ڤالا د رستێ دا پڕ بکە
  write, // ✍️ ب کیبۆردێ بنڤیسە (نڤیسین پیت ب پیت دهێتە پشکنین)
  article, // 🎨 der / die / das هەلبژێرە
  spell, // 🔤 پەیڤێ ژ پیتان چێکە
  dictation, // 🎧✍️ گوهداری بکە و بنڤیسە
  listenBank, // 🎧🧩 گوهداری بکە و رستێ ئاڤا بکە
  listenPic, // 🎧🖼️ گوهداری بکە و وێنەیی هەلبژێرە
  audioPick, // 🔊 کیژ دەنگ ڤێ رامانێ ددەت؟
  reply, // 💬 بەرسڤا گونجای د دیالۆگێ دا
  intro, // ✨ پەیڤەکا نوو: وێنە + دەنگ + نموونە (بەری پرسیاران، بێ پلە)
}

class Exercise {
  final WordConcept concept;
  final ExerciseType type;

  /// بۆ match: هەمی پەیڤێن جووتکرنێ
  final List<WordConcept> group;

  /// بۆ cloze: رستەکا تایبەت ژ «بانکا رستەیان» (null = یا پەیڤێ ب خۆ)
  final ClozeInfo? cloze;

  /// ✨ رستەیەکا نموونە ل جهێ پەیڤێ (بۆ ئاڤاکرنا رستێ): (رستە، رامان)
  final (String, String)? say;
  const Exercise(this.concept, this.type, {this.group = const [], this.cloze, this.say});

  String text(AppLanguage l) => say?.$1 ?? concept.text(l);
  String meaning(AppLanguage l) => say?.$2 ?? concept.text(l);
}

/// خەلات / دەستکەفت
class Achievement {
  final String id;
  final String emoji;
  final String ku, de, en;
  final bool unlocked;
  const Achievement(this.id, this.emoji, this.ku, this.de, this.en, this.unlocked);
}
