import 'dart:convert';

import 'package:flutter/services.dart';

import '../models.dart';
import 'cast.dart';

/// 💬 «بەرسڤا گونجای هەلبژێرە»: پرسیارەک د دیالۆگێ دا + بەرسڤا دروست + ٢ خەلەت
class ReplyItem {
  final String unitId, question, answer, questionKu, answerKu;
  final List<String> wrong;
  const ReplyItem(this.unitId, this.question, this.answer, this.wrong, this.questionKu, this.answerKu);
}

final Map<String, Map<String, dynamic>> _items = {};

/// assets/replies.json — ژ content/replies/replies.txt
Future<void> loadReplies() async {
  try {
    final raw = jsonDecode(CastStore.text(await rootBundle.loadString('assets/replies.json'))) as Map<String, dynamic>;
    _items
      ..clear()
      ..addAll({for (final e in (raw['items'] as Map<String, dynamic>).entries) e.key: e.value as Map<String, dynamic>});
  } catch (_) {}
}

ReplyItem? replyFor(String unitId, AppLanguage target) {
  final m = _items[unitId];
  final l = m?[target.code] as List?;
  if (m == null || l == null || l.length < 4) return null;
  final ku = m['ku'] as List;
  return ReplyItem(unitId, '${l[0]}', '${l[1]}', ['${l[2]}', '${l[3]}'], '${ku[0]}', '${ku[1]}');
}

/// پەیڤا دەستکرد بۆ پرسیارێ (id: pr_re_…): ناچیتە د لیستا پەیڤێن فێربووی دا
WordConcept replyConcept(ReplyItem r) => WordConcept('pr_re_${r.unitId}',
    emoji: '💬', ku: r.answerKu, kuLat: '', de: r.answer, deHint: '', en: r.answer, enHint: '');

ReplyItem? replyOfConcept(WordConcept c, AppLanguage target) =>
    c.id.startsWith('pr_re_') ? replyFor(c.id.substring(6), target) : null;
