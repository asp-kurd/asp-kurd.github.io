/// ✉️ راستکرنا نڤیسینێ — بناغە: پەیڤ (Tok)، پەیڤستان (Lex)، رستە، سلاڤ/دووماهی.
/// بێ سێرڤەر: هەمی ل سەر مۆبایلێ. یاسا: de_rules.dart و en_rules.dart · تێکستێن شلوڤەکرنێ: explain.dart
library;

import 'dart:math';

class Tok {
  final String t;
  final int s, e;
  final bool w, n; // پەیڤ / ژمارە
  const Tok(this.t, this.s, this.e, this.w, this.n);
  Tok shift(int d) => Tok(t.replaceAll('’', "'"), s + d, e + d, w, n);
}

/// ئێک تێبینی: [k] = یاسا، [s]–[e] = جهـ د تێکستی دا (‎-1 = بێ جهـ)، [fix] = راستکرن، [soft] = «درستە، بەلێ …»
class Finding {
  final String k;
  final int s, e;
  final String? fix;
  final bool soft;
  final List<String> a;
  const Finding(this.k, this.s, this.e, this.fix, this.soft, this.a);
}

final Map<String, RegExp> _rc = {};
RegExp reg(String p, [bool ci = false]) => _rc[ci ? '(?i)$p' : p] ??= RegExp(p, caseSensitive: !ci);
bool m(String p, String s) => reg(p).hasMatch(s);
bool mi(String p, String s) => reg(p, true).hasMatch(s);

Set<String> setOf(String s) => s.trim().split(RegExp(r'\s+')).toSet();
String cap(String w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1);
bool isCap(String w) => w.isNotEmpty && w[0] != w[0].toLowerCase();

extension SliceS on String {
  /// وەکی JS: ژ دەرڤەی سنۆران نا کەڤیت
  String slice(int a, [int? b]) {
    final n = length;
    final int x = a < 0 ? max<int>(0, n + a) : min<int>(a, n), y = b == null ? n : (b < 0 ? max<int>(0, n + b) : min<int>(b, n));
    return y <= x ? '' : substring(x, y);
  }
}

extension SliceL<T> on List<T> {
  List<T> slice(int a, [int? b]) {
    final int x = min<int>(max<int>(a, 0), length), y = min<int>(b ?? length, length);
    return y <= x ? <T>[] : sublist(x, y);
  }
}

extension HasSet<T> on Set<T> {
  bool has(T x) => contains(x);
}

extension HasMap<K, V> on Map<K, V> {
  bool has(K x) => containsKey(x);
}

/// پەیڤستان: ب رێزا بەربەلاڤیێ (پەیڤا ئێکێ = یا هەرە بەربەلاڤ)
class Lex {
  final Map<String, int> rank = {};
  Lex(Iterable<String> words) {
    var n = 0;
    for (final w in words) {
      if (!rank.containsKey(w)) rank[w] = n++;
    }
  }
  bool has(String w) => rank.containsKey(w);
  int at(String w) => rank[w] ?? 99999;
  void add(Iterable<String> ws) {
    for (final w in ws) {
      rank.putIfAbsent(w, () => 3000);
    }
  }

  /// چەند پیت جودانە (Damerau–Levenshtein) هەتا [lim]
  static int dist(String a, String b, int lim) {
    final n = a.length, m = b.length;
    if ((n - m).abs() > lim) return 9;
    var p2 = <int>[], p = [for (var j = 0; j <= m; j++) j], c = <int>[];
    for (var i = 1; i <= n; i++) {
      c = [i];
      var best = i;
      for (var j = 1; j <= m; j++) {
        var v = a[i - 1] == b[j - 1] ? p[j - 1] : 1 + min<int>(p[j - 1], min<int>(p[j], c[j - 1]));
        if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) v = min<int>(v, p2[j - 2] + 1);
        c.add(v);
        if (v < best) best = v;
      }
      if (best > lim) return 9;
      p2 = p;
      p = c;
    }
    return p[m];
  }

  /// نێزیکترین پەیڤا دروست، یان null
  String? suggest(String w, String Function(String) fold) {
    final a = w.toLowerCase(), fa = fold(a), lim = a.length >= 7 ? 2 : 1;
    String? best;
    var bs = 1e9;
    rank.forEach((x, r) {
      if ((x.length - a.length).abs() > lim + 1) return;
      final b = x.toLowerCase();
      if (b == a) return;
      double d;
      if (fold(b) == fa) {
        d = .35;
      } else {
        final q = dist(a, b, lim);
        if (q > lim) return;
        d = q.toDouble();
        if (a[0] != b[0]) d += .6;
      }
      final s = d * 9 + log(r + 40) / ln2 * .9 + (a.length < 5 ? d * 3 : 0);
      if (s < bs) {
        bs = s;
        best = x;
      }
    });
    return best != null && bs < (a.length < 5 ? 22 : 26) ? best : null;
  }
}

final _tok = RegExp(r"[A-Za-zÀ-ÖØ-öø-ÿĀ-ž]+\d*(?:['’\-][A-Za-zÀ-ÖØ-öø-ÿĀ-ž]+)*|\d+(?:[.:,]\d+)*|[^\s]");
final _word = RegExp(r'^[A-Za-zÀ-ÖØ-öø-ÿĀ-ž]'), _num = RegExp(r'^\d');
List<Tok> tokens(String t) => [for (final x in _tok.allMatches(t)) Tok(x[0]!, x.start, x.end, _word.hasMatch(x[0]!), _num.hasMatch(x[0]!))];

typedef Span = ({int s, int e});

/// سلاڤ · لەشێ ئیمەیلێ · دووماهی · ناڤ
class Parts {
  Span? greet, close;
  int bodyS = 0, bodyE;
  String sign = '';
  Parts(this.bodyE);
}

Parts split(String text, RegExp hi, RegExp bye) {
  final r = Parts(text.length);
  final lines = <({int s, int e, String t})>[];
  var p = 0;
  for (final l in text.split('\n')) {
    lines.add((s: p, e: p + l.length, t: l));
    p += l.length + 1;
  }
  var i = 0;
  while (i < lines.length && lines[i].t.trim().isEmpty) {
    i++;
  }
  if (i < lines.length && hi.hasMatch(lines[i].t)) {
    final l = lines[i], c = l.t.indexOf(RegExp('[,!]')), ws = l.t.trim().split(RegExp(r'\s+'));
    final cut = c >= 0 && c < 45 ? c + 1 : (ws.length <= 5 ? l.t.length : ws.take(2).join(' ').length);
    r.greet = (s: l.s, e: l.s + cut);
    r.bodyS = l.s + cut;
  }
  for (var k = lines.length - 1; k > i; k--) {
    if (bye.hasMatch(lines[k].t) && lines[k].t.trim().split(RegExp(r'\s+')).length <= 6) {
      r.close = (s: lines[k].s, e: lines[k].e);
      r.bodyE = lines[k].s;
      r.sign = text.slice(lines[k].e).trim();
      break;
    }
  }
  return r;
}

final months = setOf('Januar Februar März April Mai Juni Juli August September Oktober November Dezember');

/// رستە: (دەستپێک، دووماهی، نیشان)
List<(int, int, String)> sentences(List<Tok> tk, String text, Set<String> abbr) {
  final r = <(int, int, String)>[];
  var a = 0;
  void push(int b, String end) {
    if (b > a) r.add((a, b, end));
  }

  for (var i = 0; i < tk.length; i++) {
    final x = tk[i];
    if (i > a) {
      final gap = text.slice(tk[i - 1].e, x.s), last = tk[i - 1].t;
      if (gap.contains('\n') && (isCap(x.t) || m(r'\n\s*\n', gap) || !m(r'[a-zäöüß,]', last[last.length - 1]))) {
        push(i, '\n');
        a = i;
      }
    }
    if (x.t == '.' || x.t == '!' || x.t == '?' || x.t == '…') {
      if (x.t == '.' && i > a && i + 1 < tk.length) {
        final p = tk[i - 1], q = tk[i + 1];
        if (p.n && q.w && !text.slice(x.e, q.s).contains('\n') && text.slice(x.e, x.e + 1) == ' ' && (months.has(q.t) || !isCap(q.t))) continue;
        if (abbr.has(p.t) || (p.t.length == 1 && p.w && p.t != 'I')) continue;
      }
      push(i, x.t);
      a = i + 1;
      while (a < tk.length && m(r'^[.!?…]$', tk[a].t)) {
        a++;
        i++;
      }
    }
  }
  push(tk.length, '');
  return r;
}
