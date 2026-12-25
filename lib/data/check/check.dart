import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../kurs.dart';
import 'base.dart';
import 'de_rules.dart' as de;
import 'en_rules.dart' as en;

export 'base.dart' show Finding;

/// ✉️ راستکرنا نڤیسینێ یا ئۆتۆماتیک. داتا (پەیڤستان) تنێ دەمێ پێدڤی بیت دهێنە بارکرن.
class WriteCheck {
  WriteCheck._();
  static de.GermanCheck? _de;
  static en.EnglishCheck? _en;

  static bool ready(bool german) => german ? _de != null : _en != null;

  static Future<void> load(bool german) async {
    if (ready(german)) return;
    final j = jsonDecode(await rootBundle.loadString('assets/check/${german ? 'de' : 'en'}.json', cache: false)) as Map<String, dynamic>;
    german ? _de = de.GermanCheck(j) : _en = en.EnglishCheck(j);
  }

  static List<Finding> text(String t, {required bool german, bool mail = true, bool? uk}) {
    try {
      return german ? _de!.check(t, mail: mail) : _en!.check(t, mail: mail, uk: uk);
    } on RangeError {
      return const []; // چ جاران شاشێ نە ڕاوەستینیت
    }
  }

  static bool _greets(String t, bool german) => (german ? de.HI : en.HI).hasMatch(t);
  static bool _closes(String t, bool german) => (german ? de.BYE : en.BYE).hasMatch(t);

  static final _formal = RegExp(r'geehrte|^dear (sir|mr|ms|mrs)', caseSensitive: false);
  static final _when = RegExp(
      r'\d|uhr|heute|morgen|abend|montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag|wochenende|januar|februar|märz|april|mai|juni|juli|august|september|oktober|november|dezember|woche|today|tomorrow|tonight|morning|evening|night|day\b|weekend|january|february|march|may|june|july|october|december|week|month|year|monat|jahr',
      caseSensitive: false);
  static final _why = RegExp(r'\b(weil|denn|deshalb|damit|wegen|because|since|so that|that.s why|to)\b', caseSensitive: false);

  static const _stop = 160;
  static Set<String> _stems(String s, Lex lex) => {
        for (final t in tokens(s))
          if (t.w && t.t.length >= 4 && lex.at(t.t.toLowerCase()) > _stop && lex.at(cap(t.t.toLowerCase())) > _stop)
            t.t.toLowerCase().replaceAll(RegExp('^(ge|be|ver)'), '').slice(0, 5),
      };

  /// کیژ خال د ئیمەیلێ دا هەنە؟ (ل دویڤ پەیڤێن خالێ و نموونەیێ)
  static List<bool> points(KursMail m, String text, {required bool german}) {
    final lex = german ? _de!.lex : _en!.lex;
    final mine = _stems(text, lex);
    return [
      for (final (k, p) in m.points.indexed)
        () {
          final q = p.$1.toLowerCase();
          if (RegExp(r'^(wann|when|what time|um wie)|\b(uhrzeit|datum|date|time|termin)\b').hasMatch(q) && _when.hasMatch(text)) return true;
          if (RegExp(r'^(wie viel|how many|how much|how long|wie lange)').hasMatch(q) && RegExp(r'\d|zwei|drei|vier|fünf|two|three|four|five').hasMatch(text)) return true;
          if (RegExp(r'^(warum|why|grund|reason)').hasMatch(q) && _why.hasMatch(text)) return true;
          final want = {..._stems(p.$1, lex), for (final b in m.body) if (b.$1 == k + 1) ..._stems(b.$2, lex)};
          return want.any(mine.contains);
        }(),
    ];
  }

  /// هەمی تێبینیێن ئیمەیلەکێ: زمان + شێوێ ئیمەیلێ + خال + درێژی
  static List<Finding> review(KursMail m, String text, {required bool german, required int target, bool? uk, bool ku = true}) {
    final mail = m.bye.isNotEmpty;
    final r = [...WriteCheck.text(text, german: german, mail: mail, uk: uk)];
    if (mail) {
      final hi = _greets(text.trimLeft().split('\n').first, german), bye = text.trimRight().split('\n').skip(1).any((l) => _closes(l, german));
      if (!hi) r.insert(0, Finding('nohi', -1, -1, m.hi, false, const []));
      if (!bye) {
        r.removeWhere((f) => f.k == 'sign');
        r.add(Finding('nobye', -1, -1, m.bye, false, const []));
      }
      if (german && hi && _formal.hasMatch(m.hi) && !_formal.hasMatch(text.trimLeft())) r.add(Finding('hiformal', -1, -1, m.hi, true, const []));
    }
    for (final (k, ok) in points(m, text, german: german).indexed) {
      if (!ok) r.add(Finding('point', -1, -1, null, true, [ku ? m.points[k].$2 : m.points[k].$1, '${k + 1}']));
    }
    final n = text.trim().isEmpty ? 0 : text.trim().split(RegExp(r'\s+')).length;
    if (n < (target * .8).round()) r.add(Finding('short', -1, -1, null, true, ['$n', '$target']));
    return r;
  }

  /// راستکرنەکێ د تێکستی دا دادنێت
  static String apply(String t, Finding f) {
    final fix = f.fix;
    if (fix == null) return t;
    if (f.k == 'nohi') return '$fix\n${t.trimLeft()}';
    if (f.k == 'nobye') return '${t.trimRight()}\n$fix\n';
    if (f.s < 0 || f.e > t.length) return t;
    var e = f.e;
    if (fix.isEmpty && t.slice(e, e + 1) == ' ') e++;
    return t.replaceRange(f.s, e, fix);
  }

  /// هەمی راستکرن پێکڤە (چەند گەڕان، چونکی راستکرنەک دشێت یا دی دیار بکەت)
  static String fixAll(String t, List<Finding> Function(String) check) {
    for (var k = 0; k < 10; k++) {
      final f = [for (final x in check(t)) if (x.fix != null && x.s >= 0) x]..sort((a, b) => b.s - a.s);
      if (f.isEmpty) return t;
      final before = t;
      for (final x in f) {
        t = apply(t, x);
      }
      if (t == before) return t;
    }
    return t;
  }
}
