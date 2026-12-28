exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── Tower Bridge
TB=mat('tb',(.60,.54,.43),.88,.55,5,.18); TB2=mat('tb2',(.74,.68,.56),.85,.4,5,.12); BLU=mat('blu',(.03,.22,.42),.35,.05,4,.08); LBL=mat('lbl',(.35,.62,.78),.35,.05,4,.05); 
CY=[]
def cyl(a,b,r,L=None): (CY if L is None else L).append((Vector(a),Vector(b),r))
def flush(L,m,n=6):
    V=[];F=[]
    for a,b,r in L:
        d=(b-a)
        if d.length<1e-5: continue
        d.normalize(); u=d.orthogonal().normalized(); w=d.cross(u); k=len(V)
        for p in(a,b):
            for i in range(n): t=2*math.pi*(i+.5)/n; V.append(p+(u*math.cos(t)+w*math.sin(t))*r)
        F+=[(k+i,k+(i+1)%n,k+n+(i+1)%n,k+n+i) for i in range(n)]
    L.clear(); obj('cy',V,F,m)
def pyr(cx,cy,z0,z1,a0,a1,m,b0=None,b1=None):
    b0=b0 or a0; b1=b1 if b1 is not None else a1; obj('p',[(cx+sx*a,cy+sy*b,z) for z,a,b in((z0,a0,b0),(z1,a1,b1)) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],m)
DZ=8.6   # بلنداهیا رێکێ
def tower(cx):
    a,b=5.4,6.6; T=43
    # پایە
    o=obj('pier',[(cx-7.2,-8,z) for z in(-3,DZ-2)]+[(cx+7.2,-8,z) for z in(-3,DZ-2)]+[(cx+7.2,8,z) for z in(-3,DZ-2)]+[(cx-7.2,8,z) for z in(-3,DZ-2)]+[(cx,-14.5,z) for z in(-3,DZ-2)]+[(cx,14.5,z) for z in(-3,DZ-2)],[(0,8,9,1),(8,2,3,9),(2,4,5,3),(4,10,11,5),(10,6,7,11),(6,0,1,7),(1,9,3,5,11,7)],TB); box(cx-7.5,cx+7.5,-8.3,8.3,DZ-2.2,DZ-1.4,TB2)
    # لاقێن دەروازەیێ و لەش
    for sx in(-1,1):
        for sy in(-1,1): box(cx+sx*a-1.5,cx+sx*a+1.5,sy*b-1.5,sy*b+1.5,DZ-2,T+1,TB2); 
    box(cx-a,cx+a,-b,b,DZ+8.5,T,TB); box(cx-a,cx+a,-b,-b+.8,DZ-2,DZ+8.6,TB); box(cx-a,cx+a,b-.8,b,DZ-2,DZ+8.6,TB)
    for k in range(4):
        w,dpt=(a,b) if k%2==0 else (b,a)
        def f():
            arch(0,-dpt-.12,DZ-1.4 if k%2==0 else DZ,w*1.05,5.2,.3,DGL if k%2 else GLS,16,1.35)
            for z,h in((DZ+10.2,4.4),(DZ+17.4,4.6),(DZ+25,5.2)):
                for u in(-w*.42,0,w*.42): arch(u,-dpt-.1,z,w*.27,h*.66,.2,GLS,10,1.5); boxes([(u-.05,u+.05,-dpt-.17,-dpt,z,z+h*.8),(u-w*.18,u+w*.18,-dpt-.25,-dpt,z-.3,z-.05),(u-w*.18,u-w*.145,-dpt-.2,-dpt,z,z+h*.75),(u+w*.145,u+w*.18,-dpt-.2,-dpt,z,z+h*.75)],TB2)
                boxes([(-w,w,-dpt-.4,-dpt,z-1.5,z-1.0),(-w,w,-dpt-.28,-dpt,z+h+.9,z+h+1.15)],TB2,.03)
            boxes([(-w,w,-dpt-.6,-dpt,T-1.2,T)]+[(-w+i*.9,-w+i*.9+.5,-dpt-.6,-dpt-.2,T,T+1.1) for i in range(int(2*w/.9))],TB2,.03)
            # گەبڵ
            obj('gb',[(-2.4,-dpt-.35,T),(2.4,-dpt-.35,T),(0,-dpt-.35,T+6.2),(-2.4,-dpt+3.4,T),(2.4,-dpt+3.4,T),(0,-dpt+3.4,T+6.2)],[(0,1,2),(5,4,3),(0,2,5,3),(1,4,5,2)],TB2); arch(0,-dpt-.5,T+.6,1.5,2.2,.2,GLS,10,1.5); pin(0,-dpt,T+5.9,2.4,.22,TB2)
        place(f,(cx,0,0),k*math.pi/2)
    for sx in(-1,1):
        for sy in(-1,1):
            x,y=cx+sx*(a+.15),sy*(b+.15); lathe([(DZ-2,1.75,0),(T+1,1.75,0),(T+1.2,2.0,0),(T+1.8,2.0,0),(T+2,1.6,0),(T+7.2,1.55,0),(T+7.5,1.95,0),(T+8,1.95,0),(T+15.2,.1,0)],8,m=TB2,at=(x,y,0),smooth=False); lathe([(T+15,.12,0),(T+15.5,.3,0),(T+16,.12,0),(T+17.6,.03,0)],8,m=GOLD,at=(x,y,0))
            for k in range(8): t=k*math.pi/4+math.pi/8; box(x+1.55*math.cos(t)-.28,x+1.55*math.cos(t)+.28,y+1.55*math.sin(t)-.28,y+1.55*math.sin(t)+.28,T+3,T+6.4,GLS,0)
            for z in(DZ+8.2,DZ+15.6,DZ+23.2): lathe([(z,1.75,0),(z+.1,1.98,0),(z+.6,1.98,0),(z+.7,1.75,0)],8,m=TB2,at=(x,y,0),smooth=False)
    pyr(cx,0,T+.5,T+15,a-.4,1.0,SLATE,b-.4,1.4); box(cx-1.3,cx+1.3,-1.7,1.7,T+15,T+15.5,TB2); box(cx-.9,cx+.9,-1.2,1.2,T+15.5,T+17.4,TB2); pyr(cx,0,T+17.4,T+22,1.1,.08,SLATE,1.4,.08); lathe([(T+21.6,.12,0),(T+22.4,.35,0),(T+22.8,.1,0),(T+25,.03,0)],10,m=GOLD,at=(cx,0,0))
S=19.6; tower(-S); tower(S)
# رێکێن سەری
for y in(-3.6,3.6):
    box(-S+5,S-5,y-1.3,y+1.3,DZ+25.6,DZ+26.2,BLU); box(-S+5,S-5,y-1.3,y+1.3,DZ+30.2,DZ+30.8,BLU); n=16; L1=[];
    for i in range(n):
        x0,x1=-S+5+(2*S-10)*i/n,-S+5+(2*S-10)*(i+1)/n
        for yy in(y-1.32,): cyl((x0,yy,DZ+26.2),(x1,yy,DZ+30.2),.12,L1); cyl((x1,yy,DZ+26.2),(x0,yy,DZ+30.2),.12,L1); cyl((x0,yy,DZ+26.2),(x0,yy,DZ+30.2),.16,L1)
    flush(L1,WHT); box(-S+5,S-5,y-1.2,y+1.2,DZ+26.2,DZ+30.2,GLS,0)
box(-1.6,1.6,-5.2,-4.8,DZ+26.6,DZ+30.0,GOLD); box(-1.3,1.3,-5.3,-5.1,DZ+26.9,DZ+29.7,RED)
# باسکولێن ناڤەڕاستێ (گرتی)
for s in(-1,1):
    V=[];F=[];n=20
    for i in range(n+1):
        t=i/n; x=s*(S-6.6)*(1-t); 
        for y in(-5,5): V+=[(x,y,DZ-1.0-3.4*(1-t)**2.0),(x,y,DZ+.2)]
    for i in range(n): k=4*i; F+=[(k,k+4,k+5,k+1),(k+2,k+3,k+7,k+6),(k,k+2,k+6,k+4),(k+1,k+5,k+7,k+3)]
    obj('bs',V,F,BLU)
L2=[];L3=[]
def rail(x0,x1,y,z=DZ+.2):
    n=max(1,int(abs(x1-x0)/1.5))
    for i in range(n):
        a,b=x0+(x1-x0)*i/n,x0+(x1-x0)*(i+1)/n; cyl((a,y,z),(a,y,z+1.5),.09,L3); cyl((a,y,z+.2),(b,y,z+1.35),.05,L3); cyl((b,y,z+.2),(a,y,z+1.35),.05,L3)
    cyl((x0,y,z+1.5),(x1,y,z+1.5),.1,L2); cyl((x0,y,z+.15),(x1,y,z+.15),.08,L2)
rail(-S+5,S-5,-5.1); rail(-S+5,S-5,5.1)
# هەلاویستن ل لایان
for s in(-1,1):
    X0,X1=S+6.8,S+66; 
    box(min(s*X0,s*X1),max(s*X0,s*X1),-5.2,5.2,DZ-1.1,DZ+.2,BLU); rail(s*X0,s*X1,-5.3); rail(s*X0,s*X1,5.3)
    for y in(-5.0,5.0):
        n=34; top=lambda t:DZ+1.6+27*(1-t/.72)**2 if t<.72 else DZ+1.6+13*((t-.72)/.28)**2; low=lambda t:top(t)-(3.0*math.sin(math.pi*min(1,t/.72))**.8 if t<.72 else 2.0*math.sin(math.pi*(t-.72)/.28)**.8 if t<1 else 0)
        for i in range(n):
            t0,t1=i/n,(i+1)/n; x=lambda t:s*(S+5.4+(X1-S-5.4)*t); cyl((x(t0),y,top(t0)),(x(t1),y,top(t1)),.34,L2); cyl((x(t0),y,low(t0)),(x(t1),y,low(t1)),.28,L2); cyl((x(t0),y,top(t0)),(x(t1),y,low(t1)),.12,L3); cyl((x(t1),y,top(t1)),(x(t0),y,low(t0)),.12,L3); cyl((x(t0),y,low(t0)),(x(t0),y,DZ),.09,L3)
    # بورجا لایەکی (abutment)
    x=s*(X1+4); box(x-4,x+4,-6.5,6.5,-3,DZ+15,TB); arch(x,-6.65,DZ+.2,3.4,4.6,.3,GLS,12,1.4); boxes([(x-4.3,x+4.3,-6.8,6.8,DZ+14.4,DZ+15.2),(x-4.2,x+4.2,-6.75,6.75,DZ+9,DZ+9.5)]+[(x-4.2+i*.9,x-4.2+i*.9+.5,-6.8,-6.3,DZ+15.2,DZ+16.2) for i in range(10)],TB2,.03)
    for sx in(-1,1): lathe([(-3,1.3,0),(DZ+16,1.3,0),(DZ+16.3,1.6,0),(DZ+17,1.6,0),(DZ+22,.08,0)],8,m=TB2,at=(x+sx*4,-6.5,0),smooth=False)
    pyr(x,0,DZ+15.2,DZ+21,3.8,1,SLATE,6,3); box(min(s*(X1+8),s*300),max(s*(X1+8),s*300),-6,6,-3,DZ,TB)
flush(L2,BLU); flush(L3,WHT)
# ل پشتێ: لەندەنا نوی و کەڤن
box(-400,400,95,330,-3,2.4,BLDG,.1)
GL=[mat(f'gl{i}',c,.10,.03,2,.05,metal=.55) for i,c in enumerate(((.30,.44,.55),(.38,.50,.58),(.26,.36,.48)))]
def glassy(x,y,w,h,m,ta=1.0):
    pyr(x,y,0,h,w,w*ta,m); g=[]
    for i in range(int(h/3.4)): z=i*3.4; q=w*(1-(1-ta)*z/h); g.append((x-q-.1,x+q+.1,y-q-.1,y-q+.1,z,z+.35))
    for k in range(9): u=-w+2*w*k/8; g.append((x+u-.1,x+u+.1,y-w-.12,y-w,0,h)) if ta>.9 else None
    boxes([q for q in g if q],WHT)
for x,y,w,h,m,t in((-92,190,9,34,0,1),(-68,205,8,46,1,1),(-47,185,7,30,2,1),(-112,210,10,52,2,1),(70,190,9,38,0,1),(96,210,10,56,1,1),(118,195,8,42,2,1),(142,205,10,34,0,1),(168,200,9,50,1,1),(5,215,8,40,2,1)): glassy(x,y,w,h,GL[m],t)
pyr(48,235,0,98,11,1.0,GL[1]); boxes([(48-11*(1-z/98*.91)-.12,48+11*(1-z/98*.91)+.12,235-11*(1-z/98*.91)-.12,235-11*(1-z/98*.91)+.1,z,z+.4) for z in np.arange(4,96,3.6)],WHT)
lathe([(58*math.sin(0)+z,(10.5*math.sin(math.pi*min(1,(z+14)/80))**.75)*(1 if z<44 else max(.02,(1-((z-44)/16)**2)**.5)),0) for z in np.linspace(0,60,40)],40,m=GL[2],at=(-24,220,0))
QC=[mat(f'q{i}',c,.9,.25,3,.12) for i,c in enumerate(((.62,.44,.30),(.70,.62,.50),(.55,.36,.26),(.66,.56,.44)))]
x=-210; i=0
while x<220:
    w=R.uniform(12,20); h=R.uniform(10,17); y=108; m=QC[i%4]; box(x,x+w,y,y+16,0,h,m); n=int(w/2.6); g=[];s=[]
    for j in range(int(h/3.3)):
        for k in range(n): c=x+w*(k+.5)/n; z=2.8+j*3.2; (g.append((c-.65,c+.65,y-.06,y+.1,z,z+1.8)),s.append((c-.85,c+.85,y-.2,y,z-.2,z))) if z+2<h else None
    boxes([q for q in g if R.random()>.12],GLS); boxes([q for q in g if R.random()<.1],LIT); boxes(s+[(x-.2,x+w+.2,y-.3,y,h,h+.5)],TB2); x+=w+.3; i+=1
for q,x in enumerate(range(-150,170,13)): tree(x+R.uniform(-3,3),100,R.uniform(9,12),20+q%6)
for x in range(-140,160,14): lamp(x,96.5,5.4)
box(-400,400,94.4,95.4,2.2,3.2,TB2)
# گەمییێن بچووک
def boat():
    n=24; pr=[]
    for i in range(n+1): t=i/n; pr.append((-11+22*t,1.9*math.sin(math.pi*min(1,max(.0,t*.93+.07)))**.45))
    V=[(x,s*w,z) for z,k in((-.3,.86),(1.5,1)) for s in(-1,1) for x,w in[(a*(1 if z>0 else .95),b*k) for a,b in pr]]; m=n+1; F=[(i,i+1,2*m+i+1,2*m+i) for i in range(n)]+[(m+i+1,m+i,3*m+i,3*m+i+1) for i in range(n)]+[(2*m+i,2*m+i+1,3*m+i+1,3*m+i) for i in range(n)]
    obj('hl',V,F,WHT); box(-8,7.4,-1.55,1.55,1.5,3.5,WHT); box(-7.6,7.0,-1.6,1.6,2.0,3.1,GLS,0); box(-8.3,8,-1.8,1.8,3.5,3.7,WHT); box(3.6,6.6,-1.2,1.2,3.7,5.2,WHT); box(3.4,6.7,-1.25,1.25,4.1,4.9,GLS,0); boxes([(-8+i*.6,-7.95+i*.6,-1.75,-1.7,3.7,4.5) for i in range(19)]+[(-8,3.4,-1.77,-1.68,4.5,4.56)],WHT); box(-10.6,10.2,-1.98,-1.9,1.05,1.3,RED,0)
place(boat,(-6,-52,0),math.radians(5),.9)
water(-170,96,(.02,.13,.20))
end()
