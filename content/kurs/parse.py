import os as _o; HERE=_o.path.dirname(_o.path.abspath(__file__))+'/'; REPO=_o.path.abspath(HERE+'../..')+'/'
import re,glob,random,json,cfg
if cfg.EN: from en_laut import laut
else: from lautschrift import laut
G0=50   # 📖 شرۆڤەیێن رێزمانێ: ژمارا ناڤخۆیی ٥١، ٥٢ … (د QR ـێ دا ژی: ?b=51)
GF=HERE+f'gram/{cfg.LANG}_{cfg.LEVEL.lower()}.txt'
def gram():
    if not _o.path.exists(GF): return []
    X=load([GF])
    for i,g in enumerate(X,1): assert g['n']==i,(i,g['ku']); g['n']=G0+i; g['gram']=i
    assert [g['after'] for g in X]==sorted(g['after'] for g in X)
    return X
def load(files=None):
    L=[];cur=None;mode=None
    for f in files or sorted(glob.glob(cfg.SRC+'*.txt')):
        for no,l in enumerate(open(f),1):
            l=cfg.pick(l.rstrip('\n')); w=f'{f[-6:]}:{no}'
            if not l.strip(): mode=None; continue
            sp=lambda s:[x.strip() for x in s.split('|')]
            if l[0]==' ':
                if mode is None: raise SystemExit('indent '+w)
                b=cur['blocks'][-1]
                if mode=='t': b['rows'].append([x.strip() for x in l.split(';')])
                elif mode=='d':
                    a,k=sp(l); m=re.match(r'([^:]+): (.+)',a); b['lines'].append([m[1].strip(),m[2],k])
                continue
            k,_,r=l.partition(' '); r=r.strip(); mode=None
            if k=='#':
                a=sp(r); n,de,ku,pose=a[:4]; cur=dict(n=int(n),de=de,ku=ku,pose=pose,blocks=[],ex=[],goal=[]); L.append(cur)
                if len(a)>4: cur['after']=int(a[4])
            elif k=='ref': cur['blocks'].append(dict(k='ref',n=G0+int(r)))
            elif k=='tea': cur['blocks'].append(dict(k='tea',text=r))
            elif k=='st': cur['blocks'].append(dict(k='st',items=[x.strip() for x in r.split('؛')]))
            elif k=='+':
                a=sp(r); assert len(a)==4,w; last=cur['blocks'][-1]
                if last['k']!='pm': last=dict(k='pm',items=[]); cur['blocks'].append(last)
                last['items'].append(a)
            elif k=='cs':
                a,ku=r.rsplit(' = ',1); ps=[x.split(':',1) for x in a.split('|')]; assert all(len(x)==2 and x[0] in 'NADVX' for x in ps),w; last=cur['blocks'][-1]
                if last['k']!='cs': last=dict(k='cs',items=[]); cur['blocks'].append(last)
                last['items'].append([ps,ku])
            elif k=='>': cur['goal']=[x.strip() for x in r.split('؛')]
            elif k=='==': ku,de=sp(r); cur['blocks'].append(dict(k='h',ku=ku,de=de))
            elif k=='w':
                de,ku,p=sp(r); last=cur['blocks'][-1]
                if last['k']!='w': last=dict(k='w',items=[]); cur['blocks'].append(last)
                last['items'].append([de,ku,p])
            elif k in('s','7'):
                a=sp(r); last=cur['blocks'][-1]; kk='s' if k=='s' else 'v7'
                if last['k']!=kk: last=dict(k=kk,items=[]); cur['blocks'].append(last)
                last['items'].append(a)
            elif k=='t': cur['blocks'].append(dict(k='t',head=[x.strip() for x in r.split(';')],rows=[])); mode='t'
            elif k=='d': cur['blocks'].append(dict(k='d',lines=[])); mode='d'
            elif k in('p','r','!','i'): cur['blocks'].append(dict(k={'p':'p','r':'r','!':'warn','i':'info'}[k],text=r))
            elif k=='b':
                a,ku=r.rsplit(' = ',1); cur['blocks'].append(dict(k='b',parts=a.split('|'),ku=ku))
            elif k=='z': de,ku=sp(r); cur['blocks'].append(dict(k='z',de=de,ku='' if ku=='-' else ku))
            elif k=='n':
                it=[]
                for x in r.split(';'): a=x.split(); it.append([a[0],a[1],' '.join(a[2:])])
                cur['blocks'].append(dict(k='n',items=it))
            elif k=='abc': cur['blocks'].append(dict(k='abc',items=[re.match(r' ?(.+?):(.+?):(.+?):(.+?):(.+)',x).groups() for x in r.split(';')]))
            elif k=='col': cur['blocks'].append(dict(k='col',items=[x.strip().split(':') for x in r.split(';')]))
            elif k=='clk':
                it=[]
                for x in r.split(';'):
                    m=re.match(r'\s*(\d+:\d+) (.+?)=(.+)',x); it.append(list(m.groups()))
                cur['blocks'].append(dict(k='clk',items=it))
            elif k=='art': cur['blocks'].append(dict(k='art',items=[[*x.split(':')[:2],[y.split('=') for y in x.split(':')[2].split(',')]] for x in r.split('|')]))
            elif k=='rev': cur['blocks'].append(dict(k='rev',items=[x.strip().split(' ',1) for x in r.split(';')]))
            elif k=='mail':
                a,ku=r.rsplit(' | ',1); to,bt,body=a.split('|'); cur['blocks'].append(dict(k='mail',to=to,sub=bt,body=body.split('#'),ku=ku))
            elif k=='sign': cur['blocks'].append(dict(k='sign',lines=r.split('|')))
            elif k=='h': 
                last=cur['blocks'][-1]
                if last['k']!='listen': last=dict(k='listen',items=[]); cur['blocks'].append(last)
                last['items'].append(r)
            elif k=='wr': q,a=r.split(' = ',1); ex=dict(t='wr',q=q,a=a.split('#')); (cur['blocks'] if cur['n']==40 else cur['ex']).append(ex if cur['n']!=40 else dict(k='ex',ex=ex))
            elif k=='x':
                t,_,q=r.partition(' '); e=dict(t=t)
                if t=='gap': a,b=q.rsplit(' = ',1); e.update(q=a,a=b); assert '___' in a,w
                elif t=='sel':
                    p=sp(q); op=p[1:]; ok=[i for i,x in enumerate(op) if x.startswith('*')]; assert len(ok)==1,(w,q); e.update(q=p[0],o=[x.lstrip('*') for x in op],a=ok[0])
                elif t=='ord':
                    m=q.rsplit(' | ',1); toks=m[0].split('|'); e.update(tok=toks,ku=m[1])
                elif t=='de': a,b=q.rsplit(' = ',1); e.update(q=a,a=[x.strip() for x in b.split(' / ')])
                elif t=='match': e.update(pairs=[[y.strip() for y in x.split('=')] for x in q.split(';')])
                else: raise SystemExit('ex '+w)
                if cur['n']==40: cur['blocks'].append(dict(k='ex',ex=e))
                else: cur['ex'].append(e)
            else: raise SystemExit(f'?? {w} {l[:60]}')
    return L
if __name__=='__main__':
    L=load(); print(len(L),[l['n'] for l in L]==list(range(1,41)))
    for l in L:
        for b in l['blocks']:
            if b['k']=='t':
                for r in b['rows']:
                    if len(r)!=len(b['head']): print('cols',l['n'],b['head'],r)
    print('ex',sum(len(l['ex']) for l in L),'words',sum(len(b['items']) for l in L for b in l['blocks'] if b['k']=='w'),'sent',sum(len(b['items']) for l in L for b in l['blocks'] if b['k']=='s'))
    import os; V=REPO+'assets/img/'
    for l in L:
        for b in l['blocks']:
            its=[x[2] for x in b['items']] if b['k']=='w' else ([x[4] for x in b['items']] if b['k']=='abc' else [])
            for p in its:
                if p=='-': continue
                t,n=p.split(':',1); f=V+('vocab/'+n if t=='v' else 'emoji/'+'-'.join('%x'%ord(c) for c in n if ord(c)!=0xfe0f))+'.webp'
                if not os.path.exists(f): print('noimg',l['n'],p,'%s'%f[-20:],end='; ')
