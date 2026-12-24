"""🇦🇹 ÖSD Zertifikat A1: ٢ ئەزموون (هەمی دەق یێن مە نە) ➔ assets/goethe.json («osd»)
شێوێ فەرمی (Durchführungsbestimmungen 2023 + Modellsatzbroschüre 2024):
  Lesen 25' / 30 خال (3 × 10) · Hören ~10' / 30 (3 × 10) · Schreiben 20' / 15 (5 + 10) · Sprechen ~10' / 25
  دەرچوون: نڤیسکی ≥ 38/75، Lesen ≥ 6، Hören ≥ 6، Schreiben 2 ≥ 4/10 · دەڤکی ≥ 12/25
+ نموونەیا نڤیسینێ بۆ هەمی ئەزموونان («model»).
python3 content/goethe/build_osd.py"""
import json
from pathlib import Path

P = Path(__file__).resolve().parents[2] / "assets/goethe.json"
d = json.loads(P.read_text(encoding="utf-8"))


def A(*ls): return [dict(g=l.split(":", 1)[0], t=l.split(":", 1)[1].strip()) for l in ls]


def pick(ans, ku="", **k): return dict(t="pick", answer=ans, ku=ku, **k)


def osd(id, title, L1, ads, L2, L3, pics3, H1, picsH, H2, H3, S1, S2, SP):
    yn = [dict(t="rf", text=t, audio=None, q=q, answer=a, ku=ku) for t, qs in L2 for q, a, ku in qs]
    assert len(L1) == 5 and len(ads) == 6 and len(yn) == 6 and len(L3) == 5 and len(pics3) == 6 and len(H1) == 5 and len(picsH) == 6 and len(H2["fields"]) == 5 and len(H3) == 5 and len(S1["fields"]) == 10
    return dict(id=id, title=title, kind="osd", parts=[
        dict(id="lesen", title="Lesen", ku="📖 خواندن", minutes=25, points=30, sections=[
            dict(title="Aufgabe 1", ku="٥ کەس ل تشتەکی دگەڕن. کیژ ڕیکلام (A–F) بۆ هەر ئێکی دگونجیت؟ ئێک ڕیکلام زێدەیە.", pts=10, ads=ads, items=[pick(a, ku, q=q) for q, a, ku in L1]),
            dict(title="Aufgabe 2", ku="دەقان بخوینە و ب Ja یان Nein بەرسڤ بدە.", pts=10, yn=True, items=yn),
            dict(title="Aufgabe 3", ku="کیژ وێنە (١–٦) دگەل دەقی دگونجیت؟ ئێک وێنە زێدەیە.", pts=10, pics=pics3, items=[pick(a, ku, text=t, q="Welches Bild passt?") for t, a, ku in L3])]),
        dict(id="hoeren", title="Hören", ku="🎧 گوهداری", minutes=10, points=30, sections=[
            dict(title="Aufgabe 1", ku="هەر دەقەک تنێ ئێک جار دهێت. کیژ وێنە (١–٦) دگونجیت؟ ئێک زێدەیە.", repeat=1, pts=10, pics=picsH, items=[pick(a, ku, audio=au, q="Welches Bild passt?") for au, a, ku in H1]),
            dict(title="Aufgabe 2", ku="نامەیەکا تەلەفۆنێ ٢ جاران دهێت. زانیاریان ل سەر کاغەزێ بنڤیسە.", repeat=2, pts=10, items=[dict(t="form", head="Notizzettel", **H2)]),
            dict(title="Aufgabe 3", ku="٥ کەس دئاخڤن. هەر ئێک تنێ ئێک جار دهێت. ئێک بەرسڤ دروستە.", repeat=1, pts=10, items=[dict(t="mc", audio=au, q=q, options=o, answer=a, ku=ku) for au, q, o, a, ku in H3])]),
        dict(id="schreiben", title="Schreiben", ku="✍️ نڤیسین", minutes=20, points=15, sections=[
            dict(title="Aufgabe 1", ku="فۆرمێ تژی بکە (١٠ جه = ٥ خال).", pts=5, items=[dict(t="form", **S1)]),
            dict(title="Aufgabe 2", ku="بەرسڤا ئیمەیلێ بدە: هەر ٣ پرسیار، نێزیکی ٣٠ پەیڤ، و سلاڤ ل دووماهیێ (١٠ خال).", pts=10, items=[dict(t="write", **S2)])]),
        dict(id="sprechen", title="Sprechen", ku="🗣️ ئاخفتن", minutes=10, points=25, sections=SP)])


SELF = dict(t="speak1", ku="خۆ بناسینە. ٤ بابەتان ژ ڤان ٦ێ هەلبژێرە و ل سەر هەر ئێکی چەند رستەیان بێژە:", need=4)
KW = dict(name=["heiße", "name", "bin"], land=["komme", "aus", "land"], wohn=["wohne", "wohnung", "haus", "zimmer"], fam=["familie", "bruder", "schwester", "kinder", "verheiratet", "mutter", "vater"],
          job=["arbeite", "beruf", "arbeit", "student", "schule", "kurs"], hob=["hobby", "gern", "spiele", "lese", "höre", "freizeit"], spr=["spreche", "sprache", "deutsch", "kurdisch"], ess=["esse", "trinke", "essen", "lieblingsessen"])


def speak(cards, kws, ex, scene, scene_ku, qs, role_ku, role):
    return [dict(title="Aufgabe 1", ku="خۆناساندن", pts=9, items=[dict(SELF, cards=cards, kw=[KW[k] for k in kws], example=ex)]),
            dict(title="Aufgabe 2", ku="وێنەیەکێ شرۆڤە بکە", pts=8, items=[dict(t="speak4", ku=scene_ku, scene=scene, cards=[dict(q=q, kw=k, ex=e) for q, k, e in qs])]),
            dict(title="Aufgabe 3", ku="یاریا رۆلان", pts=8, items=[dict(t="speak4", ku=role_ku, scene=scene, role=True, cards=[dict(q=q, kw=k, ex=e) for q, k, e in role])])]


T1 = osd("o1", "ÖSD Modelltest 1",
    [("Frau Berger möchte am Wochenende schwimmen gehen.", 2, "خاتوون بێرگەر دخوازیت دووماهیا حەفتیێ بچیتە مەلەڤانیێ."),
     ("Samad sucht einen Deutschkurs am Abend.", 0, "سەمەد ل کۆرسەکا ئەلمانی یا ئێڤاری دگەڕیت."),
     ("Familie Koçer braucht eine größere Wohnung.", 4, "خێزانا کۆچەر خانیەکێ مەزنتر پێدڤییە."),
     ("Lana möchte ein gebrauchtes Fahrrad kaufen.", 5, "لانا دخوازیت پایسکلەکا ب کارئینایی بکڕیت."),
     ("Herr Hamid hat Zahnschmerzen.", 1, "بەڕێز حەمید ددانێ وی دئێشیت.")],
    ["Volkshochschule Wien\nDeutsch A1, Mo + Mi 18:30–20:30 Uhr", "Dr. Eva Lang, Zahnärztin\nTermine auch ohne Anmeldung, Mo–Fr 8–12 Uhr", "Stadtbad\nSa + So 9–19 Uhr geöffnet, Kinder gratis",
     "Café am Park\nFrühstück bis 14 Uhr, jeden Tag frischer Kuchen", "Zu vermieten: 4 Zimmer, Küche, Bad, Balkon, 95 m², 980 €", "Verkaufe Damenrad, 2 Jahre alt, wie neu, 80 €\nTel. 0660 123 45 67"],
    [("Liebe Huda,\nich bin jetzt in Salzburg. Die Stadt ist wunderschön, aber es regnet jeden Tag. Morgen besuche ich ein Museum. Am Freitag komme ich mit dem Zug zurück.\nViele Grüße\nBnar",
      [("Ist das Wetter in Salzburg schön?", False, "کەش ل سالزبورگێ خۆشە؟"), ("Fährt Bnar mit dem Zug nach Hause?", True, "بنار ب شەمەندەفەرێ دزڤڕیت؟")]),
     ("An alle Mieterinnen und Mieter!\nAm Dienstag, 14. März, gibt es von 8 bis 11 Uhr kein warmes Wasser. Wir reparieren die Heizung. Fragen? Hausverwaltung, Tel. 01 / 555 20 10.",
      [("Gibt es am Dienstag um 9 Uhr warmes Wasser?", False, "سێشەمبی دەمژمێر نەه ئاڤا گەرم هەیە؟"), ("Kann man bei Fragen anrufen?", True, "بۆ پرسیاران دشێی تەلەفۆنێ بکەی؟")]),
     ("Hallo Metin,\nkannst du am Samstag auf meinen Hund aufpassen? Ich muss arbeiten. Er ist sehr lieb und schläft viel. Um 18 Uhr bin ich wieder da. Danke!\nDilhin",
      [("Muss Dilhin am Samstag arbeiten?", True, "دیلهین شەمبی دڤێت کار بکەت؟"), ("Kommt Dilhin um acht Uhr zurück?", False, "دیلهین دەمژمێر هەشت دزڤڕیت؟")])],
    [("Bitte nicht füttern! Die Tiere werden krank.", 3, "خوارنێ نەدەنێ! گیانەوەر نەخۆش دبن."), ("Heute frisch: Lachs und Forelle, 100 g ab 2,40 €", 0, "ئەڤرۆ یێ تازە: ماسی"),
     ("Bitte Handys ausschalten! Der Film beginnt.", 5, "مۆبایلان بگرن! فیلم دەستپێدکەت."), ("Achtung: Wir bauen hier! Der Weg ist bis Mai gesperrt.", 1, "هشیار: ل ڤێرێ ئاڤا دکەین! رێک هەتا ئایارێ گرتییە."),
     ("Letzte Leerung: Mo–Fr 17 Uhr, Sa 11 Uhr", 4, "دووماهیک ڤالاکرن: دووشەمبی–ئەینی دەمژمێر ١٧")],
    ["🐟", "🚧", "🏥", "🦁", "📮", "🎬"],
    [(A("f:Guten Tag, ich hätte gern zwei Kilo Tomaten und einen Salat.", "m:Gern. Das macht vier Euro zwanzig."), 1, "ئێک کەسکاتیان دکڕیت."),
     (A("m:Achtung auf Gleis fünf! Der Zug nach Graz fährt ein."), 4, "ئاگەهداریا شەمەندەفەرێ."),
     (A("f:Sie haben neununddreißig Grad Fieber. Bleiben Sie bitte drei Tage im Bett."), 0, "دکتۆر دبێژیت د نڤینێ دا بمینە."),
     (A("m:Tor! Eins zu null für Österreich! Das ganze Stadion feiert."), 5, "تۆپا پێ."),
     (A("f:Meine Damen und Herren, wir landen in zwanzig Minuten. Bitte schnallen Sie sich an."), 2, "فرۆکە دێ نشیت.")],
    ["👩‍⚕️", "🍅", "✈️", "🎸", "🚆", "⚽"],
    dict(audio=A("m:Guten Tag, Frau Weber. Hier spricht Huber von der Sprachschule. Ihr Kurs beginnt am Donnerstag um siebzehn Uhr dreißig, im Raum zwölf. Der Kurs kostet hundertvierzig Euro. Bitte rufen Sie mich zurück: null sechs sechs null, vierundvierzig fünfundfünfzig sechsundsechzig. Danke!"),
         ku="بەڕێز هوبەر ژ قوتابخانا زمانی تەلەفۆنێ دکەت. زانیاریێن گرنگ بنڤیسە:",
         fields=[dict(label="Tag", answer=["Donnerstag", "am Donnerstag"]), dict(label="Uhrzeit", answer=["17:30", "17.30", "17:30 Uhr", "halb sechs"]), dict(label="Raum", answer=["12", "Raum 12", "zwölf"]), dict(label="Preis (Euro)", answer=["140", "140 €", "140 Euro"]), dict(label="Telefon", answer=["0660 445566", "0660445566", "0660 44 55 66", "0660 / 44 55 66"])]),
    [(A("f:Ich fahre jeden Tag mit dem Rad zur Arbeit. Das ist gesund, und ich brauche nur zehn Minuten."), "Wie fährt die Frau zur Arbeit?", ["mit dem Auto", "mit dem Bus", "mit dem Fahrrad", "zu Fuß"], 2, "ئەو چاوا دچیتە سەر کاری؟"),
     (A("m:Früher habe ich Kaffee getrunken, aber jetzt trinke ich am Morgen nur Tee."), "Was trinkt der Mann am Morgen?", ["Kaffee", "Milch", "Saft", "Tee"], 3, "ئەو سپێدێ چ ڤەدخۆت؟"),
     (A("f:Im Sommer fliege ich nicht. Wir bleiben zu Hause und gehen oft an den See."), "Was macht die Frau im Sommer?", ["Sie bleibt zu Hause.", "Sie fliegt weg.", "Sie arbeitet.", "Sie besucht Freunde."], 0, "ئەو هاڤینێ چ دکەت؟"),
     (A("m:Mein Bruder ist Koch und meine Schwester Lehrerin. Ich bin Mechaniker."), "Was ist der Mann von Beruf?", ["Koch", "Mechaniker", "Lehrer", "Arzt"], 1, "پیشەیێ وی چییە؟"),
     (A("f:Am liebsten mag ich den Winter. Ich liebe Schnee, und dann habe ich Geburtstag."), "Welche Jahreszeit mag die Frau am liebsten?", ["Frühling", "Sommer", "Herbst", "Winter"], 3, "ئەو کیژ وەرزی پتر حەز دکەت؟")],
    dict(head="Anmeldung Sportklub", ku="هەڤالێ تە دخوازیت ببیتە ئەندام د یانەیەکا وەرزشێ دا. فۆرمێ بۆ وی تژی بکە.",
         text="Zana Duski ist am 5. August 1998 in Duhok geboren. Er kommt aus dem Irak, ist ledig und wohnt in der Mozartstraße 8 in 5020 Salzburg. Er arbeitet als Kellner. Er möchte schwimmen und Tennis spielen. Seine E-Mail-Adresse ist zana@beispiel.at.",
         fields=[dict(label="Familienname", answer=["Duski"]), dict(label="Vorname", answer=["Zana"]), dict(label="Geburtsdatum", answer=["5. August 1998", "05.08.1998", "5.8.1998"]), dict(label="Geburtsort", answer=["Duhok"]),
                 dict(label="Straße, Nr.", answer=["Mozartstraße 8", "Mozartstrasse 8"]), dict(label="PLZ, Ort", answer=["5020 Salzburg", "5020, Salzburg"]), dict(label="Beruf", answer=["Kellner"]), dict(label="Sport 1", answer=["schwimmen", "Tennis", "Tennis spielen"]), dict(label="Sport 2", answer=["Tennis", "Tennis spielen", "schwimmen"]), dict(label="E-Mail", answer=["zana@beispiel.at"])]),
    dict(mail="Hallo!\nIch komme am Samstag um 14 Uhr nach Wien. Kannst du mich vom Bahnhof abholen? Was machen wir am Samstag? Und wie ist das Wetter bei euch?\nLiebe Grüße\nMaria", task="Antworten Sie Maria. Schreiben Sie ca. 30 Wörter.", ku="بەرسڤا ماریایێ بدە:",
         points=[dict(de="Können Sie Maria abholen?", ku="دشێی ل وێستگەهێ وەربگری؟", kw=["abholen", "hole dich", "bahnhof", "komme ich", "leider"]), dict(de="Was machen Sie am Samstag?", ku="شەمبی دێ چ کەن؟", kw=["gehen wir", "können wir", "essen", "museum", "kino", "stadt", "café", "park", "wir"]), dict(de="Wie ist das Wetter?", ku="کەش چاوایە؟", kw=["wetter", "sonne", "scheint", "regnet", "warm", "kalt", "grad", "schön"])],
         model="Liebe Maria,\nich freue mich! Ja, ich hole dich um 14 Uhr vom Bahnhof ab. Am Samstag gehen wir in die Stadt und essen Kuchen. Das Wetter ist schön, die Sonne scheint.\nLiebe Grüße\nDilin"),
    speak(["Name", "Land", "Wohnen", "Familie", "Arbeit / Schule", "Hobbys"], ["name", "land", "wohn", "fam", "job", "hob"], "Ich heiße Dilin. Ich komme aus Kurdistan. Ich wohne in Wien in einer kleinen Wohnung. Ich habe zwei Brüder. Ich arbeite in einem Supermarkt. In meiner Freizeit koche ich gern.",
          "👨‍👩‍👧‍👦🍽️🍲🥗", "ل ڤی وێنەی سەحکە (خێزانەک خوارنێ دخۆت) و بەرسڤێ بدە:",
          [("Wer ist auf dem Bild?", ["familie", "vater", "mutter", "kinder", "eltern", "personen"], "Auf dem Bild ist eine Familie: Vater, Mutter und zwei Kinder."), ("Wo sind die Personen?", ["zu hause", "küche", "tisch", "wohnzimmer", "restaurant"], "Sie sind zu Hause und sitzen am Tisch."), ("Was machen sie?", ["essen", "isst", "sprechen", "trinken"], "Sie essen zusammen Suppe und Salat."), ("Essen Sie auch gern mit der Familie?", ["ja", "nein", "gern", "ich"], "Ja, ich esse gern mit meiner Familie.")],
          "تو مێهڤانی ل مالا هەڤالەکێ. مامۆستا دپرسیت، تو بەرسڤێ بدە:",
          [("Möchten Sie noch etwas Suppe?", ["ja", "nein", "gern", "danke", "satt"], "Ja, gern. Die Suppe schmeckt sehr gut."), ("Was möchten Sie trinken?", ["wasser", "tee", "saft", "kaffee", "cola", "möchte", "bitte"], "Ich möchte bitte ein Glas Wasser."), ("Können Sie auch kochen?", ["ja", "nein", "koche", "kann", "nicht"], "Ja, ich kann gut Reis und Hähnchen kochen."), ("Kommen Sie am Sonntag wieder?", ["ja", "gern", "leider", "sonntag", "zeit"], "Ja, sehr gern. Am Sonntag habe ich Zeit.")]))

T2 = osd("o2", "ÖSD Modelltest 2",
    [("Huda möchte Gitarre spielen lernen.", 3, "هودا دخوازیت فێری گیتارێ ببیت."), ("Herr Müller sucht Arbeit in einer Küche.", 5, "بەڕێز مولەر ل کارەکی د مەتبەخێ دا دگەڕیت."),
     ("Metins Auto ist kaputt.", 1, "ترومبێلا مەتینی خەرابە."), ("Frau Huber möchte mit ihren Kindern Tiere sehen.", 0, "خاتوون هوبەر دخوازیت دگەل زارۆکان گیانەوەران ببینیت."), ("Sherwan braucht einen Anzug für eine Hochzeit.", 2, "شێروان بۆ داوەتەکێ قاتەک پێدڤییە.")],
    ["Tiergarten Schönwald\n300 Tiere, täglich 9–18 Uhr, Familienkarte 25 €", "Autoservice Bauer\nReparatur schnell und günstig, auch samstags", "Mode Fischer: Herrenanzüge jetzt minus 30 %", "Musikschule Allegro\nGitarre, Klavier, Gesang, erste Stunde gratis", "Reisebüro Sonne\nEine Woche Griechenland ab 399 €", "Restaurant Linde sucht Koch / Köchin\nVollzeit, ab sofort"],
    [("Sehr geehrte Frau Koçer,\nIhr Paket ist da. Sie waren heute leider nicht zu Hause. Sie können es ab morgen, 10 Uhr, in der Postfiliale Hauptstraße 3 abholen. Bitte bringen Sie einen Ausweis mit.\nIhre Post",
      [("War Frau Koçer heute zu Hause?", False, "خاتوون کۆچەر ئەڤرۆ ل مال بوو؟"), ("Braucht sie einen Ausweis?", True, "ناسنامەیەک پێدڤییە؟")]),
     ("Liebe Eltern,\nam Freitag machen wir einen Ausflug in den Wald. Wir gehen um 8:30 Uhr los und sind um 13 Uhr zurück. Ihr Kind braucht feste Schuhe und eine Flasche Wasser. Essen gibt es in der Schule.\nLana Weber, Klasse 2b",
      [("Dauert der Ausflug den ganzen Tag?", False, "گەشت هەمی رۆژێ دکێشیت؟"), ("Sollen die Kinder Wasser mitbringen?", True, "دڤێت زارۆک ئاڤێ بینن؟")]),
     ("Hi Zana,\ndanke für die Einladung! Ich komme gern zu deiner Party. Ich kann aber erst um 21 Uhr da sein, weil ich bis 20 Uhr arbeite. Ich bringe Musik mit.\nSherwan",
      [("Kommt Sherwan zur Party?", True, "شێروان دهێتە ئاهەنگێ؟"), ("Bringt Sherwan Essen mit?", False, "شێروان خوارنێ دئینیت؟")])],
    [("Ruhe bitte! Hier lesen und lernen Menschen.", 2, "بێدەنگ! ل ڤێرێ خەلک دخوینن."), ("Bitte vor dem Schwimmen duschen!", 4, "ژ کەرەما خۆ بەری مەلەڤانیێ خۆ بشۆ!"), ("Nehmen Sie täglich drei Tabletten nach dem Essen.", 0, "رۆژانە سێ حەبان پشتی خوارنێ بخۆ."),
     ("Einsteigen bitte! Die Türen schließen.", 5, "ژ کەرەما خۆ سیار ببن! دەرگەه دهێنە گرتن."), ("Vorsicht! Der Hund ist nicht freundlich.", 1, "هشیار بە! سەگ یێ نە خۆشە.")],
    ["💊", "🐕", "📚", "🍕", "🏊", "🚇"],
    [(A("m:Guten Morgen! Es ist sieben Uhr. Heute wird es sonnig und bis zu achtundzwanzig Grad warm."), 3, "نووچەیێن کەشی."), (A("f:Herzlichen Glückwunsch, lieber Opa! Hier ist deine Torte mit achtzig Kerzen."), 0, "رۆژا ژدایکبوونێ."),
     (A("m:So, die Haare sind fertig. Sind sie so kurz genug?", "f:Ja, perfekt, danke!"), 5, "ل دەف سەرتاشی."), (A("f:Hallo Schatz, ich stehe noch an der Kasse. Brauchen wir auch Milch?"), 1, "ل سوپەرمارکێتێ."), (A("m:Kinder, setzt euch bitte. Wir lesen heute auf Seite zwölf."), 4, "ل پۆلێ.")],
    ["🎂", "🛒", "🚑", "☀️", "🏫", "💇"],
    dict(audio=A("f:Hallo Herr Hamid, hier ist die Praxis Doktor Klein. Ihr Termin am Montag geht leider nicht. Können Sie am Mittwoch um Viertel nach neun kommen? Unsere neue Adresse ist Gartenstraße einundzwanzig. Bitte bringen Sie Ihre Versicherungskarte mit. Unsere Nummer ist null eins, drei drei drei, vierundfünfzig. Auf Wiederhören!"),
         ku="عەیادەیا دکتۆر کلاین تەلەفۆنێ دکەت. زانیاریێن نوو بنڤیسە:",
         fields=[dict(label="Neuer Termin: Tag", answer=["Mittwoch", "am Mittwoch"]), dict(label="Uhrzeit", answer=["9:15", "9.15", "09:15", "9:15 Uhr", "Viertel nach neun", "Viertel nach 9"]), dict(label="Adresse", answer=["Gartenstraße 21", "Gartenstrasse 21"]), dict(label="Mitbringen", answer=["Versicherungskarte", "die Versicherungskarte", "Karte"]), dict(label="Telefon", answer=["01 333 54", "0133354", "01 / 333 54", "01 33354"])]),
    [(A("m:Ich wohne nicht allein. Ich habe ein Zimmer in einer Wohnung mit drei Freunden."), "Wie wohnt der Mann?", ["allein", "bei den Eltern", "mit Freunden", "im Hotel"], 2, "ئەو چاوا دژیت؟"),
     (A("f:Zum Frühstück esse ich nie Brot. Ich nehme immer Obst und Joghurt."), "Was isst die Frau zum Frühstück?", ["Brot", "Obst und Joghurt", "Eier", "nichts"], 1, "ئەو بۆ تێشتێ چ دخۆت؟"),
     (A("m:Am Wochenende arbeite ich oft im Garten. Fernsehen finde ich langweilig."), "Was macht der Mann am Wochenende?", ["Er arbeitet im Garten.", "Er sieht fern.", "Er kocht.", "Er schläft lange."], 0, "ئەو دووماهیا حەفتیێ چ دکەت؟"),
     (A("f:Ich lerne Deutsch, weil ich in einem Krankenhaus arbeiten möchte."), "Warum lernt die Frau Deutsch?", ["für die Schule", "für eine Reise", "für ihren Mann", "für die Arbeit"], 3, "ئەو بۆچی ئەلمانی فێردبیت؟"),
     (A("m:Einen Hund haben wir nicht, die Wohnung ist zu klein. Aber wir haben zwei Katzen."), "Welche Tiere hat der Mann?", ["einen Hund", "Katzen", "Vögel", "keine"], 1, "کیژ گیانەوەر وی هەنە؟")],
    dict(head="Anmeldung Deutschkurs", ku="هەڤالا تە دخوازیت ناڤێ خۆ د کۆرسەکێ دا بنڤیسیت. فۆرمێ بۆ وێ تژی بکە.",
         text="Lana Nerweyi ist am 12. Mai 2001 in Erbil geboren. Sie kommt aus dem Irak und ist verheiratet. Sie wohnt in der Schulgasse 14 in 8010 Graz. Sie arbeitet als Friseurin. Sie spricht Kurdisch und Arabisch und möchte einen Kurs am Abend machen.",
         fields=[dict(label="Familienname", answer=["Nerweyi"]), dict(label="Vorname", answer=["Lana"]), dict(label="Geburtsdatum", answer=["12. Mai 2001", "12.05.2001", "12.5.2001"]), dict(label="Geburtsort", answer=["Erbil"]), dict(label="Straße, Nr.", answer=["Schulgasse 14"]), dict(label="PLZ, Ort", answer=["8010 Graz", "8010, Graz"]), dict(label="Beruf", answer=["Friseurin"]),
                 dict(label="Sprache 1", answer=["Kurdisch", "Arabisch"]), dict(label="Sprache 2", answer=["Arabisch", "Kurdisch"]), dict(label="Kurszeit", answer=["Abend", "am Abend", "abends"])]),
    dict(mail="Hallo!\nIch habe eine neue Wohnung und mache am Freitag eine Party. Kommst du auch? Wann kannst du da sein? Und was bringst du mit?\nBis bald\nThomas", task="Antworten Sie Thomas. Schreiben Sie ca. 30 Wörter.", ku="بەرسڤا تۆماسی بدە:",
         points=[dict(de="Kommen Sie zur Party?", ku="دێ هێیە ئاهەنگێ؟", kw=["komme gern", "ich komme", "gern", "leider", "party", "kann nicht"]), dict(de="Wann können Sie da sein?", ku="کەنگی دشێی ل وێرێ بی؟", kw=["uhr", "um ", "ab ", "später", "abend"]), dict(de="Was bringen Sie mit?", ku="دێ چ دگەل خۆ ئینی؟", kw=["bringe", "mit", "salat", "kuchen", "getränke", "saft", "musik"])],
         model="Lieber Thomas,\nvielen Dank für die Einladung! Ich komme sehr gern zu deiner Party. Ich arbeite bis 18 Uhr, deshalb bin ich um 19 Uhr da. Ich bringe einen Salat und Saft mit.\nBis Freitag!\nDein Metin"),
    speak(["Name", "Sprachen", "Wohnen", "Familie", "Essen und Trinken", "Hobbys"], ["name", "spr", "wohn", "fam", "ess", "hob"], "Mein Name ist Metin. Ich spreche Kurdisch, Arabisch und ein bisschen Deutsch. Ich wohne in Graz. Ich bin verheiratet und habe zwei Kinder. Ich esse gern Reis. Am Wochenende spiele ich Fußball.",
          "👩🛒🍎🥛🥖", "ل ڤی وێنەی سەحکە (ژنەک بازاری دکەت) و بەرسڤێ بدە:",
          [("Wer ist auf dem Bild?", ["frau", "person", "kundin"], "Auf dem Bild ist eine Frau."), ("Wo ist die Frau?", ["supermarkt", "geschäft", "laden"], "Sie ist im Supermarkt."), ("Was kauft sie?", ["äpfel", "obst", "milch", "brot", "kauft"], "Sie kauft Äpfel, Milch und Brot."), ("Wo kaufen Sie ein?", ["ich", "supermarkt", "markt", "kaufe"], "Ich kaufe oft auf dem Markt ein.")],
          "تو د سوپەرمارکێتێ دا یی. مامۆستا فرۆشیارە، تو کڕیاری:",
          [("Guten Tag! Kann ich Ihnen helfen?", ["ja", "suche", "wo", "bitte", "brauche", "möchte"], "Ja, bitte. Ich suche den Reis."), ("Der Reis ist dort. Brauchen Sie noch etwas?", ["ja", "nein", "brauche", "möchte", "kilo", "danke"], "Ja, ich brauche noch ein Kilo Tomaten."), ("Das macht zwölf Euro. Bar oder mit Karte?", ["bar", "karte"], "Mit Karte, bitte."), ("Möchten Sie eine Tasche?", ["ja", "nein", "danke", "bitte"], "Nein, danke. Ich habe eine Tasche.")]))

d["osd"] = [T1, T2]
MODEL = dict(
    t1="Lieber Tim,\nam Samstag habe ich Geburtstag und mache eine Party. Ich lade dich herzlich ein! Die Party beginnt um 19 Uhr bei mir zu Hause. Kannst du bitte einen Salat mitbringen?\nLiebe Grüße\nDilin",
    t2="Sehr geehrte Frau Berger,\nich kann morgen leider nicht zum Deutschkurs kommen, weil ich krank bin. Ich gehe morgen zum Arzt. Können Sie mir bitte die Hausaufgaben schicken?\nVielen Dank und freundliche Grüße\nMetin Duski",
    t3="Sehr geehrter Herr Koch,\nich bin neu in der Stadt und suche eine Wohnung mit zwei Zimmern. Ich kann 600 Euro im Monat bezahlen. Am Montag und Dienstag habe ich ab 15 Uhr Zeit für einen Termin.\nMit freundlichen Grüßen\nHuda Koçer",
    t4="Liebe Dilin,\nherzlichen Glückwunsch zum Baby! Ich freue mich sehr für dich. Wie heißt das Baby? Ich möchte euch gern besuchen. Hast du am Sonntag um 15 Uhr Zeit?\nLiebe Grüße\nLana",
    t5="Hallo Lina,\nich möchte am Samstag ins Kino gehen. Kommst du mit? Wir treffen uns um 18 Uhr vor dem Kino. Nach dem Film können wir Pizza essen. Hast du Lust?\nViele Grüße\nBnar")
for t in [dict(id="t1", parts=d["parts"]), *d["tests"]]:
    w = next(p for p in t["parts"] if p["id"] == "schreiben")["sections"][1]["items"][0]; w["model"] = MODEL[t["id"]]


def words(s): return len(s.split())


import re
N = lambda s: re.sub(r"\s+", " ", re.sub(r"[.,!?;:„“\"()]", " ", s.lower().replace("ä", "ae").replace("ö", "oe").replace("ü", "ue").replace("ß", "ss"))).strip()
for t in [dict(id="t1", parts=d["parts"]), *d["tests"], *d["osd"]]:  # نموونە ب خۆ دڤێت هەمی خالان بینیت
    w = next(p for p in t["parts"] if p["id"] == "schreiben")["sections"][1]["items"][0]
    assert words(w["model"]) >= 28, (t["id"], words(w["model"]))
    for p in w["points"]: assert any(N(k) in N(w["model"]) for k in p["kw"]), (t["id"], p)
for t in d["osd"]:
    for s in t["parts"][3]["sections"][1:]:
        for c in s["items"][0]["cards"]: assert any(N(k) in N(c["ex"]) for k in c["kw"]), c
    assert sum(p["points"] for p in t["parts"]) == 100
P.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
print("osd tests", len(d["osd"]), "models", len(MODEL))
