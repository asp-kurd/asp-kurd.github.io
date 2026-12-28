exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── بەرلین: بورجا تەلەفزیۆنێ، دۆما بەرلینێ، سپرێ
CON=mat('con',(.62,.62,.60),.6,.12,2,.08); STEEL=mat('steel',(.62,.65,.70),.22,.1,8,.08,metal=.9); STR=mat('str',(.62,.52,.38),.9,.6,4,.25); STR2=mat('str2',(.72,.63,.48),.9,.5,4,.2); 
def tvt():
    H_=68; lathe([(0,3.4,0),(1.5,2.7,0),(5,1.75,0),(12,1.32,0),(25,1.05,0),(40,.86,0),(H_-24.5,.80,0)],48,m=CON)
    # تەپا فەزایی
    c=46; r=3.3; pr=[]
    lathe([(c+r*math.sin(-math.pi/2+math.pi*i/40),r*math.cos(-math.pi/2+math.pi*i/40)+.01,0) for i in range(41)],72,m=STEEL)
    for j in range(-6,9):   # پانێلێن هەرەمی
        a=j*math.pi/20
        for k in range(44): 
            t=2*math.pi*(k+(j%2)*.5)/44; R_=r*math.cos(a); x,y,z=R_*math.cos(t),R_*math.sin(t),c+r*math.sin(a); n_=Vector((x,y,z-c)).normalized(); u=Vector((-math.sin(t),math.cos(t),0)); w=n_.cross(u); s=.225*math.cos(a)**.5+.02; p=Vector((x,y,z)); q=[p+u*s,p+w*s,p-u*s,p-w*s,p+n_*.14]; PV.extend(tuple(v) for v in q); k0=len(PV)-5; PF.extend([(k0,k0+1,k0+4),(k0+1,k0+2,k0+4),(k0+2,k0+3,k0+4),(k0+3,k0,k0+4)])
    obj('pn',PV,PF,STEEL)
    lathe([(c-.62,r+.10,0),(c-.05,r+.16,0)],72,m=GLS); lathe([(c-1.15,r+.02,0),(c-.75,r+.08,0)],72,m=GLS); lathe([(c-.04,r+.2,0),(c+.05,r+.2,0)],72,m=STEEL); lathe([(c-.74,r+.16,0),(c-.63,r+.16,0)],72,m=STEEL)
    lathe([(c+r-.1,1.0,0),(c+r+.9,.95,0),(c+r+1.0,1.25,0),(c+r+1.5,1.25,0),(c+r+1.6,.7,0),(c+r+3.6,.62,0)],32,m=CON)
    z=c+r+3.6; n=9; 
    for i in range(n): h=(H_+0-z)/n; lathe([(z+i*h,.46*(1-i/(n+2)),0),(z+(i+1)*h,.46*(1-(i+1)/(n+2)),0)],20,m=RED if i%2==0 else WHT)
    lathe([(H_,.07,0),(H_+3.2,.03,0)],8,m=STEEL)
    for i in range(5): lathe([(z+1.2+i*2.3,.75,0),(z+1.3+i*2.3,.75,0)],20,m=STEEL)
PV=[];PF=[]
place(tvt,(47,70,2),0,1.2)
# ── دۆما بەرلینێ
def dome(cx,cy,z,r,m=COPPER,lan=True,rib=16):
    P=[(z+r*1.12*math.sin(i*math.pi/2/24),r*math.cos(i*math.pi/2/24)+.02,0) for i in range(24)]; lathe(P,64,m=m,at=(cx,cy,0))
    for k in range(rib):
        a=2*math.pi*k/rib; V=[];F=[]
        for i,(zz,q,_) in enumerate(P): 
            for s in(-1,1): V.append((cx+(q+.10*r/5)*math.cos(a)-s*.035*r*math.sin(a),cy+(q+.10*r/5)*math.sin(a)+s*.035*r*math.cos(a),zz))
        F=[(2*i,2*i+1,2*i+3,2*i+2) for i in range(23)]; obj('ri',V,F,m)
    if lan:
        t=z+r*1.1; lathe([(t,r*.28,0),(t+r*.1,r*.3,0),(t+r*.12,r*.2,0),(t+r*.42,r*.2,0),(t+r*.45,r*.28,0),(t+r*.5,r*.26,0),(t+r*.62,r*.16,0),(t+r*.78,r*.03,0)],24,m=m,at=(cx,cy,0)); lathe([(t+r*.78,.12*r/5,0),(t+r*.84,.2*r/5,0),(t+r*.9,.05,0)],12,m=GOLD,at=(cx,cy,0)); boxes([(cx-.05*r/5,cx+.05*r/5,cy-.05,cy+.05,t+r*.88,t+r*1.15),(cx-.22*r/5,cx+.22*r/5,cy-.05,cy+.05,t+r*1.02,t+r*1.06)],GOLD)
def drum(cx,cy,z0,z1,r,n,m=STR):
    lathe([(z0,r*1.06,0),(z0+.4,r*1.06,0),(z0+.45,r,0),(z1-.6,r,0),(z1-.55,r*1.07,0),(z1,r*1.1,0)],64,m=m,at=(cx,cy,0))
    for k in range(n):
        def f(): arch(0,-r-.05,z0+.9,2*math.pi*r/n*.42,(z1-z0)*.42,.2,GLS,8); boxes([(-math.pi*r/n-.0*r-.13,-math.pi*r/n+.13,-r-.22,-r+.3,z0+.4,z1-.5)],STR2)
        place(f,(cx,cy,0),2*math.pi*k/n)
def bd():
    W_=19
    box(-W_,W_,0,26,0,13,STR); box(-W_-.5,W_+.5,-.5,26.5,12.6,13.6,STR2); box(-W_-.4,W_+.4,-.4,26.4,0,1.4,STR2); box(-W_-.25,W_+.25,-.25,26.2,6.2,6.6,STR2)
    bal=[]
    for i in range(80): x=-W_+.2+(2*W_-.4)*i/79; bal.append((x-.1,x+.1,-.3,-.1,13.6,14.5))
    boxes(bal+[(-W_-.4,W_+.4,-.4,0,14.5,14.75)],STR2)
    for i,x in enumerate(np.linspace(-W_+1.2,W_-1.2,17)):
        column(x-1.1,-.55,5.6,.30,6.9); column(x-1.1,-.55,4.6,.32,1.4)
        if abs(x)>5.4: arch(x,-.12,7.6,1.15,2.8,.25,GLS,8); arch(x,-.12,2.1,1.1,2.3,.25,GLS,8); boxes([(x-.8,x+.8,-.35,0,11.0,11.25),(x-.8,x+.8,-.35,0,5.4,5.6)],STR2)
    box(-5.6,5.6,-1.6,2,0,15.2,STR2); arch(0,-1.75,1.4,5.6,7.4,.4,DGL,16); arch(0,-1.7,1.2,6.6,7.6,.2,STR,16); box(-6,6,-2,2.2,15.2,16.0,STR2); obj('gb',[(-6,-2,16),(6,-2,16),(0,-2,18.6),(-6,2.2,16),(6,2.2,16),(0,2.2,18.6)],[(0,1,2),(5,4,3),(0,2,5,3),(1,4,5,2)],STR2)
    for x in(-4.4,4.4): column(x,-2.1,9.6,.52,1.2)
    for s in(-1,1):
        x=s*(W_-3.4); box(x-3.5,x+3.5,-.6,6.4,13.6,16.2,STR2); drum(x,2.9,16.2,20.2,2.7,8); dome(x,2.9,20.2,2.75)
        for q in(-3,3): pin(x+q,-.2,16.2,2.4,.3,STR2)
    box(-10.5,10.5,2.5,23.5,13.6,16.4,STR2); drum(0,13,16.4,24.2,9.2,18); dome(0,13,24.2,9.3,rib=24)
    for k in range(18): a=2*math.pi*(k+.5)/18; pin(9.7*math.cos(a),13+9.7*math.sin(a),24.1,1.9,.26,STR2)
place(bd,(-3.5,-6,2.2),math.radians(4),.98)
# ── دەوروبەر
box(-300,300,-24,200,-3,1.9,BLDG,.1); box(-300,300,-24.5,-23.6,1.9,2.8,STR2,.06)
for i in range(0,190): 
    pass
QC=[mat(f'q{i}',c,.9,.25,3,.12) for i,c in enumerate(((.66,.58,.46),(.72,.66,.56),(.56,.50,.44),(.70,.52,.38)))]
def block(x0,x1,y0,h,m,fl,n):
    box(x0,x1,y0,y0+18,0,h,m); box(x0-.3,x1+.3,y0-.3,y0+18,h,h+.5,STR2); w=(x1-x0)/n; g=[];s=[]
    for j in range(fl):
        for i in range(n): c=x0+w*(i+.5); z=3+(h-3.4)*j/fl; g.append((c-w*.22,c+w*.22,y0-.05,y0+.1,z,z+(h-3)/fl*.58)); s+=[(c-w*.3,c+w*.3,y0-.18,y0,z-.18,z),(c-w*.28,c+w*.28,y0-.15,y0,z+(h-3)/fl*.58,z+(h-3)/fl*.58+.2)]
    boxes([q for q in g if R.random()>.12],GLS); boxes([q for q in g if R.random()<.10],LIT); boxes(s,STR2); obj('mr',[(x0,y0,h+.5),(x1,y0,h+.5),(x1-1.6,y0+3,h+4),(x0+1.6,y0+3,h+4),(x0,y0+18,h+.5),(x1,y0+18,h+.5)],[(0,1,2,3),(0,3,4),(1,5,2),(3,2,5,4)],SLATE)
for a in((-128,-96,14,15,0,4,14),(-94,-66,16,18,1,5,12),(-64,-34,14,16,2,4,13),(34,62,13,17,3,5,12),(64,98,15,15,1,4,15),(100,130,13,18,0,5,13),(132,165,15,16,2,4,14),(-165,-130,14,17,3,5,15)): block(a[0],a[1],a[2],a[3],QC[a[4]],a[5],a[6])
for i in range(16): x=-150+i*21+R.uniform(-4,4); h=R.uniform(17,26); 0 if -26<x<20 else box(x,x+R.uniform(9,15),60,72,0,h,QC[i%4])
for i,(x,h) in enumerate(((-27,8),(-34,9),(-42,8.5),(-51,9),(-60,8),(24.5,8),(31,9),(39,8.5),(47,9),(56,8.5),(65,9),(74,8.4),(84,9),(94,8.5),(-70,9),(-80,8.6))): tree(x,-13+R.uniform(-1,1),h+2,20+i%6)
for x in list(range(-75,-20,13))+list(range(26,110,13)): lamp(x,-21.5,5.4)
# پرا ب ئاسن/کەڤر ل پشت دەستێ راستێ
def bridge():
    n=60; V=[];F=[]
    for i in range(n+1):
        x=-26+52*i/n; t=min(abs((x+17.3*1)%17.33-8.66)/8.0,1); lo=.2+4.4*math.sqrt(max(0,1-t*t)); 
        for y in(-3,3): V+= [(x,y,-1 if lo<.3 else lo),(x,y,6.2)]
    for i in range(n): k=4*i; F+=[(k,k+4,k+5,k+1),(k+6,k+2,k+3,k+7),(k,k+2,k+6,k+4)]
    obj('br',V,F,STR); box(-26,26,-3.3,3.3,6.1,6.7,STR2); boxes([(-26+i*.8,-25.75+i*.8,-3.2,-3.0,6.7,7.7) for i in range(65)]+[(-26,26,-3.25,-2.95,7.7,7.95)],STR2)
    for x in(-17.3,0,17.3): box(x-.5,x+.5,-3.6,-2.6,6.6,9,STR2); pin(x,-3.1,9,2.6,.5,COPPER)
place(bridge,(66,-52,0),math.radians(62),1)
water(-170,-23.5,(.02,.12,.24))
end()
