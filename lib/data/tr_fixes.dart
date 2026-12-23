import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../services/backend.dart';

/// ✅ پشکنینا وەرگێڕانێ: چاککرنێن ئەدمینی ل سەر سێرڤەری (content: trfix)
/// { id: [دەقێ چاککری یان '', ١ = هاتییە پەسەندکرن] }
class TrFixes {
  static Map<String, List<dynamic>> items = {};

  static Future<void> load({bool fresh = false}) async {
    try {
      final raw = await Backend.instance.contentOverride('trfix', fresh: fresh);
      if (raw == null) return;
      items = {
        for (final e in (jsonDecode(raw) as Map).entries)
          if (e.value is List) '${e.key}': e.value as List
      };
    } catch (_) {}
  }

  static String apply(String id, String ku) {
    final t = items[id];
    final v = t == null || t.isEmpty ? '' : '${t[0]}'.trim();
    return v.isEmpty ? ku : v;
  }

  static bool approved(String id) => (items[id]?.length ?? 0) > 1 && items[id]![1] == 1;

  static Future<String?> set(String id, String text, {required bool ok}) {
    items[id] = [text, ok ? 1 : 0];
    return Backend.instance.saveContent('trfix', items);
  }
}

/// دەقەکێ بۆ پشکنینێ
class TrItem {
  final String id, group, de, ku;
  final bool doubt;
  const TrItem(this.id, this.group, this.de, this.ku, this.doubt);
}

/// هەمی دەقێن کو Claude وەرگێڕاینە: کار (٦٠٤) + نموونە (٢٤٢)
Future<List<TrItem>> loadTrItems() async {
  final out = <TrItem>[];
  final j = jsonDecode(await rootBundle.loadString('assets/jobs.json')) as Map<String, dynamic>;
  for (final job in j['jobs'] as List) {
    for (final it in job['items'] as List) {
      out.add(TrItem('${it['id']}', '${job['ku']}', '${it['de']}', '${it['ku']}', it['q'] == 1));
    }
  }
  final e = jsonDecode(await rootBundle.loadString('assets/examples.json')) as Map<String, dynamic>;
  for (final x in (e['items'] as Map<String, dynamic>).entries) {
    final l = x.value as List;
    for (var k = 0; k < l.length; k++) {
      out.add(TrItem('ex_${x.key}_$k', 'نموونە', '${l[k]['de']}', '${l[k]['ku']}', false));
    }
  }
  return out;
}
