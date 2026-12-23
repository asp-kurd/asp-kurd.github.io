import 'dart:convert';

import 'package:flutter/services.dart';

import '../models.dart';
import 'cast.dart';
import 'cloze_bank.dart';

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
      _ex[e.key] = [for (final x in e.value as List) Example('${x['de']}', '${x['ku']}')];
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
