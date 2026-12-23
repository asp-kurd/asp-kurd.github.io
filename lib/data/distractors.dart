import 'dart:math';

import '../models.dart';
import 'curriculum.dart';

/// 🎯 هەلبژارتنێن خەلەت یێن زیرەک: ژ هەمان جۆر (ناڤ/رستە/کار)، هەمان بابەت و هەمان درێژی —
/// دا فێرخواز بەرسڤێ ب «شێوێ وێ» نەزانیت، بەلکو ب رامانێ.
enum WordKind { noun, sentence, phrase, word, letter }

WordKind kindOf(WordConcept c, AppLanguage target) {
  if (c.letter != null) return WordKind.letter;
  final t = c.text(target).trim();
  final n = t.split(RegExp(r'\s+')).length;
  if (RegExp(r'[.?!]$').hasMatch(t) && n >= 2) return WordKind.sentence;
  if (RegExp(r'^(der|die|das|the|a|an)\s+\S+$', caseSensitive: false).hasMatch(t)) return WordKind.noun;
  return n == 1 ? WordKind.word : WordKind.phrase;
}

String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'\([^)]*\)|[.,!?؟،؛:«»"„“]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

/// رامانێن پەیڤەکێ («مام / خال» ➔ {مام, خال})
Set<String> _senses(String s) => {for (final p in s.split(RegExp(r'[/=–]'))) if (_norm(p).isNotEmpty) _norm(p)};

/// ئایا هەردوو ئێک رامان هەنە؟ (نابیت وەکی «خەلەت» بهێنە نیشاندان)
bool sameMeaning(WordConcept a, WordConcept b, AppLanguage target, AppLanguage native) =>
    a.id == b.id ||
    _senses(a.text(native)).intersection(_senses(b.text(native))).isNotEmpty ||
    _senses(a.text(target)).intersection(_senses(b.text(target))).isNotEmpty;

/// [n] پەیڤێن خەلەت بۆ [c] — باشترین ل پێشیێ، ب هندەک هەڕەمەکی
List<WordConcept> smartDistractors(WordConcept c, int n, AppLanguage target, AppLanguage native,
    {Random? rng, Iterable<WordConcept> prefer = const []}) {
  final r = rng ?? Random();
  final kind = kindOf(c, target);
  final home = unitOfConcept(c.id);
  final near = home == null ? const <String>{} : {for (final x in home.concepts) x.id};
  final pref = {for (final x in prefer) x.id};
  final sameSection = home == null
      ? const <String>{}
      : {for (final u in appCurriculum.where((u) => u.section == home.section)) for (final x in u.concepts) x.id};
  final text = c.text(target), nat = c.text(native);
  final words = _norm(text).split(' ').toSet();
  final art = RegExp(r'^(der|die|das) ').firstMatch(text)?.group(1);
  // کۆتاییا رستێ (؟ / . / !) — پرسیار دگەل پرسیارێ
  final end = text.isEmpty ? '' : text[text.length - 1];

  final scored = <(WordConcept, double)>[];
  for (final x in {...prefer, ...allConcepts}) {
    if (x.letter != null && c.letter == null) continue;
    if (sameMeaning(c, x, target, native)) continue;
    final xt = x.text(target);
    if (xt.trim().isEmpty || x.text(native).trim().isEmpty) continue;
    var s = r.nextDouble() * 1.6;
    final k = kindOf(x, target);
    if (k == kind) {
      s += 5;
    } else if ({k, kind}.containsAll({WordKind.phrase, WordKind.sentence}) || {k, kind}.containsAll({WordKind.word, WordKind.phrase})) {
      s += 1.5;
    }
    if (near.contains(x.id)) {
      s += 2.4;
    } else if (sameSection.contains(x.id)) {
      s += 1.5;
    }
    if (pref.contains(x.id)) s += 0.6;
    if (art != null && xt.startsWith('$art ')) s += 0.5;
    if (kind == WordKind.sentence && end.isNotEmpty && xt.endsWith(end)) s += 1.0;
    if (kind == WordKind.sentence || kind == WordKind.phrase) {
      final o = _norm(xt).split(' ').toSet().intersection(words).length;
      s += min(o, 3) * 0.7;
    }
    s -= min((xt.length - text.length).abs() / 9, 2.0);
    s -= min((x.text(native).length - nat.length).abs() / 14, 1.5);
    scored.add((x, s));
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  final out = <WordConcept>[];
  for (final (x, _) in scored) {
    if (out.length >= n) break;
    if (out.any((y) => sameMeaning(x, y, target, native))) continue;
    out.add(x);
  }
  return out;
}

/// 🧩 پەیڤێن زێدە بۆ ئاڤاکرنا رستێ: ژ هەمان بابەتی، بێ خالبەندی و بێ پیتێن تاک
List<String> bankDistractors(WordConcept c, Set<String> correct, int n, AppLanguage target, Random r) {
  final low = {for (final w in correct) w.toLowerCase()};
  final home = unitOfConcept(c.id);
  List<String> wordsOf(Iterable<WordConcept> cs) => {
        for (final x in cs)
          if (x.letter == null)
            for (final w in x.text(target).split(RegExp(r'\s+')))
              if (RegExp(r'^[A-Za-zÄÖÜäöüß]{2,}$').hasMatch(cleanTile(w)) && !low.contains(cleanTile(w).toLowerCase())) cleanTile(w)
      }.toList()
        ..shuffle(r);
  // پێشی پەیڤێن وەکهەڤ (gehe ⇄ gehst): سەرێ وان ئێکە
  final near = wordsOf(home?.concepts ?? const []);
  final all = near.length >= n + 2 ? near : [...near, ...wordsOf(allConcepts).where((w) => !near.contains(w)).take(20)];
  bool alike(String w) => low.any((k) => k.length >= 3 && w.length >= 3 && k.substring(0, 3) == w.toLowerCase().substring(0, 3));
  final a = wordsOf(allConcepts).where(alike).take(1).toList();
  return {...a, ...all}.take(n).toList();
}

/// «Kino.» ➔ «Kino» (خالا دوماهیێ جهێ پەیڤێ ئاشکرا نەکەت)
String cleanTile(String w) => w.replaceAll(RegExp(r'^[„“"«(]+|[.,!?;:“”"»)]+$'), '');
