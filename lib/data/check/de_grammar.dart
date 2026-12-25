// ignore_for_file: curly_braces_in_flow_control_structures, non_constant_identifier_names, constant_identifier_names, prefer_interpolation_to_compose_strings, no_leading_underscores_for_local_identifiers, prefer_contains, type=lint, unused_local_variable, unnecessary_non_null_assertion, dead_code, dead_null_aware_expression, unnecessary_null_comparison, unused_element, invalid_null_aware_operator, unnecessary_cast, unnecessary_type_check, unused_import
// ⚙️ ئەڤ فایلە ژ یاسایێن تاقیکری هاتییە چێکرن؛ هەر یاسایەک ل test/check_test.dart دهێتە پشکنین.
import 'dart:math';

import 'base.dart';
import 'de_rules.dart';

bool _m(String p, String s) => m(p, s);
bool _mi(String p, String s) => mi(p, s);
RegExp _r(String p) => reg(p);
Map<String, String> mapOf(String s) => {for (final x in s.split('|')) x.substring(0, x.indexOf(':')): x.substring(x.indexOf(':') + 1)};

/// پارچەیەکا رستێ: [k] = جۆر، [a]–[b] = پەیڤ، [h] = سەرێ پارچێ، [d] = ئارتیکل/هژمار
class Ch {
  String k;
  int a, b, h, d;
  Ch(this.k, this.a, this.b, this.h, this.d);
}

extension ListJs<X> on Iterable<X> {
  List<X> filter(bool Function(X) f) => where(f).toList();
  bool some(bool Function(X) f) => any(f);
  X? find(bool Function(X) f) {
    for (final x in this) {
      if (f(x)) return x;
    }
    return null;
  }

  X? findI(bool Function(X, int) f) {
    var i = 0;
    for (final x in this) {
      if (f(x, i++)) return x;
    }
    return null;
  }

  int findIndex(bool Function(X) f) => findIndexI((x, _) => f(x));
  int findIndexI(bool Function(X, int) f) {
    var i = 0;
    for (final x in this) {
      if (f(x, i)) return i;
      i++;
    }
    return -1;
  }

  bool anyI(bool Function(X, int) f) => findIndexI(f) >= 0;
}

final cntN=setOf('Schiff Boot Bahn U-Bahn S-Bahn Straßenbahn Internet Auto Bus Zug Taxi Fahrrad Motorrad Flugzeug Buch Heft Stift Kugelschreiber Wörterbuch Haus Wohnung Zimmer Küche Bad Badezimmer Wohnzimmer Schlafzimmer Balkon Garten Garage Keller Tür Fenster Tisch Stuhl Bett Schrank Sofa Lampe Teppich Fernseher Kühlschrank Waschmaschine Computer Laptop Handy Telefon Smartphone Heizung Dusche Aufzug Treppe Mietvertrag Schlüssel Tasche Koffer Rucksack Geldbeutel Ausweis Pass Reisepass Führerschein Brief Karte Fahrkarte Ticket Kleid Hemd Hose Jacke Mantel Pullover Rock Hut Mütze Schuh Brille Uhr Kette Ring Geschenk Blume Kuchen Torte Pizza Apfel Banane Orange Ei Brötchen Flasche Glas Tasse Teller Salat Suppe Schule Universität Uni Kindergarten Kita Klasse Kurs Deutschkurs Sprachkurs Sprachschule Prüfung Hausaufgabe Übung Aufgabe Frage Antwort Problem Idee Termin Einladung Party Feier Fest Hochzeit Ausflug Reise Konzert Film Kino Theater Museum Park Restaurant Café Hotel Bar Laden Geschäft Supermarkt Markt Bäckerei Apotheke Krankenhaus Praxis Arztpraxis Bahnhof Flughafen Haltestelle Bushaltestelle Stadt Dorf Stadtzentrum Straße Platz Brücke Kirche Moschee Bank Post Büro Firma Fabrik Arbeitsplatz Stelle Beruf Job Chef Chefin Kollege Kollegin Freund Freundin Bruder Schwester Vater Mutter Sohn Tochter Kind Baby Mann Frau Onkel Tante Cousin Cousine Opa Oma Nachbar Nachbarin Lehrer Lehrerin Arzt Ärztin Zahnarzt Kinderarzt Hausarzt Friseur Schwimmbad Fitnessstudio Sportverein Verein Spielplatz Zoo Strand See Berg Wald Fluss Hund Katze Vogel Nachricht E-Mail Adresse Telefonnummer Nummer Foto Bild Brief Paket Rechnung Formular Vertrag Zeitung Zeitschrift Wort Satz Text Hobby Sprache Land Heimatstadt Heimat Familie Gruppe Mannschaft Treffen Besuch Tochter Unterschrift Kollege Universität Arbeitsstelle Mieter Vermieter Vermieterin Ferienwohnung Kursleiter Kursleiterin Hütte Zelt Insel Hafen Tochter Gast Geburtstagsparty Geburtstagsfeier Geburtstagskarte Toilette Stock Regenschirm Ball Spiel Fußballspiel Rad Bett Kamera Schule Bibliothek Kantine Mensa Cafeteria Rathaus Amt Jobcenter Ausländerbehörde Arbeitsamt Polizei Botschaft');
final amb=setOf('Zimmer Schlafzimmer Wohnzimmer Badezimmer Lehrer Brötchen Kuchen Schlüssel Computer Teller Koffer Fernseher Mieter Vermieter Kursleiter Fenster Treffen Pullover Keller Onkel Laden Garten Hafen Besuch Post Polizei Bank Bar Heimat Arbeit Familie Platz Spiel Fest Karte Land Bild Text Salat Suppe Pizza Uhr Klasse Kugelschreiber');
final person=setOf('Freund Freundin Bruder Schwester Vater Mutter Sohn Tochter Kind Mann Frau Onkel Tante Cousin Cousine Opa Oma Nachbar Nachbarin Lehrer Lehrerin Arzt Ärztin Zahnarzt Kinderarzt Hausarzt Friseur Chef Chefin Kollege Kollegin Eltern Freunde Freunden Freundinnen Großeltern Familie Geschwister Vermieter Vermieterin Kinder');
final adjB=setOf('schön groß klein neu alt jung nett toll lieb warm kalt heiß billig teuer lecker frisch rot blau grün schwarz weiß gelb braun wunderschön interessant süß bunt gut modern gesund');
final vehicle=setOf('Bus Zug Auto Taxi Fahrrad Motorrad Flugzeug Rad Schiff U-Bahn S-Bahn Straßenbahn Bahn');
final placeAcc=mapOf('Schule:in die Schule|Kino:ins Kino|Park:in den Park|Markt:auf den Markt|Supermarkt:in den Supermarkt|Stadt:in die Stadt|Restaurant:ins Restaurant|Café:ins Café|Schwimmbad:ins Schwimmbad|Museum:ins Museum|Theater:ins Theater|Hotel:ins Hotel|Büro:ins Büro|Krankenhaus:ins Krankenhaus|Kindergarten:in den Kindergarten|Fitnessstudio:ins Fitnessstudio|Zoo:in den Zoo|Bibliothek:in die Bibliothek|Moschee:in die Moschee|Kirche:in die Kirche|Garten:in den Garten|Arzt:zum Arzt|Zahnarzt:zum Zahnarzt|Kinderarzt:zum Kinderarzt|Friseur:zum Friseur|Bahnhof:zum Bahnhof|Flughafen:zum Flughafen|Arbeit:zur Arbeit|Uni:zur Uni|Universität:zur Universität|Apotheke:zur Apotheke|Bank:zur Bank|Post:zur Post|Party:zur Party|Hochzeit:zur Hochzeit|Bäckerei:zur Bäckerei|Rathaus:zum Rathaus|Jobcenter:zum Jobcenter|Deutschkurs:zum Deutschkurs|Kurs:zum Kurs|Polizei:zur Polizei|Bett:ins Bett|Strand:an den Strand|Meer:ans Meer|See:an den See|Dorf:ins Dorf|Berge:in die Berge');
final geo=setOf('Deutschland Österreich Kurdistan Syrien Afghanistan Italien Spanien Frankreich England Griechenland Polen Russland Ägypten Jordanien Schweden Norwegen Dänemark Holland Belgien Europa Amerika Asien Afrika China Japan Indien Berlin Hamburg München Köln Frankfurt Stuttgart Düsseldorf Leipzig Dresden Hannover Bremen Nürnberg Bonn Mainz Kassel Freiburg Heidelberg Münster Dortmund Essen Wien Graz Salzburg Linz Innsbruck Zürich Bern Basel Genf Duhok Dohuk Erbil Hawler Zakho Slemani Sulaimaniya Kirkuk Mossul Akre Amedi Bagdad Istanbul Ankara Antalya Diyarbakir Amed Damaskus Aleppo Qamischli London Paris Rom Madrid Barcelona Amsterdam Simele Semel Barzan Soran Halabja Shingal Teheran Dubai');
final geoDet=mapOf('Türkei:die|Schweiz:die|Irak:den|Iran:den|Libanon:den|USA:die|Niederlande:die|Ukraine:die|Slowakei:die|Mongolei:die');
final sayV=setOf('hören wissen denken glauben hoffen finden sagen meinen sehen lesen schreiben');
final askV=setOf('wissen fragen sagen zeigen erklären schreiben verstehen erzählen sehen überlegen vergessen lesen mitteilen erfahren informieren interessieren');
final motion=setOf('gehen kommen fahren laufen fliegen reisen ziehen umziehen mitkommen mitgehen mitfahren zurückfahren zurückgehen zurückkommen hinfahren wandern');
final motion2=setOf('bringen stellen legen setzen steigen einladen hängen werfen einsteigen abholen');
final komp=mapOf('alt:älter|jung:jünger|groß:größer|gut:besser|teuer:teurer|lang:länger|kurz:kürzer|warm:wärmer|kalt:kälter|stark:stärker|schwach:schwächer|hoch:höher|nah:näher|dunkel:dunkler|gesund:gesünder|krank:kränker|arm:ärmer|klug:klüger|müde:müder');
final massN=setOf('Essen Geld Wasser Obst Gemüse Zeit Arbeit Spaß Hunger Musik Regen Schnee Kleidung Hilfe Stress Glück Verkehr Sport Fleisch Reis Tee Kaffee Milch Zucker Lärm Luft Besuch Erfahrung');
final impM=mapOf('gib:geben|nimm:nehmen|lies:lesen|sprich:sprechen|hilf:helfen|iss:essen|sieh:sehen|triff:treffen|vergiss:vergessen|wirf:werfen');
final stay=setOf('wohnen leben arbeiten sein bleiben studieren übernachten');
final datV=setOf('sagen geben zeigen schreiben erklären helfen antworten danken schicken erzählen gefallen gehören empfehlen gratulieren wünschen schmecken erlauben leihen schenken mitbringen mitteilen versprechen');
final habN=setOf('Hunger Durst Zeit Fieber Angst Lust Kopfschmerzen Bauchschmerzen Zahnschmerzen Rückenschmerzen Halsschmerzen Schmerzen Geburtstag Urlaub Ferien Glück Pech Geld Husten Schnupfen Termin Problem Kinder Geschwister Recht Unterricht Heimweh');
final akkV=setOf('haben brauchen kaufen nehmen trinken essen sehen suchen möchten mögen bringen lesen finden bekommen machen kochen schreiben besuchen bestellen tragen geben mieten verkaufen lernen hören kennen lieben treffen fragen holen mitbringen verlieren vergessen schicken schenken einladen backen putzen reparieren abholen anrufen kennenlernen mitnehmen');
final seinJ=setOf('krank müde gesund glücklich traurig hungrig durstig verheiratet ledig geschieden froh nervös zufrieden neu nett alt jung beschäftigt verletzt interessiert allein pünktlich');
final zuN=setOf('Zeit Lust Idee Angst Problem Möglichkeit Chance Plan Glück Wunsch Spaß Recht');
final zuV=setOf('versuchen hoffen vergessen anfangen beginnen planen vorhaben versprechen vorschlagen freuen');
final infV=setOf('werden lassen gehen kommen fahren bleiben helfen lernen hören sehen können müssen wollen sollen dürfen mögen brauchen fühlen schicken heißen');
final advX=setOf('heute morgen gestern vorgestern übermorgen jetzt dann danach später bald oft immer manchmal nie abends morgens nachmittags mittags nachts vormittags samstags sonntags früh zuerst danach zuletzt dort hier da leider vielleicht deshalb deswegen trotzdem außerdem natürlich normalerweise endlich plötzlich zusammen nämlich gerade schon noch wieder täglich früher einmal neulich letztens eigentlich meistens zurzeit momentan montags hoffentlich wahrscheinlich bestimmt schließlich anschließend dafür dazu daher darum draußen drinnen zuhause überall inzwischen seitdem');
final akkO=setOf('informieren besuchen fragen einladen anrufen abholen sehen treffen kennenlernen lieben vermissen verstehen kennen');
final stay2=setOf('haben essen trinken schlafen lernen spielen treffen kaufen einkaufen kochen tanzen feiern heiraten machen sprechen suchen aufwachsen finden wohnen leben arbeiten');
final focus=setOf('allem auch nur sehr selbst sogar besonders fast genau etwa ungefähr nicht erst schon noch gern gerne immer doch eben mal wirklich persönlich allein alleine alle beide ganz so ja aber');
final tmon=setOf('Tag Woche Monat Jahr Abend Nachmittag Vormittag Morgen Mittag Nacht Stunde Stunden Minute Minuten Uhr Tage Tagen Wochen Monate Monaten Jahre Jahren Mal Sekunde Wochenende Montag Dienstag Mittwoch Donnerstag Freitag Samstag Sonntag Frühling Sommer Herbst Winter Januar Februar März April Mai Juni Juli August September Oktober November Dezember Weihnachten Ostern Newroz Silvester Montagabend Freitagabend Samstagabend Montagmorgen Sonntagnachmittag Samstagnachmittag Zeit Geburtstag Ferien Urlaub Schule Arbeit Essen Kurs Unterricht Prüfung Party Pause Frühstück');
final prof=setOf('Lehrer Lehrerin Arzt Ärztin Ingenieur Ingenieurin Verkäufer Verkäuferin Koch Köchin Kellner Kellnerin Student Studentin Schüler Schülerin Mechaniker Krankenpfleger Krankenschwester Buchhalter Friseur Friseurin Taxifahrer Busfahrer Fahrer Elektriker Bäcker Polizist Polizistin Hausfrau Hausmann Bauer Journalist Journalistin Maler Architekt Architektin Apotheker Apothekerin Anwalt Anwältin Manager Sekretärin');
final prepD=setOf('mit nach bei von zu aus seit gegenüber ab außer');
final prepA=setOf('für ohne durch gegen um bis');
final prepW=setOf('in an auf über unter vor hinter neben zwischen');
final prepG=setOf('wegen trotz während statt innerhalb');
final numW=setOf('zwei drei vier fünf sechs sieben acht neun zehn elf zwölf zwanzig dreißig hundert');
final quant=setOf('vielen einigen einiger mehreren mehrerer allen aller beiden vieler viele einige mehrere wenige alle beide andere manche verschiedene');
final subC=setOf('weil dass wenn ob obwohl damit bevor nachdem falls sodass sobald solange seitdem');
final qW=setOf('wie was wann wo woher wohin warum wer wen wem wieso weshalb wieviel worüber woran worauf womit');
final quest2=setOf('viel viele alt lange oft weit groß teuer spät hoch gut schnell');
final noDetV=setOf('spielen fahren');
final goodStart=setOf('vielen danke viel bis alles kein keine herzlichen herzliche schöne schönen liebe lieber gute guten gutes entschuldigung hallo ja nein bitte nur mit von für in am um ab ps p tel telefon adresse datum ort uhrzeit gerne gern leider super toll prima okay ok und oder aber mfg');
final mapF=mapOf('in dem:im|in das:ins|an dem:am|an das:ans|zu dem:zum|zu der:zur|bei dem:beim|von dem:vom');
String adjStem(String b)=>b=='teuer'?'teur':b=='hoch'?'hoh':b=='dunkel'?'dunkl':b=='flexibel'?'flexibl':_m(r'e$', b)?b.slice(0,-1):b;
String adjEnd(String b, String w, String q){final c=q[0],g=q[1];
  if(b=='')return g=='M'?(c=='N'?'er':c=='D'?'em':'en'):g=='N'?(c=='D'?'em':c=='G'?'en':'es'):g=='F'?(c=='N'||c=='A'?'e':'er'):(c=='D'?'en':c=='G'?'er':'e');
  if(c=='D'||c=='G'||g=='P')return 'en';
  if(b=='der'||b=='dies'||b=='jed'||b=='welch')return c=='A'&&g=='M'?'en':'e';
  return g=='M'?(c=='N'?'er':'en'):g=='N'?'es':'e';}

/// رێزمانا رستێ: پارچە ➔ رستۆک ➔ پشکنین (جهێ فرمانێ، ئارتیکل، حالەت، پێشگر …)
void grammarDe(GermanCheck E, String text, List<Tok> tk, List<String> L, List<(int, int, String)> ss, void Function(String, int, int, String?, [bool, List<String>]) add, bool mail, List<Finding> out) {
  final V = E.V, LM = E.LM, SEP = E.SEP, DET = E.DET, N = E.N, PL = E.PL, ADJL = E.ADJL, ADVL = E.ADVL, SEIN = E.SEIN, plV = E.PLV, lex = E.lex;
  final fin = E.fin, isFin = E.isFin, isInf = E.isInf, isPart = E.isPart, isV = E.isV, lem = E.lem, conj = E.conj, nounOf = E.nounOf, detFor = E.detFor, isModal = E.isModal;

  String? at(Map<String, String> m, String k)=>m[k];
  String T(int i)=>i>=0&&i<tk.length?tk[i].t:'';
  String l(int i)=>i>=0&&i<tk.length?L[i]:'';
  String txt(int a, int b)=>b>a?text.slice(tk[a].s,tk[b-1].e):'';
  String stemInf(String w){for(final x in [w+'en',w+'n'])if(LM[x]!=null)return x;return '';}
  String adjBase(String w){if(ADJL.has(w))return w;final q0=_r(r'^(best|nächst|letzt|erst|zweit|dritt|viert|fünft|ander|größt|kleinst|jüngst|ältest)(e|en|er|es|em)$').firstMatch(w);if(q0!=null)return q0[1]!;final q=_r(r'^(.{2,}?)(e|en|er|es|em)$').firstMatch(w);if(q==null)return '';final s=q[1]!;
    if(ADJL.has(s))return s;if(ADJL.has(s+'e'))return s+'e';if(s=='teur')return 'teuer';if(s=='hoh')return 'hoch';if(s=='dunkl')return 'dunkel';if(s=='flexibl')return 'flexibel';if(ADJL.has(s.replaceAll(_r(r'r$'),'er')))return s.replaceAll(_r(r'r$'),'er');return '';}
  Det? detOf(int i)=>DET[l(i)]??(l(i)=='ihr'?DET['Ihr']:null);
  bool isDet(int i)=>DET.containsKey(l(i))||quant.has(l(i))||l(i)=='ihr'&&!(i>0&&fin(l(i-1),4)&&!fin(l(i-1),2))&&!(i==1&&fin(l(0),4))&&(isCap(T(i+1))||adjBase(l(i+1))!=''&&isCap(T(i+2)));
  bool zuI(String w){final q=_r(r'^(.{2,}?)zu(.{4,})$').firstMatch(w);return q!=null&&at(SEP,q[1]!+q[2]!)==q[1];}
  Map<String, int>? mor(String w)=>nounOf(w);
  bool known(int i, int s0)=>i==s0&&!(_m(r'^(deutsch|englisch|kurdisch|arabisch|türkisch|persisch|französisch|spanisch)$', l(i))&&isFin(l(i+1)))&&(DET.containsKey(l(i))||ADVL.has(l(i))||subC.has(l(i))||qW.has(l(i))||prepD.has(l(i))||prepA.has(l(i))||prepW.has(l(i))||_m(r'^(ach|oh|hey|na|tja|bitte|danke|ja|nein|alle|viele)$', l(i))||isV(l(i))&&!cntN.has(T(i))&&(mor(T(i))==null||_m(r'^(ich|du|er|sie|es|wir|ihr|bitte|mir|dir|mich|uns)$', l(i+1)))&&lex.at(l(i))<lex.at(T(i))||adjBase(l(i))!=''||impM.has(l(i))||mor(T(i))==null&&!geo.has(T(i))&&stemInf(l(i))!='');
  bool isNoun(int i, int s0)=>isCap(T(i))&&tk[i].w&&!known(i,s0)&&!_m(r'^(Sie|Ihnen|Ihr|Ihre|Ihren|Ihrem|Ihrer|Du|Dir|Dich|Ich|Mir|Mich|Er|Wir|Es|Und|Oder|Aber|Denn|Am|Im|Vom|Zum|Zur|Ins)$', T(i));
  List<String> cellsOf(String w){final m=mor(w),o=<String>[];if(m==null)return o;for(final g in ['M','F','N','P'])for(var q=0;q<4;q++)if((((m[g]??0)>>q)&1)==1)o.add('NADG'[q]+g);return o;}
  bool title(String w)=>_m(r'^(Frau|Herr|Herrn|Familie|Dr|Professor|Onkel|Tante|Doktor)$', w);
  // noun phrase from i (or null)
  Ch? np(int i, int b, int s0, bool subj){var j=i,d=-1;final fuse=i>s0&&_m(r'^(im|am|zum|beim|vom|zur|ins|ans|aufs)$', l(i-1));
    if(!isDet(i)&&!isCap(T(i))&&isV(l(i))&&(subj||l(i)==adjBase(l(i))))return null;
    if(j<b&&isDet(j)){d=j;j++;if(j<b&&_m(r'^(paar|bisschen|wenig)$', l(j)))j++;}
    if(j<b&&(tk[j].n||numW.has(l(j)))){if(d<0)d=j;j++;if(j<b&&T(j)=='.'&&tk[j-1].n)j++;}
    var n0=0;while(j<b&&n0<4&&tk[j].w&&!isNoun(j,s0)&&(adjBase(l(j))!=''||_m(r'^(sehr|ganz|so|besonders|wirklich|viel|mehr|wenig|weniger|etwas|zwei|drei|vier|fünf|erste|ersten|erster|erstes|zweite|zweiten|letzte|letzten|letztes|nächste|nächsten|nächstes|beste|besten|bester|bestes|neue|andere|anderen|anderes|halbe|ganze|ganzen|eigene|eigenen|eigenes)$', l(j))||isPart(l(j).replaceAll(_r(r'(e|en|er|es|em)$'),''))&&_m(r'(e|en|er|es|em)$', l(j))||(d>=0||fuse)&&_m(r'.{3}(e|en|er|es|em)$', l(j))&&(!isV(l(j))||j+1<b&&isNoun(j+1,s0)&&_m(r'^(d|ein|mein|dein|kein)', l(d>=0?d:j)))&&!isDet(j)&&!ADVL.has(l(j))&&!subC.has(l(j))&&!prepW.has(l(j))&&!_m(r'^(oder|aber|ohne|unter|über|hinter|gegen|sondern)$', l(j)))){j++;n0++;}
    if(d>=0&&j==d+1&&j+1<b&&isNoun(j,s0)&&isNoun(j+1,s0)&&_m(r'(e|en|er|es)$', l(j))&&adjBase(l(j))!=''&&ADJL.has(adjBase(l(j)))&&mor(T(j+1))!=null&&tk[j+1].s-tk[j].e==1)j++;
    if(j<b&&isNoun(j,s0)){var h=j;if(title(T(h)))while(h+1<b&&isNoun(h+1,s0)&&tk[h+1].s-tk[h].e<=2)h++;else while(h+1<b&&isNoun(h+1,s0)&&(mor(T(h+1))==null||mor(T(h))==null)&&T(h)!='Name'&&T(h)!='Beruf')h++;
      final c=Ch('N',i,h+1,title(T(j))?h:j==h?h:mor(T(j))!=null?j:h,d);return c;}
    return null;}
  bool timeN(Ch c){final w=T(c.h);if(c.h<c.a)return false;return tmon.has(w)&&_m(r'^(jeden|jede|jedes|nächste|nächsten|nächstes|letzte|letzten|letztes|diese|diesen|dieses|den|die|einen|eine)$', l(c.a))&&_m(r'^(Tag|Woche|Monat|Jahr|Abend|Nachmittag|Vormittag|Morgen|Mal|Nacht|Stunde|Wochenende|Montag|Dienstag|Mittwoch|Donnerstag|Freitag|Samstag|Sonntag|Sommer|Winter|Herbst|Frühling)$', w)||_m(r'^(Uhr|Stunden|Tage|Wochen|Monate|Jahre|Minuten|Mal)$', w)&&c.d>=0&&(tk[c.d].n||numW.has(l(c.d))||quant.has(l(c.d))||c.d+1<c.h&&(tk[c.d+1].n||l(c.d+1)=='paar'||numW.has(l(c.d+1))));}
  // chunks in a sentence
  List<Ch> chunks(int a, int b){final r=<Ch>[];var i=a;
    while(i<b){final w=l(i),x=tk[i];
      if(!x.w&&!x.n){r.add(Ch(_m(r'^[,;:–]$', x.t)||x.t=='-'&&i>a&&x.s>tk[i-1].e?',':x.t=='-'?'U':'.',i,i+1,i,-1));i++;continue;}
      if(subC.has(w)&&!(w=='damit'&&i>a&&tk[i-1].w)&&!(_m(r'^(damit|seitdem)$', w)&&i==a&&isFin(l(i+1)))||w=='als'&&(_m(r'^(ich|du|er|sie|es|wir|ihr|man)$', l(i+1))||(i==a||T(i-1)==',')&&tk.slice(i,b).any((z)=>z.t==','))){r.add(Ch('C',i,i+1,i,-1));i++;continue;}
      if(qW.has(w)||_m(r'^welch(e|er|es|en|em)$', w)){var e=i+1;if(w=='wie'&&quest2.has(l(e))){e++;if(_m(r'^(viel|viele)$', l(e-1))&&isNoun(e,a))e++;}else if(w=='wieviel'&&isNoun(e,a))e++;else if(_m(r'^welch', w)&&isNoun(e,a))e++;else if(w=='was'&&l(e)=='für'){final z=np(e+1,b,a,false);if(z!=null)e=z.b;}
        r.add(Ch('Q',i,e,i,-1));i=e;continue;}
      if(_m(r'^(und|oder|aber|denn|sondern)$', w)){r.add(Ch('K',i,i+1,i,-1));i++;continue;}
      if(_m(r'^(ich|du|er|wir|man)$', w)&&!(isCap(x.t)&&i>a&&w=='er')){r.add(Ch('S',i,i+1,i,-1));i++;continue;}
      if(_m(r'^(mich|dich|mir|dir|ihm|ihn|uns|euch|ihnen|sich|einander)$', w)){r.add(Ch('O',i,i+1,i,-1));i++;continue;}
      if(w=='zu'&&isInf(l(i+1))&&!isCap(T(i+1))){r.add(Ch('Z',i,i+2,i+1,-1));i+=2;continue;}
      if(w=='um'&&i+1<b&&tk[i+1].w&&!numW.has(l(i+1))&&!_m(r'^(halb|viertel|kurz)$', l(i+1))&&!_m(r'^(mich|dich|ihn|sie|es|uns|euch)$', l(i+1))){final z=np(i+1,b,a,false);if(z==null){r.add(Ch('U',i,i+1,i,-1));i++;continue;}}
      // prepositions
      if(w=='bis'&&(_m(r'^(zu|zum|zur|nach|in|ins|an|auf)$', l(i+1)))){r.add(Ch('A',i,i+1,i,-1));i++;continue;}
      if(zuI(w)&&!isCap(x.t)){r.add(Ch('Z',i,i+1,i,-1));i++;continue;}
      if(_m(r'^(um|gegen|bis|ab|nach|vor|seit)$', w)&&(numW.has(l(i+1))||_m(r'^(halb|viertel|kurz|eins|ein)$', l(i+1)))&&!(i+2<b&&isNoun(i+2,a)&&T(i+2)!='Uhr'&&T(i+2)!='Viertel')){var e=i+2;while(e<b&&(numW.has(l(e))||tk[e].n||_m(r'^(uhr|nach|vor|viertel|halb|eins)$', l(e))))e++;r.add(Ch('R',i,e,-1,-1));i=e;continue;}
      final fu=_m(r'^(im|am|zum|beim|vom|zur|ins|ans|aufs)$', w);
      if(fu||prepD.has(w)||prepA.has(w)||prepW.has(w)||prepG.has(w)){final last=i+1>=b||!tk[i+1].w&&!tk[i+1].n||_m(r'^(und|oder|aber|weil|denn)$', l(i+1))&&!isCap(T(i+1));
        if(last){r.add(Ch('X',i,i+1,i,-1));i++;continue;}
        if(_m(r'^(nach|zu)$', w)&&_m(r'^hause?$', l(i+1))){r.add(Ch('A',i,i+2,i,-1));i+=2;continue;}
        if(w=='am'&&_m(r'sten$', l(i+1))&&!isCap(T(i+1))){r.add(Ch('J',i,i+2,i+1,-1));i+=2;continue;}
        if(_m(r'^(bis|von|ab|seit|nach|für|vor|um)$', w)&&(advX.has(l(i+1))||_m(r'^(allem|zu|unten|oben|hinten|vorn|links|rechts)$', l(i+1)))&&!isCap(T(i+1))){r.add(Ch('A',i,i+2,i,-1));i+=2;continue;}
        final z=np(i+1,b,a,false);if(z!=null){final q=Ch('R',i,z.b,z.h,z.d);r.add(q);i=z.b;continue;}
        if(_m(r'^(mich|dich|mir|dir|ihm|ihn|uns|euch|ihnen|sich|sie|ihr|es|einander|du|ich|er|wir)$', l(i+1))||T(i+1)=='Ihnen'){r.add(Ch('R',i,i+2,-1,-1));i+=2;continue;}
        if(tk[i+1].n){var e=i+2;if(T(e)=='.'&&months.has(T(e+1)))e++;if(months.has(T(e))||l(e)=='uhr'||l(e)=='prozent'||l(e)=='euro')e++;r.add(Ch('R',i,e,-1,-1));i=e;continue;}
        if(tk[i+1].w&&(isDet(i+1)||adjBase(l(i+1))!=''||!isV(l(i+1)))){r.add(Ch('R',i,i+2,-1,-1));i+=2;continue;}
        r.add(Ch('X',i,i+1,i,-1));i++;continue;}
      final pc=r.length>0?r[r.length-1]:null;final sj=pc!=null&&(pc.k=='S'||pc.k=='P'&&_m(r'^(es|sie|ihr)$', l(pc.a)));
      if(_m(r'^(heute|morgen|gestern|übermorgen|montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag)$', w)&&_m(r'^(Abend|Morgen|Nachmittag|Vormittag|Mittag|Nacht)$', T(i+1))){r.add(Ch('A',i,i+2,i,-1));i+=2;continue;}
      if(w=='ein'&&(i+1>=b||!tk[i+1].w&&!tk[i+1].n||_m(r'^(und|oder|aber|weil|wenn)$', l(i+1)))){r.add(Ch('X',i,i+1,i,-1));i++;continue;}
      if(i==a&&w=='laut'&&(isDet(i+1)||isCap(T(i+1)))){final z=np(i+1,b,a,false);if(z!=null){r.add(Ch('R',i,z.b,z.h,z.d));i=z.b;continue;}}
      final n=np(i,b,a,sj);
      if(n!=null){n.k=timeN(n)?'A':'N';if(w=='morgen'&&n.a==n.h&&n.b-n.a==1)n.k='A';if(pc!=null&&_m(r'^[NRA]$', pc.k)&&pc.h>=0&&pc.b==n.a&&isCap(T(pc.h))&&n.d==n.a&&_m(r'(er|es)$', l(n.d))&&detOf(n.d)!=null&&(cellsOf(T(n.h)).any((q)=>q[0]=='G'&&detOf(n.d)!.c.contains(q))||_m(r'es$', l(n.d))&&_m(r's$', T(n.h)))&&!(_m(r'^(der|einer|dieser)$', l(n.d))&&n.k=='A')){pc.b=n.b;i=n.b;continue;}
        if(T(n.h)=='Meinung'&&l(n.b)=='nach'){n.k='A';n.b++;}
        r.add(n);i=n.b;continue;}
      if(!isCap(x.t)&&(_m(r'^(leid|weh|schuld|spitze)$', w)||w=='weiß'&&_m(r'^(ist|sind|war|waren)$', l(i-1)))){r.add(Ch('J',i,i+1,i,-1));i++;continue;}
      if(!isCap(x.t)&&_m(r'^(hoch|runter|rauf|entlang|hinauf|hinunter|raus|rein|rüber)$', w)&&(i+1>=b||!tk[i+1].w)){r.add(Ch('X',i,i+1,i,-1));i++;continue;}
      if(x.n||numW.has(w)||w=='halb'){r.add(Ch('M',i,i+1,i,-1));i++;continue;}
      if(_m(r'^(es|sie|ihr|das|dies|alles|jemand|niemand|jeder|etwas|nichts|alle|viele|beide|einer|eine|einen|einem|ein|keinen|keine|keins|welche|der|die|den|dem|diese|dieser|dieses|meine|meins|deine|keiner|andere|einige|mein|dein|ihre)$', w)&&!(w=='meine'&&l(i-1)=='ich')){r.add(Ch('P',i,i+1,i,-1));i++;continue;}
      if(_m(r'^(ach|oh|hey|na|tja|ah|hm)$', w)||(ADVL.has(w)||advX.has(w))&&!(w=='bitte'&&l(i-1)=='ich'&&i-1==a)&&!(w=='danke'&&(l(i-1)=='ich'||l(i+1)=='dir'||l(i+1)=='ihnen'))){r.add(Ch('A',i,i+1,i,-1));i++;continue;}
      if(isV(w)&&(!isCap(x.t)||i==a)&&!(ADJL.has(w)&&!isFin(w)&&!isPart(w))){final f=isFin(w),q=isInf(w),p=isPart(w);
        final k=f&&q?'W':f&&p?'Y':q&&p?'Y':f?'V':q?'I':'T';r.add(Ch(k,i,i+1,i,-1));i++;continue;}
      if(adjBase(w)!=''){r.add(Ch('J',i,i+1,i,-1));i++;continue;}
      if((!isCap(x.t)||i==a)&&(stemInf(w)!=''&&w.length>2||_m(r'^(gib|nimm|lies|sprich|hilf|iss|sieh|triff|vergiss|wirf|sei)$', w))){r.add(Ch('V',i,i+1,i,-1));i++;continue;}
      r.add(Ch('U',i,i+1,i,-1));i++;}
    return r;}
  bool isVk(Ch c)=>_m(r'^[VWY]$', c.k);
  List<String> vl(Ch c){final im=at(impM,l(c.a));if(im!=null)return [im];final o=lem(l(c.a));return o.length>0? [...o]:(stemInf(l(c.a))!=''? [stemInf(l(c.a))]:[]);}
  String? cj(Ch c, int p){if(p<0)return null;final w=l(c.a);final f=conj(w,p);if(f!=null)return f;final s=stemInf(w);return s==''?null:conj(s,p);}
  bool fits(Ch c, int p)=>fin(l(c.a),p);
  // person in a subject chunk (-1 = not clear)
  int pers(Ch c){final w=l(c.a);if(c.k=='S')return w=='ich'?0:w=='du'?1:w=='wir'?3:2;
    if(c.k=='P')return _m(r'^(es|das|dies|alles|jemand|niemand|jeder|etwas|nichts|einer|der|dieser|dieses|keiner)$', w)?2:w=='alle'||w=='viele'||w=='beide'||w=='einige'?5:-1;
    if(c.k=='N'){final m=mor(T(c.h));if(m==null)return c.d<0&&isCap(T(c.h))&&c.b-c.a==1&&geo.has(T(c.h))?2:-1;final dt=c.d>=0?detOf(c.d):null;if(c.d>=0&&dt==null)return l(c.d)=='aller'?-1:tk[c.d].n&&T(c.d)!='1'||numW.has(l(c.d))||quant.has(l(c.d))?5:-1;
      var s=false,p=false;for(final g in ['M','F','N'])if(((m[g]??0)&1)==1&&(dt==null||dt.c.contains('N'+g)))s=true;if(((m['P']??0)&1)==1&&(dt==null||dt.c.contains('NP')))p=true;
      return s&&!p?2:p&&!s?5:-1;}
    return -1;}
  String gen(String w){final c=cellsOf(w);for(final q in ['NM','NF','NN'])if(c.contains(q))return q[1];return '';}
  String withPrep(String p, String g, String cs, bool ei){final d=detFor(ei?'ein':'der',cs+g)??'';if(!ei){final f=at(mapF,p+' '+d);if(f!=null)return f;}return p+' '+d;}
  String lcw(int i, int s0)=>i==s0&&!(mor(T(i))!=null&&!known(i,s0)&&isNoun(i,s0))&&!_m(r'^(Sie|Ihnen|Ihr|Ihre|Ihren|Ihrem|Ihrer)$', T(i))&&(lex.has(l(i))||isV(l(i))||DET.containsKey(l(i)))?l(i):T(i);
  // text in a token range without the capital in the sentence start
  String low(int a, int b, int s0)=>b>a?lcw(a,s0)+text.slice(tk[a].e,tk[b-1].e):'';
  void put(String k, int a, int b, String s, int s0, bool soft, List<String> arg){final f=a==s0?cap(s):s;if(f!=txt(a,b))add(k,tk[a].s,tk[b-1].e,f,soft,arg);}
  bool mt(List<Ch> c)=>c.length>0;
  for(final (si,(a,b,end)) in ss.indexed){
    if(b-a<2)continue;
    final all=chunks(a,b);
    // ── clauses
    final cl=<List<Ch>>[];var cur=<Ch>[];var hasV=false;
    for(var q=0;q<all.length;q++){final c=all[q];
      if(c.k==','||c.k=='.'){if(mt(cur))cl.add(cur);cur=<Ch>[];hasV=false;continue;}
      if(c.k=='K'&&hasV&&all.slice(q+1).any((x)=>isVk(x))){var v2=false;final md=cur.any((x)=>x.k=='V'&&(isModal(l(x.a))||_m(r'^(werde|wirst|wird|werden|würde|würdest|würden|mag|möchte|möchten)$', l(x.a))||_m(r'^(habe|hast|hat|haben)$', l(x.a))))||cur.any((x)=>x.k=='W'&&_m(r'^(können|müssen|wollen|möchten|sollen|dürfen|werden|haben)$', l(x.a)));for(var z=q+1;z<all.length&&all[z].k!=','&&all[z].k!='K';z++)if(isVk(all[z])&&(!md||all[z].k=='V'||all[z].k=='W'&&z>q+1&&_m(r'^[SPN]$', all[z-1].k)&&pers(all[z-1])!=2&&!(all[z-1].k=='N'&&z+1>=all.length)))v2=true;if(v2){cl.add(cur);cur=[c];hasV=false;continue;}}
      if(c.k=='C'&&mt(cur)&&!(cur.length==1&&_m(r'^[KA]$', cur[0].k))){cl.add(cur);cur=[c];hasV=false;continue;}
      if(c.k=='Q'&&mt(cur)&&hasV&&q>0&&!_m(r'^[KRX]$', all[q-1].k)&&l(c.a)!='wie'){if(tk[c.a-1].w&&cur.any((x)=>vl(x).any((z)=>askV.has(z))))add('comma',tk[c.a-1].s,tk[c.a-1].e,T(c.a-1)+',',true,[T(c.a)]);cl.add(cur);cur=[c];hasV=false;continue;}
      cur.add(c);if(isVk(c))hasV=true;}
    if(mt(cur))cl.add(cur);
    final skipS=L.slice(a,b).any((x)=>_m(r'^(je|desto|umso|entweder|weder|zwar)$', x));var prevAsk=false,prevSub=false,prevP=-1,prevMod=false,prevSein=false;
    for(var q=1;q<cl.length;q++){final k=cl[q][0];if(k.k=='K'&&_m(r'^(aber|sondern|denn)$', l(k.a))&&k.a>a&&tk[k.a-1].w&&!isVk(cl[q-1][cl[q-1].length-1])&&cl[q].length>2&&cl[q].slice(1).any((x)=>isVk(x)))add('comma',tk[k.a-1].s,tk[k.a-1].e,T(k.a-1)+',',true,[l(k.a)]);}
    for(var ci=0;ci<cl.length;ci++){
      final co=cl[ci];final k0=co[0].k=='K'?1:0;final c=co.slice(k0);if(c.length==0)continue;
      final ca=c[0].a,cb=c[c.length-1].b;final s0=a;
      final isSub=c[0].k=='C',isQ=c[0].k=='Q';
      final rel=skipS||ci>0&&k0==0&&_m(r'^(der|die|das|den|dem|denen|dessen|deren)$', l(ca))&&text.slice(tk[ca].s-2,tk[ca].s).contains(',')||ci>0&&k0==0&&c[0].k=='R'&&c[0].h<0;
      // resolve ambiguous verbs
      final um0=c[0].k=='U'&&l(ca)=='um';if(um0)for(final x in c)if(x.k=='W')x.k='I';
      var nf=0;for(final x in c)if(x.k=='V')nf++;
      if(nf>0){for(final x in c){if(x.k=='W')x.k='I';else if(x.k=='Y')x.k='T';}}
      else{var u=-1;final y=c.map((x)=>isVk(x)).toList();final mo=c.findIndexI((x,z)=>y[z]&&isModal(l(x.a)));if(isSub||rel||isQ&&!(y.length>1&&y[1])&&(ci>0&&prevAsk||y[y.length-1]&&isModal(l(c[c.length-1].a))&&!(ci==0&&y.indexOf(true)<c.length-1))){u=mo>=0?mo:y.lastIndexOf(true);}else u=y.indexOf(true);
        for(var z=0;z<c.length;z++)if(y[z]&&z!=u)c[z].k=c[z].k=='Y'?'T':'I';else if(z==u)c[z].k='V';}
      final v=c.findIndex((x)=>x.k=='V');
      final V0=v>=0?c[v]:null,vL=V0!=null?vl(V0):<String>[];
      bool has(String z)=>vL.contains(z);final last=c[c.length-1];
      final mod=V0!=null&&(isModal(l(V0.a))||_m(r'^(mag|magst|mögen|mögt)$', l(V0.a))||has('werden')||_m(r'^würde', l(V0.a)));
      // subject
      var su=-1;for(var z=0;z<c.length;z++)if(c[z].k=='S'){su=z;break;}
      if(su<0&&v>0&&(c[v-1].k=='P'||c[v-1].k=='N'))su=v-1;
      if(su<0&&v>1&&c[v-1].k=='R'&&c[v-2].k=='N'&&c[v-2].d>=0&&v==2)su=0;
      if(su<0&&v>=0&&v+1<c.length&&(c[v+1].k=='P'||c[v+1].k=='N'&&c[v+1].d>=0))su=v+1;
      if(su<0&&isSub&&c.length>1&&(c[1].k=='P'||c[1].k=='N'))su=1;
      final sp=su>=0?pers(c[su]):-1;
      final embed=ci>0&&isQ&&prevAsk;
      // ── noun phrases
      final mv2x=vL.any((q)=>motion.has(q)||motion2.has(q))||c.any((q)=>(q.k=='I'||q.k=='T')&&lem(l(q.a)).any((o)=>motion.has(o)||motion2.has(o)));
      for(var z=0;z<c.length;z++){final x=c[z];if(x.k!='N'&&x.k!='R'&&x.k!='A'||x.h<0)continue;final w=T(x.h),pre=x.k=='R'?l(x.a):'';
        if(x.k=='A'&&x.d<0)continue;if(x.k=='A'&&_m(r'^(Tagen|Monaten|Jahren)$', w)&&(tk[x.d].n||numW.has(l(x.d)))&&x.a>a&&!prepD.has(l(x.a-1))&&!_m(r'^(vor|in|an|zwischen|von|innerhalb|zu)$', l(x.a-1))){add('dativN',tk[x.h].s,tk[x.h].e,w.slice(0,-1),false,[w.slice(0,-1)]);continue;}var nameG=false;for(var j=x.a;j<x.h;j++)if(isCap(T(j))&&j>a&&j!=x.d&&!(j==x.d+1&&x.h==j+1&&ADJL.has(adjBase(l(j)))))nameG=true;if(nameG||x.h>x.a&&x.d<0&&x.k=='N'&&isCap(T(x.a))&&adjBase(l(x.a))=='')continue;
        final m=mor(w);
        // zwei Bruder ➔ Brüder
        if(x.d>=0&&m!=null){final dn=x.d+1<x.h&&l(x.d+1)=='paar'&&_m(r'^ein', l(x.d)),two=tk[x.d].n&&!_m(r'^(1|0)$', T(x.d))&&!_m(r'[.:]', T(x.d))&&!_m(r'^(1[5-9]|20)\d\d$', T(x.d))&&T(x.d+1)!='.'&&l(x.a-1)!='zu'||numW.has(l(x.d))||_m(r'^(viele|einige|mehrere|wenige|vielen|wenigen)$', l(x.d))||dn;
          final mid=x.d+1<x.h&&(tk[x.d+1].n||numW.has(l(x.d+1)));final p1=at(PL,w);
          if((two||mid)&&m['P']==null&&p1!=null&&!_m(r'^(Arbeit|Wasser|Zeit|Musik|Obst|Uhr|Euro|Grad|Prozent|Kilo|Liter|Meter|Mal|Stück|Gramm|Personen|Mann|Dollar|Cent|Mark|Dutzend|Campus|Zoll)$', w)&&adjBase(w.toLowerCase())==''&&!isPart(w.toLowerCase().replaceAll(_r(r'e$'),''))){final dat=x.k=='R'&&(prepD.has(pre)||pre=='vor'||pre=='in'&&tmon.has(w));add('plural2',tk[x.h].s,tk[x.h].e,dat&&!_m(r'[ns]$', p1)?p1+'n':p1,false,[txt(x.d,x.h),p1]);continue;}
          if((two||mid)&&x.k=='R'&&(prepD.has(pre)||pre=='vor'||pre=='in'&&tmon.has(w))&&m['P']!=null&&(m['P']!&4)==0&&mor(w+'n')!=null&&!_m(r'^(Meter|Liter|Kilometer|Zentimeter)$', w)){add('num',tk[x.h].s,tk[x.h].e,w+'n',false,[pre]);continue;}}
        if(x.d>=0&&l(x.d)=='viele'&&massN.has(w)&&x.h==x.d+1&&x.k=='N'){put('viel',x.d,x.d+1,'viel',a,false,[w]);continue;}
        if(m!=null&&x.k=='R'&&x.d==x.a+1&&prepD.has(pre)&&_m(r'^(viele|einige|mehrere|verschiedene|andere|beide|alle|wenige)$', l(x.d))&&x.h==x.d+1&&m['P']!=null){final nd=(m['P']!&4)==0&&mor(w+'n')!=null;add('plD',tk[x.d].s,tk[x.h].e,l(x.d)+'n '+(nd?w+'n':w),false,[pre]);continue;}
        // für deine Kindern ➔ Kinder
        if(m!=null&&_m(r'n$', w)&&m['M']==null&&m['F']==null&&m['N']==null&&m['P']==4&&x.d>=0&&detOf(x.d)!=null&&!detOf(x.d)!.c.contains('DP')&&(x.k=='R'&&prepA.has(pre)||x.k=='N'&&(z==su||vL.any((q)=>akkV.has(q))))&&mor(w.slice(0,-1))!=null){add('dativN',tk[x.h].s,tk[x.h].e,w.slice(0,-1),false,[w.slice(0,-1)]);continue;}
        // Angst vor die ➔ der
        if(m!=null&&x.k=='R'&&pre=='vor'&&T(x.a-1)=='Angst'&&x.d==x.a+1&&detOf(x.d)!=null&&!cellsOf(w).any((q)=>q[0]=='D'&&detOf(x.d)!.c.contains(q))){final g=gen(w)!=''?gen(w):'P';final f=detFor(detOf(x.d)!.b,'D'+g);if(f!=null){put('prepC',x.d,x.d+1,f,a,false,['vor','D']);continue;}}
        // ein Frage ➔ eine
        if(m!=null&&x.d>=0&&x.k=='N'&&detOf(x.d)!=null&&_m(r'^(eine|keine|meine|deine|seine|unsere|ihre)$', l(x.d))&&gen(w)=='N'&&m['F']==null&&m['P']==null&&m['M']==null&&x.h==x.d+1){put('gender',x.d,x.d+1,l(x.d).slice(0,-1),a,false,[w,'N']);continue;}
        if(m!=null&&x.d>=0&&x.k=='N'&&detOf(x.d)!=null&&_m(r'^(ein|kein|mein|dein|sein|unser|euer|ihr)$', l(x.d))&&gen(w)=='F'&&m['M']==null&&m['N']==null&&m['P']==null&&!_m(r'^(mal|bisschen|paar)$', l(x.d+1))){final f=l(x.d)=='euer'?'eure':T(x.d)+'e';add('gender',tk[x.d].s,tk[x.d].e,f,false,[w,'F']);continue;}
        // ein Balkon ➔ einen (object)
        if(m!=null&&x.k=='N'&&x.d>=0&&z>v&&v>=0&&z!=su&&detOf(x.d)!=null&&_m(r'^(ein|mein|dein|kein|sein|unser|der|ihr|dieser|jeder)$', l(x.d))&&(su<0&&v==0&&V0!=null&&end!='?'&&(impM.has(l(V0.a))||stemInf(l(V0.a))!='')||su>=0&&(c[su].k=='S'||c[su].k=='P'&&_m(r'^(es|sie)$', l(c[su].a))||c[su].k=='N'&&su<v&&(c[su].d>=0||mor(T(c[su].h))==null)))&&(vL.any((q)=>akkV.has(q))||mod&&last.k=='I'&&lem(l(last.a)).toList().any((q)=>akkV.has(q))||last.k=='T'&&lem(l(last.a)).toList().any((q)=>akkV.has(q))||mod&&!c.any((q)=>q.k=='I'))&&!(su>=0&&l(c[su].a)=='es'&&!has('geben'))&&!_m(r'^(sein|werden|heißen|bleiben|scheinen)$', vL[0])&&!has('sein')&&!has('werden')&&!has('heißen')&&!has('bleiben')&&!has('kosten')&&!c.any((q)=>q.k=='I'&&_m(r'^(werden|sein|bleiben|heißen)$', l(q.a)))&&!_m(r'^(als|wie)$', l(x.a-1))&&(m['M']??0)>0&&((m['M']??0)&1)==1&&m['F']==null&&m['N']==null&&!(l(x.d)=='der'&&m['P']!=null&&(c[z-1].k=='N'||c[z-1].k=='R'))&&!c.slice(v+1,z).any((q)=>q.k=='V')&&!_m(r'^(Monat|Tag|Abend|Morgen)$', w)){final f=l(x.d)=='der'?'den':_m(r'er$', l(x.d))&&_m(r'^(dies|jed)', l(x.d))?T(x.d).replaceAll(_r(r'er$'),'en'):T(x.d)+'en';add('akk',tk[x.d].s,tk[x.d].e,f,false,[w]);continue;}
        // mit meine Kinder ➔ meinen Kindern
        if(m!=null&&x.k=='R'&&prepD.has(pre)&&m['M']==null&&m['F']==null&&m['N']==null&&((m['P']??0)&1)==1){final dt=x.d>=0?detOf(x.d):null;final noD=(m['P']!&4)==0&&mor(w+'n')!=null;final f=dt!=null&&!dt.c.contains('DP')?detFor(dt.b,'DP'):null;
          if(f!=null&&x.d+1==x.h&&!_m(r'm$', l(x.d))&&(plV.has(w)||w=='Eltern'||w=='Geschwister'||w=='Großeltern')){add('plD',tk[x.d].s,tk[x.h].e,f+' '+(noD?w+'n':w),false,[pre]);continue;}
          if(noD&&plV.has(w)&&(x.d<0&&x.h==x.a+1||dt!=null&&dt.c.contains('DP'))&&!(pre=='von'&&x.d<0)){add('plD',tk[x.h].s,tk[x.h].e,w+'n',false,[pre]);continue;}}
        // Ich wohne in dritten Stock ➔ im
        if(m!=null&&x.k=='R'&&x.d<0&&_m(r'^(in|an|bei|zu|von)$', pre)&&x.h>x.a+1&&_m(r'en$', l(x.a+1))&&adjBase(l(x.a+1))!=''&&m['P']==null&&_m(r'^[MN]$', gen(w))){put('artikelP',x.a,x.a+1,at(mapF,pre+' dem')??'im',a,false,[w,pre]);continue;}
        // where? ➔ dative
        if(m!=null&&x.k=='R'&&x.d==x.a+1&&(_m(r'^(in|an|auf)$', pre)||_m(r'^(neben|vor|hinter|unter|über|zwischen)$', pre)&&vL.any((q)=>_m(r'^(stehen|liegen|sitzen|wohnen|sein|parken|warten)$', q)))&&detOf(x.d)!=null&&v>=0&&(z<v&&z>0&&c[z-1].k=='N'||z==0&&v==1&&pre=='in'&&!mv2x||vL.any((q)=>_m(r'^(wohnen|leben|arbeiten|studieren|bleiben|sitzen|liegen|stehen|parken|übernachten|warten)$', q))||pre=='in'&&(vL.any((q)=>stay2.has(q))&&!c.any((q)=>q.k=='T')||last.k=='T'&&lem(l(last.a)).toList().any((q)=>stay2.has(q))||c.any((q)=>q.k=='T'&&lem(l(q.a)).contains('aufwachsen')))||has('sein')&&!c.any((q)=>q.k=='T')||has('geben')&&L.slice(ca,cb).contains('es'))&&(z>v||has('geben')||has('sein')&&z==0||z<v&&z>0&&c[z-1].k=='N'||z==0&&v==1&&pre=='in'&&!mv2x&&_m(r'^(mein|dein|sein|ihr|unser|der|dies)$', detOf(x.d)!.b))&&(cntN.has(w)||w=='Freizeit'||has('wohnen')||has('leben'))&&!c.any((q)=>q.k=='I'||q.k=='X'||has('sein')&&q.k=='J'&&z>v)&&!(has('warten')&&pre=='auf')){final dt=detOf(x.d)!;final g3=['M','F','N'].filter((q)=>((m[q]??0)&2)==2&&dt.c.contains('A'+q)),dd=cellsOf(w).any((q)=>q[0]=='D'&&dt.c.contains(q));
          final g4=g3.length>0?g3[0]:!dd&&!cellsOf(w).any((q)=>dt.c.contains(q)&&q[0]!='N')?gen(w):'';if(g4!=''&&!dd){final f=dt.b=='der'?withPrep(pre,g4,'D',false):pre+' '+(detFor(dt.b,'D'+g4)??'');put('wo',x.a,x.d+1,f,a,false,[w]);continue;}}
        // die Deutsche Sprache
        if(m!=null&&x.d>=0&&x.h==x.d+2&&isCap(T(x.d+1))&&_m(r'(e|en|er|es)$', l(x.d+1))&&adjBase(l(x.d+1))!=''&&ADJL.has(adjBase(l(x.d+1)))&&!_m(r'^(Bahn|Bank|Post|Welle|Kreuz|Meer|Platz)$', w)){add('low',tk[x.d+1].s,tk[x.d+1].e,l(x.d+1),false,[T(x.d+1)]);continue;}
        // endings in adjectives
        if(m!=null){var cs=cellsOf(w);final dt=x.d>=0?detOf(x.d):null;final skip=x.d>=0&&dt==null;if(dt!=null)cs=cs.filter((q)=>dt.c.contains(q));
          final fu=_m(r'^(im|am|zum|beim|vom)$', pre)?'D':pre=='zur'?'D':_m(r'^(ins|ans|aufs)$', pre)?'A':'';
          var pc=fu!=''?fu:prepD.has(pre)?'D':prepA.has(pre)?'A':'';if(pc!=''){final c2=cs.filter((q)=>q[0]==pc);if(c2.length>0)cs=c2;else cs=[];}
          else if(pre!=''&&prepW.has(pre)){final c2=cs.filter((q)=>q[0]=='D'||q[0]=='A');cs=c2;}
          else if(x.k=='N')cs=cs.filter((q)=>q[0]!='G'||dt!=null&&_m(r'^(des|eines|meines|deines|unseres|seines|ihres)$', l(x.d)));
          if(x.k=='N'&&su==z&&v>z)cs=cs.filter((q)=>q[0]=='N').length>0?cs.filter((q)=>q[0]=='N'):cs;
          if(cs.length>0&&!skip&&(dt!=null||fu!=''||x.k=='R'||x.d<0)){
            final cn=x.d<0&&fu==''&&cntN.has(w)&&!amb.has(w)&&!cs.any((q)=>q[1]=='P');
            for(var j=(x.d>=0?x.d+1:x.k=='R'?x.a+1:x.a);j<x.h;j++){final base=adjBase(l(j));if(base==''||l(x.h).startsWith('zeit')||tk[j].n||j==a&&isCap(T(j))&&x.d<0&&x.k=='N'&&false)continue;
              if(_m(r'^(ungefähr|ganz|viel|mehr|wenig|so|sehr|lila|rosa|prima|extra|super|orange)$', l(j)))continue;
              var ed=l(j)==base?'':l(j).slice(base=='teuer'?4:base=='hoch'?3:base=='dunkel'?5:_m(r'e$', base)&&l(j).startsWith(base.slice(0,-1))?base.length-1:base.length);if(l(j)==base&&_m(r'e$', base))ed='e';
              if(ed==''&&j+1<x.h&&tk[j+1].w)continue; // „ganz gut besucht“, „schön warm“
              if(_m(r'^(sch|st)', ed))continue;
              final oks=cs.map((q)=>adjEnd(dt!=null?dt.b:fu!=''?'der':'',dt!=null?l(x.d):'',q)).toList();
              if(ed!=''&&(oks.contains(ed)||x.d<0&&fu==''&&ed=='er'&&cellsOf(w).any((q)=>q=='GP'||q=='GF')))continue;if(ed!=''&&!_m(r'^(e|en|er|es|em)$', ed))continue;
              if(cn&&x.k=='N'&&ed==''&&at(PL,w)!=null&&z>v&&v>=0&&!has('sein')&&_m(r'^[F]$', gen(w))){put('adjpl',j,x.h+1,adjStem(base)+'e '+(at(PL,w)??''),a,false,[w,at(PL,w)??'']);break;}
              if(l(j)=='lange'&&x.d<0||adjBase(w.toLowerCase())!=''&&!cntN.has(w)&&!_m(r'^(Abend|Grün|Rot|Blau)$', w)&&_m(r'(te|ne|e|er|en)$', w)&&isPart(w.toLowerCase().replaceAll(_r(r'(e|er|en)$'),''))||ed==''&&x.d<0&&fu==''&&!adjB.has(base)||_m(r'^solch', base)||ed==''&&x.d<0&&!(cntN.has(w)&&fu==''||m['P']!=null&&gen(w)=='')||ed==''&&_m(r'^(täglich|kurz|schnell|laut|spät|früh|genau|ungefähr|gut)$', base))continue;
              if(cn)continue; // the article is missing first
              var best='';final pri=(x.k=='R'?'DAN':su==z&&z<v||has('sein')||has('werden')?'NAD':'AND').split('');for(final p in pri)if(best=='')for(var q=0;q<cs.length;q++)if(cs[q][0]==p){best=oks[q];break;}
              if(best!=''&&best!=ed)put('adj',j,j+1,adjStem(base)+best,a,false,[base,txt(j+1,x.h+1)]);}}}
        // dates: 5 Mai
        if(x.d>=0&&tk[x.d].n&&months.has(w)&&x.h==x.d+1&&!_m(r'[.:]', T(x.d)))add('datum',tk[x.d].s,tk[x.d].e,T(x.d)+'.',false,[w]);
        if(x.d>=0)continue;
        final j0=x.k=='R'?x.a+1:x.a,ad=j0<x.h&&adjBase(l(j0))!='';if(x.k=='R'&&_m(r'^(im|am|zum|beim|vom|zur|ins|ans|aufs)$', pre))continue;
        String adOK(String cs){if(!ad)return '';final o=<String>[];for(var j=j0;j<x.h;j++){final bs=adjBase(l(j));o.add(bs==''?l(j):adjStem(bs)+cs);}return o.join(' ')+' ';}
        final g=gen(w);final coord=z>0&&c[z-1].k=='K'||z+1<c.length&&c[z+1].k=='K'||z>0&&c[z-1].k=='N'&&z-1!=su||z+1<c.length&&c[z+1].k=='N'&&c[z+1].d<0||T(x.a-1)==','&&x.a>a||T(x.b)==','&&!_m(r'^(weil|dass|wenn|ob|aber|denn|wo|wie|was|die|der|das)$', l(x.b+1));
        final nx=T(x.b);if(x.b-1>x.h)continue;if(z>0&&c[z-1].k=='U')continue;if((_m(r'^\d', nx)||numW.has(nx)||_m(r'^[A-Z]$', nx)))continue;
        final mv=vL.any((q)=>motion.has(q))||c.any((q)=>(q.k=='I'||q.k=='T'||q.k=='Z')&&lem(l(q.h)).any((o)=>motion.has(o))),mv2=mv||vL.any((q)=>motion2.has(q))||c.any((q)=>(q.k=='I'||q.k=='T')&&lem(l(q.h)).any((o)=>motion2.has(o)));
        // ── places without / with a wrong preposition
        if(x.k=='N'&&(geo.has(w)||geoDet.has(w))&&x.a==x.h&&z!=su&&v>=0&&z>v){final gd=at(geoDet,w);var f='';
          if(vL.any((q)=>_m(r'^(wohnen|leben|arbeiten|sein|bleiben|studieren)$', q))&&!has('sein'))f=gd!=null?(gd=='den'?'im ':'in der ')+w:'in '+w;else if(has('kommen')&&!c.any((q)=>q.k=='R'&&_m(r'^(aus|nach)$', l(q.a)))&&c[c.length-1].k!='X')f=gd!=null?(gd=='den'?'aus dem ':'aus der ')+w:'aus '+w;else if(mv)f=gd!=null?'in '+gd+' '+w:'nach '+w;
          if(f!=''){add('ortprep',tk[x.a].s,tk[x.h].e,f,false,[w]);continue;}}
        if(x.k=='R'&&geoDet.has(w)&&x.h==x.a+1){final gd=at(geoDet,w)??'';final f=pre=='nach'||pre=='in'&&mv||pre=='zu'?'in '+gd:pre=='in'?(gd=='den'?'im':'in der'):pre=='aus'?(gd=='den'?'aus dem':'aus der'):'';if(f!=''&&!(w=='USA'&&pre=='aus')){final f2=_m(r'^(USA|Niederlande)$', w)?f.replaceFirst('in der','in den').replaceFirst('aus der','aus den'):f;put('landart',x.a,x.a+1,f2,a,false,[w]);continue;}}
        if(x.k=='R'&&geo.has(w)&&x.h==x.a+1&&mv&&(pre=='zu'||pre=='bei'||pre=='auf')&&!_m(r'^(Bus|Zug)$', w)){put('nachland',x.a,x.a+1,'nach',a,false,[w]);continue;}
        if(x.k=='R'&&pre=='zu'&&x.h==x.a+1&&_m(r'^(Arbeit|Post|Bank|Polizei)$', w)){put('artikelP',x.a,x.a+1,'zur',a,false,[w,pre]);continue;}
        if(m==null||g==''||!cntN.has(w)||_m(r'^(Oma|Opa|Übung)$', w)||vL.any((q)=>_m(r'^(essen|trinken|liegen)$', q))&&_m(r'^(Torte|Pizza|Salat|Suppe|Kuchen|Ei|Glas|Orange)$', w)||c.any((q)=>q.k=='I'&&_m(r'^(essen|trinken|kochen|machen)$', l(q.a)))&&_m(r'^(Torte|Pizza|Salat|Suppe|Kuchen|Ei|Orange)$', w))continue;
        if(x.k=='N'){if(coord&&!(z==su&&z<v))continue;
          if(z>0&&_m(r'^(als|wie|pro|je|per|von|statt)$', l(x.a-1)))continue;if(x.a>a&&_m(r'^[„"“”:(\/]$', T(x.a-1)))continue;
          final f2=mv?at(placeAcc,w):null;
          if(v>=0&&z>v&&mv&&f2!=null&&!ad&&!(has('fahren')&&vehicle.has(w))){add('ortprep',tk[x.a].s,tk[x.h].e,f2,false,[w]);continue;}
          if(_m(r'^(Hütte|Leute|Häute|Heute)$', w)&&mv&&z>v){add('heute',tk[x.a].s,tk[x.h].e,'heute',false,[w]);continue;}
          if(amb.has(w)&&!(z==su&&z<v&&V0!=null&&fits(V0,2)&&w=='Zimmer')||person.has(w)&&z<v||w=='Kind'&&has('sein'))continue;
          if(v>=0&&z>v&&!mv&&!has('sein')&&!has('werden')&&!has('heißen')&&!has('bleiben')&&!(last.k=='I'&&_m(r'^(werden|sein|bleiben)$', l(last.a)))&&!(has('haben')&&_m(r'^(Internet|Deutschkurs|Kurs|Sprachkurs|Prüfung|Hausaufgabe|Besuch|Schule)$', w))&&!(has('verstehen')&&w=='Bahnhof')&&!(has('spielen')&&_mi(r'(ball|Tennis|spiel|Theater|Karten)$', w))&&!(has('fahren')&&vehicle.has(w))&&!c.any((q)=>q.k=='I'&&_m(r'^(fahren|spielen)$', l(q.a)))){final nom=has('kosten')||z==su||isQ&&su<0;final cs=nom?'N':'A';final d2=nom?detFor('der','N'+g):detFor('ein','A'+g);if(d2!=null&&!(z>0&&_m(r'^[AJ]$', c[z-1].k)&&_m(r'^(viel|wenig|kein|mehr|etwas|genug)$', l(c[z-1].a))))put('artikel',x.a,x.h+1,d2+' '+(nom?adOK('e'):adOK(cs=='A'&&g=='M'?'en':g=='N'?'es':'e'))+w,a,false,[w,g]);continue;}
          if(z==0&&v==1&&V0!=null&&fits(V0,2)&&g!=''){final d2=detFor('der','N'+g)??'';put('artikel0',x.a,x.h+1,d2+' '+adOK('e')+w,a,false,[w,g]);continue;}
          if(z==0&&v>1&&V0!=null&&fits(V0,2)&&c[1].k=='R'){final d2=detFor('der','N'+g)??'';put('artikel0',x.a,x.h+1,d2+' '+adOK('e')+w,a,false,[w,g]);continue;}
          if(isQ&&has('sein')&&z>v&&_m(r'^(wo|wie)$', l(ca))&&!person.has(w)&&!ad&&v==1&&z==2){put('artikel',x.a,x.h+1,(detFor('der','N'+g)??'')+' '+w,a,false,[w,g]);continue;}
          if(has('sein')&&z>v&&(c[0].k=='P'||ad&&su>=0&&su<v)&&(!person.has(w)||ad)){final d2=detFor('ein','N'+g);if(d2!=null)put('artikel',x.a,x.h+1,d2+' '+adOK(g=='M'?'er':g=='N'?'es':'e')+w,a,false,[w,g]);}
          continue;}
        // preposition + noun without an article
        if(coord&&!_m(r'^(zu|nach|in)$', pre))continue;if(_m(r'^(ohne|als|pro|per|ab|bis|wegen|trotz|statt|außer|gegen|um|während|zwischen|über|durch|unter|hinter|neben)$', pre))continue;
        if(pre=='mit'&&!(vehicle.has(w)||person.has(w)&&!_m(r'^(Kind|Kinder|Familie|Frau|Mann|Eltern|Freunde|Freunden|Freundinnen|Geschwister)$', w)))continue;
        if(pre=='von'&&!(person.has(w)||_m(r'^(Haus|Wohnung|Schule|Stadt|Bahnhof|Firma|Auto|Chef|Kurs|Party)$', w)))continue;
        if(pre=='aus'&&!_m(r'^(Haus|Wohnung|Schule|Stadt|Dorf|Zimmer|Krankenhaus)$', w))continue;if(pre=='für'&&!_m(r'^(Einladung|Geschenk|Nachricht|E-Mail|Brief|Party|Hilfe|Kurs|Prüfung|Wohnung|Auto|Termin|Schule|Antwort|Feier|Stelle|Hochzeit)$', w))continue;
        if(_m(r'^(nach|zu|in|auf|an|vor|bei|seit)$', pre)&&_m(r'^(Post|Land|Platz|Reise|Besuch|Bild|Sprache|Text|Wort|Bar|Karte|Familie|Arbeit|Kind|Nummer)$', w))continue;
        if(pre=='in'&&w=='Frage'||pre=='an'&&w=='Stelle'||ad&&_m(r'(er|em)$', l(j0)))continue;
        if(pre=='seit'||pre=='bei'&&amb.has(w))continue;
        if(pre=='nach'||pre=='zu'||pre=='in'&&person.has(w)){final f=person.has(w)||!placeAcc.has(w)?withPrep('zu',g,'D',false):'';final t2=f!=''?f+' '+adOK('en')+w:at(placeAcc,w)??'';final timeOK=pre=='nach'&&(!mv||tmon.has(w)&&w!='Schule');if(!timeOK&&(pre!='in')&&!(pre=='zu'&&!mv2&&!person.has(w)))put(pre=='zu'?'artikelP':'zurP',x.a,x.h+1,t2,a,false,[w,pre]);continue;}
        final cs=prepD.has(pre)?'D':prepA.has(pre)?'A':(mv2&&!(has('kommen')&&false)?'A':'D');
        final ei=_m(r'^(in|bei)$', pre)&&_m(r'^(Haus|Wohnung|Hotel|Dorf|Firma|Restaurant|Zimmer|Laden|Geschäft|Fabrik|Hütte|Zelt)$', w)&&cs=='D';
        put('artikelP',x.a,x.h+1,(pre=='für'&&w=='Einladung'?'für die':withPrep(pre,g,cs,ei))+' '+adOK(cs=='D'||g=='M'?'en':'e')+w,a,false,[w,pre]);
      }
      // ── nach meinem Freund ➔ zu
      for(var z=0;z<c.length;z++){final x=c[z];if(x.k!='R')continue;final pre=l(x.a),w=x.h>=0?T(x.h):'';final mv=vL.any((q)=>motion.has(q))||c.any((q)=>(q.k=='I'||q.k=='T')&&lem(l(q.h)).any((o)=>motion.has(o)));
        if(mv&&x.d>=0&&person.has(w)&&(pre=='nach'||pre=='für'&&has('kommen')&&false)){put('zuperson',x.a,x.a+1,'zu',a,false,[w]);continue;}
        if(mv&&x.d==x.a+1&&pre=='in'&&person.has(w)&&!_m(r'^(Familie)$', w)){put('zuperson',x.a,x.a+1,'zu',a,false,[w]);continue;}
        if(pre=='für'&&x.h<0&&_m(r'^(dich|euch|sie|mich|ihn|uns)$', l(x.a+1))&&(has('kommen')||has('gehen'))&&!c.any((q)=>q.k=='N'||q.k=='X'||q.k=='I'||q.k=='T')){final o=_m(r'^(dich|mich|ihn)$', l(x.a+1))?(<String, String?>{'dich':'dir','mich':'mir','ihn':'ihm'}[l(x.a+1)]??''):l(x.a+1)=='sie'?(T(x.a+1)=='Sie'?'Ihnen':'ihr'):T(x.a+1);add('zudir',tk[x.a].s,tk[x.a+1].e,(x.a==a?'Zu ':'zu ')+o,false,[]);continue;}
        if(pre=='für'&&(has('einladen')||has('laden')&&last.k=='X'&&l(last.a)=='ein'||last.k=='I'&&l(last.a)=='einladen'||last.k=='T'&&l(last.a)=='eingeladen')&&x.h>=0&&!person.has(w)&&!tmon.has(w)||pre=='für'&&(has('einladen')||has('laden')&&last.k=='X')&&_m(r'^(Geburtstag|Party|Hochzeit)$', w)){final g=gen(w),dt=x.d>=0?detOf(x.d):null;final d2=dt!=null?detFor(dt.b,'D'+g):null;final f=x.d<0||dt!=null&&dt.b=='der'?withPrep('zu',g,'D',false):'zu '+(d2??l(x.d));put('einladenzu',x.a,x.d>=0?x.d+1:x.a+1,f,a,false,[w]);continue;}
        if(x.h<0&&_m(r'^(auf|über|an)$', pre)&&_m(r'^(mir|dir|ihm)$', l(x.a+1))&&(has('freuen')||has('warten')||has('denken')||c.any((q)=>q.k=='I'&&_m(r'^(freuen|warten|denken)$', l(q.a)))))add('prepA',tk[x.a+1].s,tk[x.a+1].e,<String, String?>{'mir':'mich','dir':'dich','ihm':'ihn'}[l(x.a+1)],false,[vL.length>0?vL[0]+' '+pre:pre]);}
      for(final x in c)if(x.k=='R'&&x.h<0&&tk[x.a+1].n&&months.has(T(x.a+2))&&!_m(r'[.:]', T(x.a+1)))add('datum',tk[x.a+1].s,tk[x.a+1].e,T(x.a+1)+'.',false,[T(x.a+2)]);
      for(var j=ca;j+1<cb;j++){if(l(j)=='ganzen'&&T(j+1)=='Tag'&&!isDet(j-1))put('zeitD',j,j+1,'den ganzen',a,false,[T(j+1)]);if(l(j)=='ganze'&&_m(r'^(Woche|Nacht|Zeit)$', T(j+1))&&!isDet(j-1))put('zeitD',j,j+1,'die ganze',a,false,[T(j+1)]);
        if(l(j)=='in'&&T(j+1)=='Nähe')put('artikelP',j,j+1,'in der',a,false,['Nähe','in']);}
      for(var j=ca;j+1<cb;j++)if(l(j)=='antwort'&&_m(r'^(mir|mich|uns|bitte|schnell|auf)$', l(j+1)))add('verbform',tk[j].s,tk[j].e,T(j)+'e',false,['antworte']);
      // ── ein bisschen
      for(var j=ca;j<cb;j++){if(l(j)=='bisschen'&&!_m(r'^(ein|kein|das|dein|mein|kleines)$', l(j-1)))put('bisschen',j,j+1,'ein bisschen',a,false,[]);
        if((l(j)=='mich'||l(j)=='dich')&&_m(r'^(tut|tat)$', l(j-1))&&l(j+1)=='leid'||(l(j)=='mich'||l(j)=='dich')&&l(j-1)=='es'&&_m(r'^(tut|tat)$', l(j-2))&&l(j+1)=='leid')add('objD',tk[j].s,tk[j].e,l(j)=='mich'?'mir':'dir',false,['leidtun']);
        if(l(j)=='bin'&&l(j+1)=='gut'&&(l(j-1)=='ich')&&j+2>=cb&&c.length<=3)add('bingut',tk[j-1].s,tk[j+1].e,(isCap(T(j-1))?'Mir':'mir')+' geht es gut',true,[]);}
      for(var j=ca;j+3<cb;j++)if(l(j)=='von'&&_m(r'tag$|^Mittwoch$', T(j+1))&&l(j+2)=='zu'&&_m(r'tag$|^Mittwoch$', T(j+3)))add('vonbis',tk[j+2].s,tk[j+2].e,'bis',false,[]);
      for(var j=ca;j+3<cb;j++)if(_m(r'^(von|zu|an)$', l(j))&&tk[j+1].n&&T(j+2)=='.'&&months.has(T(j+3)))put('artikelP',j,j+1,<String, String?>{'von':'vom','zu':'zum','an':'am'}[l(j)]??'',a,false,[T(j+3),l(j)]);
      for(var j=ca;j+1<cb;j++)if(l(j)=='mehr'&&ADJL.has(l(j+1))&&(l(j+2)=='als')&&!isPart(l(j+1)))put('mehr',j,j+2,at(komp,l(j+1))??l(j+1)+'er',a,false,[l(j+1)]);
      if(l(ca)=='meine'&&T(ca+1)=='Meinung'&&l(ca+2)=='nach')put('meinung',ca,ca+1,'meiner',a,false,[]);
      if(V0!=null&&v==1&&_m(r'^(geht|ging)$', l(V0.a))&&c[0].k=='N'&&c[0].d>=0&&detOf(c[0].d)!=null&&l(V0.b)=='es'&&mor(T(c[0].h))!=null){final dt=detOf(c[0].d)!;final m=mor(T(c[0].h));final g=gen(T(c[0].h))!=''?gen(T(c[0].h)):'P';final f=detFor(dt.b,'D'+g);if(f!=null&&f!=l(c[0].d)&&!dt.c.contains('D'+g))put('gehtdat',c[0].d,c[0].d+1,f,a,false,[txt(c[0].d+1,c[0].b)]);}
      if(V0!=null&&isQ&&l(ca)=='wie'&&c[0].b-ca==1&&v==1&&l(V0.a)=='geht'&&c.length==3&&c[2].k=='N'&&c[2].d>=0&&detOf(c[2].d)!=null&&person.has(T(c[2].h))){final g=gen(T(c[2].h))!=''?gen(T(c[2].h)):'P';final f=detFor(detOf(c[2].d)!.b,'D'+g)??l(c[2].d);final w=T(c[2].h);add('gehtdat',tk[V0.a].s,tk[c[2].b-1].e,'geht es '+f+' '+(c[2].d+1<c[2].h?txt(c[2].d+1,c[2].h)+' ':'')+(g=='P'&&!_m(r'[ns]$', w)?w+'n':w),false,[w]);}
      if(V0!=null&&_m(r'^(gibt|gab)$', l(V0.a))&&!isSub&&v==1&&_m(r'^[RAQ]$', c[0].k)&&!L.slice(a,b).contains('es')&&!c.any((x)=>x.k=='S'||x.k=='O'||x.k=='X')&&c.any((x)=>x.k=='N')){add('gibtes',tk[V0.a].s,tk[V0.a].e,T(V0.a)+' es',false,[]);continue;}
      if(V0!=null&&vL.contains('sein')&&!isSub&&v==1&&(c[0].k=='R'||c[0].k=='A'&&_m(r'^(hier|dort|draußen|drinnen)$', l(ca)))&&last.k=='J'&&c.slice(2).every((x)=>x.k=='A'||x.k=='J')&&_m(r'^(kalt|warm|heiß|laut|ruhig|schön|dunkel|langweilig|sauber|schmutzig|gemütlich)$', l(last.a))&&_m(r'^(ist|war)$', l(V0.a)))add('esfehlt',tk[V0.a].s,tk[V0.a].e,T(V0.a)+' es',false,[]);
      if(V0!=null&&vL.contains('sein')&&!c.any((x)=>_m(r'^[TIU]$', x.k)))for(final x in c)if(x.k=='A'&&l(x.a)=='nach'&&_m(r'^hause?$', l(x.a+1)))put('zuhause',x.a,x.a+2,'zu Hause',a,false,[]);
      if(V0!=null&&l(ca)=='bitte'&&v==2&&(T(c[1].a)=='Sie'||l(c[1].a)=='du')&&c[1].b-c[1].a==1){if(l(c[1].a)=='du'){}else add('v2',tk[c[1].a].s,tk[V0.a].e,T(V0.a)+' Sie',false,[T(ca)]);}
      if(isSub&&c.length>=4&&(c[1].k=='R'||c[1].k=='A')&&c[2].k=='S')add('pronvor',tk[c[1].a].s,tk[c[2].a].e,l(c[2].a)+' '+txt(c[1].a,c[1].b),true,[l(ca),l(c[2].a)]);
      // ── no verb
      final anyV=c.any((x)=>_m(r'^[VWYIT]$', x.k)||x.k=='Z');
      final frag=goodStart.has(l(ca))||L.slice(a,b).contains('bitte')||last.k=='U'||ca>a&&T(ca-1)==':';
      if(!anyV&&c.length>=2&&!rel){if(c.any((x)=>x.k=='U')||c.any((x)=>x.k=='J'&&_m(r'te[nmrs]?$', l(x.a))&&l(x.a)!=adjBase(l(x.a)))||isSub&&c.length>6)continue;var q=isSub?1:0;final s=q<c.length?c[q]:null;
        if(s!=null&&(s.k=='S'||s.k=='N'&&s.d>=0&&detOf(s.d)!=null||(s.k=='N'&&isSub)||s.k=='P'&&_m(r'^(es|das|sie)$', l(s.a))&&!(l(s.a)=='das'&&(frag||q+1<c.length&&c[q+1].k=='R')))&&(isSub||ci==0||co[0].k=='K'||cl[ci-1].any((x)=>isVk(x)))&&q+1<c.length){
          var p=pers(s);if(p<0&&s.k=='P')p=2;final x=c[q+1],sb=s.k=='S'||s.k=='P'||isSub,pred=c.slice(q+1).any((z)=>z.k=='J'&&!isPart(l(z.a)))&&(sb||_m(r'^[AJ]$', x.k))||x.k=='R'&&(sb||_m(r'^(mein|dein|unser|sein|ihr)', l(s.d))&&x.k=='R'&&c.length==q+2)||x.k=='N'&&(sb||T(s.h)=='Name'||T(s.h)=='Beruf')||x.k=='A'&&c.length<=q+3&&_m(r'^(hier|da|dort|nicht|zuhause|müde|weg)$', l(x.a));
          if(p>=0&&pred&&!(frag&&s.k!='S')){final from=x.k=='R'&&l(x.a)=='aus'&&x.h>=0&&(geo.has(T(x.h))||geoDet.has(T(x.h)));final f=from?conj('kommen',p)??'':['bin','bist','ist','sind','seid','sind'][p];
            if(l(s.a)=='ich'&&_m(r'^(nicht|sehr|auch)$', l(x.a))&&last.k=='J'&&l(last.a)=='gut'&&!isSub)add('mirgeht0',tk[s.a].s,tk[last.a].e,(isCap(T(s.a))&&s.a==a?'Mir':'mir')+' geht es '+txt(x.a,last.b),false,[]);
            else if(isSub)add('ohneverb',tk[last.b-1].s,tk[last.b-1].e,T(last.b-1)+' '+f,false,[txt(s.a,s.b),f]);
            else add('ohneverb',tk[s.b-1].s,tk[s.b-1].e,T(s.b-1)+' '+f,false,[txt(s.a,s.b),f]);}
          else if(!frag&&s.k=='S'&&!(c.length==2&&x.k=='A'))add('noverb',tk[ca].s,tk[cb-1].e,null,false,[txt(s.a,s.b)]);}
        else if(!frag&&cl.length==1&&c.length>=3&&b-a>=4&&!isQ&&c[0].k=='S'&&!_m(r'^[NK]$', c[1].k)&&c.any((x)=>x.k=='J'||x.k=='A'))add('noverb',tk[ca].s,tk[cb-1].e,null,true,[txt(c[0].a,c[0].b)]);
        continue;}
      if(V0==null){ // um … (zu)
        if(l(ca)=='um'){final q=c.findIndex((x)=>x.k=='I');if(q>0&&!c.any((x)=>x.k=='Z')){final x=c[q],r1=txt(c[1].a,x.a),r2=txt(x.b,cb);final pre=at(SEP,l(x.a));final zi=pre!=null?pre+'zu'+l(x.a).slice(pre.length):'zu '+l(x.a);add('umzu',tk[c[1].a].s,tk[cb-1].e,[r1,r2,zi].filter((q2)=>q2!='').join(' '),false,[]);}}
        if(isSub||c.any((x)=>x.k=='I'||x.k=='Z')){} continue;}
      if(rel){continue;}
      final vi=V0.a,sV=su>=0?c[su]:null;
      final stem=!isV(l(vi));
      // ── two verbs next to each other: ich bin wohne
      if(isSub&&v==2&&_m(r'^[SPN]$', c[1].k)&&!(l(ca)=='als'&&c[1].k=='N'&&c[1].d<0)&&V0!=last&&!stem&&c.length>3&&(pers(c[1])<0||fits(V0,pers(c[1])))&&!c.slice(3).any((x)=>_m(r'^[VKCQUS]$', x.k))){
        var f='';if(mod&&c[3].k=='I'&&c.length>4)f=txt(c[3].b,cb)+' '+txt(c[3].a,c[3].b)+' '+T(vi);else f=txt(vi+1,cb)+' '+T(vi);add('vend',tk[vi].s,tk[cb-1].e,f,false,[l(ca)]);prevSub=ci==0;continue;}
      if(isSub&&mod&&V0==last&&c.length>4&&c[2].k=='I'&&_m(r'^[SPN]$', c[1].k)&&!c.slice(3).any((x)=>_m(r'^[ITKUZX]$', x.k)))add('vend',tk[c[2].a].s,tk[vi].e,txt(c[2].b,vi)+' '+txt(c[2].a,c[2].b)+' '+T(vi),false,[l(ca)]);
      if(isSub&&v==1&&c.length>3&&_m(r'^[SP]$', c[2].k)&&V0!=last&&!c.slice(3).any((x)=>_m(r'^[VKCQUS]$', x.k))&&!_m(r'^(sei|wäre|hätte)', l(vi))){add('vend',tk[vi].s,tk[cb-1].e,txt(vi+1,cb)+' '+l(vi),false,[l(ca)]);prevSub=ci==0;continue;}
      if(isSub&&v==3&&c[1].k=='N'&&(c[2].k=='A'||c[2].k=='R')&&V0!=last&&!stem&&c.length>4&&fits(V0,pers(c[1]))&&!mod&&!c.slice(4).any((x)=>_m(r'^[VKCQUSIT]$', x.k))){add('vend',tk[vi].s,tk[cb-1].e,txt(vi+1,cb)+' '+l(vi),false,[l(ca)]);prevSub=ci==0;continue;}
      if(isSub&&l(ca)=='dass'&&v==1&&!_m(r'^(ist|war|sind)$', l(vi))&&c.length>2&&!c.slice(2).any((x)=>_m(r'^[SPOVKCQUIT]$', x.k))&&fits(V0,2)&&(last.k=='N'||last.k=='J'||last.k=='A')){add('dasses',tk[vi].s,tk[cb-1].e,'es '+txt(vi+1,cb)+' '+l(vi),false,[]);continue;}
      // ── question order: wann du kommst?
      if(isQ&&v>=2&&!embed&&!(end!='?'&&V0==last&&(ci+1<cl.length||l(ca)=='wie'))&&!(ci>0&&!prevAsk&&V0==last&&end!='?')){final s=c[1];var p=pers(s);if(p<0&&s.k=='P')p=fits(V0,2)?2:fits(V0,5)?5:-1;
        if((s.k=='S'||s.k=='P'||s.k=='N'&&s.d>=0&&detOf(s.d)!=null)&&p>=0&&!(_m(r'^(wer|was|welche[rs]?)$', l(ca))&&s.k!='S'&&false)){final f=stem||!fits(V0,p)?cj(V0,p):l(vi);
          if(f!=null&&(fits(V0,p)||stem)){final mid=txt(s.b,V0.a);var vv=f,tail='';final sv=[...vL].find((q)=>SEP.has(q));if(sv!=null&&!stem&&vL.every((q)=>SEP.has(q))){final pr=SEP[sv]??'';vv=f.slice(pr.length);tail=txt(V0.b,cb);add('frage',tk[s.a].s,tk[cb-1].e,[vv,txt(s.a,s.b),mid,tail,pr].filter((q)=>q!='').join(' '),false,[T(ca)]);}
            else add('frage',tk[s.a].s,tk[vi].e,[vv,low(s.a,s.b,a),mid].filter((q)=>q!='').join(' '),false,[txt(ca,c[0].b)]);
            prevAsk=false;continue;}}}
      // ── indirect question: ich weiß nicht, wo ist …
      if(embed&&v==1&&c.length>2&&_m(r'^[SPNA]$', c[2].k)&&!(l(ca)=='wer'||l(ca)=='was'&&c[2].k!='S'&&!(c[2].k=='N'&&c[2].d>=0))&&T(ca-1)!=':'){
        if(!(end=='?'&&false)){var q=cb;add('vendq',tk[vi].s,tk[q-1].e,txt(vi+1,q)+' '+l(vi),false,[txt(ca,c[0].b)]);prevAsk=false;continue;}}
      if(embed&&v==2&&V0!=last&&_m(r'^[SPN]$', c[1].k)&&(pers(c[1])<0||fits(V0,pers(c[1])))&&!c.slice(3).any((x)=>_m(r'^[VKCQUS]$', x.k))){add('vendq',tk[vi].s,tk[cb-1].e,txt(vi+1,cb)+' '+l(vi),false,[txt(ca,c[0].b)]);continue;}
      if(isQ&&!embed&&ci>0&&ci==cl.length-1&&end=='.'&&v==1&&_m(r'^(warum|wann|wo|wie|wer|woher|wohin)$', l(ca))&&T(ca-1)==','&&c.length>2&&_m(r'^[SPN]$', c[2].k))add('qm',tk[b-1].e,tk[b-1].e+1,'?',false,[]);
      // ── after „Wenn …,“ the verb comes first
      if(prevSub&&k0==0&&!isSub&&!isQ&&v==1&&(c[0].k=='S'||c[0].k=='P'&&!_m(r'^(das|die|der)$', l(ca))||c[0].k=='N'&&c[0].d>=0)&&ci==1&&(pers(c[0])<0||fits(V0,pers(c[0])))){add('v2sub',tk[ca].s,tk[vi].e,l(vi)+' '+txt(ca,c[0].b),false,[]);prevSub=false;continue;}
      // ── ich höre du krank bist ➔ , dass
      {var done=false;for(var z=v;z<c.length-2;z++){final y=c[z];if(done||!(z==v&&vL.any((q)=>sayV.has(q))||y.k=='T'&&lem(l(y.a)).any((q)=>sayV.has(q)))||isSub)continue;if(z==v&&!(su>=0&&su<v))continue;final s=c[z+1];if(!(s.k=='S'||s.k=='P'&&_m(r'^(es|sie|ihr)$', l(s.a))||s.k=='N'&&s.d>=0))continue;
          var u=-1;for(var q=z+2;q<c.length;q++)if(_m(r'^[IWVYT]$', c[q].k)&&isFin(l(c[q].a))){final p=pers(s);if(p<0||fin(l(c[q].a),p))u=q;}
          if(u<0||isPart(l(c[u].a))&&!fin(l(c[u].a),pers(s))&&true&&u<0)continue;
          if(u==c.length-1&&u>z+2)add('dassfehlt',tk[y.b-1].s,tk[y.b-1].e,T(y.b-1)+', dass',false,[T(y.a)]);
          else if(u==z+2)add('kommasatz',tk[y.b-1].s,tk[y.b-1].e,T(y.b-1)+',',true,[T(y.a)]);
          else continue;done=true;}
        if(done){prevAsk=vL.any((q)=>askV.has(q));continue;}}
      // ── a second sentence without a comma: tut mir leid ich kann …
      if(!isSub&&!isQ){for(var z=v+2;z+1<c.length;z++)if(c[z].k=='S'&&_m(r'^[IWVYT]$', c[z+1].k)&&fin(l(c[z+1].a),pers(c[z]))&&!isCap(T(c[z+1].a))&&(!_m(r'^[KCQVU]$', c[z-1].k)||l(c[z-1].a)=='leid')&&!(isInf(l(c[z+1].a))&&mod)&&(su>=0&&su<z||l(vi)=='tut')){add('kommasatz',tk[c[z].a-1].s,tk[c[z].a-1].e,T(c[z].a-1)+',',true,[T(c[z].a)]);break;}}
      // ── word order in the main clause
      if(!isSub&&!isQ&&!prevSub&&v>=2){
        final g=<Ch>[];var subj=-1; // groups before the verb
        for(var z=0;z<v;z++){final x=c[z];final tm=x.k=='A'||x.k=='M'||x.k=='J'||x.k=='R'&&(x.h<0?x.a+1<tk.length&&tk[x.a+1].n:tmon.has(T(x.h)));
          final pg=g.length>0?g[g.length-1]:null;
          if(x.k=='K'&&pg!=null&&z+1<v){z++;pg.b=c[z].b;pg.d=99;if(c[z].k=='S'&&l(c[z].a)=='ich')pg.h=3;else pg.h=5;continue;}
          if(pg!=null&&(x.k=='A'&&focus.has(l(x.a))&&x.b-x.a==1&&!((pg.k=='S'||pg.k=='N')&&_m(r'^(nicht|gern|gerne|immer|schon|noch|wirklich)$', l(x.a)))||pg.k=='N'&&(x.k=='R'||x.k=='N'||x.k=='A'&&_m(r'^(hier|dort|da|heute|gestern|oben|unten)$', l(x.a)))&&!(x.k=='N'&&x.d>=0&&_m(r'^(mein|dein|ich)', l(x.d)))||pg.k=='t'&&tm||pg.k=='R'&&x.k=='R'||x.k=='M'||pg.k=='A'&&x.k=='J')){pg.b=x.b;continue;}
          if(pg!=null&&(pg.k=='R')&&tm&&x.k!='J'){pg.b=x.b;continue;}
          if(x.k=='S'||x.k=='P'||x.k=='N')subj=g.length;
          final y=Ch(tm?'t':x.k,x.a,x.b,_m(r'^[SPN]$', x.k)?pers(x):-1,x.k=='N'?x.d:-1);g.add(y);}
        final n0=g.length;final first=g.length>0?g[0]:null,lg=n0>0?g[n0-1]:null;final u=g.any((x)=>x.k=='U'||x.k=='X'||x.k=='O'&&false);
        if(n0>=2&&first!=null&&lg!=null&&!u&&!_m(r'^(bitte|danke|ja|nein|also|hallo)$', l(ca))){
          final lastSub=!(first.k=='R'&&lg.k=='N'&&lg.d>=0&&lg.d!=99&&_m(r'^(des|der|einer|eines|dieser|dieses|meiner|seiner|ihrer)$', l(lg.d))&&lg.h<0)&&(lg.k=='S'||lg.k=='P'&&!_m(r'^(das|die|der|den|dem|alles)$', l(lg.a))||lg.k=='N'&&lg.d>=0&&(lg.d==99||detOf(lg.d)!=null));
          final okP=lg.h<0||fits(V0,lg.h);
          if(n0==2&&lastSub&&okP&&!(first.k=='N'&&_m(r'^(sie|er|es)$', l(lg.a))&&first.d>=0&&first.h>=0&&fits(V0,first.h))&&!(first.k=='t'&&first.b-first.a==1&&!advX.has(l(first.a)))&&!_m(r'^(etwas|nichts|doch|auch|wobei)$', l(lg.a))&&!_m(r'^(auch|nur|besonders|selbst|sogar|etwa|fast|doch)$', l(first.a))&&l(first.b-1)!='allem'&&_m(r'^[tARNJ]$', first.k)&&!(first.k=='N'&&(first.d<0||pers(c[0])>=0&&fits(V0,pers(c[0]))&&lg.k!='S'))){
            if(first.k=='N'&&lg.k=='S'){final m0=mor(T(c[0].h)),dt=DET[l(c[0].a)];if(m0!=null&&dt!=null&&dt.b=='der'&&(m0['M']??0)>0&&l(c[0].a)=='der'){add('v2akk',tk[ca].s,tk[vi].e,(ca==a?'Den ':'den ')+txt(c[0].a+1,c[0].b)+' '+T(vi)+' '+l(lg.a),false,[T(c[0].h)]);continue;}}
            add('v2',tk[lg.a].s,tk[vi].e,T(vi)+' '+txt(lg.a,lg.b),false,[txt(ca,lg.a)]);continue;}
          if(n0==2&&first.k=='N'&&first.d>=0&&first.d!=99&&(l(lg.a)=='sie'||l(lg.a)=='er'||l(lg.a)=='es')&&first.h>=0&&fits(V0,first.h)&&!tk.slice(first.a,lg.a).any((q)=>q.t==',')){add('doppel',tk[lg.a-1].s,tk[lg.a].e,T(lg.a-1),false,[txt(first.a,first.b),T(lg.a)]);continue;}
          if((first.k=='S'||first.k=='N'&&first.d>=0&&first.d!=99&&detOf(first.d)!=null&&first.h>=0)&&fits(V0,first.h)&&g.slice(1).every((x)=>x.b-x.a>1||x.k!='t'||advX.has(l(x.a))||_m(r'^(nicht|gern|gerne|immer|auch)$', l(x.a))||first.k=='S'&&!_m(r'^(jedenfalls|persönlich|selbst|selber|auch|allein|allerdings|jedoch|aber)$', l(x.a)))&&!(first.k=='N'&&g.slice(1).any((x)=>_m(r'^(da|hier)(zu|für|von|mit|bei|gegen|durch|nach|rin|ran|rauf)$', l(x.a))||x.k=='R'||tk[x.a].n||x.k=='J'))&&!g.slice(1).any((x)=>_m(r'^[SP]$', x.k)||x.k=='N'&&x.d>=0&&first.k=='N')){
            add('v2c',tk[g[1].a].s,tk[vi].e,T(vi)+' '+txt(g[1].a,vi),false,[txt(ca,first.b)]);continue;}}}
      // ── … und viel Spaß haben ➔ und haben viel Spaß
      if(k0==1&&ci>0&&v>=1&&V0==last&&su<v&&!prevMod&&!prevSein&&prevP>=3&&isInf(l(vi))&&!isSub&&c.every((x)=>x.k!='S'&&x.k!='P'&&!(x.k=='N'&&x.d>=0))){add('v2und',tk[ca].s,tk[vi].e,l(vi)+' '+txt(ca,vi),false,[l(co[0].a)]);continue;}
      // ── subject and verb
      if(su>=0&&sV!=null&&!stem&&sV.k=='N'&&(su==v-1||su==0&&v==2&&c[1].k=='R'||isSub&&su==1&&V0==last||su==v+1&&v>=1&&sV.d>=0&&(pers(sV)==5||c[0].k=='O'&&v==1&&pers(sV)>=0)&&!c.slice(0,v).any((x)=>x.k=='N'||x.k=='P'||x.k=='S'))){
        var p=pers(sV);var from=su;
        if(su>=2&&c[su-1].k=='K'&&_m(r'^(und)$', l(c[su-1].a))&&(c[su-2].k=='N'||c[su-2].k=='S')){p=5;from=su-2;}
        final free=from==0?!(k0==1&&c[0].k=='N'&&c[0].d<0):isSub&&from==1||su==v+1||c.slice(0,from).every((x)=>_m(r'^[AO]$', x.k));
        if(p>=0&&free&&!isQ&&!fits(V0,p)&&!_m(r'^(sei|seien|müsse|könne|wolle|solle|dürfe|werde)$', l(vi))&&!(p==2&&_m(r'e$', l(vi))&&!_m(r'^(habe|arbeite|wohne|komme|gehe|heiße|mache|spiele|lerne|koche|lebe|fahre|kaufe|möge|sage|brauche|bleibe|schreibe|kenne|studiere|finde|esse|trinke|schlafe|liebe|helfe|spreche|lese|sehe)$', l(vi)))&&!(from!=su&&!person.has(T(sV.h)))&&!(su<v&&c.slice(v+1).any((q)=>(q.k=='S'||q.k=='P'||q.k=='N')&&(q.k=='S'||q.k=='P'||person.has(T(q.h))||mor(T(q.h))==null||has('geben'))&&(pers(q)<0||fits(V0,pers(q)))&&!has('sein')&&!has('heißen')))&&!(p==2&&fits(V0,5)&&from!=su)&&(!isPart(l(vi))||isInf(l(vi))||v==su+1&&c.length>v+1&&last.k!='T'&&!L.slice(a,b).any((q)=>_m(r'^(habe|hast|hat|haben|habt|bin|ist|sind|war|waren|wird|werden|wurde|wurden)$', q)))&&!(p==2&&_m(r'^(Familie|Leute|Gruppe|Paar)$', T(sV.h)))&&!(su==v-1&&isSub)){final f=cj(V0,p);if(f!=null&&f!=l(vi)){add('verb3',tk[vi].s,tk[vi].e,isCap(T(vi))?cap(f):f,false,[txt(c[from].a,sV.b),f]);continue;}}}
      if(su>=2&&sV!=null&&su==v-1&&sV.k=='S'&&l(sV.a)=='ich'&&c[su-1].k=='K'&&l(c[su-1].a)=='und'&&(c[su-2].k=='N'||c[su-2].k=='S')&&su==2&&!fits(V0,3)){final f=cj(V0,3);if(f!=null){add('verb3',tk[vi].s,tk[vi].e,f,false,[txt(c[0].a,sV.b),f]);continue;}}
      if(stem&&sV!=null&&su==v-1&&(sp>=0)&&sV.k!='S'&&!_m(r'^(sei|seien|müsse|könne|wolle|solle|dürfe|werde)$', l(vi))){final f=cj(V0,sp);if(f!=null)add('verb3',tk[vi].s,tk[vi].e,f,false,[txt(sV.a,sV.b),f]);}
      // ── ich anrufe dich ➔ rufe … an
      if(!isSub&&!isQ&&v+0<c.length&&vL.length>0&&vL.every((q)=>SEP.has(q))&&!_m(r'^(übersetz|überzieh|umgeh|unterstell|unterlieg|unterlag|umgeb|durchlauf|durchlief|umfass|durchsetz)', l(vi))&&isFin(l(vi))&&(!isInf(l(vi))||sV!=null&&l(sV.a)=='wir'&&su==v-1)&&sV!=null&&!c.slice(0,v).any((x)=>x.k=='Q'||x.k=='C')&&!(V0==last&&v!=1)){final pr=SEP[vL[0]]??'';final r1=txt(V0.b,cb);final f=l(vi).slice(pr.length);if(f.length>1){put('sep',vi,cb,[f,r1,pr].filter((q)=>q!='').join(' '),a,false,[txt(sV.a,sV.b),f,pr]);continue;}}
      if(has('haben')&&v>=1&&c.length==v+2&&last.k=='A'&&last.h>=0&&T(last.h)=='Jahre'&&sV!=null&&l(vi)!='haben'){final f=conj(_m(r'^hatt', l(vi))?'war':'bin',max<int>(0,sp));if(f!=null)add('alter',tk[vi].s,tk[vi].e,f,false,[]);}
      // ── haben / sein: Hunger, krank
      if(has('sein')&&v>0&&V0!=null&&_m(r'^(bin|bist|ist|sind|war|waren|warst)$', l(vi))&&!c.any((x)=>x.k=='T')){final x=v+1<c.length?c.slice(v+1).find((q)=>!(q.k=='A'))??null:null;if(x!=null&&x.k=='N'&&habN.has(T(x.h))&&(x.d<0||_m(r'^(kein|keine|keinen|viel)$', l(x.d)))&&c.indexOf(x)<=v+2&&sV!=null&&sV.k=='S'){final p=pers(sV);final f=conj(_m(r'^war', l(vi))?'hatte':'habe',p);if(f!=null)add('habenN',tk[vi].s,tk[vi].e,isCap(T(vi))?cap(f):f,false,[T(x.h)]);}}
      if(has('haben')&&!c.any((x)=>_m(r'^[TI]$', x.k))&&last.k=='J'&&seinJ.has(l(last.a))&&!c.slice(v+1).any((x)=>x.k=='N'||x.k=='P'||x.k=='M')&&sV!=null){final p=pers(sV);if(p>=0){final f=conj(_m(r'^hatt', l(vi))?'war':'bin',p);if(f!=null)add('seinJ',tk[vi].s,tk[vi].e,isCap(T(vi))?cap(f):f,false,[l(last.a)]);}}
      // ── treffen + uns
      {final t2=(has('treffen')||has('sehen')&&sV!=null&&l(sV.a)=='wir'&&c.length>v+1&&(last.k=='R'||last.k=='A'&&l(last.a)!='fern'))&&!mod||last.k=='I'&&l(last.a)=='treffen'&&mod;if(t2&&sV!=null&&_m(r'^(wir|ihr|sie)$', l(sV.a))&&!c.any((x)=>x.k=='O'||x.k=='N'||x.k=='P'&&x!=sV)&&!c.any((x)=>x.k=='R'&&l(x.a)=='mit')){final j=max<int>(sV.b,V0.b);final r=l(sV.a)=='wir'?'uns':l(sV.a)=='ihr'?'euch':'sich';if(!isSub)add('uns',tk[j-1].s,tk[j-1].e,T(j-1)+' '+r,false,[l(sV.a)+(has('sehen')?' sehen':' treffen'),r]);}}
      // ── mich ➔ mir
      {final List<String> main=last.k=='I'?lem(l(last.a)).toList():last.k=='T'?lem(l(last.a)).toList():vL;final full=last.k=='X'?main.map((q)=>l(last.a)+q).toList():main;final dv=(last.k=='T'&&!full.every((q)=>datV.has(q))?null:full.find((q)=>datV.has(q)))??(main.any((q)=>_m(r'^(bringen|kaufen|holen|mitbringen|kochen)$', q))&&c.any((x)=>x.k=='N'&&x!=sV)&&!c.any((x)=>x.k=='R'&&!_m(r'^(zu|für|mit|am|um)$', l(x.a)))?main[0]:null);
        if(dv!=null&&!(last.k=='X'&&!full.any((q)=>datV.has(q))&&!_m(r'^(bringen|kaufen|holen)$', main[0])))for(final x in c)if(x.k=='O'&&!c.slice(c.indexOf(x)).any((q)=>q.k=='K')&&(_m(r'^(mich|dich)$', l(x.a))||l(x.a)=='ihn'&&(_m(r'^(helfen|danken|antworten|gratulieren)$', dv)||c.any((q)=>q.k=='N'&&q!=sV&&q.a>=x.b)))){final g=<String, String?>{'mich':'mir','dich':'dir','ihn':'ihm'}[l(x.a)]??'';final nn=x.a-1>=a&&l(x.a-1)=='nicht'&&x==last&&!c.any((q)=>q.k=='N'&&q!=sV);
            if(nn)add('objD',tk[x.a-1].s,tk[x.a].e,g+(has('sagen')?' nichts':' nicht'),false,[dv]);else if(has('sagen')&&x.b<cb&&l(x.b)=='nicht'&&x.b+1==cb&&!c.any((q)=>q.k=='N'&&q!=sV))add('objD',tk[x.a].s,tk[x.b].e,g+' nichts',false,[dv]);else add('objD',tk[x.a].s,tk[x.a].e,g,false,[dv]);break;}}
      {final List<String> main=last.k=='I'||last.k=='T'?lem(l(last.a)).toList():last.k=='X'?vL.map((q)=>l(last.a)+q).toList():vL;if(main.length>0&&main.every((q)=>akkO.has(q))&&!c.any((x)=>x.k=='N'&&x!=sV&&!tmon.has(T(x.h))||x.k=='P'&&x!=sV))for(final x in c)if(x.k=='O'&&_m(r'^(mir|dir|ihm)$', l(x.a))){add('objA',tk[x.a].s,tk[x.a].e,<String, String?>{'mir':'mich','dir':'dich','ihm':'ihn'}[l(x.a)]??'',false,[main[0]]);break;}}
      if(!isSub&&!isQ&&v==1&&c.length==4&&c[2].k=='A'&&l(c[2].a)=='nicht'&&c[2].b-c[2].a==1&&last.k=='N'&&last.d>=0&&detOf(last.d)!=null&&_m(r'^(der|dies|mein|dein|sein|ihr|Ihr|unser)$', detOf(last.d)!.b)&&vL.any((q)=>akkV.has(q)||_m(r'^(wissen|verstehen|mögen)$', q))&&T(cb)!=',')add('nichtpos',tk[c[2].a].s,tk[last.b-1].e,txt(last.a,last.b)+' nicht',true,[txt(last.a,last.b)]);
      if(c.length>=2&&last.k=='O'&&l(last.a-1)=='nicht'&&v>=0&&!prevMod&&T(last.b)!=','&&_m(r'^(mir|dir|mich|dich|ihm|ihn)$', l(last.a)))add('nichtpos',tk[last.a-1].s,tk[last.a].e,T(last.a)+' nicht',false,[T(last.a)]);
      if(sV!=null&&l(sV.a)=='ich'&&!mod)for(final x in c)if(x.k=='P'&&T(x.a)=='Sie'&&x.a>vi&&last.k!='J'&&(last.k!='X'&&vL.any((q)=>_m(r'^(schreiben|helfen|danken|antworten|sagen|geben|schicken|erklären|zeigen)$', q))||last.k=='T'&&_m(r'^(geschrieben|geholfen|gedankt|geantwortet|gesagt|gegeben|geschickt)$', l(last.a)))&&!(vL.contains('geben')&&false)){add('objD',tk[x.a].s,tk[x.a].e,'Ihnen',false,[last.k=='T'?l(last.a):vL[0]]);break;}
      // ── perfect: habe … kaufen
      final pastA=c.find((x)=>x.k=='A'&&(_m(r'^(gestern|vorgestern)$', l(x.a))||x.h>=0&&_m(r'^(letzte|letzten|letztes)$', l(x.a))&&tmon.has(T(x.h))))??c.find((x)=>x.k=='R'&&l(x.a)=='vor'&&x.h>=0&&_m(r'^(Tagen|Wochen|Monaten|Jahren|Stunden|Woche|Monat|Jahr|Stunde)$', T(x.h))&&x.d>=0&&c.indexOf(x)<=v+2)??null;
      if((has('haben')||has('sein'))&&last.k=='I'&&last!=V0&&c.filter((x)=>x.k=='I').length==1&&!c.any((x)=>x.k=='T')&&!mod&&isFin(l(vi))){final il=lem(l(last.a)).toList().find((q)=>q==l(last.a))??'';final f=il==''?null:LM[il];final pa=f!=null&&f.length>12?f[12]:'';final mvv=SEIN.has(pa);if(l(last.a)=='lassen')continue;
        final zu=has('haben')&&c.any((x)=>x.k=='N'&&zuN.has(T(x.h))&&x.d!=-2);
        if(pa!=''&&zu&&!(pastA!=null)){final pr=at(SEP,l(last.a));add('zuinf',tk[last.a].s,tk[last.a].e,pr!=null?pr+'zu'+l(last.a).slice(pr.length):'zu '+l(last.a),false,[T(vi)]);}
        else if(pa!=''&&pa!=l(last.a)&&(has('haben')||mvv&&(c.length>v+2||pastA!=null)||pastA!=null&&c.length>v+2)&&sV!=null)add('partinf',tk[last.a].s,tk[last.a].e,pa,false,[l(last.a),T(vi),pa]);}
      // ── zu: ich hoffe dich sehen
      else if(last.k=='I'&&!mod&&!isSub&&last!=V0&&!c.any((x)=>x.k=='T')&&vL.any((q)=>zuV.has(q))&&!vL.any((q)=>infV.has(q))){final pr=at(SEP,l(last.a));add('zuinf',tk[last.a].s,tk[last.a].e,pr!=null?pr+'zu'+l(last.a).slice(pr.length):'zu '+l(last.a),false,[T(vi)]);}
      if(has('haben')&&last.k=='T'&&SEIN.has(l(last.a))&&!_m(r'^(gefallen|gefolgt)$', l(last.a))&&!c.anyI((x,z)=>z!=su&&(x.k=='N'||x.k=='P'||x.k=='O'))&&sp>=0&&!isSub){final f=conj(_m(r'^hatt', l(vi))?'war':'bin',sp);if(f!=null)add('sein',tk[vi].s,tk[vi].e,isCap(T(vi))?cap(f):f,false,[l(last.a)]);}
      else if(!mod&&!isSub&&!c.any((x)=>x.k=='T'||x.k=='Z')&&vL.any((q)=>_m(r'^(hoffen|versuchen|vergessen|beginnen|planen)$', q))){final x=c.find((q)=>q.k=='I'&&q!=V0);if(x!=null){final pr=at(SEP,l(x.a));add('zuinf',tk[x.a].s,tk[x.a].e,pr!=null?pr+'zu'+l(x.a).slice(pr.length):'zu '+l(x.a),false,[T(vi)]);}}
      // ── the participle goes to the end
      {final t=c.findIndex((x)=>x.k=='T');if(t>v&&t<c.length-1&&!isSub&&(has('haben')||has('sein')&&(SEIN.has(l(c[t].a))||_m(r'^(geboren|aufgewachsen)$', l(c[t].a))))&&adjBase(l(c[t].a))!=l(c[t].a)&&!c.slice(t+1).any((x)=>_m(r'^[KCQVITZXUPS]$', x.k)&&l(x.a)!='als')&&!_m(r'^(als|wie)$', l(c[t].b))&&(T(cb)!=','||_m(r'^(aber|denn|und|sondern|dann|weil|deshalb)$', l(cb+1)))){final hard=c.slice(t+1).any((x)=>x.k=='N'||x.k=='O');add('partend',tk[c[t].a].s,tk[cb-1].e,txt(c[t].b,cb)+' '+l(c[t].a),!hard,[l(c[t].a)]);}}
      // ── ich möchte kaufen ein Auto · du musst nimmst den Bus
      if(mod&&!isSub){final u=c.findIndexI((x,z)=>z>v&&_m(r'^[VIY]$', x.k)&&x!=V0);if(u>v){final x=c[u];final f0=lem(l(x.a));var inf=isInf(l(x.a))?l(x.a):'';if(inf=='')for(final (w,s) in V[l(x.a)]??const <(String,int)>[])if(inf==''&&s<12&&LM[w]!=null)inf=w;final rest=c.slice(u+1);
          final ok=inf!=''&&!(has('werden')&&!isInf(l(x.a)))&&!rest.any((z)=>_m(r'^[KCQVIYTZUSPXW]$', z.k))&&T(cb)!=':'&&!f0.any((z)=>_m(r'^(gehen|lassen)$', z)&&rest.length==0);
          if(ok&&rest.length>0&&u==c.findIndexI((z,i)=>i>v&&z.k=='I'||z==x)){final hard=!isInf(l(x.a))||rest.any((z)=>z.k=='N'||z.k=='O'||z.k=='J')||rest.any((z)=>z.k=='A')&&rest.length>1;add('infend',tk[x.a].s,tk[cb-1].e,txt(x.b,cb)+' '+inf,!hard,[T(vi)]);}
          else if(ok&&!has('werden')&&!isInf(l(x.a))&&!isPart(l(x.a))&&!isModal(l(x.a)))add('modalinf',tk[x.a].s,tk[x.a].e,inf,false,[T(vi),inf]);}}
      if(mod&&!isSub&&last.k=='T'&&!isInf(l(last.a))&&(has('können')||has('müssen')||has('wollen')||has('dürfen'))&&!c.any((x)=>x.k=='I')&&c.any((x)=>x.k=='N'||x.k=='O')&&T(cb)!='haben'){final q=(V[l(last.a)]??const <(String,int)>[]).where((x)=>x.$2==12).firstOrNull;if(q!=null&&LM[q.$1]!=null)add('modalinf',tk[last.a].s,tk[last.a].e,q.$1,false,[T(vi),q.$1]);}
      // ── gestern + Gegenwart
      if(pastA!=null&&!isSub&&!mod||pastA!=null&&!isSub&&isModal(l(vi))&&!_m(r'^(möchte|möchten|möchtest)$', l(vi))){final sl=(V[l(vi)]??const <(String,int)>[]).where((x)=>x.$2<12).toList();final pres=sl.length>0&&sl.every((x)=>x.$2<6);final p=sV!=null?pers(sV):-1;
        if(pres&&!c.any((x)=>x.k=='T'||x.k=='I'&&!isModal(l(vi)))&&p>=0&&fits(V0,p)&&sV!=null&&!c.any((x)=>x.k=='A'&&_m(r'^(seit|von|bis)$', l(x.a)))){final lm0=sl[0].$1;final f=LM[lm0];
          if(lm0=='sein'||lm0=='haben'||isModal(l(vi))){final g=f!=null?f[6+p]:'';if(g!='')add('past',tk[vi].s,tk[vi].e,isCap(T(vi))?cap(g):g,false,[txt(pastA.a,pastA.b),g]);}
          else{final xx=last.k=='X'?l(last.a)+lm0:lm0;final f2=LM[xx];final pa=f2!=null&&f2.length>12?f2[12]:'';if(pa!=''&&last.k!='U'){final sn=SEIN.has(pa);final ax=conj(sn?'bin':'habe',p)??'';final r1=txt(V0.b,last.k=='X'?last.a:cb);final f3=[isCap(T(vi))&&vi==a?cap(ax):ax,r1,pa].filter((q)=>q!='').join(' ');add('past',tk[vi].s,tk[cb-1].e,f3,false,[txt(pastA.a,pastA.b),ax+' … '+pa]);}}}}
      // ── we do not follow this clause: say so instead of „no mistakes“
      {bool free(int p, int q)=>!out.any((x)=>x.s<q&&p<x.e);final p0=tk[ca].s,q0=tk[cb-1].e;
        if(free(p0,q0)){
          final nn=c.findI((x,z)=>z>v&&x.k=='N'&&x!=sV&&!tmon.has(T(x.h))&&!(z>0&&_m(r'^(als|wie|von)$', l(x.a-1))));
          final intr=vL.length>0&&vL.every((q)=>_m(r'^(kommen|gehen|wohnen|schlafen|ankommen|bleiben|reisen|warten|aufstehen|umziehen|telefonieren)$', q));
          final mainV=c.filter((x)=>x.k=='V'||x.k=='Y').length;
          if(intr&&nn!=null&&su>=0&&su<v&&last.k!='X'&&last.k!='I'&&last.k!='T'&&!(sV!=null&&l(sV.a)=='es'))add('unklar',p0,q0,null,true,[txt(nn.a,nn.b)]);
          else if(mainV>1&&!isSub&&!isQ&&!skipS)add('unklar',p0,q0,null,true,[txt(ca,cb)]);
          else if(v==0&&su<0&&end!='?'&&ci==0&&!c.any((x)=>x.k=='P')&&_m(r'^(habe|bin|freue|möchte|kann|muss|will|komme|wohne|gehe|arbeite|heiße|lerne|suche|brauche|danke)$', l(vi))&&!(l(vi)=='danke'))add('subj',tk[vi].s,tk[vi].e,'Ich '+l(vi),true,[]);
        }}
      // ── bitte bringst du ➔ bitte bring
      if(c[0].k=='A'&&l(ca)=='bitte'&&v==1&&c.length>2&&c[2].k=='S'&&l(c[2].a)=='du'&&end!='?'&&fits(V0,1)&&!mod){final f=l(vi).replaceAll(_r(r'est$'),'e').replaceAll(_r(r'st$'),'').replaceAll(_r(r'^fähr$'),'fahr').replaceAll(_r(r'^bis$'),'sei').replaceAll(_r(r'^has$'),'hab').replaceAll(_r(r'^ha$'),'hab');add('imper',tk[vi].s,tk[c[2].a].e,f,false,[]);}
      // ── das Wetter ist schönes
      if((has('sein')||has('werden')||has('finden'))&&!isSub)for(var z=v+1;z<c.length;z++){final x=c[z];if(x.k!='J'||x.b-x.a!=1)continue;final w=l(x.a),bs=adjBase(w);if(bs!=''&&bs!=w&&w!='spitze'&&_m(r'(e|es|en|em)$', w)&&!ADJL.has(w)&&sV!=null&&!(sV.k=='P'&&!_m(r'^(es|sie)$', l(sV.a)))&&!has('finden')&&!_m(r'^(etwas|nichts|viel|wenig|was)$', l(x.a-1))&&!isDet(x.a-1)&&!_m(r'^(nächste|erste|letzte|beste|andere|anderes)$', w)&&!(z>0&&c[z-1].k=='P'&&c[z-1]!=sV)&&(z==c.length-1||c[z+1].k=='K'))add('praed',tk[x.a].s,tk[x.a].e,bs,false,[bs,w]);}
      // ── Mein Beruf ist ein Lehrer
      if(has('sein')&&v==1&&c.length>=3&&c[2].k=='N'&&c[2].d>=0&&_m(r'^(ein|eine)$', l(c[2].d))&&c[2].h==c[2].d+1&&prof.has(T(c[2].h))&&c.length==3&&T(cb)!=','){final hb=c[0].k=='N'&&T(c[0].h)=='Beruf';add('beruf',tk[c[2].d].s,tk[c[2].h].e,T(c[2].h),!hb,[T(c[2].h)]);}
      prevAsk=prevAsk||c.any((x)=>x.k=='N'&&_m(r'^(Idee|Ahnung|Frage)$', T(x.h)))||vL.any((q)=>askV.has(q))||c.any((x)=>(x.k=='I'||x.k=='T')&&lem(l(x.a)).any((q)=>askV.has(q)));prevSub=isSub&&ci==0;if(su>=0||k0==0)prevP=sp;prevSein=has('sein')||has('heißen');prevMod=mod||has('haben')&&c.any((x)=>x.k=='T');
    }
  }
}
