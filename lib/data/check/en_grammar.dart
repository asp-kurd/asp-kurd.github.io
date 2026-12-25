// ignore_for_file: curly_braces_in_flow_control_structures, non_constant_identifier_names, constant_identifier_names, prefer_interpolation_to_compose_strings, no_leading_underscores_for_local_identifiers, prefer_contains, type=lint, unused_local_variable, unnecessary_non_null_assertion, dead_code, dead_null_aware_expression, unnecessary_null_comparison, unused_element, invalid_null_aware_operator, unnecessary_cast, unnecessary_type_check, unused_import
// ⚙️ ئەڤ فایلە ژ یاسایێن تاقیکری هاتییە چێکرن؛ هەر یاسایەک ل test/check_test.dart دهێتە پشکنین.
import 'dart:math';

import 'base.dart';
import 'de_grammar.dart' show mapOf;
import 'en_rules.dart';

bool _m(String p, String s) => m(p, s);
bool _mi(String p, String s) => mi(p, s);
RegExp _r(String p) => reg(p);

final cntE=setOf('car bus train taxi bike bicycle book pen pencil notebook dictionary house flat apartment room kitchen bathroom bedroom balcony garden garage door window table chair bed wardrobe sofa lamp carpet tv fridge computer laptop phone smartphone camera shower lift key bag suitcase rucksack wallet passport ticket dress shirt jacket coat hat shoe watch ring present gift flower cake pizza apple banana egg sandwich bottle glass cup plate salad university kindergarten course exam test exercise question answer problem idea appointment invitation party wedding trip journey concert film movie cinema theatre theater museum park restaurant café cafe hotel bar shop supermarket market bakery pharmacy hospital station airport stop village street bridge mosque church bank office company factory job boss colleague friend brother sister father mother son daughter baby uncle aunt cousin neighbour neighbor teacher doctor dentist hairdresser swimming-pool pool gym club playground zoo beach lake mountain river dog cat bird message email e-mail letter address photo picture parcel bill contract newspaper magazine word sentence text hobby country family group team visit guest umbrella ball game library square student engineer driver nurse cook waiter shopkeeper farmer girl boy man woman child person city town meeting break holiday ticket reservation map menu recipe table chance nice week month year');
final profE=setOf('teacher doctor dentist engineer student nurse cook chef waiter waitress driver farmer accountant mechanic lawyer journalist manager shopkeeper hairdresser secretary police-officer policeman pilot photographer designer programmer electrician baker cleaner builder journalist housewife artist singer actor');
final placeE=setOf('park cinema restaurant supermarket market station airport hotel museum zoo beach library office doctor dentist hairdresser bank party gym cafe café theatre theater mosque village city shop pharmacy pool swimming-pool bakery kitchen garden bus-stop hospital');
final noArt=setOf('home school work bed university church town hospital class college court prison breakfast lunch dinner');
final geoE=setOf('duhok dohuk erbil zakho akre slemani sulaymaniyah kirkuk mosul baghdad kurdistan iraq iran turkey syria germany england london berlin paris istanbul ankara france italy spain america canada europe australia dubai manchester birmingham liverpool oxford cambridge scotland ireland wales austria vienna sweden norway greece egypt');
final stateV=setOf('like want need know think love hope understand agree believe hate remember');
final act2=setOf('live work study go come play eat drink read write learn speak watch help visit cook travel stay meet buy');
final compE=mapOf('tall:taller|small:smaller|big:bigger|old:older|young:younger|cheap:cheaper|fast:faster|slow:slower|nice:nicer|long:longer|short:shorter|cold:colder|warm:warmer|hot:hotter|easy:easier|happy:happier|good:better|bad:worse|strong:stronger|clean:cleaner|kind:kinder|rich:richer|poor:poorer|high:higher|low:lower|large:larger|busy:busier|funny:funnier|quiet:quieter|hard:harder|early:earlier|late:later|near:nearer|safe:safer|dirty:dirtier|pretty:prettier|heavy:heavier|healthy:healthier');
final detE=setOf("a an the my your his her its our their this that these those some any no every each another either many much few several all both enough more most what which whose one two three four five six seven eight nine ten first second next last own");
final auxE=setOf("am is are was were be been do does did have has had can could will would should must may might shall can't cannot couldn't won't wouldn't shouldn't mustn't don't doesn't didn't isn't aren't wasn't weren't haven't hasn't hadn't i'm you're he's she's it's we're they're that's there's i've you've we've they've i'll you'll he'll she'll we'll they'll it'll i'd you'd he'd she'd we'd they'd var's what's where's who's how's here's");
final bnd=setOf('and but or so because if when that while although though before after until since as where who which what why how than');
final adv=setOf('very really so too quite not always often never usually sometimes also still just now already only here there today again always maybe perhaps then');
final plE=setOf('parents children friends people hobbies brothers sisters teachers students shoes flowers kids neighbours neighbors colleagues men women cousins books houses cars rooms days grandparents dogs cats');
bool SGE(String w)=>w=='he'||w=='she'||w=='it';
String lowI(String s)=>s=='I'||_m(r'^I ', s)?s:s[0].toLowerCase()+s.slice(1);

/// رێزمانا رستێ یا ئینگلیزی: پرسیار، فرمان، ئارتیکل، دەم …
void grammarEn(EnglishCheck E, String text, List<Tok> tk, List<String> L, List<(int, int, String)> ss, void Function(String, int, int, String?, [bool, List<String>]) add) {
  final BASE = E.BASE, V2 = E.V2, S3 = E.S3, PST = E.PST, ING = E.ING, IR = E.IR, NOUN = E.NOUN, N2 = E.N2, ADJ = E.ADJ, lex = E.lex;
  final s3 = E.s3, ing = E.ing, ed = E.ed;

  String? at(Map<String, String> m, String k)=>m[k];
  for(final (si,(a,b,end)) in ss.indexed){
    if(b-a<2)continue;
    String l(int i)=>i>=a&&i<b?L[i]:'';
    String T(int i)=>i>=a&&i<b?tk[i].t:'';
    String txt(int p, int q)=>q>p?text.slice(tk[p].s,tk[q-1].e):'';
    String C(int i, String f)=>i<b&&i>=a&&i==a&&isCap(T(i))?cap(f):f;
    void R(String k, int p, int q, String f, bool soft, List<String> arg){if(q>p&&q<=b&&f!=txt(p,q))add(k,tk[p].s,tk[q-1].e,f,soft,arg);}
    bool base(String w)=>BASE.has(w)||V2.has(w);
    bool isP(int i)=>_m(r'^(i|you|he|she|it|we|they)$', l(i));
    bool verbW(String w)=>base(w)||S3.has(w)||PST.has(w)||ING.has(w)||auxE.has(w)||_m(r'^(been|gone|seen|done|given|taken|written|eaten)$', w);
    bool wd(int i)=>i>=a&&i<b&&tk[i].w;
    bool pn(String w)=>plE.has(w)||w.length>3&&_m(r'[^s]s$', w)&&(NOUN.has(w.slice(0,-1))||N2.has(w.slice(0,-1))||cntE.has(w.slice(0,-1)))||_m(r'ies$', w)&&(NOUN.has(w.slice(0,-3)+'y')||N2.has(w.slice(0,-3)+'y')||cntE.has(w.slice(0,-3)+'y'));
    bool sn(String w)=>!auxE.has(w)&&(NOUN.has(w)||N2.has(w)||cntE.has(w)||MASS.has(w));
    // subject phrase from i → end index (exclusive) or -1; number: 1 = I, 2 = you/we/they/plural, 3 = he/she/it/singular
    int subj(int i){if(isP(i))return i+1;if(!wd(i))return -1;final w=l(i);
      if(_m(r'^(my|your|his|her|its|our|their|the|this|that|these|those)$', w)){var j=i+1;while(j<b&&(ADJ.has(l(j))||_m(r'^(own|new|first|second|last|two|three|four|five|old|little|big|best)$', l(j)))&&(sn(l(j+1))||pn(l(j+1))||ADJ.has(l(j+1))))j++;
        if(j<b&&(sn(l(j))||pn(l(j)))){while(j+1<b&&(sn(l(j+1))||pn(l(j+1)))&&!base(l(j+1))&&!S3.has(l(j+1)))j++;return j+1;}return -1;}
      if(plE.has(w)&&i==a)return i+1;return -1;}
    int num(int i, int e){final w=l(i);if(e==i+1&&isP(i))return w=='i'?1:SGE(w)?3:2;final h=l(e-1);if(h=='family'||h=='police'||h=='team'||h=='staff')return 0;return pn(h)&&!sn(h)?2:sn(h)?3:0;}
    bool start(int i)=>i==a||!wd(i-1)&&!tk[i-1].n||_m(r'^(and|but|because|so|that|if|when|while|although|now|today|yesterday|tomorrow|sorry|think|hope|know|hear|heard|believe|say|says|said|maybe|then)$', l(i-1));
    int nextB(int i){var j=i;while(j<b&&wd(j)&&!_m(r'^(and|but|because|so|if|when|that|although)$', l(j)))j++;return j;}
    String be(int n)=>n==1?'am':n==3?'is':'are';
    final Z=L.slice(a,b);final past=Z.contains('yesterday')||Z.contains('ago')||_m(r'last (week|month|year|night|summer|winter|weekend|monday|tuesday|wednesday|thursday|friday|saturday|sunday)', Z.join(' '));
    // ── question words
    for(var i=a;i<b;i++){final w=l(i);if(!_m(r'^(what|where|when|why|how|who|which)$', w))continue;
      var k=i+1;if(w=='how'&&_m(r'^(old|long|much|many|often|far|big|tall|good|expensive)$', l(k))){k++;if(_m(r'^(much|many)$', l(k-1))&&(pn(l(k))||MASS.has(l(k))))k++;}else if(_m(r'^(what|which)$', w)&&(_m(r'^(time|day|kind|colour|color)$', l(k))||w=='which'&&(sn(l(k))||pn(l(k)))))k++;
      var emb=false;for(var q=i-1;q>=a;q--){if(!wd(q))break;if(_m(r'^(know|knows|tell|ask|asked|understand|remember|wonder|sure|see|say|explain|forget|forgot|find|told|show)$', l(q))){emb=true;break;}}
      final main=(i==a||i==a+1&&_m(r'^(and|but|so|hi|hello)$', l(a))||!wd(i-1)&&!emb||l(i-1)=='and'&&end=='?'&&!emb);
      final e=subj(k);
      if(main&&!emb&&(end=='?'&&!(w=='when'&&b-a>9)||i==a&&b-a<=(_m(r'^(when|what|which|who)$', w)?5:7)&&!Z.contains(',')&&end!=',')&&e>0){final n=num(k,e),v=l(e);
        if(_m(r"^(am|is|are|was|were|can|could|will|would|should|must|don't|doesn't|didn't|can't|won't|have|has|isn't|aren't)$", v)&&!(_m(r'^(have|has)$', v)&&!(PST.has(l(e+1))||_m(r'^(been|seen|gone|done)$', l(e+1))))&&!(w=='what'&&k==i+1&&_m(r'^(is|are|was|were)$', v)&&e+1>=b&&false)){R('askorder',k,e+1,T(e)+' '+lowI(txt(k,e)),false,[txt(i,k)]);continue;}
        if(v=='not'&&base(l(e+1))){R('askdo',k,e+2,(n==3?"doesn't ":"don't ")+lowI(txt(k,e))+' '+l(e+1),false,[txt(k,e),n==3?"doesn't":"don't"]);continue;}
        if((base(v)&&v!='be'||S3.has(v))&&!past){final v0=base(v)?v:S3[v]??v;R('askdo',k,e+1,(n==3?'does ':'do ')+lowI(txt(k,e))+' '+v0,false,[txt(k,e),n==3?'does':'do']);continue;}
        if((ADJ.has(v)||_m(r'^(from|here|there|at|in)$', v))&&n>0){R('askorder',k,e,be(n)+' '+lowI(txt(k,e)),false,[txt(i,k)]);continue;}}
      if(main&&!emb&&_m(r'^(cost|costs|start|starts|begin|begins|mean|means|open|opens|close|closes|finish|leave|arrive)$', l(k))&&subj(k+1)>0&&subj(k+1)>=nextB(k+1)){final e2=subj(k+1),n=num(k+1,e2),v0=base(l(k))?l(k):S3[l(k)]??l(k);R('askdo',k,e2,(n==3||n==0?'does ':'do ')+txt(k+1,e2)+' '+v0,false,[txt(k+1,e2),n==3?'does':'do']);continue;}
      // indirect: I want to know where is the hotel
      if(emb&&_m(r'^(is|are|was|were|am|can|will|should)$', l(k))&&subj(k+1)>0){final e2=subj(k+1);R('askind',k,e2,txt(k+1,e2)+' '+T(k),false,[txt(i,k)]);continue;}
      if(emb&&_m(r'^(do|does|did)$', l(k))&&subj(k+1)>0){final e2=subj(k+1);final v=l(e2);if(base(v)){final n=num(k+1,e2);R('askind',k,e2+1,txt(k+1,e2)+' '+(l(k)=='did'?ed(v):n==3?s3(v):v),false,[txt(i,k)]);continue;}}}
    // ── subject + …
    for(var i=a;i<b;i++){if(!start(i))continue;final e0=subj(i);if(e0<0)continue;var e=e0;if(!isP(i)&&_m(r'^(in|at|of|on|from|with)$', l(e0))){final g=_m(r'^(my|your|his|her|our|their|the|this)$', l(e0+1))?subj(e0+1):-1;if(g>0&&(auxE.has(l(g))||l(g)=='not'))e=g;}
      final n=num(i,e0),w=l(e),w2=l(e+1);if(e>=b)continue;final sT=txt(i,e);
      if(i>a&&_m(r'^(see|var|make|help|and)$', l(i-1))&&!(l(i-1)=='and'&&isP(i)))continue;
      final nb=nextB(i);var hasVerb=false;for(var j=e;j<nb;j++)if(verbW(l(j))&&!(ADJ.has(l(j))&&!auxE.has(l(j)))||_m(r'^(been|born)$', l(j))&&false)hasVerb=true;
      final q0=i>a&&_m(r'^(am|is|are|was|were|do|does|did|can|could|will|would|should|have|has|what|where|when|why|how|if)$', l(i-1))&&l(i-1)!='if'&&l(i-1)!='when';if(q0)continue;
      var j=e;while(j<nb&&_m(r'^(very|really|so|too|quite|not|also|still|always|now|a|bit|little)$', l(j)))j++;
      // no verb
      if(!hasVerb&&n>0&&!_m(r'^(morning|afternoon|evening|week|month|year|time|day|weekend)$', l(e-1))){
        if(l(e-1)=='name'&&wd(e)){R('nobe',e-1,e,T(e-1)+' is',false,[sT,'is']);continue;}
        if(w=='born'){R('born',e-1,e,T(e-1)+' '+(n==2?'were':'was'),false,[sT]);continue;}
        if((ADJ.has(l(j))&&!PST.has(l(j))&&!_m(r'^(alone|frequent|open|clean|clear|dry|warm|cool)$', l(j))||_m(r'^(interested|bored|tired|excited|afraid|worried|fine|ok|okay|sick|ill|happy|here|there|from|at|in)$', l(j)))&&!(sn(l(j+1))&&!_m(r'^(at|in|from)$', l(j)))&&(j+1>=nb||_m(r'^(in|on|at|for|with|about|to|and|today|now|here|this|of|from|that|than|yesterday)$', l(j+1))||_m(r'^(from|at|in|here|there)$', l(j)))&&!(l(i-1)=='hear'&&false)){final f=past?(n==2?'were':'was'):be(n);R('nobe',e-1,e,T(e-1)+' '+f,false,[sT,f]);continue;}
        if(_m(r'^(a|an)$', w)&&wd(e+1)){R('nobe',e-1,e,T(e-1)+' '+be(n),false,[sT,be(n)]);continue;}}
      // interested without be
      if(_m(r'^(interested|born|bored|tired|excited|married|worried)$', l(j))&&j<=e+1&&n>0&&(j==e||_m(r'^(very|not|so|really)$', w))){final f=l(j)=='born'||past?(n==2?'were':'was'):be(n);R(l(j)=='born'?'born':'nobe',e-1,e,T(e-1)+' '+f,false,[sT,f]);continue;}
      // number in the verb after a noun
      if(!isP(i)&&n==2){final f=at(mapOf('has:have|is:are|was:were|doesn\'t:don\'t|isn\'t:aren\'t|does:do'),w)??(S3.has(w)&&!pn(w)?S3[w]:S3.has(w)&&_m(r'^(in|at|the|a|my|to|very|football|on|with|every|me|us|him|her|them|you|their|his|our|your|it)$', w2)?S3[w]:null)??null;if(f!=null){R('subpl',e,e+1,f,false,[sT,f]);continue;}}
      if(!isP(i)&&n==3&&_m(r"^(are|were|don't|have|aren't)$", w)&&!(l(i-1)=='and')){final f=at(mapOf('are:is|were:was|don\'t:doesn\'t|have:has|aren\'t:isn\'t'),w)??w;R('subsg',e,e+1,f,false,[sT,f]);continue;}
      if(!isP(i)&&w=='and'&&l(e+1)=='i'&&_m(r'^(am|is|was)$', l(e+2))){R('subpl',e+2,e+3,l(e+2)=='was'?'were':'are',false,[txt(i,e+2),l(e+2)=='was'?'were':'are']);continue;}
      // I no have · I not understand · I am not have
      if(_m(r'^(no|not)$', w)&&(base(w2)||S3.has(w2))&&n>0&&!ADJ.has(w2)){final v0=base(w2)?w2:S3[w2]??w2;final f=past?"didn't":n==3?"doesn't":"don't";R('neg',e,e+2,f+' '+v0,false,[sT,f]);continue;}
      if(_m(r'^(am|is|are)$', w)&&w2=='not'&&!(l(e+2)=='like'&&n==3)&&_m(r'^(have|like|want|need|know|understand|go|work|live|speak|eat|drink|think)$', l(e+2))){final f=n==3?"doesn't":"don't";R('neg',e,e+3,f+' '+l(e+2),false,[sT,f]);continue;}
      if(_m(r'^(have|has)$', w)&&n>0&&e+1<b&&(tk[e+1].n||_m(r'^(two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|twenty|thirty)$', w2))&&_m(r'^years?$', l(e+2))&&(e+3>=b||!wd(e+3)&&!_m(r"^['’]", T(e+3))||l(e+3)=='and')){R('age',e,e+3,be(n)+' '+T(e+1)+' years old',false,[]);continue;}
      if(_m(r'^(am|is|are)$', w)&&n>0&&_m(r'^(here|in|at|married|sick|ill)$', w2)&&(_m(r' (since|for) (\w+ )?(year|years|month|months|week|weeks|day|days)', ' '+Z.join(' '))||_m(r' since (\d|january|february|march|april|june|july|august|september|october|november|december|monday)', ' '+Z.join(' ')))){R('sincepp',e,e+1,n==3?'has been':'have been',false,[n==3?'has been':'have been']);continue;}
      // I am live
      if(l(e-1)!='hobby'&&_m(r'^(am|is|are)$', w)&&(stateV.has(w2)&&!(w2=='like'&&(!isP(i)||n==3||_m(r'^(a|an|the|this|that|no|my|you|him|her)$', l(e+2))))||_m(r'^(live|speak|come|know)$', w2)||_m(r'^(work|study|play|stay)$', w2)&&_m(r'^(in|at|as|with|the|football|english|here|for)$', l(e+2)))&&w2!='agree'){R('twobe',e,e+2,n==3?s3(w2):w2,false,[w2,sT]);continue;}
      // I have hungry
      if(_m(r'^(have|has|had)$', w)&&_m(r'^(hungry|thirsty|tired|sick|ill|happy|cold|hot|afraid|sad|busy|angry|married)$', w2)&&(e+2>=nb||_m(r'^(and|now|today|because|with)$', l(e+2)))){R('haveadj',e,e+1,w=='had'?(n==2?'were':'was'):be(n),false,[w2]);continue;}
      // tense
      if(_m(r'^(have|has)$', w)&&past&&!Z.contains('since')){final p0=IR.entries.where((z)=>z.value[1]==w2&&z.value[0]!=w2).firstOrNull;var v0=p0!=null?p0.key:'';if(v0==''&&PST.has(w2))v0=PST[w2]??'';if(v0=='be'||w2=='been'){if(l(e+2)=='to'){R('pastno',e,e+2,'went',false,['went']);continue;}else if(!ING.has(l(e+2))){R('pastno',e,e+2,n==2?'were':'was',false,[n==2?'were':'was']);continue;}}else if(v0!=''&&!_m(r'^(just|already|never)$', w2)){R('pastno',e,e+2,ed(v0),false,[ed(v0)]);continue;}}
      if((base(w)||S3.has(w))&&w!='have'&&n>0&&_m(r'^(live|lives|work|works|study|studies|learn|learns|know|knows)$', w)&&(Z.contains('since')||_m(r' for \w+ (years|months|weeks|year)', ' '+Z.join(' '))&&!past)&&!Z.contains('if')){final v0=S3[w]??w;final pp=IR[v0]!=null?(IR[v0]?? ['',''])[1]:ed(v0);R('sincepp',e,e+1,(n==3?'has ':'have ')+pp,false,[(n==3?'has ':'have ')+pp]);continue;}
      if(!isP(i)&&!past&&n==3&&_m(r'^(cook|work|live|help|play|visit|call|study|phone|drink|love|like|travel|need|want|smoke|study)$', w)&&!(sn(w)&&(sn(w2)||auxE.has(w2)||w2==''))&&!_m(r'^(and|var|make|help|see)$', l(i-1))&&!q0){R('s3',e,e+1,s3(w),false,[sT,w,s3(w)]);continue;}
      if(past&&_m(r'^(already|also|just|then|only)$', w)&&base(w2)&&!PST.has(w2)&&n>0){R('past',e+1,e+2,ed(w2),false,[w2,ed(w2)]);continue;}
      if(!isP(i)&&past&&base(w)&&!PST.has(w)&&n>0&&!sn(w)&&w!='have'){R('past',e,e+1,ed(w),false,[w,ed(w)]);continue;}}
    // ── word by word
    for(var i=a;i<b;i++){final w=l(i),n=l(i+1),n2=l(i+2),p=l(i-1);
      if(_m(r'^(is|was)$', w)&&_m(r'^(you|we|they)$', n)&&i<=a+2&&end=='?'||_m(r'^(is|was)$', w)&&_m(r'^(you|they)$', n)&&_m(r'^(where|how|when|why|what)$', p))R('be',i,i+1,C(i,w=='is'?'are':'were'),false,[T(i+1),w=='is'?'are':'were']);
      if(_m(r'^(are|were)$', w)&&_m(r'^(he|she|it)$', n)&&i<=a+2)R('be',i,i+1,C(i,w=='are'?'is':'was'),false,[T(i+1),w=='are'?'is':'was']);
      if(_m(r"^(do|don't)$", w)&&_m(r'^(he|she|it)$', n)&&base(n2))R('dosg',i,i+1,C(i,w=='do'?'does':"doesn't"),false,[T(i+1),w=='do'?'does':"doesn't"]);
      if(_m(r"^(does|doesn't)$", w)&&_m(r'^(you|we|they|i)$', n)&&base(n2))R('dosg',i,i+1,C(i,w=='does'?'do':"don't"),false,[T(i+1),w=='does'?'do':"don't"]);
      // Is raining
      if(i==a&&_m(r'^(is|was)$', w)&&end!='?'&&(ING.has(n)&&!_m(r'^(evening|morning)$', n)||ADJ.has(n)||_m(r'^(very|too|so|not|really)$', n)&&(ADJ.has(n2))))R('itis',i,i+1,'It '+w,false,[]);
      if(i==a&&_m(r'^(you|they|we)$', w)&&end=='?'&&_m(r'^(like|have|want|need|know|live|work|speak|come|go|play|understand|think|eat|drink)$', n)&&!Z.contains('or')&&!Z.contains(','))R('doyou',i,i+1,'Do '+w,true,[]);
      if(w=='good'&&(p=='very'||p=='so'||p=='really')&&(i+1>=b||!wd(i+1)||_m(r'^(and|but|because)$', n))){var vv=-1;for(var k=i-2;k>=a&&k>=i-4;k--)if(_m(r'^(cook|cooks|cooked|speak|speaks|play|plays|sing|sings|swim|swims|write|writes|drive|drives|sleep|slept|sleeps|dance|dances|understand)$', l(k))&&!detE.has(l(k-1)))vv=k;if(vv>=0&&!Z.slice(vv-a,i-a).any((x)=>_m(r'^(is|was|are|were|a|an)$', x)))R('well',i,i+1,'well',false,[T(vv)]);}
      if(_m(r'^(think|hope|believe|because|that)$', w)&&_m(r'^(is|was)$', n)&&(_m(r'^(a|an|very|not|too|so|the)$', n2)||ADJ.has(n2))&&!(w=='that'&&!_m(r'^(think|hope|believe|say|said|know)$', p))&&w!='that')R('itis2',i,i+1,T(i)+' it',false,[T(i)]);
      if(w=='less'&&pn(n)&&!_m(r'^(than)$', n))R('fewer',i,i+1,C(i,'fewer'),true,[T(i+1)]);
      if(_m(r'^(everybody|everyone|nobody|somebody|someone|everything)$', w)&&_m(r"^(have|are|were|don't|like|want|need|know|live|work|go)$", n)&&!_m(r'^(do|does|did|can|will|var|make|is|was|see|help|may|should|would|could|to)$', p))R('subsg',i+1,i+2,n=='have'?'has':n=='are'?'is':n=='were'?'was':n=="don't"?"doesn't":s3(n),false,[T(i),n=='have'?'has':n=='are'?'is':n=='were'?'was':n=="don't"?"doesn't":s3(n)]);
      if(_m(r'^(is|was)$', w)&&p=='there'&&cntE.has(n)&&!(sn(n2)&&!base(n2))&&!pn(n2))R('article',i+1,i+2,(_m(r'^[aeiou]', n)&&!_m(r'^(uni|use|euro)', n)?'an ':'a ')+T(i+1),false,[T(i+1)]);
      if(p=='was'&&_m(r'^(child|kid|boy|girl|baby)$', w))R('article',i,i+1,'a '+T(i),false,[T(i)]);
      if(w=='near'&&n=='to'&&wd(i+2))R('nearto',i,i+2,T(i),false,[]);
      if(_m(r'^(in|to|near|from|at)$', p)&&(_m(r'^(city|town)$', w)&&_m(r'^(centre|center)$', n)||w=='mountains'))R('articleP',i,i+1,'the '+T(i),false,[w=='mountains'?T(i):txt(i,i+2),'the']);
      if((i==a||T(i-1)==',')&&_m(r'^(live|work|study|learn|eat|play|cook|read|travel|smoke|swim|drive|speak)$', w)&&end!='?'&&!(sn(w)&&_m(r'^(is|was)$', n))){var k2=-1;for(var k=i+1;k<min<int>(b,i+6)&&wd(k)&&!isP(k)&&!bnd.has(l(k));k++)if(l(k)=='is'){k2=k;break;}if(k2>0&&(ADJ.has(l(k2+1))||_m(r'^(better|very|not|good|bad|more|my|a)$', l(k2+1))))R('gerund',i,i+1,C(i,ing(w)),false,[ing(w)]);}
      if((_m(r'^(want|wants|wanted|need|needs|hope|hopes|plan|decided)$', w)||w=='like'&&(p=='would'||_m(r"'d$", p)))&&base(n)&&!sn(n)&&!ADJ.has(n)&&!_m(r'^(like|love|help|experience|document|vary|change|email|contact|support|access)$', n)&&n!='be'&&!_m(r'^(the|a|these|this|my|your|his|her|our|their|new)$', p))R('to',i,i+2,T(i)+' to '+T(i+1),false,[T(i),T(i+1)]);
      if(i==a&&w=='have'&&_m(r'^(you|they|we)$', n)&&end=='?'&&(n2=='a'||n2=='an'||n2=='any'||sn(n2)||ADJ.has(n2))&&!PST.has(n2)&&!Z.any((x)=>_m(r'^(been|got|seen|done|ever|already|had|gone|eaten|taken|written)$', x)))R('doyou',i,i+2,'Do '+n+' have',true,[]);
      if(w=='that'&&_m(r'^(said|says|say|think|thinks|know|hope|me|us|him|her)$', p)&&_m(r'^(is|was|cost|costs|takes|will|looks|works)$', n)&&!(n=='is'&&!(ADJ.has(n2)||n2=='very'||n2=='not')))R('itis2',i,i+2,'that it '+(n=='cost'?'costs':n),false,['that']);
      if(p=='we'&&_m(r'^(see|meet|saw|met|love|help|know)$', w)&&n=='us')R('eachother',i+1,i+2,'each other',false,[T(i)]);
      if(w=='very'&&ADJ.has(n)&&cntE.has(n2)&&_m(r"^(is|was|am|are|'s|have|has|had|it's|she's|he's|i'm|in|with)$", p)&&!pn(n2)&&!(sn(l(i+3))&&!base(l(i+3)))&&!pn(l(i+3)))R('article',i,i+1,'a very',false,[txt(i,i+3)]);
      if(i==a&&w=='not'&&base(n)&&n!='be'&&!(sn(n)&&!_m(r'^(forget|help|call|visit)$', n)))R('neg',i,i+2,"Don't "+n,false,["","Don't"]);
      if(_m(r'^(tomorrow)$', l(a))&&isP(i)&&i<=a+2&&PST.has(n)&&!base(n)&&!auxE.has(n))R('future',i+1,i+2,'will '+(PST[n]??n),false,['tomorrow']);
      if(_m(r'^(he|she|it)$', p)&&_m(r'^(likes|loves|hates|prefers)$', w)&&base(n)&&_m(r'^(play|go|eat|drink|read|write|learn|swim|cook|travel|listen|dance|sing|run|meet|visit|speak|see|watch|study|sleep|stay|work)$', n))R('likeing',i+1,i+2,ing(n),false,[T(i),ing(n)]);
      // articles
      final own=i>a&&(detE.has(p)||_m(r"'s$", p)||tk[i-1].n);final adjB=ADJ.has(w)&&w!='good'||w=='good'||_m(r'^(new|old|big|small|nice|little|large)$', w);
      if((cntE.has(w)||adjB&&cntE.has(n))&&!own&&wd(i)&&!isCap(T(i))){final h=cntE.has(w)&&!(adjB&&cntE.has(n))?i:i+1,hw=l(h),nx=l(h+1),ad=h>i;
        final okN=!(sn(nx)&&!base(nx))&&!pn(nx)&&!(hw=='room'&&_m(r'^(got|make|made|get)$', p)&&!ad)&&!(hw=='email'&&_m(r'^(get|got)$', p))&&l(i)!='very'&&!_m(r'^(number|one|two|three)$', nx)&&!(h+1<b&&tk[h+1].n)&&!_m(r'^-$', T(h+1))&&!(nx=='and'&&(cntE.has(l(h+2))||MASS.has(l(h+2))))&&!(_m(r'^(or|,)$', T(i-1))||p=='and'&&!(ad&&i>=a+3&&pn(l(i-2))&&_m(r'^(have|has|two|three|four|five)$', l(i-4)+'')))&&hw!='nice';
        if(okN&&!_m(r'^(week|month|year|person|man|word|text|break|visit|game|address|answer|stop|watch|cook|test|exam|ring|family|table)$', hw)||okN&&ad&&_m(r'^(family|week|person|man|game|visit|word|text|break|answer)$', hw)&&_m(r'^(have|had|has|is|was|am|are)$', p)){
          final an=_m(r'^[aeiou]', w)&&!_m(r'^(uni|use|euro|one)', w)?'an ':'a ';
          if(_m(r'^(have|has|had|buy|bought|want|need|needs|find|found|know|rent|bring|brought|see|saw|got|get|give|send|sent|make|made|write|wrote|book|booked|looking-for|take|took|bake|with-a)$', p)&&!(hw=='school')&&!(_m(r'^(have|has)$', p)&&_m(r'^(course|class)$', hw)&&!ad)&&!(_m(r'^(take|took)$', p)&&!ad&&false))R('article',i,i+1,an+T(i),false,[txt(i,h+1)]);
          else if(p=='and'&&ad)R('article',i,i+1,an+T(i),false,[txt(i,h+1)]);
          else if(_m(r"^(am|is|was|i'm|he's|she's|it's|become|became|as)$", p)&&(profE.has(hw)||ad)&&!(p=='is'&&i-1==a)&&!(ad&&_m(r'^(home|time)$', hw)))R('article',i,i+1,an+T(i),false,[txt(i,h+1)]);
          else if(_m(r'^(in|at|to|near|from)$', p)&&!noArt.has(hw)&&!(p=='from'&&!placeE.has(hw))&&!(p=='to'&&(base(w)||!placeE.has(hw)))){final gen=ad||_m(r'^(village|company|factory|flat|house|apartment|hotel|restaurant|office|shop|city)$', hw)&&p=='in';R('articleP',i,i+1,(gen?an:'the ')+T(i),false,[txt(i,h+1),gen?an.trim():'the']);}
          else if(p=='with'&&_m(r'^(bus|train|taxi|car|bike)$', hw)&&!ad)R('bytr',i-1,i,'by',false,[w]);}}
      if(_m(r'^(i|we|he|she|they|and)$', l(i-3))&&_m(r'^work(s|ed)?$', l(i-2))&&p=='in'&&w=='school'&&!(sn(n)))R('articleP',i,i+1,'a '+T(i),true,['school','a']);
      if(w=='by'&&_m(r'^(the|a|my)$', n)&&_m(r'^(bus|train|taxi|car|bike|plane)$', n2)&&_m(r'^(the|a)$', n))R('bytr2',i,i+3,'by '+T(i+2),false,[n2]);
      if(_m(r'^(a|an)$', w)&&ADJ.has(n)&&(MASS.has(n2)&&!_m(r'^(work|help|coffee|tea|water|milk)$', n2)||n2=='weather')&&!sn(l(i+3)))R('massadj',i,i+2,C(i,T(i+1)),false,[n2]);
      // places
      if(geoE.has(w)&&wd(i)&&!(i+1<b&&_m(r'^(is|was|has|and)$', n)&&i==a)){if(_m(r'^(live|lives|lived|living)$', p))R('geo',i,i+1,'in '+T(i),false,['live in '+T(i)]);else if(_m(r'^(come|comes)$', p)&&isP(i-2))R('geo',i,i+1,'from '+T(i),false,['come from '+T(i)]);else if(_m(r'^(go|goes|went|going|travel|travelled|fly|flew|moved)$', p))R('geo',i,i+1,'to '+T(i),false,['go to '+T(i)]);}
      // verbs with prepositions
      if(_m(r'^(wait|waiting|waited)$', w)&&_m(r'^(you|me|him|her|them|us|your)$', n))R('waitfor',i,i+1,T(i)+' for',false,[]);
      if(w=='said'&&(_m(r'^(me|him|us|them)$', n)||_m(r'^(you|her)$', n)&&n2=='that'))R('told',i,i+1,'told',false,[]);if(_m(r'^(say|says)$', w)&&_m(r'^(me|him|her|us|them)$', n))R('told',i,i+1,w=='say'?'tell':'tells',false,[]);
      if(w=='explain'&&_m(r'^(me|him|her|us)$', n)&&_m(r'^(this|that|it)$', n2)&&!sn(l(i+3)))R('explain',i,i+3,T(i)+' '+T(i+2)+' to '+T(i+1),false,[]);
      if(_m(r'^(want|wants|wanted)$', w)&&n=='that'&&_m(r'^(you|he|she|we|they|i)$', n2)&&(base(l(i+3))||S3.has(l(i+3)))){final o=<String, String?>{'you':'you','he':'him','she':'her','we':'us','they':'them','i':'me'}[n2]??n2;final v0=base(l(i+3))?l(i+3):S3[l(i+3)]??l(i+3);R('wantto',i,i+4,T(i)+' '+o+' to '+v0,false,[]);}
      if(_m(r'^(i|we|you|they)$', p)&&_m(r'^(like|love|hate|prefer)$', w)&&base(n)&&_m(r'^(play|go|eat|drink|read|write|learn|swim|cook|travel|listen|dance|sing|run|meet|visit|speak|see|watch|study|sleep|stay|work)$', n)&&(n2!=''&&wd(i+2)||n=='swim'||n=='read'||n=='cook'||n=='travel')&&!_m(r"^(would|to|you'd)$", l(i-2)))R('likeing',i+1,i+2,ing(n),false,[T(i),ing(n)]);
      if(_m(r'^(enjoy|enjoys|finish|finished|mind|suggest|enjoyed)$', w)&&n=='to'&&base(n2))R('enjoy',i+1,i+3,ing(n2),false,[T(i),ing(n2)]);
      if(_m(r'^(hobby|hobbies)$', p)&&_m(r'^(is|are)$', w)&&base(n)&&!pn(n)&&!(sn(n)&&n2==''))R('hobby',i+1,i+2,ing(n),false,[ing(n)]);
      // negation twice
      if(_m(r"n't$|^(never|cannot)$", w)){for(var k=i+1;k<min<int>(b,i+5)&&wd(k)&&!bnd.has(l(k));k++){final z=<String, String?>{'nothing':'anything','nobody':'anybody','nowhere':'anywhere'}[l(k)]??(l(k)=='no'&&(sn(l(k+1))||pn(l(k+1)))?'any':null);if(z!=null){R('neg2',k,k+1,z,false,[T(i),z]);break;}}}
      // more tall
      if(w=='more'&&compE.has(n)&&!(p=='much'&&false)&&!sn(n2))R('morer',i,i+2,C(i,at(compE,n)??n),false,[n,at(compE,n)??n]);
      // if I will
      if(w=='if'&&isP(i+1)&&_m(r'^(will|would)$', n2)&&base(l(i+3))&&l(i+3)!='like'){final v=l(i+3);R('ifwill',i+2,i+4,n2=='would'?(v=='be'?'were':ed(v)):v=='be'?be(n=='i'?1:SGE(n)?3:2):SGE(n)?s3(v):v,false,[]);}
      if(w=='if'&&isP(i+1)&&_m(r"'ll$", n)&&false){}
      if(w=='hope'&&n=='you'&&n2=='to'&&l(i+3)=='be')R('hopeare',i+2,i+4,'are',false,[]);
      if((w=='am'&&p=='i'||w=="i'm")&&_m(r'^(boring|interesting)$', n)&&_m(r'^(in|at|here|now|today|with|by|)$', n2)){R('intd',i+1,i+2,n=='boring'?'bored':'interested',false,[]);}
      if((tk[i].n&&!_m(r'^1$|[:.]', T(i))&&!_m(r'^(19|20)\d\d$', T(i))||_m(r'^(two|three|four|five|six|seven|eight|nine|ten|many|several|few)$', w))&&cntE.has(n)&&!NOUN.has(n)&&(n2==''||!wd(i+2)||_m(r'^(and|or|in|on|at|with|for|to|from|is|are|because|but|ago|now|today|there|here|of)$', n2))&&!(p=='a'||p=='number'||p=='page'||p=='room')&&n!='nice'){final q=_m(r'y$', n)&&!_m(r'[aeiou]y$', n)?n.slice(0,-1)+'ies':_m(r'(s|x|ch|sh)$', n)?n+'es':n=='person'?'people':n+'s';R('pl',i+1,i+2,q,false,[T(i),q]);}}
  }
}
