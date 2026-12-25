// ignore_for_file: curly_braces_in_flow_control_structures, non_constant_identifier_names, constant_identifier_names, prefer_interpolation_to_compose_strings, no_leading_underscores_for_local_identifiers, prefer_contains, type=lint, unused_local_variable, unnecessary_non_null_assertion, dead_code, dead_null_aware_expression, unused_element, prefer_final_locals, unnecessary_brace_in_string_interps
// ⚙️ ئەڤ فایلە ژ یاسایێن تاقیکری هاتییە چێکرن؛ هەر یاسایەک ل test/check_test.dart دهێتە پشکنین.
import 'base.dart';
import 'de_grammar.dart';

bool _m(String p, String s) => m(p, s);
bool _mi(String p, String s) => mi(p, s);
RegExp _r(String p) => reg(p);

typedef Det = ({String b, List<String> c});
typedef _Det = Det;
const P = {'ich': 0, 'du': 1, 'er': 2, 'es': 2, 'man': 2, 'wir': 3};
const PN = {'ich': 0, 'du': 1, 'er': 2, 'wir': 3};
const GD = {'mich': 'mir', 'dich': 'dir', 'ihn': 'ihm'}, GA = {'mir': 'mich', 'dir': 'dich', 'ihm': 'ihn'};
const TEND = {'Woche': 'e', 'Monat': 'en', 'Jahr': 'es', 'Tag': 'en', 'Mal': 'es', 'Montag': 'en', 'Dienstag': 'en', 'Mittwoch': 'en', 'Donnerstag': 'en', 'Freitag': 'en', 'Samstag': 'en', 'Sonntag': 'en', 'Wochenende': 'es', 'Sommer': 'en', 'Winter': 'en', 'Abend': 'en', 'Morgen': 'en'};
const FUS = {'im': 'DM DN', 'am': 'DM DN', 'zum': 'DM DN', 'beim': 'DM DN', 'vom': 'DM DN', 'zur': 'DF', 'ins': 'AN', 'ans': 'AN', 'aufs': 'AN'};
final HABEN = setOf('gemacht gekauft gegessen getrunken gelernt gearbeitet gespielt gesehen gelesen geschrieben gehört gehabt gekocht geschlafen getroffen bekommen gefunden gesagt gefragt telefoniert besucht vergessen verloren verstanden gewohnt geholfen angerufen eingekauft eingeladen mitgebracht mitgenommen geputzt studiert gebraucht genommen gegeben gebracht gewartet getanzt gesucht bezahlt bestellt');
final CONJ=setOf('weil dass wenn ob obwohl'), CONJ2=setOf('weil dass wenn ob obwohl damit bevor nachdem falls sodass');
final TIME=setOf('heute morgen gestern übermorgen jetzt dann danach leider vielleicht später manchmal normalerweise abends morgens natürlich deshalb deswegen trotzdem hier dort zuerst zuletzt endlich bald oft');
final ADV=setOf('nicht auch heute morgen gern gerne immer jetzt leider oft manchmal dann nie schon sehr bald gestern');
final DAYS=setOf('Montag Dienstag Mittwoch Donnerstag Freitag Samstag Sonntag Sonnabend Wochenende Montagabend Freitagabend Samstagabend Vormittag Nachmittag Abend Mittag');
final SEAS=setOf('Frühling Sommer Herbst Winter Frühjahr');
final F_NAMES=setOf('Dilin Dilhin Huda Avin Lana Lina Mina Anna Maria Julia Sara Laura Lisa Petra Sabine Claudia Monika Emma Sophie Eva Karin Susanne Nina Marie Lea Hanna Hannah Lena Katja Zara Fatima Ayşe Nazdar Berivan Rojin Shilan Jana Mia Inge Birgit Renate Andrea Tina Leyla Mary Sarah Kate Emily');
final M_NAMES=setOf('Safin Poya Metin Samad Hamid Mohammed Sherwan Peter Thomas Michael Paul Max Jan Tim Felix Lukas Jonas Leon Stefan Andreas Martin Klaus Hans Karl Markus Daniel David Ali Ahmed Omar Karwan Hawraz Shaho Tom Ben Simon Alexander Jens Uwe Jürgen Wolfgang Mark John Jack Sebastian Christian Florian Tobias');

final PD=setOf('mit nach bei von zu aus seit gegenüber'), PA=setOf('für ohne durch gegen'), PW=setOf('in an auf über unter vor hinter neben zwischen');
final ADJ=setOf('schön gut groß klein neu alt jung lang kurz nett toll lieb warm kalt heiß billig teuer günstig lecker gesund krank wichtig interessant langweilig schnell langsam freundlich frisch rot blau grün schwarz weiß gelb braun ruhig hell modern bequem einfach schwer leicht wunderschön deutsch süß richtig');


final VDAT=setOf('helfen danken antworten gratulieren schreiben geben schenken zeigen erzählen'),VAKK=setOf('fragen besuchen sehen treffen lieben kennen verstehen einladen vermissen brauchen');
final AKKV=setOf('haben brauchen kaufen nehmen trinken essen sehen suchen möchten mögen bringen lesen finden bekommen machen kochen schreiben besuchen bestellen tragen');
final Q=setOf('wie was wann wo woher wohin warum wer welche welcher welches welchen wieviel');
final QV=setOf('kannst hast bist möchtest willst darfst musst magst weißt kommst gehst brauchst kennst wohnst arbeitest lernst findest');

final abbr = setOf('Dr Nr usw bzw ca z B Str Tel Hr Fr Prof St inkl evtl');
final HI = RegExp(r'^\s*(liebe[rs]?|hallo|hi|hey|sehr geehrte[rns]?|geehrte[r]?|guten (tag|morgen|abend)|servus|moin)(?![a-zäöüß])', caseSensitive: false);
final BYE = RegExp(r'(gr(ü|u|ue)(ß|ss|s)e?n?(?![a-zäöüß])|bis (bald|dann|gleich|nachher|dahin|morgen|später|samstag|sonntag|montag|dienstag|mittwoch|donnerstag|freitag)|tschüss?(?![a-zäöüß])|tschüß|^alles (gute|liebe)|^(lg|vg|mfg)$|^\s*(viel|lieb|best|herzlich|schön|freundlich)[a-zäöüß]*\s+gr[a-zäöüß]+[,.!]?\s*$|^\s*mit\s+(viel|lieb|best|herzlich|freundlich)[a-zäöüß]*\s+gr[a-zäöüß]+[,.!]?\s*$|deine?[r]?$|ihre?$)', caseSensitive: false);
String ADJF(String w) => w == 'teuer' ? 'teur' : w;
final _dbl = RegExp(r'(.)\1');
String fold(String s) => s.replaceAll(_r('ae|ä'), 'a').replaceAll(_r('oe|ö'), 'o').replaceAll(_r('ue|ü'), 'u').replaceAll(_r('ß|ss'), 's').replaceAllMapped(_dbl, (x) => x[1]!);

/// 🇩🇪 داتایێن ئەلمانی (assets/check/de.json)
class GermanCheck {
  late final Lex lex;
  final Map<String, Map<String, int>> N = {}; // ناڤ ➔ جنس/حالەت
  final Map<String, List<(String, int)>> V = {}; // فۆرم ➔ (بناغە، جهـ)
  final Map<String, List<String>?> LM = {};
  final Map<String, String> SEP = {};
  final Map<String, _Det> DET = {};
  late final Set<String> SEIN, ADJL, ADVL, PLV;
  final Map<String, String> PL = {}; // ئێک ➔ کۆم

  GermanCheck(Map<String, dynamic> D) {
    final W = <String>[];
    for (final t in (D['w'] as String).split(' ')) {
      final i = t.indexOf(':');
      if (i < 0) {
        W.add(t);
        continue;
      }
      final w = t.substring(0, i), mm = <String, int>{};
      W.add(w);
      for (var k = i + 1; k + 1 <= t.length - 1; k += 2) {
        mm[t[k]] = int.parse(t[k + 1], radix: 16);
      }
      N[w] = mm;
    }
    lex = Lex(W);
    void addV(String f, String l, int s) {
      if (f.isNotEmpty) (V[f] ??= []).add((l, s));
    }

    for (final t in (D['v'] as String).split(' ')) {
      final i = t.indexOf(':');
      var l = t.substring(0, i);
      final f = t.substring(i + 1).split(','), q = l.indexOf('|');
      if (q > 0) {
        final pre = l.substring(0, q);
        l = l.replaceAll('|', '');
        SEP[l] = pre;
      }
      addV(l, l, 19);
      if (f.length == 1) {
        LM[l] = null;
        addV(f[0], l, 12);
      } else {
        LM[l] = f;
        for (var k = 0; k < f.length; k++) {
          addV(f[k], l, k);
        }
      }
    }
    addV('hab', 'haben', 0);
    SEIN = setOf(D['sein'] as String);
    ADJL = setOf(D['a'] as String);
    ADVL = setOf(D['b'] as String);
    for (final t in (D['p'] as String).split(' ')) {
      final i = t.indexOf(':');
      PL[t.substring(0, i)] = t.substring(i + 1);
    }
    PLV = PL.values.toSet();
    lex.add([...F_NAMES, ...M_NAMES, 'Bnar','Zana','Duhok','Zakho','Erbil','Akre','Kurdistan','Badini','WhatsApp','Koçer','Nerweyi','Duski','Amedi','Slemani','Simele','okay','ok','wäre','geht\'s','gibt\'s','hab\'','Newroz','Nauroz','Instagram','ca','rauf','runter','Mo','Di','Mi','Do','Fr','Sa','So','Burger','Döner','WLAN','Homeoffice','Jeans','Sandwich','Pizza','Kebab','Falafel','Selfie','Chat','Podcast','Smartphone','Netflix','YouTube','Facebook','sei','seien','super','lecker','nen','Wiederhören','Hauptspeise','Joghurt','Ciao','Dönerladen','hallo']);
    const der = {'der': 'NM DF GF GP', 'die': 'NF AF NP AP', 'das': 'NN AN', 'den': 'AM DP', 'dem': 'DM DN', 'des': 'GM GN'};
    const ein = {'': 'NM NN AN', 'e': 'NF AF NP AP', 'en': 'AM DP', 'em': 'DM DN', 'er': 'DF GF GP', 'es': 'GM GN'};
    const dies = {'er': 'NM DF GF GP', 'e': 'NF AF NP AP', 'es': 'NN AN GM GN', 'en': 'AM DP', 'em': 'DM DN'};
    der.forEach((k, v) => DET[k] = (b: 'der', c: v.split(' ')));
    for (final b in ['ein', 'kein', 'mein', 'dein', 'sein', 'unser', 'Ihr', 'euer']) {
      ein.forEach((k, v) {
        final c = v.split(' ');
        DET[b == 'euer' && k.isNotEmpty ? 'eur$k' : '$b$k'] = (b: b, c: b == 'ein' ? [for (final x in c) if (x[1] != 'P') x] : c);
      });
    }
    for (final k in ['e', 'en', 'em', 'er', 'es']) {
      DET['ihr$k'] = (b: 'ihr', c: ein[k]!.split(' '));
    }
    for (final b in ['dies', 'jed', 'welch']) {
      dies.forEach((k, v) => DET['$b$k'] = (b: b, c: [for (final x in v.split(' ')) if (b != 'jed' || x[1] != 'P') x]));
    }
  }

  bool _slot(String w, bool Function(int) f) => V[w]?.any((x) => f(x.$2)) ?? false;
  bool fin(String w, int? p) => _slot(w, (s) => s < 12 && s % 6 == p || s >= 13 && s < 19 && s - 13 == p);
  bool isFin(String w) => _slot(w, (s) => s < 12 || s >= 13 && s < 19);
  bool isInf(String w) => _slot(w, (s) => s == 19);
  bool isPart(String w) => _slot(w, (s) => s == 12);
  bool isV(String w) => V.containsKey(w);
  Iterable<String> lem(String w) => (V[w] ?? const []).map((x) => x.$1);
  bool isModal(String w) => lem(w).any(_modal.has) && w != 'mag' && w != 'magst' && w != 'mögen' && w != 'mochte' && w != 'mochten';
  String? firstFin(String w) {
    for (final x in V[w] ?? const <(String, int)>[]) {
      if (x.$2 < 12) return x.$1;
    }
    return null;
  }

  /// هەمان فرمان ب کەسێ [p]
  String? conj(String w, int? p) {
    final a = V[w];
    if (a == null || p == null || p < 0) return null;
    (String, int)? find(bool Function(int) f) {
      for (final x in a) {
        if (f(x.$2)) return x;
      }
      return null;
    }

    final best = find((s) => s < 12) ?? find((s) => s == 19) ?? find((s) => s >= 13 && s < 19) ?? a.first;
    final f = LM[best.$1];
    if (f == null) return null;
    final s = best.$2, i = (s >= 6 && s < 12 ? 6 : s >= 13 && s < 19 && f.length > 13 ? 13 : 0) + p;
    return i < f.length && f[i].isNotEmpty ? f[i] : null;
  }

  int rank(String w) => lex.at(w);
  bool isN(String w) => nounOf(w) != null;

  /// جنس و حالەتێن ناڤی (پەیڤێن تێکەل ژی: Kranken+haus)
  Map<String, int>? nounOf(String w) {
    final q = N[w];
    if (q != null) return q;
    final hy = w.lastIndexOf('-');
    if (hy > 0 && hy < w.length - 3) return nounOf(cap(w.substring(hy + 1)));
    if (w.length < 5) return null;
    if (w.startsWith('Lieblings') && w.length > 12) return nounOf(cap(w.substring(9)));
    if (w.length > 6 && _m(r'(ung|heit|keit|schaft|tion|sion|tät|tage|rage|ette)$', w)) return const {'F': 15};
    if (w.length < 8) return null;
    final l = w.toLowerCase();
    for (var i = 3; i <= l.length - 3; i++) {
      final h = cap(l.substring(i)), mm = N[h];
      if (mm == null || lex.at(h) > 30000) continue;
      final a = l.substring(0, i);
      for (final x in [a, a.replaceAll(_r(r's$'), ''), a.replaceAll(_r(r'n$'), ''), a.replaceAll(_r(r'en$'), ''), '${a}e', '${a}en', a.replaceAll(_r(r'er$'), '')]) {
        if (x.length >= 3 && (lex.has(cap(x)) || lex.has(x))) return mm;
      }
    }
    return null;
  }

  /// gefahrt، geschreibt، gegeht ➔ Partizip ـێ دروست
  String? wrongPart(String w) {
    final q = RegExp(r'^(.*?)ge(.{2,})t$').firstMatch(w);
    if (q == null) return null;
    for (final i in ['${q[1]}${q[2]}en', '${q[1]}${q[2]}n']) {
      final f = LM[i];
      if (f != null && f.length > 12 && f[12].isNotEmpty && f[12] != w) return f[12];
    }
    return null;
  }

  bool near1(String w) => lex.rank.keys.any((x) => x.length >= w.length - 1 && x.length <= w.length + 1 && !isCap(x) && Lex.dist(w, x, 1) <= 1);

  String? detFor(String b, String c) {
    for (final e in DET.entries) {
      if (e.value.b == b && e.value.c.contains(c)) return e.key;
    }
    return null;
  }

  static bool _bit(Map<String, int> q, String g, int i) => ((q[g] ?? 0) >> i & 1) == 1;
  static bool _onlyP(Map<String, int>? q) => q != null && q['P'] != null && q['M'] == null && q['F'] == null && q['N'] == null;
  static String? _fusOut(String w, String g) => g == 'M' || g == 'N'
      ? {'zur': 'zum', 'ins': g == 'M' ? 'in den' : null, 'ans': g == 'M' ? 'an den' : null, 'aufs': g == 'M' ? 'auf den' : null}[w]
      : const {'im': 'in der', 'am': 'an der', 'zum': 'zur', 'beim': 'bei der', 'vom': 'von der', 'ins': 'in die', 'ans': 'an die', 'aufs': 'auf die'}[w];

  List<Finding> check(String text, {bool mail = true}) {
  final out=<Finding>[];
  void add(String k,int s,int e,String? fix,[bool soft=false,List<String> a=const []]){if(!out.any((x)=>x.s<e&&s<x.e))out.add(Finding(k,s,e,fix,soft,a));}
  final sp=split(text,HI,BYE);
  final greet=sp.greet,close=sp.close;
  // ── greeting
  var formal=false;
  if(mail&&greet!=null){final g=text.slice(greet.s,greet.e),t=tokens(g).map((x)=>x.shift(greet.s)).toList(),w=t.where((x)=>x.w).toList();
    formal=_mi(r'geehrt', g);
    if(!isCap(w[0].t))add('cap1',w[0].s,w[0].e,cap(w[0].t));
    final l=w[0].t.toLowerCase(),n=w.length>1?w[1].t:null; String? who;
    if(formal){final k=w.indexWhere((x)=>_mi(r'geehrt', x.t)),a=w[k],h=k+1<w.length?w[k+1].t:null;who=h=='Herr'?'M':h=='Frau'?'F':_m(r'^Damen', h??'')?'P':null;final f=<String, String?>{'M':'geehrter','F':'geehrte','P':'geehrte'}[who];if(f!=null&&a.t!=f)add('greetG',a.s,a.e,f,false,[h!]);if(h=='Herrn')add('herr',w[k+1].s,w[k+1].e,'Herr');}
    else if((l=='liebe'||l=='lieber')&&n!=null){final c=cap(n);who=c=='Herr'||M_NAMES.has(c)?'M':c=='Frau'||F_NAMES.has(c)?'F':_m(r'^(Eltern|Freunde|Kollegen|Alle|Leute|Kinder)$', c)?'P':null;final f=<String, String?>{'M':'Lieber','F':'Liebe','P':'Liebe'}[who];if(f!=null&&cap(l)!=f)add('greetG',w[0].s,w[0].e,f,false,[c]);if(!isCap(n)&&_m(r'^(herr|frau)$', n))add('noun',w[1].s,w[1].e,cap(n));
      else if(!isCap(n)&&n!='alle')add('name',w[1].s,w[1].e,cap(n));}
    else if(n!=null&&!isCap(n)&&_m(r'^(hallo|hi|hey)$', l)&&n!='alle'&&n!='zusammen')add('name',w[1].s,w[1].e,cap(n));
    final z=t[t.length-1];if(z.t!=','&&z.t!='!')add('gcomma',z.s,z.e,z.t+',',true);
  }
  // ── closing
  if(mail&&close!=null){final c=text.slice(close.s,close.e),b=c.trim(),s=close.s+c.indexOf(b),base=b.replaceAll(_r(r'[,.!]+$'),'');String? f;
    final x=base.toLowerCase();
    if(_m(r'^mit .*gr', x)){if(_m(r'^mit (freundlich|lieb|best|herzlich|viel)\w* gr\S+$', x)){final a=x.split(' ')[1].replaceAll(_r(r'(en|em|er|e)$'),'');f='Mit '+a+'en Grüßen';}}
    else if(_m(r'^(viel|lieb|schön|herzlich|best|freundlich)\w* gr\S+$', x)){final a=x.split(' ')[0].replaceAll(_r(r'(en|er|es|e)$'),'');f=_m(r'gru(ß|ss)$', x)&&_m(r'er$', x.split(' ')[0])?cap(a)+'er Gruß':cap(a)+'e Grüße';}
    else if(_m(r'^bis ', x))f=cap(base);
    if(f!=null&&f!=base){final ss=f.replaceAll(_r(r'ß'),'ss')==base;add(ss?'ss':'close',s,s+base.length,f,ss);}
    else if(_m(r',$', b))add('bcomma',s+b.length-1,s+b.length,'',true);
    if(sp.sign=='')out.add(const Finding('sign',-1,-1,null,true,[]));
  }
  // ── body
  final raw=text.slice(sp.bodyS,sp.bodyE);final tk=tokens(raw).map((x)=>x.shift(sp.bodyS)).toList();
  final L=tk.map((x)=>x.t.toLowerCase()).toList(), ss=sentences(tk,text,abbr);
  for(var i=1;i<tk.length;i++)if(L[i]=='er'&&tk[i-1].n&&tk[i-1].e==tk[i].s)L[i]='-er';
  // spelling + capitals
  for(final (si,(a,b,end)) in ss.indexed)for(var i=a;i<b;i++){final x=tk[i];if(!x.w||i>0&&_m(r'^[@]$', tk[i-1].t)||i+1<tk.length&&(tk[i+1].t=='@'||tk[i+1].t=='.'&&i+2<tk.length&&tk[i+2].s==tk[i+1].e&&tk[i+2].w))continue;final w=x.t.replaceAll('’',"'"),l=w.toLowerCase(),first=i==a,c=isCap(w);
    if(i>0&&L[i-1]==l&&tk[i-1].w&&l!='sie'&&l!='die'&&l!='der'&&l!='das')add('twice',tk[i-1].s,x.e,x.t,false,[w]);
    if(first){ if(si==0&&greet!=null&&mail){if(c&&!(l=='dass'&&i+1<b&&isN(tk[i+1].t))&&(P[l]!=null||!isN(w))&&!F_NAMES.has(w)&&!M_NAMES.has(w)&&(lex.has(l)||P[l]!=null)&&!_m(r'^(Sie|Ihr|Ihre|Ihnen|Ihren|Ihrem|Ihrer)$', w)&&text.slice(greet.s,greet.e).trim().endsWith(','))add('low1',x.s,x.e,l,true);}
      else if(!c&&(si>0||greet==null)&&!_m(r'^(z|u)$', l)){final p=si>0?ss[si-1].$3:'';if(p!=':')add('cap1',x.s,x.e,cap(w));}}
    if(w.length<2)continue;
    final known=lex.has(w)||lex.has(l)||isV(l)||(c&&isN(w))||(first&&lex.has(cap(l)))||isV(l+'en')||isV(l+'n')||c&&_m(r's$', l)&&(F_NAMES.has(w.slice(0,-1))||M_NAMES.has(w.slice(0,-1))||lex.has(w.slice(0,-1)));
    if(_m(r'^e-?mails?$', l)&&!_m(r'^E-Mails?$', w)){add('noun',x.s,x.e,_m(r's$', l)?'E-Mails':'E-Mail');continue;}
    if(!known){if(_m(r'-', w))continue;
      {final p2=wrongPart(l);if(p2!=null){add('part',x.s,x.e,p2,false,[p2]);continue;}}
      if(!c&&(N.has(cap(l))||lex.has(cap(l))||isN(cap(l))&&!near1(l))){final m=nounOf(cap(l));add(m!=null?'noun':'name',x.s,x.e,cap(l));continue;}
      if(_m(r'[-îûêâ]', w)||_m(r'\d', w)||w==w.toUpperCase())continue;
      final g=lex.suggest(w,fold);
      if(g!=null){final f=c||first||isN(g)&&!lex.has(g.toLowerCase())?cap(g):g;final mid=c&&!first;
        if(fold(f.toLowerCase())==fold(l)&&f.replaceAll(_r(r'ß'),'ss').toLowerCase()==l){add('ss',x.s,x.e,f,true,[w,f]);continue;}
        if(mid&&(lex.at(g)>9000||l.length<5||l[0]!=g[0].toLowerCase()))continue; // probably a name
        add(_m(r'[äöüß]', f)&&fold(f.toLowerCase())==fold(l)?'umlaut':'spell',x.s,x.e,f,mid&&!isN(f),[w,f]);}
      else if(!c)add('unknown',x.s,x.e,null,true,[w]);
      continue;}
    if(l=='antwort'&&i+1<b&&_m(r'^(mir|mich|uns|bitte|schnell|auf)$', L[i+1])){}
    else if(!c&&!lex.has(w)&&!isV(w)&&lex.has(cap(l)))add('noun',x.s,x.e,cap(l));
    else if(!c&&i>a&&!first){final pv=L[i-1],nx=i+1<b?tk[i+1]:null;
      // das essen, am abend, beim lernen
      if((FUS[pv]!=null||pv=='das'||pv=='ein'||pv=='mein'||pv=='kein')&&N.has(cap(l))&&!_m(r'^(ist|war|sind|bin|hat|haben|habe|ganze|erste|nächste|andere|beste|gute)$', l)&&!ADJ.has(l)&&!(isFin(l)&&!isInf(l))&&(nx==null||!nx.w||_m(r'^(ist|war|sind|hat|und|oder|mit|in|für|um|von|zu|am|im|bei|kann|muss|sehr|nicht)$', nx.t))&&!_m(r'sten$', l)&&(FUS[pv]!=null||isInf(l)&&nx!=null&&_m(r'^(ist|war|sehr)$', nx.t)))add('noun',x.s,x.e,cap(l));}
    else if(c&&i>a&&!first&&!N.has(w)&&!isN(w)&&!lex.has(w)&&lex.has(l)&&(tk[i-1].w||tk[i-1].t==',')&&!_m(r'^(Frau|Herr|Herrn|Dr|Name|Familie)$', tk[i-1].t)&&!(isCap(tk[i-1].t)&&!isN(tk[i-1].t))&&w!=w.toUpperCase()&&!_m(r'^(Sie|Ihr|Ihre|Ihnen|Ihren|Ihrem|Ihrer|Ihres|Du|Dir|Dich|Dein|Deine|Deinen|Deinem|Deiner|Euch|Euer|Eure)$', w))add('low',x.s,x.e,l,l!='ich',[w]);
    else if(w=='Ich'&&i>a&&(tk[i-1].w||tk[i-1].t==','))add('low',x.s,x.e,'ich',false,[w]);
  }
  // punctuation
  for(var i=1;i<tk.length;i++)if(_m(r'^[,.!?]$', tk[i].t)){if(tk[i].s>tk[i-1].e&&!_m(r'\n', text.slice(tk[i-1].e,tk[i].s)))add('space',tk[i-1].e,tk[i].e,tk[i].t,true);
    else if(tk[i].t==','&&i+1<tk.length&&tk[i+1].s==tk[i].e&&tk[i+1].w)add('space',tk[i].s,tk[i].e,', ',true);}
  grammarDe(this,text,tk,L,ss,add,mail,out);
  var du=-1,sie=-1;
  for(final (si,(a,b,end)) in ss.indexed){
    String T(int k)=>k>=a&&k<b?tk[k].t:'';
    String l(int k)=>k>=a&&k<b?L[k]:'';
    // clause borders
    int cs(int k){while(k>a&&!_m(r'^[,;:]$', tk[k-1].t))k--;return k;}
    int ce(int k){while(k<b&&!_m(r'^[,;:]$', tk[k].t))k++;return k;}
    bool op(int k)=>k==a||_m(r'^[:„"“–-]$', T(k-1));
    bool verbish(int k)=>k>=a&&k<b&&tk[k].w&&isV(l(k))&&!DET.has(l(k))&&!_m(r'^(sieben|achte)$', l(k))&&(!isCap(T(k))||op(k));
    bool hasConj(int s,int k){for(var j=s;j<k;j++)if(CONJ2.has(l(j))||_m(r'^(sobald|solange|seitdem|während|bis)$', l(j))||l(j)=='als'&&j==a||_m(r'^(wie|was|wo|wann|warum|wer|woher|wohin|welch\w*|als|die|der|das|den|dem|während|bis|seit|denen)$', l(j))&&s>a)return true;return false;}
    // fixed phrases
    for(var i=a;i<b;i++){final w=l(i),n=l(i+1),n2=l(i+2);
      if(_m(r'^(du|dir|dich|dein|deine|deinen|deinem|deiner)$', w)){if(du<0)du=i;}
      if(i>a&&_m(r'^(Sie|Ihnen)$', T(i))){if(sie<0)sie=i;}
      if(w=='wie'&&n=='geht'&&(n2=='es'||n2=="s")&&_m(r'^(dich|du|sie|ihr|ihn|er|euch|ihnen)$', l(i+3))&&!_m(r'^(euch|ihr|ihnen)$', l(i+3))){final x=tk[i+3];if(x.t!='Ihnen')add('wiegeht',x.s,x.e,<String, String?>{'dich':'dir','du':'dir','ihn':'ihm','er':'ihm','sie':x.t=='Sie'?'Ihnen':'ihr'}[l(i+3)]);}
      if(w=='wie'&&n=='geht'&&_m(r'^(du|dir|dich|sie|ihnen)$', n2))add('wiegeht',tk[i+1].s,tk[i+2].e,'geht es '+(T(i+2)=='Sie'||T(i+2)=='Ihnen'?'Ihnen':n2=='sie'?'ihr':'dir'));
      if(w=='gehts'&&l(i-1)=='wie')add('gehts',tk[i].s,tk[i].e,"geht's",true);
      if((w=='mir'||w=='uns')&&n=='geht'&&_m(r'^(gut|sehr|nicht|auch|schlecht|super|prima)$', n2)&&!L.slice(i,b).contains('es'))add('mirgeht',tk[i+1].s,tk[i+1].e,'geht es');
      if(w=='ich'&&n=='bin'&&n2=='gut'&&i+3>=b)add('bingut',tk[i].s,tk[i+2].e,i==a?'Mir geht es gut':'mir geht es gut',true);
      if(_m(r'^(viele|viel)$', w)&&n=='dank')add('dank',tk[i].s,tk[i+1].e,(isCap(T(i))?'Vielen':'vielen')+' Dank');
      if(w=='vielen'&&T(i+1)=='dank')add('noun',tk[i+1].s,tk[i+1].e,'Dank');
      if(w=='viele'&&_m(r'^(spaß|spass|glück|erfolg|geld|zeit|wasser|arbeit)$', n))add('viel',tk[i].s,tk[i].e,isCap(T(i))?'Viel':'viel',false,[T(i+1)]);
      if(w=='viel'){final m=nounOf(T(i+1));if(_onlyP(m))add('viele',tk[i].s,tk[i].e,isCap(T(i))?'Viele':'viele',false,[T(i+1)]);}
      if(w=='nicht'&&_m(r'^(ein|eine|einen|einem|einer)$', n)&&isN(T(i+2))&&l(i-1)!='und'&&!_m(r'^(nur|mal)$', n2)&&end!='?')add('kein',tk[i].s,tk[i+1].e,'k'+n);
      if(w=='nicht'&&_m(r'^(Zeit|Geld|Lust|Hunger|Durst|Auto|Internet|Arbeit|Kinder)$', T(i+1))&&_m(r'^(ich|du|wir|er|sie|habe|hast|haben|hat)$', l(i-1))){final m=nounOf(T(i+1));add('kein',tk[i].s,tk[i].e,m!['F']!=null||_onlyP(m)?'keine':m['N']!=null?'kein':'keinen');}
      if(w=='ich'&&n=='habe'&&_m(r'^\d+$', n2)&&_m(r'^jahre?$', l(i+3))&&!_m(r'^(in|als|lang|gearbeitet|gelernt)$', l(i+4))&&(i+4>=b||l(i+4)=='alt'))add('alter',tk[i+1].s,tk[i+1].e,'bin');
      // Uhr / am / im
      if(_m(r'^(am|im|in|an)$', w)&&i+1<tk.length&&tk[i+1].n&&l(i+2)=='uhr')add('um',tk[i].s,tk[i].e,isCap(T(i))?'Um':'um',false,[T(i+1)]);
      if(_m(r'^(am|in|an|um)$', w)&&months.has(T(i+1)))add('im',tk[i].s,tk[i].e,isCap(T(i))?'Im':'im',false,[T(i+1)]);
      if(_m(r'^(am|in|an|um)$', w)&&SEAS.has(T(i+1)))add('im',tk[i].s,tk[i].e,isCap(T(i))?'Im':'im',false,[T(i+1)]);
      if(_m(r'^(im|in|an|um)$', w)&&(DAYS.has(T(i+1))||T(i+1)=='Morgen'&&w!='um'))add('am',tk[i].s,tk[i].e,isCap(T(i))?'Am':'am',false,[T(i+1)]);
      if(w=='am'&&_m(r'^(nacht|mitternacht)$', n))add('nacht',tk[i].s,tk[i+1].e,n=='nacht'?'in der Nacht':'um Mitternacht');
      if(w=='in'&&_m(r'^nächste$', n)&&_m(r'^(Woche|Monat|Jahr)$', T(i+2)))add('naechste',tk[i].s,tk[i+1].e,<String, String?>{'Woche':'nächste','Monat':'nächsten','Jahr':'nächstes'}[T(i+2)]);
      // zu Hause / nach Hause
      if(_m(r'^(zu|zum)$', w)&&_m(r'^hause?$', n)){var v='';for(var k=cs(i);k<ce(i);k++)if(_m(r'^(gehe|gehst|geht|gehen|fahre|fährst|fährt|fahren|komme|kommst|kommt|kommen)$', l(k)))v=l(k);var st=false;for(var k=cs(i);k<ce(i);k++)if(_m(r'^(bin|bist|ist|sind|bleib\w*|war\w*|bei)$', l(k)))st=true;if(v.isNotEmpty&&!st)add('nachhause',tk[i].s,tk[i+1].e,'nach Hause');}
      if(w=='nach'&&n=='hause'&&T(i+1)=='Hause'){for(var k=cs(i);k<ce(i);k++)if(_m(r'^(bleibe|bleibst|bleibt|bleiben)$', l(k))){add('zuhause',tk[i].s,tk[i+1].e,'zu Hause');break;}if(_m(r'^(bin|bist|sind)$', l(i-1))&&i+2>=ce(i))add('zuhause',tk[i].s,tk[i+1].e,'zu Hause');}
      // preposition + pronoun
      if(PD.has(w)&&GD[n]!=null&&!(w=='zu'))add('prepD',tk[i+1].s,tk[i+1].e,GD[n],false,[w]);
      if(PA.has(w)&&GA[n]!=null)add('prepA',tk[i+1].s,tk[i+1].e,GA[n],false,[w]);
      // sich freuen / interessieren
      if(_m(r'^(freue|interessiere)$', w)&&l(i-1)=='ich'&&_m(r'^(auf|über|für|sehr)$', n)&&!L.slice(i,ce(i)).contains('mich'))add('mich',tk[i].s,tk[i].e,T(i)+' mich');
      if(w=='warte'&&n=='für')add('wartenauf',tk[i+1].s,tk[i+1].e,'auf');
      if(w=='dass'&&(_m(r'^(ist|war|sind)$', n)||(i==a&&isN(T(i+1))&&verbish(i+2)&&!L.slice(i,b).contains(','))))add('das',tk[i].s,tk[i].e,isCap(T(i))?'Das':'das');
      if(w=='das'&&l(i-1)==','&&_m(r'^(ich|du|er|es|wir|ihr|sie|man|der|die|das|mein|meine|dein|deine|alle|alles)$', n)&&_m(r'^(hoffe|hoffen|weiß|weißt|wissen|glaube|denke|finde|meine|sage|sagt|schade|gut|schön|toll|freue|mich|wichtig|sicher|leid|klar|möglich|froh|gehört|gesagt|traurig|glücklich)$', l(i-2))&&!isCap(T(i-2)))add('dass',tk[i].s,tk[i].e,'dass');
    }
    // commas before weil, dass …
    for(var i=a+1;i<b;i++)if(CONJ.has(l(i))&&tk[i-1].w&&!_m(r'^(und|oder|aber|sondern|denn|auch|nur|besonders|als|erst|immer|außer|selbst|sogar|kurz|so|außerdem|vor|allem|gerade|vielleicht|genau|jedes|mal|bitte|ohne|anstatt|nicht|dann|doch|und|bedeutet|heißt)$', l(i-1))&&!(l(i)=='ob'&&l(i-1)=='als'))add('comma',tk[i-1].s,tk[i-1].e,T(i-1)+',',true,[l(i)]);
    // subordinate word order
    for(var i=a;i<b;i++)if(CONJ2.has(l(i))&&!(l(i)=='damit'&&i==a)){final e=ce(i);var v=-1;
      if(PN[l(i+1)]!=null||_m(r'^(sie|es|man)$', l(i+1)))v=i+2;
      else if(DET.has(l(i+1))&&isN(T(i+2)))v=i+3;
      if(v<0||v>=e-1)continue; final p=PN[l(i+1)]!=null?PN[l(i+1)]!:_m(r'^(es|man)$', l(i+1))?2:-1; final w=l(v);
      if(!verbish(v)||isCap(T(v)))continue; if(p>=0?!fin(w,p):!(isFin(w)&&!isInf(w)||_m(r'^(sind|haben|können|müssen|wollen|möchten)$', w)))continue;
      if(v==i+3&&!_m(r'^(ist|sind|war|hat|kann|muss|will|kommt|geht|macht|haben|können)$', w))continue;
      var q=e;for(var k=v+1;k<e;k++)if(_m(r'^(und|oder|aber|denn)$', l(k))&&(PN[l(k+1)]!=null||verbish(k+1))){q=k;break;}
      var la=q-1;while(la>v&&!tk[la].w&&!tk[la].n)la--; if(la<=v)continue; final z=l(la);
      if(!isCap(T(la))&&isFin(z)&&(p<0||fin(z,p))&&!(isPart(z)&&_m(r'^(habe|hast|hat|haben|bin|bist|ist|sind|wird|werden)$', w)||isInf(z)&&isModal(w)))continue;
      if(isInf(z)&&!isCap(T(la))&&!isModal(w)&&isInf(w))continue;
      add('vend',tk[v].s,tk[la].e,text.slice(tk[v+1].s,tk[la].e)+' '+T(v),false,[l(i)]);}
    // fronted time: „Morgen ich komme“
    {var k=-1;final w=l(a),n=l(a+1);
      if(TIME.has(w)&&!CONJ2.has(w))k=a+1;
      else if(_m(r'^(am|im|um|an)$', w)){k=a+2;if(l(a+2)=='uhr')k=a+3;if(_m(r'^(abend|morgen|nachmittag|vormittag)$', l(k))&&PN[l(k+1)]!=null)k++;}
      else if(_m(r'^(nächste|nächsten|nächstes|diese|diesen|jeden|jede|letzte|letzten)$', w))k=a+2;
      if(w=='heute'&&_m(r'^(abend|morgen|nachmittag|vormittag|mittag)$', n))k=a+2; if(w=='morgen'&&_m(r'^(abend|früh|nachmittag|vormittag)$', n))k=a+2;
      if(k>0&&k+1<b&&PN[l(k)]!=null&&verbish(k+1)&&!isCap(T(k+1))&&fin(l(k+1),PN[l(k)])&&!_m(r'^(das|dass|weil|wenn)$', l(k-1)))add('v2',tk[k].s,tk[k+1].e,T(k+1)+' '+l(k),false,[text.slice(tk[a].s,tk[k-1].e)]);
      else if(PN[w]!=null&&ADV.has(n)&&verbish(a+2)&&fin(l(a+2),PN[w])&&!isCap(T(a+2)))add('v2b',tk[a+1].s,tk[a+2].e,T(a+2)+' '+n,false,[T(a)]);}
    for(var i=a+1;i+2<b;i++)if(_m(r'^(deshalb|deswegen|trotzdem|danach|dann)$', l(i))&&PN[l(i+1)]!=null&&verbish(i+2)&&fin(l(i+2),PN[l(i+1)])&&!hasConj(cs(i),i))add('v2',tk[i+1].s,tk[i+2].e,T(i+2)+' '+l(i+1),false,[T(i)]);
    // ich bin komme …
    for(var i=a;i<b;i++)if((l(i)=='bin'&&(l(i-1)=='ich'||l(i+1)=='ich'))){var k=i+1;while(k<b&&(l(k)=='ich'||ADV.has(l(k))||l(k)=='sehr'))k++;final z=l(k),v=V[z];if(v!=null&&!isCap(T(k))&&v.any((x)=>x.$2==0)&&_m(r'e$', z)&&!isPart(z)&&!ADJ.has(z.slice(0,-1))&&rank(z)>150&&!_m(r'^(gerade|alle|eine|ohne|heute|bitte|gerne)$', z)){if(k==i+1)add('twoverbs',tk[i].s,tk[k].e,z=='freue'?null:z,false,[z]);else add('twoverbs',tk[i].s,tk[i].e,null,false,[z]);}}
    // seit drei Jahre ➔ Jahren
    for(var i=a;i+2<b;i++)if(_m(r'^(seit|vor|mit|nach|von|in)$', l(i))&&(tk[i+1].n||_m(r'^(zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|vielen|paar)$', l(i+1)))){final m=N[T(i+2)];if(_onlyP(m)&&(m!['P']!&4)==0&&N.has(T(i+2)+'n'))add('num',tk[i+2].s,tk[i+2].e,T(i+2)+'n',false,[l(i)]);}
    // subject + verb
    for(var i=a;i<b;i++){final s=l(i);var p=PN[s];if(p==null&&T(i)=='Sie'&&i>a)p=5;if(p==null&&s=='man')p=2;if(p==null)continue;
      if(p==5&&L.slice(cs(i),ce(i)).any((x)=>PN[x]!=null))continue; final R=i+1,Lf=i-1,rv=verbish(R)&&!isCap(T(R)),lv=Lf>=a&&verbish(Lf);if(PN[l(Lf)]!=null)continue;if(p==5&&!(lv&&!rv&&(Lf==cs(i)||TIME.has(l(Lf-1)))||CONJ2.has(l(Lf))&&rv))continue;
      final c0=cs(i),sub=hasConj(c0,i);var c1=ce(i);if(rv&&!sub)for(var k=R+1;k<c1;k++)if(_m(r'^(und|oder|aber|denn)$', l(k))){c1=k;break;}
      final good=(rv&&fin(l(R),p))||(lv&&fin(l(Lf),p));if(good&&rv&&!sub&&!lv&&p<4){final v=V[l(R)]!.where((x)=>x.$2<12&&x.$2%6==p).toList();if(v.isNotEmpty&&v.every((x)=>SEP.has(x.$1))){final pre=SEP[v[0].$1]!;add('sep',tk[R].s,tk[R].e,null,false,[T(i),l(R).slice(pre.length),pre]);}}if(good)continue;
      if(l(Lf)=='als'||l(Lf)=='wie'&&!(rv)||l(Lf)=='und'||l(Lf)=='oder'||l(R)=='und'||l(R)=='oder')continue;
      var ok=false;for(var k=c0;k<c1;k++)if(verbish(k)&&fin(l(k),p)&&!isCap(T(k))||k==c0&&verbish(k)&&fin(l(k),p)){ok=true;break;}
      if(ok&&(sub||!rv&&!lv||isInf(l(R))||isPart(l(R))))continue;
      if(ok&&lv&&!rv){continue;}
      // no fitting verb in the clause (or the neighbour is wrong)
      var t=-1;if(sub){var k=c1-1;while(k>i&&!verbish(k))k--;if(k>i)t=k;}
      if(t<0&&rv)t=R;else if(t<0&&lv)t=Lf;
      if(t<0)for(var k=i+1;k<c1;k++)if(verbish(k)&&!isCap(T(k))){t=k;if(!sub)break;}
      if(t>=0){final f=conj(l(t),p);if(f!=null&&f!=l(t)){if(ADV.has(l(t))||_m(r'^(die|der|weg|eine|alle|gut|statt|gegen|ohne|sein|seine)$', l(t)))continue;
          {final z=firstFin(l(t))??V[l(t)]![0].$1;if(SEP.has(z)&&!sub){final pre=SEP[z]!;add('sep',tk[t].s,tk[t].e,null,false,[T(i),f.slice(pre.length),pre]);continue;}}
          add('verb',tk[t].s,tk[t].e,isCap(T(t))?cap(f):f,false,[T(i),isCap(T(t))?cap(f):f]);}}
      else if(!ok&&c1-c0>=2&&i==c0&&(p<3)&&!lv&&L[i+1]!='auch'&&!L.slice(c0,c1).indexed.any((y){final (q,x)=y;return !isCap(T(c0+q))&&(_m(r'e$', x)&&!DET.has(x)&&!ADV.has(x)&&!ADJ.has(x.slice(0,-1)))||!lex.has(x)&&!lex.has(cap(x))&&_m(r'^[a-zà-ÿ]', x)||x=='sei';})){ // no verb at all
        if(false)add('noverb',tk[i].s,tk[i].e,null,true,[T(i)]);}
    }
    // modals
    for(var i=a;i<b;i++)if(isModal(l(i))&&(!isCap(T(i))||i==a)&&isFin(l(i))){final e=ce(i);var q=e;for(var k=i+1;k<e;k++)if(_m(r'^(und|oder|aber|denn)$', l(k))){q=k;break;}
      if(l(q-1)==l(i)&&q-1==i)continue; var inf=-1;for(var k=i+1;k<q;k++)if(isInf(l(k))&&!isCap(T(k))&&!(DET.has(l(k)))&&!ADJ.has(l(k))){inf=k;break;}
      if(inf>0&&l(inf-1)=='zu'&&l(inf-2)!='um')add('modalzu',tk[inf-1].s,tk[inf].e,T(inf),false,[T(i)]);
      if(inf>0&&inf<q-1&&tk[inf+1].w&&!isV(l(inf+1))&&!_m(r'^(als|wie|zu|,|gehen|ob|wann|wo|was|lassen|und)$', l(inf+1))&&!hasConj(cs(i),i)&&!L.slice(inf+1,q).any((x)=>isInf(x)||isPart(x))&&!_m(r'^(bitte|danke)$', l(inf+1))){var la=q-1;while(la>inf&&!tk[la].w&&!tk[la].n)la--;if(la>inf&&la-inf<=5)add('infend',tk[inf].s,tk[la].e,text.slice(tk[inf+1].s,tk[la].e)+' '+T(inf),true,[T(i)]);}
      if(inf<0&&q-1>i){var z=q-1;for(var k=i+1;k<q;k++)if(PN[l(k)]==null&&!ADV.has(l(k))){final v=V[l(k)];if(v!=null&&!isCap(T(k))&&!DET.has(l(k))&&v.any((x)=>x.$2==0)&&_m(r'e$', l(k))&&!ADJ.has(l(k).slice(0,-1))&&rank(l(k))>150)z=k;break;}final f=l(z);if(!isCap(T(z))&&isFin(f)&&!isInf(f)&&!isPart(f)&&!hasConj(cs(i),i)&&!isModal(f)&&!_m(r'^(gern|gerne|weg|heute|bitte|zurück|mit|aus|statt)$', f)&&PN[l(z)]==null){final g=firstFin(f);if(g!=null&&LM[g]!=null&&rank(f)>250)add('modalinf',tk[z].s,tk[z].e,g,false,[T(i),g]);}}}
    // perfect: bin / habe
    for(var i=a;i<b;i++){final w=l(i);final pi=_m(r'^(habe|hast|hat|haben|habt)$', w)?0:_m(r'^(bin|bist|sind)$', w)?1:-1;if(pi<0)continue;
      final near=PN[l(i-1)]!=null||PN[l(i+1)]!=null||_m(r'^(sie|ihr)$', l(i+1))||l(i-1)=='sie';if(!near)continue;var k=ce(i)-1;for(var j=i+1;j<=k;j++)if(_m(r'^(und|oder)$', l(j))){k=j-1;break;}final z=l(k);
      if(pi==0&&SEIN.has(z)&&!L.slice(i,k).any((x)=>_m(r'^(auto|bus|es|taxi|rad|fahrrad)$', x)))add('sein',tk[i].s,tk[i].e,(<String, String?>{'habe':'bin','hast':'bist','hat':'ist','haben':'sind','habt':'seid'})[w]!.replaceAllMapped(_r(r'^.'),(q)=>isCap(T(i))?q[0]!.toUpperCase():q[0]!),false,[T(k)]);
      if(pi==1&&HABEN.has(z)&&!_m(r'worden', z))add('haben',tk[i].s,tk[i].e,(<String, String?>{'bin':'habe','bist':'hast','sind':'haben'})[w]!.replaceAllMapped(_r(r'^.'),(q)=>isCap(T(i))?q[0]!.toUpperCase():q[0]!),false,[T(k)]);}
    // participle goes to the end
    for(var i=a;i<b;i++){if(!(_m(r'^(habe|hast|haben|bin|bist|sind)$', l(i))&&(PN[l(i-1)]!=null||PN[l(i+1)]!=null))||hasConj(cs(i),i))continue;final e=ce(i);var q=e;for(var k=i+1;k<e;k++)if(_m(r'^(und|oder|aber|denn|als|wie|weil|dass)$', l(k))){q=k;break;}
      for(var k=i+1;k<q-1;k++)if((HABEN.has(l(k))||SEIN.has(l(k)))&&!isCap(T(k))){if((DET.has(l(k+1))||PW.has(l(k+1))||PD.has(l(k+1))||PA.has(l(k+1))||FUS[l(k+1)]!=null||ADV.has(l(k+1))||isN(T(k+1))||tk[k+1].n)&&tk[q-1].w)add('partend',tk[k].s,tk[q-1].e,text.slice(tk[k+1].s,tk[q-1].e)+' '+T(k),true,[T(k)]);break;}}
    // determiner + noun
    for(var i=a;i<b;i++)if(_m(r'^(im|am|zum|beim|vom)$', l(i))&&_m(r'^(ein|einem|eine|einen|einer|mein|meinem|meine|meiner|dein|deinem|deine)$', l(i+1))){final m=nounOf(T(i+2)),st=l(i+1).replaceAll(_r(r'(em|en|er|e)$'),''),pp=const {'im':'in','am':'an','zum':'zu','beim':'bei','vom':'von'}[l(i)]!;add('fused',tk[i].s,tk[i+1].e,(isCap(T(i))?cap(pp):pp)+' '+st+(m!=null&&m['F']!=null&&m['M']==null&&m['N']==null?'er':'em'),false,[T(i)]);}
    for(var i=a;i<b;i++){final q=_r(r'^(nächst|letzt|jed|dies)(e|en|es|er)$').firstMatch(l(i)),z=TEND[T(i+1)];if(q!=null&&z!=null&&q[2]!=z&&!(i>a&&(DET.has(l(i-1))||FUS[l(i-1)]!=null||PD.has(l(i-1))||PA.has(l(i-1))||PW.has(l(i-1))))&&!(q[2]=='er')&&!(q[2]=='es'&&q[1]=='dies'))add('zeit',tk[i].s,tk[i].e,isCap(T(i))?cap(q[1]!+z):q[1]!+z,false,[T(i+1)]);}
    for(var i=a+1;i+1<b;i++)if(l(i)=='aber'&&(ADJ.has(l(i-1))||isPart(l(i-1))&&!isInf(l(i-1))&&!isCap(T(i-1))||isN(T(i-1))&&isCap(T(i-1))&&(PN[l(i+1)]!=null||_m(r'^(kein|keine|keinen|nicht|leider)$', l(i+1)))))add('comma',tk[i-1].s,tk[i-1].e,T(i-1)+',',true,['aber']);
    for(var i=a;i<b;i++){final w=l(i),d=DET.at(T(i)=='Ihr'&&i==a?'Ihr':T(i))??DET.at(w),fu=FUS[w];if(d==null&&fu==null)continue;
      if(i>a&&l(i-1)==','&&d!=null&&_m(r'^(der|die|das|den|dem)$', w)||T(i+1)=='Ich')continue;
      var j=i+1,ad=0;while(j<b&&ad<3&&tk[j].w&&!isCap(T(j))&&(_m(r'(e|en|er|es|em)$', l(j))&&lex.has(l(j))&&!isInf(l(j))&&PN[l(j)]==null&&!_m(r'^(er|es|sie|der|die|das|den|dem|des|eine|einen|ohne|aber|oder|bitte|heute|gerne|gerade|habe|werde|wegen|gegen|zwischen|neben|unter|über|hier|immer)$', l(j))&&!DET.has(l(j))||l(j)=='ganz'||l(j)=='sehr'||ADJ.has(l(j)))){j++;ad++;}
      if(j>=b)continue;final x=tk[j];if(!x.w||!isCap(x.t))continue;final m=nounOf(x.t);
      final pv=i>a?l(i-1):'',pc=PD.has(pv)?'D':PA.has(pv)?'A':PW.has(pv)?'DA':null;
      if(x.t=='Uhr'||w=='das'&&_m(r'^(nächste|letzte|diese|jede)$', l(i+1)))continue;if(lex.has(l(j))&&_m(r'(e|en|er|es)$', l(j))&&rank(l(j))<rank(x.t))continue;if(j+1<b&&tk[j+1].w&&isCap(T(j+1))&&isN(T(j+1)))continue;
      var have=fu!=null?fu.split(' '):d!.c; if(pc!=null)have=have.where((y)=>pc.contains(y[0])).toList();
      final cells=<String>[];if(m!=null)for(final g in ['M','F','N','P'])for(var q=0;q<4;q++)if(_bit(m,g,q))cells.add('NADG'[q]+g);
      final bare=ad==1&&ADJ.has(l(j-1))&&fu==null;
      if(m==null){if(pc!=null&&have.length==0&&d!=null&&!(pc=='D'&&pv=='zu'))add('prepC',tk[i].s,tk[i].e,null,false,[pv,pc]);continue;}
      if(w=='der'&&i==a&&cells.every((q)=>q[1]=='F')&&verbish(j+1)&&fin(l(j+1),2)){add('gender',tk[i].s,tk[i].e,'Die',false,[x.t,'F']);continue;}
      if(have.any((h)=>cells.contains(h))){
        // Ich habe ein Hund ➔ einen
        if(pc==null&&fu==null&&have.contains('NM')&&!have.contains('AM')&&cells.contains('NM')&&!cells.any((q)=>_m(r'[FNP]', q[1])&&have.contains(q))&&_m(r'^(ein|mein|dein|kein|sein|unser|der)$', w)){
          var vk=-1;for(var k=i-1;k>=cs(i)&&k>=i-3;k--)if(verbish(k)&&lem(l(k)).any((z)=>AKKV.has(z))&&!_m(r'^(ist|sind|war)$', l(k))){vk=k;break;}
          final zi=l(ce(i)-1),mo=i-1>=a&&(isModal(l(i-1))||PN[l(i-1)]!=null&&isModal(l(i-2)))&&isInf(zi)&&lem(zi).any((z)=>AKKV.has(z));
          final gibt=l(i-1)=='es'&&l(i-2)=='gibt'||l(i-1)=='gibt'&&l(i-2)=='es',hat=i>=a+3&&_m(r'^(hat|haben|hast)$', l(i-3))&&DET.has(l(i-2))&&isN(T(i-1));if(w!='der'&&(mo||gibt||hat))add('akk',tk[i].s,tk[i].e,T(i)+'en',false,[x.t]);
          else if(vk>=0&&(PN[l(vk-1)]!=null||PN[l(vk+1)]!=null||T(vk+1)=='Sie'||l(vk-1)=='sie')){var ok2=true;for(var k=vk+1;k<i;k++)if(!(PN[l(k)]!=null||ADV.has(l(k))||_m(r'^(sie|dir|mir|auch|noch)$', l(k))))ok2=false;if(ok2)add('akk',tk[i].s,tk[i].e,(w=='der'?'den':T(i)+'en'),false,[x.t]);}}
        // ich wohne in ein Haus ➔ einem
        if(pc=='DA'&&pv=='in'&&!have.any((h)=>h[0]=='D'&&cells.contains(h))){var st=false,mv=false;for(var k=cs(i);k<ce(i);k++){if(k<i&&k>=i-5&&_m(r'^(wohn(e|st|t|en)|arbeit(e|est|et|en)|leb(e|st|t|en)|bin|bist|ist|sind|war|waren|bleib(e|st|t|en)|sitz(e|t|en))$', l(k)))st=true;if(isPart(l(k))||_m(r'^(geh|komm|fahr)', l(k)))mv=true;}
          if(st&&!mv)for(final gg in <String>{for(final q in cells)if(q[0]=='A')q[1]}){String? f;if(cells.contains('D'+gg))f=detFor(d!.b,'D'+gg);if(f!=null){add('wo',tk[i].s,tk[i].e,f,false,[x.t]);break;}}}
        if(bare){final A=l(j-1);final g=have.firstWhere(cells.contains);String en;if(w=='einen'||_m(r'(en|em)$', w)||_m(r'D|G', g[0]))en='en';else if(_m(r'e$', w)&&g[1]!='P')en='e';else if(_m(r'^(der|das)$', w))en='e';else if(g[1]=='P')en='en';else en=g[1]=='N'?'es':g[1]=='M'?'er':'e';
          add('adj',tk[j-1].s,tk[j-1].e,ADJF(A)+en,false,[A,x.t]);}
        continue;}
      // plural nouns that are also used like names, dates, numbers … leave them
      if(cells.length==0)continue;
      final g=<String>{for(final q in cells)q[1]}.toList();
      if(fu!=null){final gg=g[0];if(g.length>1||gg=='P')continue;final f=_fusOut(w,gg);if(f!=null&&f!=w)add('gender',tk[i].s,tk[i].e,isCap(T(i))?cap(f):f,false,[x.t,gg]);continue;}
      // which case is meant
      var c=pc=='D'? ['D']:pc=='A'? ['A']:pc=='DA'?(d!.c.any((h)=>h[0]=='D')&&!d.c.any((h)=>h[0]=='A')? ['D','A']:['A','D']):null;
      if(c==null){var vk=-1;for(var k=i-1;k>=cs(i)&&k>=i-3;k--)if(verbish(k)){vk=k;break;}final cop=vk>=0&&lem(l(vk)).any((z)=>_m(r'^(sein|werden|heißen|bleiben)$', z));
        final obj=vk>=0&&!cop&&(PN[l(vk-1)]!=null||PN[l(vk+1)]!=null);c=obj? ['A','N','D']:['N','A','D'];}
      String? f;var cg='';outer:for(final cc in c)for(final gg in g){if(!cells.contains(cc+gg))continue;f=detFor(d!.b,cc+gg);if(f!=null){cg=gg;break outer;}}
      if(d!.b=='ein'&&f==null&&g.contains('P')){add('einpl',tk[i].s,tk[i].e,'',false,[x.t]);continue;}
      if(f!=null&&f!=w){if(i==a)f=cap(f);
        final pw=pc!=null&&!d.c.any((h)=>pc.contains(h[0]));add(pw?'prepC':'gender',tk[i].s,tk[i].e,f,false,pw? [pv,pc]:[x.t,cg]);}
    }
    // object pronoun
    for(var i=a;i<b;i++)if(verbish(i)&&(PN[l(i-1)]!=null||PN[l(i+1)]!=null)){final le=lem(l(i)).toList(),k=PN[l(i+1)]!=null?i+2:i+1,o2=l(k),rest=L.slice(k,ce(i));
      if(_m(r'^(mich|dich|ihn)$', o2)&&le.any((z)=>VDAT.has(z))&&!le.any((z)=>z=='anschreiben')&&!rest.contains('an')&&!rest.contains('auf'))add('objD',tk[k].s,tk[k].e,GD[o2],false,[le[0]]);
      if(_m(r'^(mir|dir|ihm)$', o2)&&(le.any((z)=>VAKK.has(z)&&z!='brauchen')&&!isN(T(k+1))&&!DET.has(l(k+1))||_m(r'^(rufe|ruf|rufst|ruft|rufen|lade|lädst|laden)$', l(i))&&(rest.contains('an')||rest.contains('ein'))||_m(r'^(hole|holst|holen)$', l(i))&&rest.contains('ab')))add('objA',tk[k].s,tk[k].e,GA[o2],false,[le[0]]);}
    for(var i=a;i<b;i++)if((isModal(l(i))||_m(r'^(habe|hast|haben)$', l(i)))&&(PN[l(i-1)]!=null||PN[l(i+1)]!=null)){final k=PN[l(i+1)]!=null?i+2:i+1,o2=l(k),z=ce(i)-1;if(!_m(r'^(mir|dir|ihm|mich|dich|ihn)$', o2)||z<=k)continue;var nn=false;for(var q=k+1;q<z;q++)if(isN(T(q))&&!DAYS.has(T(q))||DET.has(l(q))||PD.has(l(q))||PW.has(l(q)))nn=true;if(nn)continue;final le=(V[l(z)]??const <(String,int)>[]).where((x)=>x.$2==12||x.$2==19).map((x)=>x.$1).toList();
      if(GA[o2]!=null&&le.any((q)=>VAKK.has(q)&&q!='brauchen'||q=='anrufen'||q=='abholen'))add('objA',tk[k].s,tk[k].e,GA[o2],false,[le[0]]);if(GD[o2]!=null&&le.any((q)=>VDAT.has(q)&&!_m(r'^(geben|schenken|schreiben)$', q)))add('objD',tk[k].s,tk[k].e,GD[o2],false,[le[0]]);}
    // question mark
    final q1=Q.has(l(a))&&(verbish(a+1)||l(a)=='wieviel')||QV.has(l(a))&&l(a+1)=='du'||l(a)=='gibt'&&l(a+1)=='es'||_m(r'^(ist|hat|kann|geht|kommt|darf|muss|will)$', l(a))&&_m(r'^(es|er|sie|das|dein|deine|ihr|ihre)$', l(a+1))||_m(r'^(können|haben|sind|möchten|wollen|dürfen)$', l(a))&&T(a+1)=='Sie';
    if(q1&&end!='?'&&!(L.slice(a,b).contains(',')&&isV(l(a+L.slice(a,b).lastIndexOf(',')+1)))&&!(end=='!'&&Q.has(l(a)))&&!L.slice(a,b).contains(':')){final z=tk[b-1];if(end=='.')add('qm',z.e,z.e+1,'?');else add('qm',z.s,z.e,z.t+'?');}
    else if((end==''||end=='\n')&&b-a>=3&&tk[b-1].t!=':'&&tk[b-1].t!=','&&L.slice(a,b).any((x)=>isFin(x)))add('dot',tk[b-1].s,tk[b-1].e,tk[b-1].t+'.',true);
  }
  if(mail&&formal&&du>=0){final x=tk[du];final m=const {'du':'Sie','dir':'Ihnen','dich':'Sie','dein':'Ihr','deine':'Ihre','deinen':'Ihren','deinem':'Ihrem','deiner':'Ihrer'};add('formal',x.s,x.e,m[L[du]]);}
  else if(mail&&!formal&&greet!=null&&du>=0&&sie>=0)add('mix',tk[sie].s,tk[sie].e,null,true);
  out.sort((p,q)=>p.s-q.s);
  return out;
}
}

final _modal = setOf('können müssen wollen sollen dürfen mögen');

extension on Map<String, _Det> {
  _Det? at(String k) => this[k];
}
