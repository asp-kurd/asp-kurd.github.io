"""خواندنا ئەلمانی ب پیتێن کوردی — هەمان یاسایێن پەرتووکا «Deutsch mit Poya»"""
import re
V='aeiouäöüy'
SPLIT={}   # پەیڤێن لێکدای: ب «|» دهێنە جوداکرن
for w in """früh|stück früh|stücken früh|stücke früh|stückst früh|stückt auf|stehen auf|stehe auf|stehst auf|steht auf|ge|standen ein|kaufen ein|kaufe ein|kaufst ein|kauft ein|ge|kauft fern|sehen fern|sehe fern|seher
an|rufen an|rufe an|rufst an|ruft an|ge|rufen an|ruf an|ziehen an|ziehe an|ziehst an|zieht an|fangen an|kommen an|ge|kommen ab|sagen ab|sage ab|fahren ab|fahrt ab|fahrts|zeit ab|biegen an|zug auf|machen auf|räumen auf|wachen aus|steigen aus|sehen ein|steigen um|steigen mit|kommen mit|bringen mit|bringe mit|nehmen zu|machen zurück|kommen vor|stellen vor|mittag nach|mittag vor|gestern über|morgen vor|name nach|name
haupt|bahn|hof bahn|hof bahn|steig flug|hafen flug|zeug flug|steig bus|halte|stelle halte|stelle fahr|karte fahr|karten fahr|rad fahr|kartenautomat reise|pass kranken|haus kranken|wagen schlaf|zimmer wohn|zimmer kinder|zimmer bade|zimmer doppel|zimmer einzel|zimmer kühl|schrank wasch|maschine wochen|ende wochen|tag wochen|tage kopf|schmerzen bauch|schmerzen hals|schmerzen zahn|schmerzen rücken|schmerzen groß|vater groß|mutter groß|eltern
geburts|tag geburts|tags|party geburts|datum lieblings|farbe lieblings|essen handy|nummer telefon|nummer haus|nummer haus|aufgabe haus|aufgaben post|leit|zahl speise|karte trink|geld klein|geld super|markt sport|platz park|platz arzt|praxis tages|ablauf tages|zeit jahres|zeit jahres|zeiten straßen|bahn regen|schirm sonnen|brille winter|jacke ab|sender fuß|ball fußball|spiel frei|zeit haus|frau haus|mann ver|spätung ver|stehen ver|stehe ver|stehst ver|steht ver|standen ent|schuldigung ent|schuldigen be|stellen be|stelle be|stellt be|sprechen ge|sprochen ge|spielt ge|sprech ge|spräch ge|schwister ge|schrieben ge|schenk ge|schenke ge|schäft ge|stern
wie|der|sehen wie|der|hören wie|der|holen klassen|zimmer deutsch|land deutsch|kurs deutsch|lehrer sprach|kurs mutter|sprache fremd|sprache mineral|wasser orangen|saft apfel|saft kartoffel|suppe tomaten|suppe guten|morgen haus|arzt zahn|arzt kinder|arzt augen|arzt arbeits|platz arbeits|zeit bau|stelle bus|fahrer taxi|fahrer kranken|schwester kranken|pfleger pass|port brief|marke brief|kasten rat|haus stadt|plan stadt|mitte hand|gepäck bord|karte check|in ein|gang aus|gang erd|geschoss drei|ßig ein|und|zwanzig viel|leicht zusammen|stoß geöffnet spiel|platz sprech|stunde sprech|zeiten öffnungs|zeiten
selb|st|ständig herbst|tag über|nachtung ge|storben ge|stellt ge|stiegen ab|ge|stiegen""".split(): SPLIT[w.replace('|','')]=w.split('|')
EX={'jacke':'یاکە','jacken':'یاکن','winterjacke':'ڤینتەریاکە', # پەیڤێن تایبەت
'ich':'ئیش','sie':'زی','die':'دی','das':'داس','der':'دێر','den':'دێن','dem':'دێم','des':'دێس','er':'ئێر','es':'ئێس','wir':'ڤیر','ihr':'ئیر','du':'دوو','zu':'تسوو','gut':'گووت','nur':'نوور','uhr':'ئوور','und':'ئوند','um':'ئوم','zum':'تسوم','zur':'تسوور','wer':'ڤێر','wen':'ڤێن','wem':'ڤێم','woher':'ڤۆهێر','wohin':'ڤۆهین','wo':'ڤۆ','so':'زۆ','ja':'یا','da':'دا','ab':'ئاپ','an':'ئان','am':'ئام','im':'ئیم','in':'ئین','ins':'ئینس','ist':'ئیست','bis':'بیس','was':'ڤاس','man':'مان','mal':'مال','nah':'نا',
'restaurant':'رێستۆران','café':'کافێ','cafe':'کافێ','computer':'کۆمپیوتەر','laptop':'لێپتۆپ','handy':'هێندی','hobby':'هۆبی','hobbys':'هۆبیس','party':'پارتی','baby':'بێیبی','t-shirt':'تی‌شێرت','jeans':'جینس','pullover':'پولۆڤەر','ticket':'تیکێت','team':'تیم','job':'جۆپ','geehrte':'گئێرتە','geehrter':'گئێرتەر','ruhig':'روویش','ruhe':'رووهە','heiße':'هایسە','geöffnet':'گئوێفنت','geht':'گێت','gehst':'گێست','beeil':'بئایل','beeile':'بئایلە','beeilen':'بئایلن','beginnt':'بگینت','begann':'بگان','arbeitslos':'ئاربایتس‌لۆس','lehrer':'لێرەر','lehrerin':'لێرەرین','jemand':'یێمانت','niemand':'نیمانت','bezahlen':'بتسالن','bezahle':'بتسالە','besuchen':'بزووخن','bekommen':'بکۆمن','abend':'ئابنت','abendessen':'ئابنت‌ئێسن','wochenende':'ڤۆخن‌ئێندە','e-mail':'ئی‌مەیل','e-mails':'ئی‌مەیلس','internet':'ئینتەرنێت','whatsapp':'ڤاتس‌ئاپ','check-in':'چێک‌ئین','gate':'گەیت','taxi':'تاکسی','sofa':'زۆفا','couch':'کاوچ','euro':'ئۆیرۆ','familie':'فامیلیە','ingenieur':'ئینژێنیوێر','ingenieurin':'ئینژێنیوێرین','friseur':'فریزوێر','toilette':'تۆیالێتە','orange':'ئۆرانژە','violett':'ڤیۆلێت','visum':'ڤیزوم','video':'ڤیدیۆ','klavier':'کلاڤیر','november':'نۆڤێمبەر','vokabeln':'ڤۆکابێلن','verb':'ڤێرپ','januar':'یانوار','februar':'فێبروار','august':'ئاوگوست','april':'ئاپریل','herr':'هێر','herrn':'هێرن','wetter':'ڤێتەر','yoga':'یۆگا','xylophon':'کسیلۆفۆن','information':'ئینفۆرماتسیۆن','station':'شتاتسیۆن','rezeption':'رێتسێپتسیۆن','situation':'زیتواتسیۆن','portion':'پۆرتسیۆن','lektion':'لێکتسیۆن','nation':'ناتسیۆن','reservation':'رێزێرڤاتسیۆن',
'england':'ئێنگلانت','englisch':'ئێنگلیش','syrien':'زویریەن','italien':'ئیتالیەن','spanien':'شپانیەن','türkei':'تویرکای','türkisch':'تویرکیش','arabisch':'ئارابیش','kurdistan':'کوردیستان','duhok':'دهۆک','erbil':'ئێربیل','berlin':'بێرلین','münchen':'مونشن','hamburg':'هامبورگ','köln':'کوێلن','wien':'ڤین','frankfurt':'فرانکفورت','irak':'ئیراک','schweiz':'شڤایتس','österreich':'ئوێستەرایش','poya':'پۆیا','avin':'ئەڤین','safin':'سەفین','dilin':'دلین','dilhin':'دلهین','huda':'هودا','metin':'مەتین','zana':'زانا','samad':'سەمەد','bnar':'بنار','hamid':'حەمید','koçer':'کۆچەر','duskî':'دۆسکی','piko':'پیکۆ','asp':'ئا ئێس پێ','müller':'مویلەر','anna':'ئانا','thomas':'تۆماس','peter':'پێتەر','maria':'ماریا','lisa':'لیزا',
'obst':'ئۆپست','sechs':'زێکس','sechzehn':'زێشتسێن','sechzig':'زێشتسیش','acht':'ئاخت','fünf':'فونف','zwölf':'تسڤوێلف','jahr':'یار','jahre':'یارە','bruder':'بروودەر','brüder':'برویدەر','buch':'بووخ','besuch':'بزووخ','tuch':'تووخ','kuchen':'کووخن','fuß':'فووس','füße':'فویسە','schuh':'شوو','schuhe':'شووهە','stuhl':'شتوول','hut':'هووت','blut':'بلووت','flug':'فلووک','zug':'تسووک','anzug':'ئانتسووک','ruf':'رووف','rufe':'رووفە','beruf':'بەرووف','berufe':'بەرووفە','juni':'یوونی','juli':'یوولی','minuten':'مینووتن','minute':'مینووتە','tun':'توون','tut':'تووت','genug':'گنووک','musik':'مووزیک','student':'شتودێنت','studentin':'شتودێنتین','studieren':'شتودیرن','studiere':'شتودیرە',
'chef':'شێف','chefin':'شێفین','chemie':'شێمی','china':'شینا','orangen':'ئۆرانژن','garage':'گاراژە','saison':'زێزۆن','tschüss':'چویس','tschüs':'چویس','deutsch':'دۆیچ','deutsche':'دۆیچە','deutschen':'دۆیچن','quatsch':'کڤاچ','cousin':'کوزێن','cousine':'کوزینە','polizei':'پۆلیتسای','polizist':'پۆلیتسیست','polizistin':'پۆلیتسیستین','apotheke':'ئاپۆتێکە','theater':'تێئاتەر','thema':'تێما','tee':'تێ','see':'زێ','schnee':'شنێ','idee':'ئیدێ','kaffee':'کافێ','museum':'موزێوم','zentrum':'تسێنتروم','medikament':'مێدیکامێنت','medikamente':'مێدیکامێنتە','termin':'تێرمین','termine':'تێرمینە','kino':'کینۆ','kilo':'کیلۆ','liter':'لیتەر','bitte':'بیتە','danke':'دانکە','hallo':'هالۆ','hotel':'هۆتێل','adresse':'ئادرێسە','telefon':'تێلێفۆن','telefonnummer':'تێلێفۆن‌نومەر','spaß':'شپاس','oma':'ئۆما','opa':'ئۆپا','mama':'ماما','papa':'پاپا','tante':'تانتە','onkel':'ئۆنکەل','nein':'ناین','doch':'دۆخ','noch':'نۆخ','auch':'ئاوخ','hoch':'هۆخ','nach':'ناخ','von':'فۆن','vom':'فۆم','vor':'فۆر','viel':'فیل','viele':'فیلە','vielen':'فیلن','vier':'فیر','voll':'فۆل','oder':'ئۆدەر','aber':'ئابەر','über':'ئویبەر','für':'فویر','grüß':'گرویس','grüße':'گرویسە','grüßen':'گرویسن','woche':'ڤۆخە','wochen':'ڤۆخن','ohr':'ئۆر','ohren':'ئۆرن','monat':'مۆنات','monate':'مۆناتە','geschwister':'گشڤیستەر','gesund':'گزوند','gesundheit':'گزوندهایت','name':'نامە','ihnen':'ئینن','ihn':'ئین','ihm':'ئیم','ihre':'ئیرە','ihren':'ئیرن','ihrem':'ئیرم','ihrer':'ئیرەر',
'mir':'میر','dir':'دیر','ihrs':'ئیرس','wem':'ڤێم','wird':'ڤیرت','lebensmittel':'لێبنس‌میتەل','schreiben':'شرایبن','fernsehen':'فێرن‌زێهن','vielleicht':'فیلایشت','kommissar':'کۆمیسار','arzt':'ئارتست','ärztin':'ئێرتستین','ärzte':'ئێرتستە','erste':'ئێرستە','ersten':'ئێرستن','zuerst':'تسووئێرست','jetzt':'یێتست','einmal':'ئاینمال','zusammen':'تسوزامن','zurück':'تسورویک','zuhause':'تسووهاوزە','interessant':'ئینتێرێسانت','perfekt':'پێرفێکت','prima':'پریما','super':'زووپەر','toll':'تۆل','okay':'ئۆکەی','mach':'ماخ','los':'لۆس','rot':'رۆت','brot':'برۆت','tot':'تۆت','boot':'بۆت','zoo':'تسۆ','haar':'هار','haare':'هارە','paar':'پار','meer':'مێر','leer':'لێر','team':'تیم','weg':'ڤێک','tag':'تاک','tage':'تاگە','sonntag':'زۆنتاک','montag':'مۆنتاک','dienstag':'دینستاک','mittwoch':'میتڤۆخ','donnerstag':'دۆنەرستاک','freitag':'فرایتاک','samstag':'زامستاک','ä':'ێ','ö':'وێ','ü':'وی'}
def word(w,start=True):
    l=w.lower()
    if start and l in EX: return EX[l]
    if l in SPLIT: return ''.join(word_part(p,i==0) for i,p in enumerate(SPLIT[l]))
    return word_part(l,start)
PRE={'auf':'ئاوف','an':'ئان','aus':'ئاوس','ab':'ئاپ','ein':'ئاین','mit':'میت','um':'ئوم','be':'بە','ge':'گە','ver':'فێر','ent':'ئێنت','er':'ئێر','zu':'تسوو','vor':'فۆر','nach':'ناخ','über':'ئویبەر','der':'دەر','wie':'ڤی','und':'ئوند'}
def word_part(l,start=True):
    if l in PRE: r=PRE[l]; return r if start or not r.startswith('ئ') else r[1:] if False else r
    if l in EX: return EX[l]
    o=''; i=0; n=len(l)
    # پێشگرێن سڤک
    m=re.match(r'^(ge|be)(?=[bcdfghjklmnpqrstvwxzäöüa-z])',l)
    if m and n>4 and l[2] not in 'eiuräöh' or (l.startswith('ge') and n>5 and l[2] in 'r' and l[3] in V and not l.startswith('gern')):
        if m and not re.match(r'^(geld|gelb|gern|gest|geme|berg|bett|best|bess|beide|benz|geb$|geben|gebe|gebt|gegen|gehen|gerad)',l): o={'ge':'گ','be':'ب'}[m.group(1)]; i=2
    vs=lambda k: k<n and l[k] in V
    while i<n:
        c=l[i]; r=l[i:]; pv=i>0 and l[i-1] in V; first=(o=='') 
        def add(x,k):
            nonlocal o,i
            if x and x[0] in 'اەێیۆو' and o=='' : x='ئ'+x
            elif x and x[0] in 'اێۆ' and i>0 and l[i-1] in V: x='ئ'+x
            o+=x; i+=k
        if r.startswith('tsch'): add('چ',4)
        elif r.startswith('sch'): add('ش',3)
        elif r.startswith('chs') and re.search('(wa|wä|fu|fü|we|o)chs',l): add('کس',3)
        elif r.startswith('ch'): add('خ' if i>0 and l[i-1] in 'aou' and not (l[max(0,i-2):i] in('eu','äu')) else 'ش',2)
        elif r.startswith('ck'): add('ک',2)
        elif r.startswith('tz'): add('تس',2)
        elif r.startswith('ph'): add('ف',2)
        elif r.startswith('th'): add('ت',2)
        elif r.startswith('qu'): add('کڤ',2)
        elif r.startswith('dt'): add('ت',2)
        elif r.startswith('ßt'): add('ست',2)
        elif (r.startswith('st') or r.startswith('sp')) and i==0: add('شت' if r[1]=='t' else 'شپ',2)
        elif r.startswith('ng'): add('نگ',2)
        elif r=='ig' and i>0: add('یش',2)
        elif r.startswith('tion'): add('تسیۆن',4)
        elif r.startswith('äu') or r.startswith('eu'): add('ۆی',2)
        elif r.startswith('au'): add('او',2)
        elif r.startswith('ei') or r.startswith('ai') or r.startswith('ey') or r.startswith('ay'): add('ای',2)
        elif r.startswith('ie'): add('ی',2 if not r.startswith('ieh') else (3 if not vs(i+3) else 2))
        elif c in 'aeou' and r[1:2]==c: add({'a':'ا','e':'ێ','o':'ۆ','u':'وو'}[c],2)
        elif c in V and r[1:2]=='h' and not vs(i+2): add({'a':'ا','e':'ێ','i':'ی','o':'ۆ','u':'وو','ä':'ێ','ö':'وێ','ü':'وی','y':'وی'}[c],2)
        elif c=='e':
            if i==n-1: add('ە' if not pv else 'ە',1)
            elif r=='en' and i>0: add('' ,1)
            elif r in('em',) and i>1: add('',1)
            elif r in('er','ern','ers','ert','erst') and i>0 and len([x for x in l[:i] if x in V]): add('ە',1)
            elif r in('el','eln','els') and i>0 and any(x in V for x in l[:i]): add('',1)
            elif r in('est','et','es') and i>1 and any(x in V for x in l[:i]): add('',1)
            else: add('ێ',1)
        elif c=='a': add('ا',1)
        elif c=='i': add('ی',1)
        elif c=='o': add('ۆ',1)
        elif c=='u': add('وو' if re.match(r'uch(e|t|st|en)',r) and l[i-1:i]=='s' or i+2<n and l[i+1] not in V and vs(i+2) and l[i+1]!='x' else 'و',1)
        elif c=='ä': add('ێ',1)
        elif c=='ö': add('وێ',1)
        elif c in 'üy': add('وی' if c=='ü' else 'ی',1)
        elif c=='s':
            if r[1:2]=='s': add('س',2)
            elif vs(i+1) and (i==0 or l[i-1] in V+'nrl'): add('ز',1)
            else: add('س',1)
        elif c=='ß': add('س',1)
        elif c=='z': add('تس',2 if r[1:2]=='z' else 1)
        elif c=='v': add('ف',1)
        elif c=='w': add('ڤ',1)
        elif c=='j': add('ی',1)
        elif c=='x': add('کس',1)
        elif c=='c': add('ک',1)
        elif c=='q': add('ک',1)
        elif c=='h': add('ه',1)
        else:
            t={'b':'ب','d':'د','f':'ف','g':'گ','k':'ک','l':'ل','m':'م','n':'ن','p':'پ','r':'ر','t':'ت'}.get(c,'')
            k=2 if r[1:2]==c else 1
            end=(i+k==n) or (l[i+k] in 'st' and i+k+1>=n) or (l[i+k:]=='st')
            if c in 'bdg' and end: t={'b':'پ','d':'ت','g':'ک'}[c]
            add(t,k)
    return o
PUN={',':'،','?':'؟',';':'؛'}
def laut(s):
    s=re.sub(r'\([^)]*\)','',s).strip()
    out=[]
    for m in re.finditer(r"[A-Za-zÀ-ÿçî]+(?:-[A-Za-zÀ-ÿ]+)*|\d+|[^\w\s]|\s+",s):
        t=m.group(0)
        if re.match(r'[A-Za-zÀ-ÿ]',t):
            if t.lower() in EX or '-' not in t: out.append(word(t))
            else: out.append('‌'.join(word(p) for p in t.split('-') if p))
        elif t.isdigit(): out.append(t)
        elif t.isspace(): out.append(' ')
        else: out.append(PUN.get(t,t))
    return ''.join(out)
if __name__=='__main__':
    import difflib
    n=ok=0
    for l in open('pairs.txt'):
        a,b=l.rstrip('\n').split('\t'); a=re.sub(r'^([!?.]+)(.*)$',r'\2\1',a); g=laut(a); b=re.sub(r' ([،؟!])',r'\1 ',b); b=re.sub(r'\s+',' ',b).strip(); b=b.replace('،ئ','، ئ')
        f=lambda x:re.sub('[^\u0620-\u06ff ]','',x.replace('،','').replace('؟','')).split()
        A,B=f(g),f(b)
        if len(A)!=len(B) or difflib.SequenceMatcher(None,''.join(A),''.join(B)).ratio()<.72: continue
        for x,y in zip(A,B):
            n+=1
            if x==y: ok+=1
            else: print(f'{x}≠{y}',end='  ')
    print('\n',ok,n)
