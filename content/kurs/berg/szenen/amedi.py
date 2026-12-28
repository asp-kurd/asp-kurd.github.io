exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── ئامێدی: باژێڕێ ل سەر چیای
from mathutils import noise as mn
CLF=bpy.data.materials.new('clf'); CLF.use_nodes=True; N=CLF.node_tree.nodes; L=CLF.node_tree.links; b=next(q for q in N if q.type=='BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value=.95
ge=N.new('ShaderNodeNewGeometry'); sp=N.new('ShaderNodeSeparateXYZ'); L.new(ge.outputs['Position'],sp.inputs[0]); wv=N.new('ShaderNodeTexNoise'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(.05,.05,.9); L.new(ge.outputs['Position'],mp.inputs[0]); L.new(mp.outputs[0],wv.inputs['Vector']); wv.inputs['Scale'].default_value=1; wv.inputs['Detail'].default_value=9
cr=N.new('ShaderNodeValToRGB'); e=cr.color_ramp.elements; e[0].position=.32; e[0].color=(.30,.21,.13,1); e[1].position=.68; e[1].color=(.74,.60,.42,1); q=e.new(.5); q.color=(.55,.42,.28,1); L.new(wv.outputs[0],cr.inputs[0])
gm=N.new('ShaderNodeMix'); gm.data_type='RGBA'; sn=N.new('ShaderNodeSeparateXYZ'); L.new(ge.outputs['Normal'],sn.inputs[0]); mr=N.new('ShaderNodeMapRange'); mr.inputs[1].default_value=.55; mr.inputs[2].default_value=.8; L.new(sn.outputs[2],mr.inputs[0]); L.new(mr.outputs[0],gm.inputs[0]); L.new(cr.outputs[0],gm.inputs[6]); gm.inputs[7].default_value=(.15,.20,.055,1); L.new(gm.outputs[2],b.inputs['Base Color'])
n2=N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value=1.6; n2.inputs['Detail'].default_value=9; L.new(ge.outputs['Position'],n2.inputs['Vector']); bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=.8; bp.inputs['Distance'].default_value=.35; L.new(n2.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
CX,CY,RX,RY=16,75,86,44; Ht=46
def edge(a): return 1+.05*math.sin(3*a+1)+.035*math.sin(7*a)+.02*math.sin(13*a+2)
nA=900; prof=[(1.62,0),(1.48,4),(1.36,9),(1.26,14.5),(1.17,20),(1.10,24.5),(1.055,27),(1.045,30),(1.03,31),(1.028,35),(1.01,36.5),(1.012,41),(1.0,43),(1.0,Ht),(.97,Ht+.4),(.6,Ht+1.2),(0.01,Ht+1.6)]
P2=[]
for (a0,z0),(a1,z1) in zip(prof,prof[1:]):
    k=max(1,int(abs(z1-z0)/.8)+(1 if abs(a1-a0)<.2 else 5))
    for q in range(k): t=q/k; P2.append((a0+(a1-a0)*t,z0+(z1-z0)*t))
P2.append(prof[-1]); V=[];F=[]
for f_,z in P2:
    for i in range(nA):
        a=2*math.pi*i/nA; r=f_*edge(a); x,y=CX+RX*r*math.cos(a),CY+RY*r*math.sin(a); st=1 if 26<z<Ht-.5 else .55 if z<=26 else 0
        d=(mn.noise(Vector((x*.16,y*.16,z*.03)))*2.6+mn.noise(Vector((x*.5,y*.5,z*.09)))*1.1+abs(mn.noise(Vector((x*.09,y*.09,3))))*-3.2)*st; V.append((x+d*math.cos(a),y+d*math.sin(a),z+(mn.noise(Vector((x*.08,y*.08,z*.1)))*1.8 if z<26 else 0)))
for j in range(len(P2)-1):
    for i in range(nA): F.append((j*nA+i,j*nA+(i+1)%nA,(j+1)*nA+(i+1)%nA,(j+1)*nA+i))
obj('mesa',V,F,CLF,True)
HM=[mat(f'h{i}',c,.9,.3,4,.12) for i,c in enumerate(((.80,.72,.58),(.72,.58,.42),(.86,.82,.74),(.66,.52,.38),(.78,.64,.50),(.60,.62,.60)))]
def hh(x,y,w,d,h,m,rot):
    def f():
        box(-w/2,w/2,-d/2,d/2,-1.5,h,m,.04); g=[];fr=[]; n=max(1,int(w/1.9)); fl=max(1,int(h/2.7))
        for j in range(fl):
            for i in range(n):
                c=-w/2+w*(i+.5)/n; z=.9+j*2.7
                if z+1.4<h: g.append((c-.38,c+.38,-d/2-.05,-d/2+.1,z,z+1.35)); fr+=[(c-.5,c+.5,-d/2-.12,-d/2,z-.12,z),(c-.5,c+.5,-d/2-.1,-d/2,z+1.35,z+1.47)]
        boxes([q for q in g if R.random()>.2],GLS); boxes([q for q in g if R.random()<.14],LIT); boxes(fr,WHT); boxes([(-w/2-.15,w/2+.15,-d/2-.15,d/2+.15,h,h+.22),(-w/2,w/2,-d/2,-d/2+.15,h+.2,h+.75),(-w/2,-w/2+.15,-d/2,d/2,h+.2,h+.75),(w/2-.15,w/2,-d/2,d/2,h+.2,h+.75)],m)
        if R.random()<.45: lathe([(h+.2,.55,0),(h+1.5,.55,0),(h+1.6,.1,0)],14,m=WHT,at=(R.uniform(-w/4,w/4),0,0))
    place(f,(x,y,Ht+.6),rot,1)
k=0
for ring,(rr,n,h0,h1) in enumerate(((.94,64,4.5,8),(.86,54,6,10),(.76,46,7,12),(.65,36,8,13))):
    for i in range(n):
        a=math.pi+math.pi*(i+.5)/n+R.uniform(-.01,.01); r=rr*edge(a); x,y=CX+RX*r*math.cos(a),CY+RY*r*math.sin(a)
        if abs(x-(-2))<4.5 and ring in(1,2): continue
        hh(x,y,R.uniform(4.6,7.2),R.uniform(4,6),R.uniform(h0,h1),HM[k%6],R.uniform(-.12,.12)+(a-1.5*math.pi)*.55); k+=1
        if R.random()<.16: tree(x+3,y-2.6,R.uniform(4,7),20+k%6)
# منارا مەزن یا ئامێدیێ
def minar():
    ST=mat('mn',(.78,.63,.44),.9,.7,5,.2); lathe([(0,2.5,0),(3.2,2.5,0),(3.3,2.75,0),(3.8,2.75,0),(4.4,2.05,0),(24,1.62,0),(24.2,2.1,0),(24.6,2.5,0),(25.3,2.5,0),(25.31,2.3,0),(26.2,2.3,0),(26.21,1.35,0),(25.4,1.3,0),(31.4,1.2,0),(31.6,1.5,0),(32,1.5,0),(33.0,1.25,0),(34.2,.8,0),(35.2,.15,0),(37,.05,0)],36,m=ST)
    for z in np.arange(6,23.5,2.6): lathe([(z,2.1-.018*z,0),(z+.22,2.12-.018*z,0)],36,m=ST)
    for i in range(8): 
        a=i*math.pi/4; place(lambda:arch(0,-1.36,27,.55,2.2,.2,BLK,10,1.2),(0,0,0),a)
place(minar,(-2,CY-RY*.84,Ht+.5),0,.82)
# رێکا پێچ‌پێچ + دەرگەه
# ── گەلی: ئەرد، دار، رووبارەک
n1,n2=340,260; gx=np.linspace(-240,240,n1); gy=np.linspace(-130,330,n2); G,Yg=np.meshgrid(gx,gy); Nz=fbm(512,3.0,12); q=Nz[(np.arange(n2)[:,None]*1)%512,(np.arange(n1)[None])%512]
Zt=q*3.2+np.clip((np.abs(G-5)-30)/14,0,9)*1.1+np.clip((Yg+25)/40,0,2)*2-1.5-np.exp(-((G-20-14*np.sin(Yg/26))/7)**2)*3.4*(Yg<20)
SO=mat('soil',(.21,.25,.07),.95,.9,3,.35)
obj('erd',[tuple(p) for p in np.stack([G,Yg,Zt],-1).reshape(-1,3)],[(j*n1+i,j*n1+i+1,(j+1)*n1+i+1,(j+1)*n1+i) for j in range(n2-1) for i in range(n1-1)],SO,True)
hg=lambda x,y:float(Zt[int(np.clip(np.searchsorted(gy,y),0,n2-1)),int(np.clip(np.searchsorted(gx,x),0,n1-1))])
water(-130,30,(.02,.16,.20),-1.9,240,.4)
src=[]
def base(h,s):
    n0=set(col.objects); tree(0,0,h,s); bpy.context.view_layer.update(); return [o for o in col.objects if o not in n0]
B_=[base(10,20+i) for i in range(6)]
def pine():
    n0=set(col.objects); lathe([(0,.28,0),(9,.08,0)],8,m=BARK); V=[];F=[]
    for q in range(2600):
        t=R.random()**.8; z=1.6+t*9.2; r=(1-t)*2.3*(.75+.25*math.sin(z*5))*R.uniform(.35,1); a=R.uniform(0,6.283); p=Vector((r*math.cos(a),r*math.sin(a),z-r*.35)); d=Vector((math.cos(a),math.sin(a),-.35))*R.uniform(.25,.5); s=Vector((-math.sin(a),math.cos(a),0))*.07; k=len(V); V+=[p-s,p+s,p+d]; F.append((k,k+1,k+2))
    obj('pn',V,F,PN); return [o for o in col.objects if o not in n0]
PN=mat('pine',(.045,.11,.035),.7,0,2,.3); B2=[pine() for _ in range(3)]
def inst(g,x,y,z,s):
    M_=Matrix.Translation((x,y,z))@Matrix.Rotation(R.uniform(0,6.28),4,'Z')@Matrix.Scale(s,4)
    for o in g: c=o.copy(); col.objects.link(c); c.matrix_world=M_
for _ in range(2100):
    x=R.uniform(-150,190); y=R.uniform(-70,60); 
    ex=((x-CX)/RX)**2+((y-CY)/RY)**2
    if ex<1.95: continue
    if abs(x-20-14*math.sin(y/26))<7.5: continue
    if y<-40 and -40<x<32 and R.random()<.75: continue
    g=R.choice(B2) if R.random()<.45 else R.choice(B_); inst(g,x,y,hg(x,y)-.2,R.uniform(.45,.95))
for _ in range(520):   # دارێن ل سەر لێڤێن چیای
    a=R.uniform(math.pi*1.0,math.pi*2); f_=R.uniform(1.08,1.5); r=f_*edge(a); x,y=CX+RX*r*math.cos(a),CY+RY*r*math.sin(a); z=np.interp(f_,[1.045,1.10,1.17,1.26,1.36,1.48,1.62],[29,24.5,20,14.5,9,4,0]); inst(R.choice(B2+B_),x,y,z-.6,R.uniform(.25,.6))
for g in B_+B2:
    for o in g: o.matrix_world=Matrix.Translation((0,0,-500))
P=[]
for _ in range(700): y=R.uniform(-125,15); s=R.choice((-1,1)); x=20+14*math.sin(y/26)+s*(6+abs(R.gauss(0,1.7))); w=abs(R.gauss(0,.5))+.2; P.append((x,y,hg(x,y)+.1,w))
rocks(P,ROCK)
mtn(330,745,190,31,mm('m1',(.12,.16,.05),(.36,.31,.23),240)); mtn(520,745,215,58,mm("m2",(.20,.22,.12),(.42,.39,.35),330))
end()
