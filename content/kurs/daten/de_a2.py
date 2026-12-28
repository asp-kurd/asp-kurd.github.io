SLOGAN = 'ئەلمانییا هەر رۆژ: کار، دائیرە، ساخلەمی و هەڤالینی'
FARBE = '#1E63D0'
PIKO = 'talk'
STD = 100
WILLKOMMEN = 'تە A1 تەمام کر، ئەڤە بناغەیەکێ باشە. د A1 دا تو فێر بووی خۆ بدەیە ناسین و تشتێن سادە بپرسی. نوکە د A2 دا تو دێ چیرۆکان ڤەگێڕی، هۆکاران بێژی و ل سەر کار، تەندروستی و پلانان بئاخڤی. ئەگەر هێشتا هندەک تشتێن A1 د بیرا تە دا نینن، رێزمانا وێ پەرتووکێ جارەکا دی بخوینە.'
KANN = [('بۆری ڤەگێڕی', 'Perfekt و war / hatte: تە چ کر، چ قەومی و زارۆکینیا تە چاوا بوو.'),
        ('هۆکار و هزر بێژی', 'weil، deshalb، dass، wenn: رستێن درێژ و زەلال.'),
        ('تشتان وەسف بکەی', 'ein großer Tisch، der rote Mantel، größer als …'),
        ('ل دائیرێ و کاری بئاخڤی', 'ژڤان، فۆرم، بانک، داخوازیا کاری و چاڤپێکەفتن.'),
        ('ب رێز بئاخڤی', 'Könnten Sie …? Ich hätte gern … Können Sie mir sagen, wo …?'),
        ('ئەزموونا A2 تاقی بکەی', 'وانە ٤٠ ئەزموونەکا نموونەییە ب هەر چار بەشان.')]
TIPP = 'د A2 دا تشتێ گرنگ ئەوە تو **بئاخڤی**. هەر رۆژ سێ رستان ل سەر رۆژا خۆ ب دەنگێ بلند بێژە، تا کو ئەگەر شاشی ژی هەبن. شاشی نیشانا فێربوونێ یە.'
PLANS = [(200, 30, 'هێدی', 'هەر وانەیەک ب پێنج رۆژان: خواندن، گوهداری، راهێنان و دووبارە.', 'یێ دەمێ وی کێمە'),
         (150, 45, 'باش', 'هەر وانەیەک ب سێ یان چار رۆژان.', 'یێ کار ژی دکەت'),
         (100, 60, 'ناڤنجی', 'هەر وانەیەک ب دوو یان سێ رۆژان.', 'یێ ب رێکوپێکی دخوینیت'),
         (70, 90, 'بلەز', 'هەر وانەیەک ب رۆژ و نیڤەکێ، هەر حەفتی پێداچوون.', 'یێ ئەزموونا وی نێزیکە')]
SCHLUSS = 'تو نوکە دشێی د ژیانا هەر رۆژ دا ب ئەلمانی بئاخڤی. هەر رۆژ پیچەکێ بخوینە، گوهداری بکە و بئاخڤە. ئاستێ B1 ل هیڤیا تە یە.'
GRAMMATIK = [
    ('رەوش بەری ناڤی', ['', 'نێر', 'مێ', 'بێلایەن', 'کۆ'], [
        ['Nom. + der', 'der gute Tee', 'die gute Suppe', 'das gute Brot', 'die guten Eier'],
        ['Nom. + ein', 'ein guter Tee', 'eine gute Suppe', 'ein gutes Brot', 'gute Eier'],
        ['Akk.', 'den / einen guten Tee', 'die / eine gute Suppe', 'das gute / ein gutes Brot', 'die guten / gute Eier'],
        ['Dativ', 'dem guten Tee', 'der guten Suppe', 'dem guten Brot', 'den guten Eiern'],
        ['بێ ئارتیکل', 'guter Tee', 'gute Suppe', 'gutes Brot', 'gute Eier']]),
    ('بۆری: Perfekt و Präteritum', ['جۆر', 'نموونە', 'رامان'], [
        ['haben + ge…t', 'Ich habe gearbeitet.', 'من کار کر.'], ['sein + ge…en', 'Ich bin gefahren.', 'ئەز چووم.'],
        ['دوو پارچە', 'Ich bin aufgestanden.', 'ئەز رابووم.'], ['بێ ge', 'Ich habe bezahlt. Er hat telefoniert.', 'من پارە دا. وی تەلەفۆن کر.'],
        ['Präteritum', 'Ich war / hatte / konnte / musste / wollte …', 'ئەز بووم / من هەبوو …']]),
    ('گرێدانا رستان', ['پەیڤ', 'جهێ کاری', 'نموونە'], [
        ['weil, dass, wenn, ob, als, bevor', 'دووماهی', 'Ich komme nicht, weil ich krank bin.'],
        ['deshalb, trotzdem, dann', 'ئێکسەر پشتی', 'Ich bin krank, deshalb bleibe ich zu Hause.'],
        ['und, aber, oder, denn, sondern', 'ناگوهۆڕیت', 'Ich bin krank, aber ich komme.'],
        ['پرسیارا نەراستەوخۆ', 'دووماهی', 'Weißt du, wann der Bus kommt?']]),
    ('پێشناڤ', ['حالەت', 'پێشناڤ'], [
        ['هەردەم Akkusativ', 'durch, für, gegen, ohne, um, bis'], ['هەردەم Dativ', 'aus, bei, mit, nach, seit, von, zu, gegenüber'],
        ['Wohin? Akk. · Wo? Dat.', 'in, an, auf, unter, über, vor, hinter, neben, zwischen'], ['دەم', 'vor einem Jahr · seit einem Jahr · ab Montag · bis Freitag']]),
    ('werden و Konjunktiv', ['بۆ چ؟', 'نموونە', 'رامان'], [
        ['پاشەرۆژ', 'Ich werde kommen.', 'ئەز دێ هێم.'], ['Passiv', 'Das Auto wird repariert.', 'ترومبێل دهێتە چاککرن.'], ['گوهۆڕین', 'Er wird Arzt.', 'ئەو دێ بیتە دکتۆر.'],
        ['خۆزی', 'Ich hätte / wäre / würde gern …', 'خۆزی …'], ['شیرەت', 'Du solltest schlafen.', 'باشترە تو بنڤی.']])]
VKOPF = ['کار', 'رامان', 'er / sie / es', 'بۆری']
VERBEN = '''abgeben|دانان / رادەستکرن|gibt ab|hat abgegeben;abheben|پارە دەرئینان|hebt ab|hat abgehoben;anbieten|پێشکێشکرن|bietet an|hat angeboten;anfangen|دەستپێکرن|fängt an|hat angefangen;anmelden|تۆمارکرن|meldet an|hat angemeldet;ankommen|گەهشتن|kommt an|ist angekommen;anziehen|جل لبەرکرن|zieht an|hat angezogen;aufhören|راوەستان|hört auf|hat aufgehört;aufmachen|ڤەکرن|macht auf|hat aufgemacht;aufräumen|پاقژکرن|räumt auf|hat aufgeräumt;ausfüllen|تژیکرن|füllt aus|hat ausgefüllt;sich ausruhen|بێهنا خۆ دان|ruht sich aus|hat sich ausgeruht;aussteigen|پەیابوون|steigt aus|ist ausgestiegen;sich beeilen|لەزکرن|beeilt sich|hat sich beeilt;sich bewerben|داخوازیا کاری دان|bewirbt sich|hat sich beworben;bestehen|دەرچوون|besteht|hat bestanden;bestellen|داخوازکرن|bestellt|hat bestellt;buchen|حەجزکرن|bucht|hat gebucht;denken|هزرکرن|denkt|hat gedacht;dürfen|دەستووربوون|darf|durfte;einladen|داخوازکرن (مێڤان)|lädt ein|hat eingeladen;einschlafen|نڤستن (کەفتنە خەو)|schläft ein|ist eingeschlafen;einsteigen|سیاربوون|steigt ein|ist eingestiegen;empfehlen|پێشنیارکرن|empfiehlt|hat empfohlen;entscheiden|بڕیاردان|entscheidet|hat entschieden;erklären|شرۆڤەکرن|erklärt|hat erklärt;erzählen|ڤەگێڕان|erzählt|hat erzählt;fallen|کەفتن|fällt|ist gefallen;feiern|ئاهەنگ گێڕان|feiert|hat gefeiert;sich freuen|کەیفخۆش بوون|freut sich|hat sich gefreut;gefallen|ب دل بوون|gefällt|hat gefallen;gewinnen|سەرکەفتن|gewinnt|hat gewonnen;glauben|باوەرکرن|glaubt|hat geglaubt;hängen|هەلاویستن|hängt|hat gehängt;heiraten|زەواج کرن|heiratet|hat geheiratet;hoffen|هیڤیکرن|hofft|hat gehofft;kennen|نیاسین|kennt|hat gekannt;kennenlernen|ناسکرن|lernt kennen|hat kennengelernt;können|شیان|kann|konnte;sich kümmern|چاڤدێریکرن|kümmert sich|hat sich gekümmert;lachen|کەنین|lacht|hat gelacht;lassen|هێلان / ب کەسەکی دانەکرن|lässt|hat gelassen;laufen|بەزین / ب پێیان چوون|läuft|ist gelaufen;legen|دانان (درێژکری)|legt|hat gelegt;leihen|ب دەین دان|leiht|hat geliehen;liegen|درێژکری بوون|liegt|hat gelegen;löschen|ژێبرن|löscht|hat gelöscht;mieten|ب کرێ گرتن|mietet|hat gemietet;mitbringen|دگەل خۆ ئینان|bringt mit|hat mitgebracht;müssen|دڤێت (ناچار)|muss|musste;passen|لێ هاتن (قیاس)|passt|hat gepasst;passieren|قەومین|passiert|ist passiert;putzen|پاقژکرن|putzt|hat geputzt;reisen|گەشتکرن|reist|ist gereist;rufen|گازیکرن|ruft|hat gerufen;schicken|هنارتن|schickt|hat geschickt;schließen|گرتن|schließt|hat geschlossen;schmecken|ب تام بوون|schmeckt|hat geschmeckt;schneiden|برین|schneidet|hat geschnitten;sitzen|روونشتی بوون|sitzt|hat gesessen;sollen|دڤێت (داخواز)|soll|sollte;sparen|پاشەکەوتکرن|spart|hat gespart;stehen|راوەستیان|steht|hat gestanden;stellen|دانان (راست)|stellt|hat gestellt;sterben|مرن|stirbt|ist gestorben;umsteigen|گوهۆڕینا پاسێ|steigt um|ist umgestiegen;umziehen|مال ڤەگوهاستن|zieht um|ist umgezogen;unterschreiben|ئیمزاکرن|unterschreibt|hat unterschrieben;verdienen|موچە وەرگرتن|verdient|hat verdient;vergessen|ژبیرکرن|vergisst|hat vergessen;verkaufen|فرۆتن|verkauft|hat verkauft;verlieren|بەرزەکرن|verliert|hat verloren;vermieten|ب کرێ دان|vermietet|hat vermietet;versuchen|هەولدان|versucht|hat versucht;wachsen|مەزنبوون|wächst|ist gewachsen;waschen|شویشتن|wäscht|hat gewaschen;werden|بوون|wird|ist geworden;werfen|هاڤێتن|wirft|hat geworfen;wollen|ڤیان|will|wollte;zeigen|نیشادان|zeigt|hat gezeigt;ziehen|کێشان|zieht|hat gezogen'''
FEHLER = [('Ich habe nach Hause gegangen.', 'Ich bin nach Hause gegangen.', 'لڤین ب sein دهێت.'),
          ('…, weil ich bin müde.', '…, weil ich müde bin.', 'پشتی weil کار ل دووماهیێ.'),
          ('Deshalb ich gehe.', 'Deshalb gehe ich.', 'deshalb جهێ ئێکێ دگریت.'),
          ('Er ist größer wie ich.', 'Er ist größer als ich.', '-er + als.'),
          ('mehr schnell', 'schneller', 'د ئەلمانی دا -er، نە mehr.'),
          ('Wenn ich klein war, …', 'Als ich klein war, …', 'جارەکێ د بۆری دا = als.'),
          ('Ich warte dich.', 'Ich warte auf dich.', 'کار دگەل پێشناڤێ خۆ.'),
          ('Ich weiß Berlin.', 'Ich kenne Berlin.', 'کەس و جه ب kennen.'),
          ('Ich gehe in die Küche und bin in die Küche.', 'Ich gehe in die Küche und bin in der Küche.', 'Wohin? Akk. · Wo? Dativ.'),
          ('ein großes Tisch', 'ein großer Tisch', 'der Tisch ➔ großer.'),
          ('Ich fühle gut.', 'Ich fühle mich gut.', 'fühlen ب «خۆ» دهێت.'),
          ('Ich habe hier seit zwei Jahren gewohnt.', 'Ich wohne hier seit zwei Jahren.', 'هێشتا بەردەوامە: Präsens.')]
