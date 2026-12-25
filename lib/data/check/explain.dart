import '../../models.dart';
import 'base.dart';

/// ⓘ شلوڤەکرنا هەر یاسایەکێ ب زمانێ فێرخوازی ب خۆ (بادینی · ئەلمانی · ئینگلیزی).
/// {x} = یا تە نڤیسی · {y} = راستکرن · {0} {1} … = پەیڤێن یاسایێ
typedef Why = (String t, String ku, String en, String de);

const Map<String, Why> _both = {
  'cap1': ('دەستپێکا رستێ', 'پەیڤا ئێکێ یا هەر رستەیەکێ ب پیتا مەزن دەستپێدکەت: {y}.', 'A sentence starts with a capital letter: {y}.', 'Ein Satz beginnt groß: {y}.'),
  'name': ('ناڤ ب پیتا مەزن', 'ناڤێ کەسان، باژێران و وەڵاتان هەردەم ب پیتا مەزن دهێتە نڤیسین: {y}.', 'Names of people, cities and countries take a capital letter: {y}.', 'Namen schreibt man groß: {y}.'),
  'gcomma': ('فاریزە پشتی سلاڤێ', 'پشتی سلاڤێ فاریزەیەک (,) دهێت، پاشی دێ ل خەتێ نوو دەستپێکەی.', 'Put a comma after the greeting, then start a new line.', 'Nach der Anrede kommt ein Komma, dann eine neue Zeile.'),
  'close': ('دووماهیا ئیمەیلێ', 'ئەڤ دووماهیە ب ڤی رەنگی دهێتە نڤیسین: {y}. ئەڤە فۆرمەکا بەرهەڤە، وەکی خۆ ژبەر بکە.', 'This closing is a fixed phrase: {y}.', 'Diese Grußformel ist fest: {y}.'),
  'sign': ('ناڤێ تە', 'ل بن سلاڤا دووماهیێ ناڤێ خۆ بنڤیسە، دا کەسێ دی بزانیت ژ کێ هاتییە.', 'Write your name under the closing.', 'Schreib deinen Namen unter den Gruß.'),
  'twice': ('دوو جاران', 'تە پەیڤا «{0}» دوو جاران ل دویڤ ئێک نڤیسییە. ئێکێ ژێببە.', 'You wrote “{0}” twice. Remove one.', '„{0}“ steht zweimal da. Lösche eins.'),
  'spell': ('نڤیسینا پەیڤێ', 'پیتێن ڤێ پەیڤێ دروست نینن. {x} ب ڤی رەنگی دهێتە نڤیسین: {y}.', 'Check the spelling: {x} → {y}.', 'Achte auf die Schreibung: {x} → {y}.'),
  'unknown': ('پەیڤەکا نەنیاس', 'مە ئەڤ پەیڤە د فەرهەنگێ دا نەدیت. دبیت دروست بیت؛ جارەکا دی پیتێن وێ ببینە.', 'This word is not in our dictionary. It may be right; look at the letters once more.', 'Dieses Wort steht nicht in unserem Wörterbuch. Vielleicht stimmt es; schau noch einmal hin.'),
  'space': ('ڤالاهی', 'بەری خالێ و فاریزێ ڤالاهی نینە، بەلێ پشتی وان ئێک ڤالاهی دهێت.', 'No space before a full stop or comma, one space after it.', 'Vor Punkt und Komma steht kein Leerzeichen, danach eins.'),
  'low': ('پیتا بچویک', 'د ناڤەراستا رستێ دا ئەڤ پەیڤە ب پیتا بچویک دهێتە نڤیسین: {y}.', 'In the middle of a sentence this word has a small letter: {y}.', 'Mitten im Satz schreibt man dieses Wort klein: {y}.'),
  'qm': ('نیشانا پرسیارێ', 'ئەڤە پرسیارە، لەوما ل دووماهیێ «?» دڤێت، نە خال.', 'This is a question, so it ends with “?”.', 'Das ist eine Frage, also steht am Ende „?“.'),
  'dot': ('خال ل دووماهیێ', 'ل دووماهیا هەر رستەیەکێ خالەک دهێت.', 'Every sentence ends with a full stop.', 'Am Satzende steht ein Punkt.'),
  'point': ('خالەک کێمە؟', 'مە بەرسڤا ڤێ خالێ د ئیمەیلا تە دا نەدیت: «{0}». ئەگەر تە نەنڤیسی بیت، رستەیەکێ بۆ زێدە بکە. ل ئەزموونێ هەر خالەک نمرە هەیە.',
      'We could not find your answer to this point: “{0}”. If it is missing, add a sentence. Every point counts in the exam.', 'Wir haben zu diesem Punkt nichts gefunden: „{0}“. Wenn er fehlt, schreib einen Satz dazu. In der Prüfung zählt jeder Punkt.'),
  'nohi': ('سلاڤ نینە', 'ئیمەیل ب سلاڤەکێ دەستپێدکەت. ل خەتێ ئێکێ بنڤیسە: {y}', 'An e-mail starts with a greeting. Write on the first line: {y}', 'Eine E-Mail beginnt mit einer Anrede. Schreib in die erste Zeile: {y}'),
  'nobye': ('سلاڤا دووماهیێ نینە', 'ئیمەیل ب سلاڤەکێ ب دووماهی دهێت، پاشی ناڤێ تە: {y}', 'An e-mail ends with a closing and your name: {y}', 'Eine E-Mail endet mit einem Gruß und deinem Namen: {y}'),
  'short': ('پیچەک کورتە', 'تە {0} پەیڤ نڤیسینە، بەلێ د ئەزموونێ دا نێزیکی {1} پەیڤان دڤێت. رستەیەکا دی زێدە بکە.', 'You wrote {0} words; the exam wants about {1}. Add another sentence.', 'Du hast {0} Wörter geschrieben; in der Prüfung sind es etwa {1}. Schreib noch einen Satz.'),
};

const Map<String, Why> _de = {
  'noun': ('ناڤ ب پیتا مەزن', 'د ئەلمانی دا هەمی ناڤ (کەس، تشت، رۆژ، جهـ) ب پیتا مەزن دهێنە نڤیسین، خۆ د ناڤەراستا رستێ ژی دا: {y}.', 'In German every noun has a capital letter: {y}.', 'Nomen schreibt man immer groß: {y}.'),
  'greetG': ('سلاڤ ل دویڤ جنسی', 'بۆ زەلامەکی Lieber / Sehr geehrter، بۆ ژنەکێ و بۆ گەلەک کەسان Liebe / Sehr geehrte. ل ڤێرێ: {y} {0}.', 'Lieber / Sehr geehrter for a man, Liebe / Sehr geehrte for a woman or a group. Here: {y} {0}.', 'Lieber / Sehr geehrter für einen Mann, Liebe / Sehr geehrte für eine Frau oder mehrere. Hier: {y} {0}.'),
  'herr': ('Herr', 'د سلاڤێ دا تنێ Herr دهێت. Herrn تنێ ل سەر زەرفێ و پشتی an دهێت.', 'In a greeting it is Herr; Herrn is used after “an”.', 'In der Anrede steht Herr. Herrn steht nach „an“.'),
  'ss': ('ß', 'درستە: ل سویسرا ب ss دنڤیسن. ل ئەلمانیا دروستتر ئەڤەیە: {y}. پشتی دەنگەکێ درێژ یان ei، au، ie ß دهێت.', 'ss is used in Switzerland. In Germany it is {y}: ß after a long vowel or ei, au, ie.', 'In der Schweiz schreibt man ss. In Deutschland: {y}, denn nach langem Vokal oder ei, au, ie steht ß.'),
  'bcomma': ('بێ فاریزە', 'درستە، بەلێ د ئەلمانی دا پشتی سلاڤا دووماهیێ فاریزە ناهێت (وەکی ئینگلیزی نینە).', 'In German there is no comma after the closing.', 'Nach dem Gruß steht im Deutschen kein Komma.'),
  'low1': ('پشتی فاریزێ', 'درستە، بەلێ د ئەلمانی دا پشتی «Liebe …,» رستە ب پیتا بچویک بەردەوام دبیت، چونکی فاریزە هەیە نە خال: {y}.', 'After the greeting comma German goes on with a small letter: {y}.', 'Nach dem Komma der Anrede geht es klein weiter: {y}.'),
  'umlaut': ('ä · ö · ü', 'خالێن سەر پیتێ دەنگی و رامانێ دگوهۆڕن. دروست: {y}.', 'The dots change the sound and the meaning: {y}.', 'Die Punkte ändern Klang und Bedeutung: {y}.'),
  'wiegeht': ('Wie geht es dir?', 'پشتی «Wie geht es» داتیڤ دهێت: dir (تو)، Ihnen (هوین ب رێز)، ihm (ئەو کوڕ)، ihr (ئەو کچ).', 'After “Wie geht es” comes the dative: dir, Ihnen, ihm, ihr.', 'Nach „Wie geht es“ steht der Dativ: dir, Ihnen, ihm, ihr.'),
  'gehts': ("Wie geht's", "درستە د ئاخفتنێ دا. ب نڤیسین: Wie geht's? یان Wie geht es dir?", "In writing: Wie geht's? or Wie geht es dir?", "Geschrieben: Wie geht's? oder Wie geht es dir?"),
  'mirgeht': ('Mir geht es gut', 'پەیڤا es دڤێت: «Mir geht es gut». بێ es رستە کێمە.', 'You need “es”: Mir geht es gut.', 'Hier fehlt „es“: Mir geht es gut.'),
  'bingut': ('Mir geht es gut', '«Ich bin gut» یانی «ئەز د کارەکی دا باشم». بۆ حالێ خۆ بێژە: Mir geht es gut.', '“Ich bin gut” means you are good at something. For how you feel: Mir geht es gut.', '„Ich bin gut“ heißt, du kannst etwas gut. Für dein Befinden: Mir geht es gut.'),
  'dank': ('Vielen Dank', 'ئەڤە فۆرمەکا بەرهەڤە: Vielen Dank für …', 'A fixed phrase: Vielen Dank für …', 'Eine feste Wendung: Vielen Dank für …'),
  'viel': ('viel یان viele؟', 'بۆ تشتێن ناهێنە هژمارتن (Zeit، Geld، Spaß) viel دهێت، بێ e.', 'viel for things you cannot count (Zeit, Geld, Spaß).', 'viel steht bei Unzählbarem (Zeit, Geld, Spaß).'),
  'viele': ('viele', '{0} کۆمە (گەلەکن)، لەوما viele ب e.', '{0} is plural, so viele.', '{0} ist Plural, also viele.'),
  'kein': ('kein، نە nicht ein', 'دەمێ دبێژی «من … نینە» بۆ ناڤەکی، kein دهێت نە nicht: Ich habe keine Zeit.', 'To say you have no …, use kein, not nicht: Ich habe keine Zeit.', 'Vor einem Nomen verneint man mit kein: Ich habe keine Zeit.'),
  'alter': ('تەمەن ب sein', 'د ئەلمانی دا تەمەن ب bin دهێتە گۆتن، نە habe: Ich bin 20 Jahre alt.', 'Age goes with sein: Ich bin 20 Jahre alt.', 'Das Alter steht mit sein: Ich bin 20 Jahre alt.'),
  'um': ('um + دەمژمێر', 'بۆ دەمژمێرێ um دهێت: um 8 Uhr. am بۆ رۆژانە، im بۆ هەیڤانە.', 'um for the time, am for days, im for months.', 'um für die Uhrzeit, am für Tage, im für Monate.'),
  'im': ('im + هەیڤ', 'بۆ هەیڤ و وەرزان im دهێت: im Januar، im Sommer. am بۆ رۆژانە، um بۆ دەمژمێرێ.', 'im for months and seasons, am for days, um for the time.', 'im für Monate und Jahreszeiten, am für Tage, um für die Uhrzeit.'),
  'am': ('am + رۆژ', 'بۆ رۆژان و پشکێن رۆژێ am دهێت: am Montag، am Abend. im بۆ هەیڤانە، um بۆ دەمژمێرێ.', 'am for days and parts of the day, im for months, um for the time.', 'am für Tage und Tageszeiten, im für Monate, um für die Uhrzeit.'),
  'nacht': ('in der Nacht', 'هەمی پشکێن رۆژێ ب am دهێن (am Abend)، بەلێ شەڤ جودایە: in der Nacht.', 'am Morgen, am Abend, but: in der Nacht.', 'am Morgen, am Abend, aber: in der Nacht.'),
  'naechste': ('nächste Woche', 'ل ڤێرێ in ناهێت: nächste Woche، nächsten Monat، nächstes Jahr.', 'No “in” here: nächste Woche, nächsten Monat, nächstes Jahr.', 'Hier steht kein „in“: nächste Woche, nächsten Monat, nächstes Jahr.'),
  'nachhause': ('nach Hause', 'دەمێ دچی مال: nach Hause (لڤین). دەمێ ل مال ی: zu Hause (جهـ).', 'Going home: nach Hause. Being at home: zu Hause.', 'Bewegung: nach Hause. Ort: zu Hause.'),
  'zuhause': ('zu Hause', 'دەمێ ل مال ی: zu Hause (جهـ). دەمێ دچی مال: nach Hause (لڤین).', 'Being at home: zu Hause. Going home: nach Hause.', 'Ort: zu Hause. Bewegung: nach Hause.'),
  'prepD': ('{0} + داتیڤ', 'پشتی {0} هەردەم داتیڤ دهێت: mir، dir، ihm. ژبەر بکە: mit، nach، bei، von، zu، aus، seit.', '{0} always takes the dative: mir, dir, ihm (mit, nach, bei, von, zu, aus, seit).', 'Nach {0} steht immer der Dativ: mir, dir, ihm (mit, nach, bei, von, zu, aus, seit).'),
  'prepA': ('{0} + ئەکوزاتیڤ', 'پشتی {0} هەردەم ئەکوزاتیڤ دهێت: mich، dich، ihn. ژبەر بکە: für، ohne، durch، gegen، um.', '{0} always takes the accusative: mich, dich, ihn (für, ohne, durch, gegen, um).', 'Nach {0} steht immer der Akkusativ: mich, dich, ihn (für, ohne, durch, gegen, um).'),
  'mich': ('sich', 'ئەڤ فرمانە ب mich دهێت: Ich freue mich، Ich interessiere mich.', 'This verb needs mich: Ich freue mich, Ich interessiere mich.', 'Dieses Verb ist reflexiv: Ich freue mich, Ich interessiere mich.'),
  'wartenauf': ('warten auf', 'warten ب auf دهێت، نە für: Ich warte auf dich.', 'warten goes with auf: Ich warte auf dich.', 'warten steht mit auf: Ich warte auf dich.'),
  'das': ('das یان dass؟', 'بەری ناڤەکی، یان «ئەڤە …»، das ب ئێک s دهێت. dass ب دوو s رستەیەکێ ب یا دی ڤە گرێددەت.', 'das (one s) goes before a noun; dass joins two sentences.', 'Vor einem Nomen steht das; dass verbindet zwei Sätze.'),
  'dass': ('dass ب دوو s', 'ل ڤێرێ رستەیەک ب یا دی ڤە دهێتە گرێدان («کو …»)، لەوما dass ب دوو s: Ich hoffe, dass du kommst.', 'Here it joins two sentences (“that”), so dass: Ich hoffe, dass du kommst.', 'Hier werden zwei Sätze verbunden, also dass: Ich hoffe, dass du kommst.'),
  'comma': ('فاریزە بەری {0}', 'درستە، بەلێ د ئەلمانی دا بەری {0} هەردەم فاریزەیەک دهێت.', 'In German there is always a comma before {0}.', 'Vor {0} steht immer ein Komma.'),
  'vend': ('فرمان دچیتە دووماهیێ', 'پشتی {0} فرمان دچیتە دووماهیا رستێ: …, {0} … {y}.', 'After {0} the verb goes to the end: {y}.', 'Nach {0} steht das Verb am Ende: {y}.'),
  'v2': ('فرمان ل جهێ دووێ', 'فرمان هەردەم ل جهێ دووێ یە. ئەگەر رستە ب «{0}» دەستپێبکەت، فرمان دهێت و پاشی کەس: {0} {y} …', 'The verb is always in second place. After “{0}” comes the verb, then the person: {0} {y} …', 'Das Verb steht immer an zweiter Stelle: {0} {y} …'),
  'v2b': ('فرمان ل جهێ دووێ', 'پشتی «{0}» ئێکسەر فرمان دهێت، پاشی یێ مای: {0} {y}.', 'The verb comes right after “{0}”: {0} {y}.', 'Nach „{0}“ kommt gleich das Verb: {0} {y}.'),
  'twoverbs': ('دوو فرمان', '«bin» و «{0}» پێکڤە ناهێن. د ئەلمانی دا تنێ ئێک فرمان: Ich {0} … (وەکی: Ich komme، نە Ich bin komme). بۆ کەیفخۆشیێ: Ich freue mich.', '“bin” and “{0}” do not go together. Use one verb: Ich komme, not Ich bin komme.', '„bin“ und „{0}“ passen nicht zusammen. Nimm nur ein Verb: Ich komme.'),
  'num': ('داتیڤا کۆمێ', 'پشتی {0} داتیڤە، و د داتیڤا کۆمێ دا ناڤ -n وەردگریت: {y}.', 'After {0} comes the dative, and dative plurals take -n: {y}.', 'Nach {0} steht der Dativ; im Dativ Plural kommt -n dazu: {y}.'),
  'sep': ('فرمانێن ژێکڤەبووی', 'ئەڤ فرمانە د رستێ دا دبیتە دوو پارچە: {0} {1} … {2}. پارچا «{2}» دچیتە دووماهیێ.', 'This verb splits in a sentence: {0} {1} … {2}.', 'Dieses Verb ist trennbar: {0} {1} … {2}.'),
  'verb': ('فرمان ل دویڤ کەسی', 'فرمان ل دویڤ کەسی دهێتە گوهۆڕین. دگەل {0} دبیتە: {0} {1}.', 'The verb changes with the person: {0} {1}.', 'Das Verb richtet sich nach der Person: {0} {1}.'),
  'noverb': ('فرمان کێمە؟', 'مە فرمانەک بۆ «{0}» نەدیت. هەر رستەیەک فرمانەکێ دخوازیت: Ich komme، Ich bin krank.', 'We found no verb for “{0}”. Every sentence needs one: Ich komme, Ich bin krank.', 'Wir finden kein Verb zu „{0}“. Jeder Satz braucht eins: Ich komme, Ich bin krank.'),
  'verb3': ('فرمان ل دویڤ کەسی', '«{0}» ئێک کەسە (er / sie)، لەوما فرمان: {1}.', '“{0}” is one person (er / sie), so: {1}.', '„{0}“ ist Singular (er / sie), also: {1}.'),
  'modalzu': ('بێ zu', 'پشتی {0} فرمان بێ zu دهێت: Ich möchte kommen.', 'No zu after {0}: Ich möchte kommen.', 'Nach {0} steht kein zu: Ich möchte kommen.'),
  'infend': ('فرمانا دووێ ل دووماهیێ', 'د ئاخفتنێ دا دهێتە گۆتن، بەلێ دروستتر: دگەل {0} فرمانا دووێ دچیتە دووماهیێ: {y}.', 'Better: with {0} the second verb goes to the end: {y}.', 'Besser: Bei {0} steht das zweite Verb am Ende: {y}.'),
  'modalinf': ('فرمانا بنەڕەت', 'پشتی {0} فرمانا دووێ وەکی خۆ (بنەڕەت، ب -en) دمینیت: {0} … {1}.', 'After {0} the second verb stays in the basic form: {1}.', 'Nach {0} steht das zweite Verb im Infinitiv: {1}.'),
  'sein': ('bin … {0}', 'فرمانێن لڤینێ (gehen، fahren، kommen) و bleiben د بۆری دا ب sein دهێن: Ich {y} … {0}.', 'Verbs of movement and bleiben take sein in the perfect: Ich {y} … {0}.', 'Verben der Bewegung und bleiben bilden das Perfekt mit sein: Ich {y} … {0}.'),
  'haben': ('habe … {0}', 'پترییا فرمانان د بۆری دا ب haben دهێن: Ich {y} … {0}. تنێ لڤین و bleiben ب sein.', 'Most verbs take haben in the perfect: Ich {y} … {0}.', 'Die meisten Verben bilden das Perfekt mit haben: Ich {y} … {0}.'),
  'partend': ('{0} ل دووماهیێ', 'دروستتر: د بۆری دا پارچا دووێ «{0}» دچیتە دووماهیا رستێ: {y}.', 'Better: “{0}” goes to the end of the sentence: {y}.', 'Besser: „{0}“ steht am Satzende: {y}.'),
  'prepC': ('{0} و حالەت', '{case}', '{case}', '{case}'),
  'part': ('Partizip', 'ئەڤ فرمانە نەئاسایییە: د بۆری دا دبیتە {y}. ژبەر بکە دگەل فرمانێ (gehen ➔ gegangen، schreiben ➔ geschrieben).', 'This verb is irregular: the participle is {y}.', 'Dieses Verb ist unregelmäßig: {y}.'),
  'fused': ('{0} = دو پەیڤ', 'im = in + dem، am = an + dem، zum = zu + dem. لەوما ein دگەل ناهێت: {y}.', 'im = in + dem, so no ein after it: {y}.', 'im = in + dem, deshalb kein ein danach: {y}.'),
  'zeit': ('دەم بێ پێشگر', 'دەم بێ پێشگر ئەکوزاتیڤە: nächste Woche، nächsten Monat، nächstes Jahr. ل ڤێرێ: {y} {0}.', 'Time without a preposition is accusative: nächste Woche, nächsten Monat, nächstes Jahr. Here: {y} {0}.', 'Zeit ohne Präposition steht im Akkusativ: nächste Woche, nächsten Monat, nächstes Jahr. Hier: {y} {0}.'),
  'gender': ('جنسێ ناڤی', '«{0}» {g}. لەوما: {y} {0}. ناڤی هەردەم دگەل der / die / das ژبەر بکە.', '“{0}” is {g}, so: {y} {0}. Always learn nouns with der / die / das.', '„{0}“ ist {g}, also: {y} {0}. Lern Nomen immer mit Artikel.'),
  'akk': ('einen (ئەکوزاتیڤ)', '«{0}» نێرە (der). پشتی haben، kaufen، möchten … دبیتە ئەکوزاتیڤ: ein ➔ einen. (die و das ناهێنە گوهۆڕین.)', '“{0}” is masculine. After haben, kaufen, möchten … it is accusative: ein → einen.', '„{0}“ ist maskulin. Nach haben, kaufen, möchten … steht der Akkusativ: ein → einen.'),
  'wo': ('ل کیرێ؟ ➔ داتیڤ', 'دەمێ پرسیار «ل کیرێ؟» بیت (wohnen، sein، arbeiten)، in داتیڤێ دخوازیت: in {y} {0}. دەمێ «بۆ کیرێ؟» بیت (gehen)، ئەکوزاتیڤ.', 'Where? (wohnen, sein, arbeiten) takes the dative: in {y} {0}. Where to? takes the accusative.', 'Wo? (wohnen, sein, arbeiten) → Dativ: in {y} {0}. Wohin? → Akkusativ.'),
  'adj': ('دووماهیا هەڤالناڤی', 'هەڤالناڤ بەری ناڤی دووماهیەکێ وەردگریت: {y} {1}. (پشتی ist بێ دووماهی: … ist {0}.)', 'An adjective before a noun needs an ending: {y} {1}.', 'Vor dem Nomen bekommt das Adjektiv eine Endung: {y} {1}.'),
  'einpl': ('کۆم بێ ein', '«{0}» کۆمە. د ئەلمانی دا کۆم ein نینە: تنێ {0}.', '“{0}” is plural, and there is no plural of ein.', '„{0}“ ist Plural; ein hat keinen Plural.'),
  'objD': ('{0} + داتیڤ', 'فرمانا {0} داتیڤێ دخوازیت: mir، dir، ihm.', '{0} takes the dative: mir, dir, ihm.', '{0} steht mit Dativ: mir, dir, ihm.'),
  'objA': ('{0} + ئەکوزاتیڤ', 'فرمانا {0} ئەکوزاتیڤێ دخوازیت: mich، dich، ihn.', '{0} takes the accusative: mich, dich, ihn.', '{0} steht mit Akkusativ: mich, dich, ihn.'),
  'formal': ('ب رێز: Sie', 'تە ب «Sehr geehrte …» دەستپێکرییە، لەوما هەمی ئیمەیل ب Sie / Ihnen / Ihr دهێتە نڤیسین، نە du.', 'You began with “Sehr geehrte …”, so use Sie / Ihnen / Ihr everywhere.', 'Du hast mit „Sehr geehrte …“ begonnen, also überall Sie / Ihnen / Ihr.'),
  'mix': ('du یان Sie؟', 'تە du و Sie تێکەل کرینە. بۆ هەڤالان du، بۆ کەسێن نەنیاس و فەرمی Sie. ئێکێ هەلبژێرە.', 'You mixed du and Sie. Choose one: du for friends, Sie for formal letters.', 'Du mischst du und Sie. Entscheide dich: du für Freunde, Sie formell.'),
  'hiformal': ('سلاڤەکا فەرمی', 'ئەڤ ئیمەیلە بۆ کەسەکێ فەرمییە. دروستتر: {y}', 'This e-mail is formal. Better: {y}', 'Diese E-Mail ist formell. Besser: {y}'),
};

const Map<String, Why> _en = {
  'I': ('I ب پیتا مەزن', 'د ئینگلیزی دا «I» (ئەز) هەردەم ب پیتا مەزنە، خۆ د ناڤەراستا رستێ ژی دا.', '“I” is always a capital letter.', '„I“ schreibt man immer groß.'),
  'capday': ('رۆژ و هەیڤ', 'ناڤێن رۆژان، هەیڤان، زمانان و وەڵاتان ب پیتا مەزن دهێنە نڤیسین: {y}.', 'Days, months, languages and countries take a capital letter: {y}.', 'Tage, Monate, Sprachen und Länder schreibt man groß: {y}.'),
  'apos': ('نیشانا «\'»', 'ئەڤ پەیڤە ژ دووان هاتییە چێکرن (do not ➔ don\'t)، لەوما نیشانا \' دڤێت: {y}.', 'Two words became one, so you need the apostrophe: {y}.', 'Hier fehlt der Apostroph: {y}.'),
  'plural': ('کۆما نەئاسایی', '«{0}» ب ڤی رەنگی نینە. دروست: {y}. هندەک پەیڤ (information، advice، homework) کۆم نینن.', '“{0}” is not used. Say {y}; words like information and advice have no plural.', '„{0}“ gibt es nicht. Richtig: {y}.'),
  'irreg': ('بۆریا نەئاسایی', 'فرمانا {0} د بۆری دا -ed وەرناگریت: {0} ➔ {1}. ژبەر بکە.', '{0} is irregular: {0} → {1}.', '{0} ist unregelmäßig: {0} → {1}.'),
  'oe': ('بریتانی و ئەمریکی', 'درستە، بەلێ تە پەرتووکا {2} هەلبژارتییە، و ل وێرێ دهێتە نڤیسین: {1}. د ئیمەیلەکێ دا هەمیان ئێک رەنگ بنڤیسە.', 'Correct, but in the edition you chose it is spelled {1}. Keep one style in an e-mail.', 'Richtig, aber in deiner Ausgabe schreibt man {1}.'),
  'faith': ('Yours faithfully', 'درستە، بەلێ ئەگەر تە ناڤ نەزانیبیت (Dear Sir or Madam)، دروستتر Yours faithfully یە. Yours sincerely دەمێ ناڤی دزانی.', 'After “Dear Sir or Madam” use Yours faithfully; with a name use Yours sincerely.', 'Nach „Dear Sir or Madam“ steht Yours faithfully, mit Namen Yours sincerely.'),
  'an': ('an بەری دەنگدێری', 'بەری دەنگێن a، e، i، o، u پەیڤا an دهێت: an {0}.', 'Use an before a vowel sound: an {0}.', 'Vor einem Vokal steht an: an {0}.'),
  'a': ('a بەری بێ دەنگان', '«{0}» ب دەنگەکێ بێدەنگ دەستپێدکەت، لەوما a: a {0}.', '“{0}” starts with a consonant sound, so a {0}.', '„{0}“ beginnt mit einem Konsonanten: a {0}.'),
  'mass': ('ناهێتە هژمارتن', '«{0}» ناهێتە هژمارتن، لەوما a / an ناهێت. بێژە some {0}.', 'You cannot count {0}: say some {0}.', '{0} ist unzählbar: some {0}.'),
  's3': ('he / she / it + s', 'دگەل ئێک کەسێ دی (he، she، it، my brother …) فرمان s وەردگریت: {0} {2}.', 'With he, she, it the verb takes -s: {0} {2}.', 'Bei he, she, it kommt -s ans Verb: {0} {2}.'),
  's0': ('بێ s', 'دگەل I، you، we، they فرمان بێ s دهێت: {0} {1}. تنێ he، she، it ب s.', 'No -s with I, you, we, they: {0} {1}.', 'Bei I, you, we, they steht kein -s: {0} {1}.'),
  'be': ('am · is · are', 'ژبەر بکە: I am، you are، he / she / it is، we / they are. ل ڤێرێ: {0} {1}.', 'I am, you are, he / she / it is, we / they are. Here: {0} {1}.', 'I am, you are, he / she / it is, we / they are. Hier: {0} {1}.'),
  'dobase': ('پشتی {0}', 'پشتی do / does / did فرمان هەردەم بنەڕەتە، چونکی did ب خۆ دەمێ دیار دکەت: {0} … {1}.', 'After do / does / did use the base form: {0} … {1}.', 'Nach do / does / did steht die Grundform: {0} … {1}.'),
  'modalto': ('بێ to', 'پشتی {0} پەیڤا to ناهێت: I can help.', 'No “to” after {0}: I can help.', 'Nach {0} steht kein to: I can help.'),
  'modalb': ('پشتی {0}', 'پشتی can، will، should … فرمان بنەڕەتە، بێ s و بێ -ed: {0} {1}.', 'After can, will, should … use the base form: {0} {1}.', 'Nach can, will, should … steht die Grundform: {0} {1}.'),
  'to': ('{0} to', 'پشتی {0} بەری فرمانا دووێ to دهێت: {0} to {1}.', 'After {0} you need to: {0} to {1}.', 'Nach {0} steht to: {0} to {1}.'),
  'tobase': ('to + بنەڕەت', 'پشتی to فرمان بنەڕەتە: to {0}.', 'After to use the base form: to {0}.', 'Nach to steht die Grundform: to {0}.'),
  'agree': ('I agree', 'agree ب خۆ فرمانە، am / is / are ناهێت: I agree.', 'agree is a verb: I agree, without am.', 'agree ist ein Verb: I agree, ohne am.'),
  'ing': ('am … -ing', 'پشتی am / is / are فرمان -ing وەردگریت: {0} {2}. یان بێ am: I {1}.', 'After am / is / are the verb takes -ing: {0} {2}.', 'Nach am / is / are steht -ing: {0} {2}.'),
  'amhave': ('I have', 'have ب تنێ دهێت: I have، نە I am have.', 'Say I have, not I am have.', 'Es heißt I have, nicht I am have.'),
  'age': ('تەمەن ب be', 'د ئینگلیزی دا تەمەن ب am / is دهێتە گۆتن: I am 20 years old.', 'Age goes with be: I am 20 years old.', 'Das Alter steht mit be: I am 20 years old.'),
  'on': ('on + رۆژ', 'بۆ رۆژان on دهێت: on {0}. in بۆ هەیڤانە، at بۆ دەمژمێرێ.', 'on for days, in for months, at for the time.', 'on für Tage, in für Monate, at für die Uhrzeit.'),
  'in': ('in + هەیڤ', 'بۆ هەیڤ، وەرز و سالان in دهێت: in {0}. on بۆ رۆژانە، at بۆ دەمژمێرێ.', 'in for months, seasons and years, on for days, at for the time.', 'in für Monate und Jahre, on für Tage, at für die Uhrzeit.'),
  'at': ('at + دەمژمێر', 'بۆ دەمژمێرێ at دهێت: at 5 pm. on بۆ رۆژانە، in بۆ هەیڤانە.', 'at for the time, on for days, in for months.', 'at für die Uhrzeit, on für Tage, in für Monate.'),
  'atnight': ('at night', 'in the morning، in the evening، بەلێ شەڤ: at night.', 'in the morning, in the evening, but at night.', 'in the morning, in the evening, aber at night.'),
  'notime': ('بێ in / on', 'بەری next، last، every و tomorrow پەیڤا in / on / at ناهێت: {0}.', 'No in / on / at before next, last, every, tomorrow: {0}.', 'Vor next, last, every, tomorrow steht keine Präposition: {0}.'),
  'for': ('for یان since؟', 'for بۆ درێژیا دەمی (for {0})، since بۆ دەستپێکێ (since Monday، since 2020).', 'for + length of time (for {0}), since + starting point (since 2020).', 'for + Dauer (for {0}), since + Zeitpunkt (since 2020).'),
  'pl': ('کۆم ب s', 'پشتی {0} ناڤ دبیتە کۆم: {0} {1}.', 'After {0} the noun is plural: {0} {1}.', 'Nach {0} steht der Plural: {0} {1}.'),
  'many': ('many', 'بۆ تشتێن دهێنە هژمارتن many دهێت، much بۆ یێن ناهێنە هژمارتن: many {0}.', 'many for things you can count: many {0}.', 'many bei Zählbarem: many {0}.'),
  'much': ('much', 'بۆ تشتێن ناهێنە هژمارتن much دهێت: much {0}.', 'much for things you cannot count: much {0}.', 'much bei Unzählbarem: much {0}.'),
  'these': ('these', 'this بۆ ئێک تشتی، these بۆ گەلەکان.', 'this for one, these for several.', 'this für eins, these für mehrere.'),
  'thanky': ('Thank you for', 'دروست: Thank you for … یان Thanks for …', 'Thank you for … or Thanks for …', 'Thank you for … oder Thanks for …'),
  'thankyou': ('Thank you', 'دروست: Thank you، یان ب تنێ Thanks.', 'Thank you, or just Thanks.', 'Thank you oder nur Thanks.'),
  'thanky2': ('Thank you for', 'دروست: Thank you for your …', 'Thank you for your …', 'Thank you for your …'),
  'ping': ('{0} + -ing', 'پشتی {0} فرمان -ing وەردگریت: {0} {1}.', 'After {0} the verb takes -ing: {0} {1}.', 'Nach {0} steht -ing: {0} {1}.'),
  'fwd': ('look forward to … -ing', 'فۆرمەکا بەرهەڤە بۆ دووماهیا ئیمەیلێ: I look forward to {0} from you.', 'A fixed phrase: I look forward to {0} from you.', 'Eine feste Wendung: I look forward to {0} from you.'),
  'fwd2': ('look forward to', 'پەیڤا to کێمە: I look forward to hearing from you.', 'You need to: I look forward to hearing from you.', 'Hier fehlt to: I look forward to hearing from you.'),
  'verylike': ('really like', 'very دگەل فرمانێ ناهێت. بێژە: I really like … یان I like … very much.', 'very does not go with a verb: I really like …', 'very steht nicht beim Verb: I really like …'),
  'likevm': ('very much ل دووماهیێ', 'دروستتر: very much دچیتە دووماهیێ (I like pizza very much) یان بێژە I really like pizza.', 'Better: I like pizza very much, or I really like pizza.', 'Besser: I like pizza very much oder I really like pizza.'),
  'more': ('بێ more', '{y} ب خۆ یانی «پتر»، لەوما more ناهێت.', '{y} already means “more”, so no more.', '{y} ist schon der Komparativ, also ohne more.'),
  'than': ('than', 'بۆ بەراوردکرنێ than دهێت (ژ …). then یانی «پاشی».', 'than compares; then means afterwards.', 'than vergleicht; then heißt „dann“.'),
  'too': ('too', 'too ب دوو o یانی «ژی»: Me too!', 'too with two o’s means also.', 'too mit zwei o heißt „auch“.'),
  'there': ('there is', 'there is / there are یانی «هەیە». their یانی «یێ وان».', 'there is / are = exists; their = belongs to them.', 'there is / are = es gibt; their = ihr.'),
  'youre': ("you're", "you're = you are. your یانی «یێ تە».", "you're = you are; your = belongs to you.", "you're = you are; your = dein."),
  'its': ("it's", "it's = it is. its یانی «یێ وی».", "it's = it is; its = belongs to it.", "it's = it is; its = sein."),
  'explain': ('explain to', 'explain ب to دهێت: explain it to me.', 'Say explain it to me.', 'Es heißt explain it to me.'),
  'listen': ('listen to', 'listen ب to دهێت: listen to music.', 'listen to music.', 'Es heißt listen to music.'),
  'depend': ('depend on', 'depend ب on دهێت: It depends on …', 'It depends on …', 'It depends on …'),
  'married': ('married to', 'married ب to دهێت: married to …', 'married to …', 'married to …'),
  'interin': ('interested in', 'interested ب in دهێت: interested in music.', 'interested in music.', 'interested in music.'),
  'intd': ('-ed یان -ing؟', 'هەستا کەسی ب -ed: I am interested، bored، excited. تشت ب خۆ ب -ing: The film is boring.', 'Feelings take -ed (I am bored); things take -ing (The film is boring).', 'Gefühle mit -ed (I am bored), Dinge mit -ing (The film is boring).'),
  'tohome': ('go home', 'بەری home، there، here پەیڤا to ناهێت: go home.', 'No to before home, there, here: go home.', 'Vor home, there, here steht kein to: go home.'),
  'goto': ('go to', 'بۆ چوونێ to دهێت: go to school.', 'Movement: go to school.', 'Bewegung: go to school.'),
  'arrive': ('arrive in / at', 'arrive ب to ناهێت: arrive in (باژێر، وەڵات)، arrive at (جهەکێ بچویک).', 'arrive in a city, arrive at a place.', 'arrive in (Stadt), arrive at (Ort).'),
  'are': ('there are', 'بۆ پتر ژ ئێکێ there are دهێت.', 'there are for more than one.', 'there are bei mehreren.'),
  'your': ('your، نە you', 'you یانی «تو»، your یانی «یا تە»: your {0}.', 'you = the person, your = belongs to you: your {0}.', 'you = du, your = dein: your {0}.'),
  'being': ('am / is / are کێمە', 'بەری -ing هەردەم am / is / are دڤێت: {0} {1}.', 'Before -ing you need am / is / are: {0} {1}.', 'Vor -ing steht immer am / is / are: {0} {1}.'),
  'pp': ('have + فۆرما ٣', 'پشتی have / has فۆرما سێیێ دهێت: {0} {1} (go · went · gone).', 'After have / has use the third form: {0} {1} (go, went, gone).', 'Nach have / has steht die dritte Form: {0} {1} (go, went, gone).'),
  'pastno': ('بێ have', 'دگەل yesterday و ago تنێ بۆری دهێت، بێ have: {0}.', 'With yesterday and ago use the simple past, without have: {0}.', 'Mit yesterday und ago steht das Simple Past ohne have: {0}.'),
  'past': ('بۆری', 'تە دەمەکێ بۆری گۆتییە (yesterday، last …، ago)، لەوما فرمان بۆری: {0} ➔ {1}.', 'You named a past time, so use the past: {0} → {1}.', 'Eine Zeitangabe der Vergangenheit braucht das Past: {0} → {1}.'),
  'askdo': ('پرسیار ب do', 'د پرسیارێ دا بەری کەسی do / does دهێت: {y}؟', 'Questions need do / does: {y}?', 'Fragen brauchen do / does: {y}?'),
};

const _g = {
  'M': ('نێرە (der)', 'masculine (der)', 'maskulin (der)'),
  'F': ('مێیە (die)', 'feminine (die)', 'feminin (die)'),
  'N': ('بێلایەنە (das)', 'neuter (das)', 'neutral (das)'),
  'P': ('کۆمە (die)', 'plural (die)', 'Plural (die)'),
};

/// (ناڤ، شلوڤەکرن) ب زمانێ [ui]
(String, String) explain(Finding f, {required bool german, required AppLanguage ui, required String old}) {
  final w = (german ? _de[f.k] : _en[f.k]) ?? _both[f.k];
  if (w == null) return (old, f.fix ?? '');
  final i = switch (ui) { AppLanguage.german => 2, AppLanguage.english => 1, _ => 0 };
  var b = switch (i) { 2 => w.$4, 1 => w.$3, _ => w.$2 };
  if (f.k == 'prepC') {
    final d = f.a.length > 1 && f.a[1] == 'D', two = f.a.length > 1 && f.a[1] == 'DA';
    b = switch (i) {
      0 => two
          ? '{0} داتیڤ (ل کیرێ؟) یان ئەکوزاتیڤ (بۆ کیرێ؟) دخوازیت.'
          : d
              ? 'پشتی {0} هەردەم داتیڤ دهێت: der ➔ dem، die ➔ der، das ➔ dem، ein ➔ einem، eine ➔ einer.'
              : 'پشتی {0} هەردەم ئەکوزاتیڤ دهێت: der ➔ den، ein ➔ einen؛ die و das ناهێنە گوهۆڕین.',
      1 => two ? '{0} takes the dative (where?) or the accusative (where to?).' : d ? '{0} always takes the dative: der → dem, die → der, das → dem.' : '{0} always takes the accusative: der → den; die and das stay.',
      _ => two ? '{0} steht mit Dativ (wo?) oder Akkusativ (wohin?).' : d ? 'Nach {0} steht immer der Dativ: der → dem, die → der, das → dem.' : 'Nach {0} steht immer der Akkusativ: der → den; die und das bleiben.',
    };
    if (f.fix != null) b += i == 0 ? ' لەوما: {y}.' : i == 1 ? ' So: {y}.' : ' Also: {y}.';
  }
  final g = f.k == 'gender' && f.a.length > 1 ? _g[f.a[1]] : null;
  String fill(String s) {
    var r = s.replaceAll('{x}', old).replaceAll('{y}', (f.fix ?? '').trim());
    if (g != null) r = r.replaceAll('{g}', switch (i) { 2 => g.$3, 1 => g.$2, _ => g.$1 });
    for (var k = 0; k < f.a.length; k++) {
      r = r.replaceAll('{$k}', f.k == 'oe' && k == 2 ? (f.a[k] == 'uk' ? (i == 0 ? 'بریتانی' : 'British') : (i == 0 ? 'ئەمریکی' : 'American')) : f.a[k]);
    }
    return r;
  }

  return (i == 0 ? fill(w.$1) : fill(b).split(RegExp('[.:]')).first, fill(b));
}

/// هەمی کلیلێن شلوڤەکری (بۆ تاقیکرنێ)
bool hasWhy(String k, bool german) => (german ? _de : _en).containsKey(k) || _both.containsKey(k);
