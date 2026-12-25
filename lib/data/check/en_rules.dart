// ignore_for_file: curly_braces_in_flow_control_structures, non_constant_identifier_names, constant_identifier_names, prefer_interpolation_to_compose_strings, no_leading_underscores_for_local_identifiers, prefer_contains, type=lint, unused_local_variable, unnecessary_non_null_assertion, dead_code, dead_null_aware_expression, unused_element, prefer_final_locals, unnecessary_brace_in_string_interps
// ⚙️ ئەڤ فایلە ژ یاسایێن تاقیکری هاتییە چێکرن؛ هەر یاسایەک ل test/check_test.dart دهێتە پشکنین.
import 'base.dart';
import 'en_grammar.dart';

bool _m(String p, String s) => m(p, s);
bool _mi(String p, String s) => mi(p, s);
RegExp _r(String p) => reg(p);

final MASS = setOf('information advice homework furniture luggage money water rice bread weather news traffic work music milk coffee tea help knowledge equipment'), ACT = setOf('go come eat drink write read live work study learn play visit meet buy want need like love think know agree make take give see watch help cook travel stay arrive leave call send bring wait start finish have speak talk ask pay sleep sit drive understand hope wish enjoy invite');
final DAYS = setOf('monday tuesday wednesday thursday friday saturday sunday'), MON = setOf('january february april june july august september october november december');
final LANG = setOf('english german kurdish french arabic turkish spanish american british italian persian england germany london kurdistan iraq christmas europe america');
final MD = setOf("can could will would should must may might can't cannot couldn't won't wouldn't shouldn't mustn't 'll"), DO = setOf("do does did don't doesn't didn't"), PRO = setOf('i you he she it we they'), SG = setOf('he she it');
const CONTR = {'dont':"don't",'doesnt':"doesn't",'didnt':"didn't",'cant':"can't",'isnt':"isn't",'arent':"aren't",'wasnt':"wasn't",'werent':"weren't",'im':"I'm",'ive':"I've",'youre':"you're",'theyre':"they're",'thats':"that's",'wouldnt':"wouldn't",'couldnt':"couldn't",'shouldnt':"shouldn't",'havent':"haven't",'hasnt':"hasn't",'whats':"what's",'theres':"there's",'hes':"he's",'shes':"she's",'itll':"it'll",'youll':"you'll"};
const MASSP = {'informations':'information','advices':'advice','homeworks':'homework','furnitures':'furniture','luggages':'luggage','childs':'children','peoples':'people','mans':'men','womans':'women','foots':'feet','tooths':'teeth','persons':'people','equipments':'equipment','knowledges':'knowledge','staffs':'staff'};
final abbr = setOf('Mr Mrs Ms Dr St etc e g i eg ie p m a No');
final HI = RegExp(r'^\s*(dear|hi|hello|hey|good (morning|afternoon|evening))\b', caseSensitive: false);
final BYE = RegExp(r'(regards?\b|best wish|sincerely|sincerly|faithfully|^\s*love\b|see you|wishes|take care|^\s*yours\b|^\s*thanks\W*$|speak soon|bye\W*$|hugs|\blove,?\W*$)', caseSensitive: false);
final _dbl = RegExp(r'(.)\1'), _vow = RegExp('[aeiou]+'), _ise = RegExp('is(e|ing|ed|ation)');
String fold(String s) => s.replaceAll(_r('ie|ei'), 'i').replaceAllMapped(_dbl, (x) => x[1]!).replaceAll('ph', 'f').replaceAllMapped(_vow, (x) => x[0]![0]);
String foldOE(String s) => s.replaceAll('our', 'or').replaceAll(_r(r're$'), 'er').replaceAllMapped(_ise, (x) => 'iz${x[1]}').replaceAll('ll', 'l').replaceAll(_r(r'ence$'), 'ense').replaceAll(_r(r'ogue$'), 'og').replaceAll(_r(r'mm?e?$'), 'm');
bool lexN(String w) => _m(r'^(evening|morning|meeting|building|wedding|swimming|parking|shopping|something|nothing|anything|everything|feeling|interesting|boring|exciting|tiring|during|training|cooking|dancing|reading|writing|painting|drawing|king|ring|spring|thing|bring|string)$', w);
bool AN(String w) => _m('^(hour|honest|honour|honor|heir)', w) || _m('^[aeiou]', w) && !_m(r'^(uni(?!n)|use|usu|euro|one\b|once|eu|ut|uk)', w);

/// 🇬🇧🇺🇸 داتایێن ئینگلیزی (assets/check/en.json)
class EnglishCheck {
  late final Lex lex;
  final Map<String, String> OE = {}; // g = بریتانی، u = ئەمریکی
  final Map<String, List<String>> IR = {};
  late final Set<String> BASE, NOUN, V2, N2, ADJ;
  final Map<String, String> S3 = {}, PST = {}, ING = {}, BAD = {};

  EnglishCheck(Map<String, dynamic> D) {
    final W = <String>[];
    for (final t in (D['w'] as String).split(' ')) {
      final i = t.indexOf(':');
      if (i < 0) {
        W.add(t);
      } else {
        W.add(t.substring(0, i));
        OE[t.substring(0, i)] = t[i + 1];
      }
    }
    lex = Lex(W);
    for (final t in (D['ir'] as String).split(' ')) {
      final x = t.split(',');
      IR[x[0]] = [x[1], x.length > 2 ? x[2] : x[1]];
    }
    BASE = setOf(D['vb'] as String);
    NOUN = setOf(D['nn'] as String);
    for (final v in BASE) {
      S3[s3(v)] = v;
      PST[ed(v)] = v;
      ING[ing(v)] = v;
      if (IR[v] != null) {
        final r = _m(r'e$', v) ? '${v}d' : '${v}ed';
        if (!lex.has(r)) BAD[r] = v;
        if (_m(r'^[^aeiou]*[aeiou][bdgmnpt]$', v)) BAD['$v${v[v.length - 1]}ed'] = v;
      }
    }
    V2 = setOf(D['v2'] as String);
    N2 = setOf(D['n2'] as String);
    ADJ = setOf(D['aj'] as String);
    for (final v in V2) {
      S3.putIfAbsent(s3(v), () => v);
      PST.putIfAbsent(ed(v), () => v);
      ING.putIfAbsent(ing(v), () => v);
    }
    lex.add('Safin Avin Poya Dilin Dilhin Huda Metin Samad Bnar Zana Hamid Lana Sherwan Duhok Zakho Erbil Akre Koçer Nerweyi Duski dolma café kebab falafel Newroz Kurdistan Badini WhatsApp Instagram YouTube Netflix okay ok selfie yoghurt yoghurts'.split(' '));
  }

  String s3(String v) => switch (v) {
        'have' => 'has',
        'be' => 'is',
        _ when _m(r'(s|x|z|ch|sh|o)$', v) => '${v}es',
        _ when _m(r'[^aeiou]y$', v) => '${v.slice(0, -1)}ies',
        _ => '${v}s',
      };
  String ing(String v) => v == 'be'
      ? 'being'
      : _m(r'ie$', v)
          ? '${v.slice(0, -2)}ying'
          : _m(r'[^eoy]e$', v)
              ? '${v.slice(0, -1)}ing'
              : _m(r'^[^aeiou]*[aeiou][bdgmnprt]$', v) || _m('^(begin|prefer|forget|swim)\$', v)
                  ? '$v${v[v.length - 1]}ing'
                  : '${v}ing';
  String ed(String v) => IR[v] != null
      ? IR[v]![0]
      : _m(r'e$', v)
          ? '${v}d'
          : _m(r'[^aeiou]y$', v)
              ? '${v.slice(0, -1)}ied'
              : _m(r'^[^aeiou]*[aeiou][bdgmnpt]$', v)
                  ? '$v${v[v.length - 1]}ed'
                  : '${v}ed';

  /// [uk]: true = بریتانی، false = ئەمریکی، null = هەردوو
  List<Finding> check(String text, {bool mail = true, bool? uk}) {
  final out=<Finding>[];
  void add(String k,int s,int e,String? fix,[bool soft=false,List<String> a=const []]){if(!out.any((x)=>x.s<e&&s<x.e))out.add(Finding(k,s,e,fix,soft,a));}
  final sp=mail?split(text,HI,BYE):Parts(text.length);
  final greet=sp.greet,close=sp.close;
  if(greet!=null){final t=tokens(text.slice(greet.s,greet.e)).map((x)=>x.shift(greet.s)).toList(),w=t.where((x)=>x.w).toList();
    if(!isCap(w[0].t))add('cap1',w[0].s,w[0].e,cap(w[0].t));
    for(final x in w.slice(1))if(!isCap(x.t)&&!_m(r'^(or|and|all|everyone|there|morning|afternoon|evening|friend|friends|team|my|colleagues|colleague)$', x.t))add('name',x.s,x.e,cap(x.t));
    final z=t[t.length-1];if(z.t!=','&&z.t!='!')add('gcomma',z.s,z.e,z.t+',',true);}
  if(close!=null){final c=text.slice(close.s,close.e),b=c.trim(),s=close.s+c.indexOf(b),base=b.replaceAll(_r(r'[,.!]+$'),''),x=base.toLowerCase();String? f;
    if(_m(r'^yours? sincerly|^yours? sincerely|^your sincerely', x))f='Yours sincerely';else if(_m(r'^yours? faithful', x))f='Yours faithfully';else if(_m(r'^(best|kind|warm) (regard|wish)s?$', x)||_m(r'^(best|kind|warm) (regards|wishes)$', x))f=cap(x.split(' ')[0])+(_m(r'wish', x)?' wishes':' regards');else if(_m(r'^(love|see you|take care|bye|thanks|regards)', x)&&!isCap(base))f=cap(base);
    if(f!=null&&f!=base)add('close',s,s+base.length,f);
    if(greet!=null){final g=text.slice(greet.s,greet.e);if(_mi(r'sir|madam', g)&&_mi(r'sincerely', base))add('faith',s,s+base.length,'Yours faithfully',true);}
    if(sp.sign=='')out.add(const Finding('sign',-1,-1,null,true,[]));}
  final tk=tokens(text.slice(sp.bodyS,sp.bodyE)).map((x)=>x.shift(sp.bodyS)).toList();
  final L=tk.map((x)=>x.t.toLowerCase()).toList(),ss=sentences(tk,text,abbr);
  for(final (si,(a,b,end)) in ss.indexed)for(var i=a;i<b;i++){final x=tk[i];if(!x.w||i>0&&tk[i-1].n&&tk[i-1].e==x.s||i>0&&tk[i-1].t=='@'||i+1<tk.length&&(tk[i+1].t=='@'||tk[i+1].t=='.'&&i+2<tk.length&&tk[i+2].s==tk[i+1].e&&tk[i+2].w))continue;final w=x.t,l=L[i],first=i==a,c=isCap(w);
    if(i>0&&L[i-1]==l&&!_m(r'^(that|had|very|bye|ha|no|so|really)$', l))add('twice',tk[i-1].s,x.e,tk[i-1].t,false,[w]);
    if(l=='i'&&w=='i'||_m(r"^i'(m|ll|ve|d)$", w)){add('I',x.s,x.e,cap(w));continue;}
    if(first&&!c){if(si==0||ss[si-1].$3!=':')add('cap1',x.s,x.e,cap(w));}
    {final z=CONTR[l];if(z!=null&&l!='hes'){add('apos',x.s,x.e,c&&l[0]!='i'?cap(z):z);continue;}}
    if(!c&&(DAYS.has(l)||MON.has(l)||LANG.has(l)&&l!='turkey'||DAYS.has(l.slice(0,-1)))){add('capday',x.s,x.e,cap(w));continue;}
    {final z=MASSP[l];if(z!=null){add('plural',x.s,x.e,c?cap(z):z,l=='persons',[w]);continue;}}
    if(BAD.has(l)){final v=BAD[l]!;add('irreg',x.s,x.e,ed(v),false,[v,ed(v)]);continue;}
    if(l=='alot'){add('spell',x.s,x.e,'a lot',false,[w,'a lot']);continue;}
    final oe=OE[l];if(oe!=null&&uk!=null&&(oe=='g')!=uk&&!c){final g=lex.suggest(l,foldOE);if(g!=null&&OE[g]!=null&&OE[g]!=oe)add('oe',x.s,x.e,g,true,[w,g,uk?'uk':'us']);}
    final core=l.replaceAll(_r(r"'(s|ll|re|ve|d|m)$"),'').replaceAll(_r(r"'$"),''),known=lex.has(l)||lex.has(core)||lex.has(cap(core))||S3.has(l)||PST.has(l)||ING.has(l);
    if(!known){if(_m(r'-', w)){continue;}if(_m(r'\d', w)||w==w.toUpperCase()||c&&!first)continue;final g=lex.suggest(l,fold);if(c&&(g==null||lex.at(g)>4000))continue;if(g!=null)add('spell',x.s,x.e,c?cap(g):g,false,[w,g]);else add('unknown',x.s,x.e,null,true,[w]);}
    else if(!c&&!first&&!lex.has(l)&&!lex.has(core)&&lex.has(cap(core))&&!S3.has(l)&&!PST.has(l)&&!ING.has(l))add('name',x.s,x.e,cap(w));
    else if(c&&!first&&(tk[i-1].w||tk[i-1].t==',')&&w.length>1&&!lex.has(w)&&_m(r'^(the|and|is|are|to|my|your|a|an|in|on|at|for|with|have|can|you|we|he|she|it|they|will|go|come|very|good|bring|when|because|but|that|this|friend|party|house|tomorrow|today|yesterday|morning|evening|thank|please|not|because)$', l)&&!isCap(tk[i-1].t))add('low',x.s,x.e,l,true,[w]);
  }
  for(var i=1;i<tk.length;i++)if(_m(r'^[,.!?]$', tk[i].t)){if(tk[i].s>tk[i-1].e&&!_m(r'\n', text.slice(tk[i-1].e,tk[i].s)))add('space',tk[i-1].e,tk[i].e,tk[i].t,true);else if(tk[i].t==','&&i+1<tk.length&&tk[i+1].s==tk[i].e&&tk[i+1].w)add('space',tk[i].s,tk[i].e,', ',true);}
  grammarEn(this,text,tk,L,ss,add);
  for(final (a,b,end) in ss){String l(int k)=>k>=a&&k<b?L[k]:'';
    String T(int k)=>k>=a&&k<b?tk[k].t:'';
    void R(String k,int s,int e,String? f,[bool soft=false,List<String> g=const []])=>add(k,tk[s].s,tk[e].e,f,soft,g);
    String C(int i,String f)=>isCap(T(i))?cap(f):f;
    bool askBefore(int i)=>MD.has(l(i-1))||DO.has(l(i-1))||_m(r'^(is|are|was|were|let|make|made|help|see|saw|hear|heard|and|or|than|watch|suggest|recommend|if|that|lets|makes)$', l(i-1))||_m(r"^(can|could|will|would|should|must|may|might|do|does|did)n?'?t?$", l(i-1));
    for(var i=a;i<b;i++){final w=l(i),n=l(i+1),n2=l(i+2),p=l(i-1);
      if(w=='you'&&NOUN.has(n)&&!BASE.has(n)&&p!=''&&_m(r'^(for|of|in|about|to|with|like|love|see|at|from|got|get|read|receive|received|recieve|recieved|visit|meet|on)$', p))R('your',i,i,'your',false,[T(i+1)]);
      // a / an
      if(w=='a'&&_m(r'^[a-z]', n)&&AN(n)&&n.length>1&&n!='u')R('an',i,i,C(i,'an'),false,[T(i+1)]);
      if(w=='an'&&_m(r'^[a-z]', n)&&!AN(n)&&n.length>1)R('a',i,i,C(i,'a'),false,[T(i+1)]);
      if(_m(r'^(a|an)$', w)&&(MASS.has(n)&&!_m(r'^(work|help|coffee|tea|water|milk|music)$', n)&&!NOUN.has(n2)&&n2!='-'))R('mass',i,i,'some',false,[T(i+1)]);
      // he go ➔ goes
      if(SG.has(w)){final j=_m(r'^(always|often|never|usually|sometimes|also|really|still|only|just)$', n)?i+2:i+1,v=l(j);if((!askBefore(i)||p=='and'&&w!='it'&&!L.slice(i-7<a?a:i-7,i).any((q)=>MD.has(q)||DO.has(q)||_m(r"^(to|var|and'|both)$", q)))&&(BASE.has(v)&&!PST.has(v)||v=='have')&&v!='be'&&!(v=='like'&&_m(r"(^|')(s|is|was|does|did)$", p))&&!(w=='it'&&!_m(r'^(have|go|make|take|look|start|begin|cost|need|sound|seem|help|work|come|get|want|like|rain|snow|taste|smell|feel)$', v)))R('s3',j,j,s3(v),false,[T(i),v,s3(v)]);
        if(v=='are')R('be',j,j,'is',false,[T(i),'is']);if(v=='were'&&!_m(r'^(if|wish)$', p))R('be',j,j,'was',false,[T(i),'was']);if(v=="don't"&&!askBefore(i))R('be',j,j,"doesn't",false,[T(i),"doesn't"]);if(v=='am')R('be',j,j,'is',false,[T(i),'is']);}
      if(_m(r'^(i|you|we|they)$', w)&&!(w=='you'&&_m(r'^(of|to|for|with|and|like|around|about|near)$', p))){final j=_m(r'^(always|often|never|usually|sometimes|also|really|still)$', n)?i+2:i+1,v=l(j);
        if((S3.has(v)&&!NOUN.has(v)&&!PST.has(v)||v=='has'||v=='goes'||v=='does'||v=='likes'||v=='wants')&&!_m(r'^(is|was)$', v)){final q=v=='has'?'have':v=='does'?'do':S3[v];if(q!=null&&!(w=='you'&&_m(r'^(who|that|which)$', p)))R('s0',j,j,q,false,[T(i),q]);}
        if(v=="doesn't")R('be',j,j,"don't",false,[T(i),"don't"]);
        if(w=='i'&&_m(r'^(is|are)$', v)&&p!='and')R('be',j,j,'am',false,[T(i),'am']);if(w!='i'&&(v=='is'||v=='am')&&!(w=='you'&&PRO.has(p)))if(p!='and'||v=='am')R('be',j,j,'are',false,[T(i),'are']);
        if(w!='i'&&v=='was'&&!_m(r'^(you)$', p))R('be',j,j,'were',false,[T(i),'were']);if(w=='i'&&v=='were'&&!_m(r'^(if|wish|as|though)$', p))R('be',j,j,'was',true,[T(i),'was']);}
      if(_m(r'^(people|children|friends|parents)$', w)&&_m(r'^(is|was|has)$', n)&&!_m(r'^(of|for|with|and|your|my)$', p)&&n!='was'&&i==a)R('be',i+1,i+1,<String, String?>{'is':'are','has':'have'}[n],false,[T(i),n=='is'?'are':'have']);
      // do / did + base
      if(DO.has(w)){var j=i+1;if(PRO.has(l(j))||_m(r'^(not)$', l(j)))j++;else if(_m(r'^(your|my|his|her|the|our|their)$', l(j))&&!_m(r"n't$", w))j+=2;final v=l(j);String? q;if(j>i+1||_m(r"n't$", w)){if(S3.has(v)&&!NOUN.has(v)&&!BASE.has(v))q=S3[v];else if(v=='has')q='have';else if(PST.has(v)&&!BASE.has(v)&&!_m(r'^(left|found|used|need)$', v))q=PST[v];else if(v=='had')q='have';else if(v=='was'||v=='were'||v=='is'||v=='are')q=null;}
        if(q!=null)R('dobase',j,j,q,false,[T(i),q]);}
      // modal + base
      if(MD.has(w)||_m(r"'ll$", w)){var j=i+1;if(PRO.has(l(j)))j++;if(_m(r'^(not|also|always|never|only|just)$', l(j)))j++;final v=l(j);if(j==i+1&&NOUN.has(v.replaceAll(_r(r's$'),''))){}else if(v=='to'&&BASE.has(l(j+1))&&w!='may')add('modalto',tk[j].s,tk[j+1].e,T(j+1),false,[T(i)]);else{String? q;if(!BASE.has(v)&&(S3.has(v)&&!NOUN.has(v)))q=S3[v];else if(v=='has'||v=='had'&&!(w=='would'||w=='could'))q='have';else if(!BASE.has(v)&&PST.has(v)&&!_m(r'^(left|like)$', v))q=PST[v];else if(_m(r'^(am|is|are|was|were)$', v))q='be';else if(ING.has(v)&&!BASE.has(v)&&!lexN(v))q=ING[v];if(q!=null)R('modalb',j,j,q,false,[T(i),q]);}}
      // want go ➔ want to go
      if((_m(r'^(want|wants|wanted|need|needs|hope|hopes|decide|decided|plan|promise)$', w)||w=='like'&&_m(r"^(would|i'd|'d|we'd|you|i)$", p)&&(l(i-2)=='would'||_m(r"'d$", p)||p=='would'))&&BASE.has(n)&&ACT.has(n)&&!_m(r'^(help|work|love|call|drink|study|start|play|hope)$', n))add('to',tk[i].s,tk[i+1].e,T(i)+' to '+T(i+1),false,[T(i),T(i+1)]);
      if(_m(r'^(want|would like|like|need)$', w)&&n=='to'&&(ING.has(n2)&&!BASE.has(n2)||PST.has(n2)&&!BASE.has(n2)||S3.has(n2)&&!BASE.has(n2)&&!NOUN.has(n2))&&w!='like'){final q=ING[n2]??PST[n2]??S3[n2];R('tobase',i+2,i+2,q,false,[q!]);}
      // I am go / I am agree
      if(_m(r"^(am|i'm|is|are|he's|she's|we're|they're|you're)$", w)){if(n=='agree')add('agree',tk[i].s,tk[i+1].e,w=="i'm"?'I agree':w=='am'?'agree':'agree');else if(ACT.has(n)&&!_m(r'^(love|work|play|help|start|visit|study|cook|like|read|open|drink|call|talk|need|wait|wish|hope)$', n)&&(PRO.has(p)||_m(r"'", w))||_m(r'^(read|write|cook|study|visit|wait)$', n)&&(p=='i'||w=="i'm"))R('ing',i+1,i+1,ing(n),false,[T(i),n,ing(n)]);
        if(n=='have'&&p=='i')add('amhave',tk[i].s,tk[i+1].e,'have');}
      if(_m(r'^(i|he|she|we|they)$', w)&&_m(r'^(have|has)$', n)&&i+2<tk.length&&tk[i+2].n&&_m(r'^years?$', l(i+3))&&(l(i+4)=='old'||i+4>=b))add('age',tk[i+1].s,tk[i+1].e,w=='i'?'am':n=='has'?'is':'are');
      if(PRO.has(w)&&ING.has(n)&&!BASE.has(n)&&!lexN(n)&&(i==a||_m(r'^(and|but|because|so|now|today|,|that)$', p))&&!L.slice(a,i).any((q)=>_m(r'^(see|hear|like|love|hate|watch|enjoy)$', q)))R('being',i+1,i+1,(w=='i'?'am ':SG.has(w)?'is ':'are ')+n,false,[T(i),(w=='i'?'am ':SG.has(w)?'is ':'are ')+n]);
      if(_m(r"^(have|has|haven't|hasn't|i've|we've|you've|they've)$", w)){final j=_m(r'^(not|never|already|just|ever|also|always)$', n)||PRO.has(n)?i+2:i+1,v=l(j),q=PST[v],pp=q==null?null:IR[q]?[1];if(pp!=null&&pp!=v&&IR[q]![0]==v){final Z=L.slice(a,b);if((Z.contains('yesterday')||Z.contains('ago'))&&j==i+1&&!_m(r"'", w))R('pastno',i,j,v,false,[v]);else R('pp',j,j,pp,false,[T(i),pp]);}}
      // time words
      if(_m(r'^(in|at)$', w)&&DAYS.has(n))R('on',i,i,C(i,'on'),false,[T(i+1)]);
      if(_m(r'^(on|at)$', w)&&(MON.has(n)||n=='march'||n=='may'&&isCap(T(i+1))||_m(r'^(spring|winter|autumn)$', n))&&!(i+2<tk.length&&(tk[i+2].n||tk[i+2].w&&_m(r'^(the|first|second|third|\w+th|\w+first)$', n2))))R('in',i,i,C(i,'in'),false,[T(i+1)]);
      if(_m(r'^(in|on)$', w)&&i+1<tk.length&&tk[i+1].n&&_m(r"^(o'clock|pm|am)$", n2))R('at',i,i,C(i,'at'),false,[T(i+1)]);
      if(_m(r'^(in|on)$', w)&&n=='night')R('atnight',i,i,C(i,'at'));
      if(_m(r'^(in|on|at)$', w)&&_m(r'^(next|last|every|tomorrow)$', n)&&_m(r'^(week|month|year|monday|tuesday|wednesday|thursday|friday|saturday|sunday|morning|day)$', n=='tomorrow'?'day':n2))add('notime',tk[i].s,tk[i+1].e,C(i,l(i+1)),false,[T(i+1)+(n=='tomorrow'?'':' '+T(i+2))]);
      if(w=='since'&&(i+1<tk.length&&tk[i+1].n||_m(r'^(two|three|four|five|six|seven|eight|nine|ten|a|many)$', n))&&_m(r'^(years?|months?|weeks?|days?|hours?|minutes?)$', n2))R('for',i,i,C(i,'for'),false,[T(i+1)+' '+T(i+2)]);
      // number + singular
      if((tk[i].n&&!_m(r'^1$|[:.]', T(i))||_m(r'^(two|three|four|five|six|seven|eight|nine|ten|many|these|those|several|few)$', w))&&NOUN.has(n)&&(n2==''||!_m(r'^[a-z]', n2)||_m(r'^(and|or|in|on|at|with|for|to|from|is|are|because|but|ago|now|today|there|here|of)$', n2))&&!(p=='a'||p=='number'||p=='page'||p=='room'||p=='lesson')){final q=n=='person'?'people':_m(r'y$', n)&&!_m(r'[aeiou]y$', n)?n.slice(0,-1)+'ies':_m(r'(s|x|ch|sh)$', n)?n+'es':n=='child'?'children':n=='man'?'men':n=='woman'?'women':n=='wife'?'wives':n+'s';R('pl',i+1,i+1,q,false,[T(i),q]);}
      if(w=='much'&&(_m(r'^(people|friends|children|books|things|years|days|times|questions)$', n)))R('many',i,i,C(i,'many'),false,[T(i+1)]);
      if(w=='many'&&MASS.has(n)&&!NOUN.has(n))R('much',i,i,C(i,'much'),false,[T(i+1)]);
      if(_m(r'^(this|that)$', w)&&_m(r'^(books|things|people|children|days|shoes|photos|friends)$', n)&&!(w=='that'))R('these',i,i,C(i,'these'));
      // fixed
      if(w=='thank'&&_m(r'^(for|very)$', n))R('thanky',i,i,T(i)+' you'); if(w=='thanks'&&n=='you')R('thankyou',i,i,C(i,'thank')); if(w=='thank'&&n=='your')R('thanky2',i+1,i+1,'you for your');
      
      if(_m(r'^(for|about|of|without|before|after|at|by)$', w)&&ACT.has(n)&&!NOUN.has(n)&&!_m(r'^(work|love|help|visit|play|drink|call|like|need|start|sleep|talk|wish|hope|study|finish|stay|travel|cook|read)$', n))R('ping',i+1,i+1,ing(n),false,[T(i),ing(n)]);
      if(w=='forward'&&n=='to'&&BASE.has(n2)&&ACT.has(n2)&&!_m(r'^(work|call|visit|help|start)$', n2)||w=='forward'&&n=='to'&&_m(r'^(hear|visit|work)$', n2)&&_m(r'^(from|you|with)$', l(i+3)))R('fwd',i+2,i+2,ing(n2),false,[ing(n2)]);
      if(w=='forward'&&(n=='hearing'||n=='seeing'||n=='meeting'))R('fwd2',i,i,T(i)+' to');
      if(w=='very'&&n=='like'&&PRO.has(p))R('verylike',i,i+1,'really like');
      if(w=='like'&&n=='very'&&n2=='much'&&i+3<b&&_m(r'^[a-z]', l(i+3)))R('likevm',i,i+2,'really like',true);
      if(w=='more'&&_m(r'^(better|bigger|cheaper|easier|faster|older|nicer|smaller|happier|taller|worse)$', n))add('more',tk[i].s,tk[i+1].e,T(i+1));
      if(_m(r'^(better|bigger|more|less|cheaper|easier|faster|older|smaller|nicer|taller|worse)$', w)&&n=='then'&&!_m(r'^(,)$', n2)&&n2.isNotEmpty)R('than',i+1,i+1,'than');
      if(w=='me'&&n=='to'&&i+2>=b&&i<=a+1)R('too',i+1,i+1,'too');
      if(_m(r"^(their|they're)$", w)&&_m(r'^(is|are)$', n))R('there',i,i,C(i,'there'));
      if(w=='your'&&_m(r'^(welcome|right|very|so|late|invited|going|not|coming)$', n)&&(n!='late'||i+2>=b))R('youre',i,i,C(i,"you're"));
      if(w=='its'&&_m(r'^(a|very|not|the|my|so|time|really|too|on|in|for|at|been|cold|hot|ok|okay)$', n))R('its',i,i,C(i,"it's"));
      if(w=='an'&&n=='other')add('spell',tk[i].s,tk[i+1].e,C(i,'another'),false,['an other','another']);
      if(w=='explain'&&_m(r'^(me|him|her|us)$', n))R('explain',i,i+1,T(i)+' to '+T(i+1)); if(_m(r'^(listen|listening)$', w)&&_m(r'^(music|me|the|songs)$', n))R('listen',i,i,T(i)+' to');
      if(w=='depend'&&n=='of'||w=='depends'&&n=='of')R('depend',i+1,i+1,'on'); if(_m(r'^(married|angry)$', w)&&n=='with'&&w=='married')R('married',i+1,i+1,'to'); if(w=='interested'&&n=='for')R('interin',i+1,i+1,'in');
      if((w=='very'||w=='so'||w=='really')&&_m(r'^(boring|exciting|tiring)$', n)&&(p=='am'&&l(i-2)=='i'||p=="i'm"))R('intd',i+1,i+1,<String, String?>{'boring':'bored','exciting':'excited','tiring':'tired'}[n]);
      if(_m(r"^(i'm|am|is|are)$", w)&&n=='interesting'&&n2=='in')R('intd',i+1,i+1,'interested'); if((w=="i'm"||w=='am'&&p=='i')&&_m(r'^(boring|exciting|tiring)$', n)&&(i+2>=b||_m(r'^(about|to|because|of|and)$', n2)))R('intd',i+1,i+1,<String, String?>{'boring':'bored','exciting':'excited','tiring':'tired'}[n]);
      if(_m(r'^(go|goes|went|going|come|came|coming)$', w)&&n=='to'&&_m(r'^(home|there|here)$', n2))add('tohome',tk[i+1].s,tk[i+2].e,T(i+2)); if(_m(r'^(go|went|going)$', w)&&n=='in'&&(_m(r'^(school|work|london|duhok|germany)$', n2)||n2=='the'&&_m(r'^(park|cinema|city|centre|center|restaurant|supermarket|shop|market|beach|zoo|doctor)$', l(i+3))))R('goto',i+1,i+1,'to');
      if(_m(r'^(arrive|arrived|arriving)$', w)&&n=='to')R('arrive',i+1,i+1,_m(r'^(the|my|school|work)$', n2)?'at':'in');
      if(w=='there'&&(n=='is'||n=="'s")&&(i+2<tk.length&&tk[i+2].n&&T(i+2)!='1'||_m(r'^(two|three|four|five|six|many|some|lots)$', n2)&&!MASS.has(l(i+3))&&(n2!='some'||_m(r's$', l(i+3)))))R('are',i+1,i+1,'are');
       if(w=='how'&&_m(r'^(is|are)$', n)&&n2=='you'&&n=='is')R('be',i+1,i+1,'are',false,['you','are']);
      // yesterday I go
      if(BASE.has(w)&&PRO.has(p)&&!PST.has(w)&&!NOUN.has(w)&&!_m(r'^(can|will|have)$', w)){final Z=L.slice(a,b);if((Z.contains('yesterday')||_m(r'last (week|month|year|night|summer|weekend|monday|saturday|sunday)', Z.join(' '))||Z.contains('ago'))&&!Z.any((q)=>_m(r"^(did|didn't|will|because|when|if|now|today|hope|every)$", q))&&!askBefore(i-1)&&!_m(r'^(think|hope|know|want|remember)$', w))R('past',i,i,ed(w),false,[w,ed(w)]);}
    }
    {final k=_m(r'^(my|your|his|her|our|their|the|this)$', l(a))&&NOUN.has(l(a+1))?a+2:-1;if(k>0&&k<b){final j=_m(r'^(always|often|never|usually|sometimes|also|really|still)$', l(k))?k+1:k,v=l(j),nm=T(a)+' '+T(a+1);final f=v=='have'?'has':v=='are'?'is':v=="don't"?"doesn't":BASE.has(v)&&!NOUN.has(v)&&!PST.has(v)&&!_m(r'^(work|call|play|help|visit|plan|phone|order|offer|shop|use)$', v)?s3(v):v=='work'&&_m(r'^(in|as|at|for|with)$', l(j+1))?'works':null;if(f!=null)R('s3',j,j,f,false,[nm,v,f]);}}
    {var k=-1;final w=l(a);if(_m(r'^(what|where|when|why|how)$', w)){k=a+1;if(_m(r'^(time|day|often|long|much|kind)$', l(k)))k++;}if(k>0&&PRO.has(l(k))&&(BASE.has(l(k+1))&&l(k+1)!='be'||S3.has(l(k+1))&&!_m(r'^(is|has)$', l(k+1)))&&(end=='?'||b-a<=6)&&!L.slice(a,b).contains(',')){final p3=SG.has(l(k)),v=BASE.has(l(k+1))?l(k+1):S3[l(k+1)]!;add('askdo',tk[k].s,tk[k+1].e,(p3?'does ':'do ')+l(k)+' '+v,false,[T(k),p3?'does':'do']);}}
    // question
    final f=l(a),s=l(a+1);final q=(_m(r'^(what|where|when|who|why|how|which)$', f)&&(_m(r'^(is|are|do|does|did|can|will|would|was|were|about|many|much|long|old|time|far)$', s)))||(_m(r'^(do|does|did|can|could|would|will|are|is|have|has|shall|should)$', f)&&PRO.has(s));
    if(q&&end!='?'&&end!=':'&&!(end=='!')){final z=tk[b-1];if(z.t!=':'&&z.t!=','){if(end=='.')add('qm',z.e,z.e+1,'?');else add('qm',z.s,z.e,z.t+'?');}}
    else if((end==''||end=='\n')&&b-a>=3&&!_m(r'[:,]', tk[b-1].t)&&L.slice(a,b).any((x)=>BASE.has(x)||_m(r"^(is|am|are|was|were|has|had|will|can|i'm)$", x)||PST.has(x)))add('dot',tk[b-1].s,tk[b-1].e,tk[b-1].t+'.',true);
  }
  out.sort((p,q)=>p.s-q.s);
  return out;
}
}
