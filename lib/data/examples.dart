import 'dart:convert';

import 'package:flutter/services.dart';

import '../models.dart';
import 'cast.dart';
import 'cloze_bank.dart';
import 'tr_fixes.dart';

/// ✨ رستەیەکا نموونە بۆ پەیڤەکێ
class Example {
  final String text, ku;
  const Example(this.text, this.ku);
}

final Map<String, List<Example>> _ex = {};

/// assets/examples.json — ژ content/examples/examples.txt
Future<void> loadExamples() async {
  try {
    final raw = jsonDecode(CastStore.text(await rootBundle.loadString('assets/examples.json'))) as Map<String, dynamic>;
    for (final e in (raw['items'] as Map<String, dynamic>).entries) {
      final l = e.value as List;
      _ex[e.key] = [for (var k = 0; k < l.length; k++) Example('${l[k]['de']}', TrFixes.apply('ex_${e.key}_$k', '${l[k]['ku']}'))];
    }
  } catch (_) {}
}

/// هەمی نموونەیێن پەیڤێ: یێن نڤیسی + رستەیێن جهێ ڤالا (ب بەرسڤ)
List<Example> examplesFor(WordConcept c, AppLanguage target) {
  final out = <Example>[];
  void add(String t, String ku) {
    if (t.trim().isEmpty || ku.trim().isEmpty || t == c.text(target)) return;
    if (out.any((e) => e.text == t)) return;
    out.add(Example(t, ku));
  }

  if (target == AppLanguage.german) {
    for (final e in _ex[c.id] ?? const <Example>[]) {
      add(e.text, e.ku);
    }
    if (c.cloze != null) add(clozeSpeech(c.cloze!), c.cloze!.ku);
  }
  final b = clozeForConcept(c.id, target);
  if (b != null) add(clozeSpeech(b.info), b.info.ku);
  return out;
}
