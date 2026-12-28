exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── Golden Gate, San Francisco
IO=mat('io',(.62,.105,.035),.45,.08,3,.10); IO2=mat('io2',(.70,.14,.05),.45,.06,3,.08); CON=mat('con',(.62,.56,.48),.85,.4,3,.15)
def flush(L,m,n=6):
    V=[];F=[]
    for a,b,r in L:
        a,b=Vector(a),Vector(b); d=(b-a)
        if d.length<1e-5: continue
        d.normalize(); u=d.orthogonal().normalized(); w=d.cross(u); k=len(V)
        for p in(a,b):
            for i in range(n): t=2*math.pi*(i+.5)/n; V.append(p+(u*math.cos(t)+w*math.sin(t))*r)
        F+=[(k+i,k+(i+1)%n,k+n+(i+1)%n,k+n+i) for i in range(n)]
    L.clear(); obj('cy',V,F,m)
DZ=22; TT=74; HY=5.2; SP=190     # رێک، سەرێ بورجێ، نیڤا پانیێ، دویراهی
def tower(x):
    box(x-6,x+6,-HY-5,HY+5,-4,5,CON,.4); box(x-5,x+5,-HY-3.4,HY+3.4,5,6.5,CON,.2)
    lv=[(6.5,DZ+1,3.0,1.75),(DZ+1,37,2.75,1.6),(37,50,2.45,1.42),(50,62,2.15,1.26),(62,TT,1.9,1.12)]
    for y in(-HY,HY):
        for z0,z1,a,b in lv:
            box(x-a,x+a,y-b*.62,y+b*.62,z0,z1,IO,.05); box(x-a*.62,x+a*.62,y-b,y+b,z0,z1,IO,.05); box(x-a*.82,x+a*.82,y-b*.82,y+b*.82,z0,z1+.5,IO2,.05)
        box(x-1.9,x+1.9,y-1.2,y+1.2,TT,TT+1.3,IO2,.05); lathe([(0,.3,0),(1.2,.28,0),(1.3,.5,0),(1.7,.45,0),(2.0,.05,0)],12,m=LIT,at=(x,y,TT+1.3))
    for z,h in((37,3.4),(50,3.2),(62,3.0),(TT-3.4,3.6)):    # بەستێن ئاسۆیی art‑deco
        box(x-1.7,x+1.7,-HY+1,HY-1,z-h,z,IO2,.05)
        for s in(-1,1): boxes([(x+s*1.72-.1,x+s*1.72+.1,-HY+1.3+q*.78,-HY+1.3+q*.78+.42,z-h+.4,z-.4) for q in range(10)],IO,.02); boxes([(x-1.75+0,x+1.75,s*(HY-1)-s*q*.55-.28,s*(HY-1)-s*q*.55+.28,z-h-1.5+q*.5,z-h) for q in range(3)],IO)
    L=[]
    for z0,z1 in((7,14.2),(14.2,21)):
        for sx in(-1.4,1.4): L+=[((x+sx,-HY,z0),(x+sx,HY,z1),.42),((x+sx,HY,z0),(x+sx,-HY,z1),.42)]
    flush(L,IO)
def bridge():
    X0=0; tower(X0); tower(X0+SP); 
    sagc=lambda t:DZ+3.2+(TT+1-DZ-3.2)*(2*t-1)**2
    L=[];S=[]
    for y in(-HY,HY):
        n=70
        for i in range(n):
            t0,t1=i/n,(i+1)/n; L.append(((X0+SP*t0,y,sagc(t0)),(X0+SP*t1,y,sagc(t1)),.42)); S.append(((X0+SP*t0,y,DZ),(X0+SP*t0,y,sagc(t0)),.075))
        for s,xs in((-1,X0),(1,X0+SP)):
            f=lambda t:TT+1-(TT-DZ-3)*(t*1.42-.42*t*t); n2=36
            for i in range(n2): t0,t1=i/n2,(i+1)/n2; L.append(((xs+s*95*t0,y,f(t0)),(xs+s*95*t1,y,f(t1)),.42)); S.append(((xs+s*95*t0,y,DZ),(xs+s*95*t0,y,f(t0)),.075))
    flush(L,IO2,10); flush(S,IO,5)
    xa,xb=X0-95,X0+SP+260; box(xa,xb,-HY-.6,HY+.6,DZ-.5,DZ+.25,IO,.05); D_=[];n=int((xb-xa)/2.7)
    for y in(-HY,HY):
        D_+=[((xa,y,DZ-.4),(xb,y,DZ-.4),.32),((xa,y,DZ-3.4),(xb,y,DZ-3.4),.32)]
        for i in range(n): a,b=xa+(xb-xa)*i/n,xa+(xb-xa)*(i+1)/n; D_+=[((a,y,DZ-3.4),(a,y,DZ-.4),.13),(((a if i%2 else b),y,DZ-3.4),((b if i%2 else a),y,DZ-.4),.16)]
    flush(D_,IO); boxes([(xa+i*1.3,xa+i*1.3+.12,-HY-.62,-HY-.5,DZ+.25,DZ+1.35) for i in range(int((xb-xa)/1.3))]+[(xa,xb,-HY-.64,-HY-.48,DZ+1.35,DZ+1.5)],IO)
    for i in range(16): x=xa+i*(xb-xa)/15; lathe([(0,.12,0),(4.4,.08,0)],8,m=IO,at=(x,-HY-.3,DZ+.2)); box(x-.25,x+.25,-HY-.6,-HY+.9,DZ+4.4,DZ+4.7,LIT,.02)
    R2=random.Random(3); CC=[mat(f'cc{i}',c,.25,var=0) for i,c in enumerate(((.8,.8,.8),(.7,.05,.04),(.05,.12,.3),(.9,.7,.1),(.06,.06,.07)))]
    for i in range(46): x=xa+R2.uniform(0,xb-xa); y=R2.choice((-3,-1,1.4,3.4)); m=R2.choice(CC); box(x-1.1,x+1.1,y-.45,y+.45,DZ+.45,DZ+1.05,m,.12); box(x-.6,x+.6,y-.4,y+.4,DZ+1.0,DZ+1.5,GLS,.1)
place(bridge,(0,0,0),math.radians(41),1)
# ── کەنار و چیا
def land(x0,x1,y0,y1,f,m,nx=260,ny=150):
    gx=np.linspace(x0,x1,nx); gy=np.linspace(y0,y1,ny); G,Y_=np.meshgrid(gx,gy); Z=f(G,Y_); obj('ld',[tuple(p) for p in np.stack([G,Y_,Z],-1).reshape(-1,3)],[(j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i) for j in range(ny-1) for i in range(nx-1)],m,True); return lambda x,y:float(Z[int(np.clip(np.searchsorted(gy,y),0,ny-1)),int(np.clip(np.searchsorted(gx,x),0,nx-1))])
Nz=fbm(1024,3.1,8); Nf=fbm(1024,2.2,5); ns=lambda G,Y_,s:Nz[(np.abs(Y_*s)+300).astype(int)%1024,(np.abs(G*s)+300).astype(int)%1024]; nf=lambda G,Y_,s:Nf[(np.abs(Y_*s)+300).astype(int)%1024,(np.abs(G*s)+300).astype(int)%1024]
HI=mm('hi',(.21,.25,.07),(.46,.36,.22),900); CLI=mat('cli',(.42,.33,.22),.95,.9,1.2,.3)
def far(G,Y_): 
    e=np.clip((Y_-300)/70,0,1)*np.clip((760-Y_)/160,0,1); r=1-np.abs(ns(G,Y_,.9))*.42; b=.30+.70*np.clip((G+60)/330,0,1); return e*(20+66*np.clip(r,0,1.2)*b+14*np.exp(-((G-330)/130)**2)*3.2)+nf(G,Y_,3)*.9*e-1.5
land(-700,900,290,800,far,HI,520,240)
def near(G,Y_):   # گرێ پێشیێ لایێ چەپێ
    d=((G+58)/40)**2+((Y_+78)/26)**2; h=np.clip(1.15-d,0,1)**.8*17; return h+ns(G,Y_,3)*1.4*np.clip(h/6,0,1)+nf(G,Y_,9)*.35*np.clip(h/4,0,1)-1.2
hg=land(-130,30,-130,-20,near,mat('ng',(.20,.23,.07),.95,.9,2.5,.35),420,320)
P=[]
for _ in range(900):
    a=R.uniform(0,6.28); r=R.gauss(1.05,.035); x,y=-58+40*r*math.cos(a),-78+26*r*math.sin(a); P.append((x,y,R.uniform(-.4,.5),abs(R.gauss(0,.8))+.3))
rocks(P,ROCK)
V=[];F=[];MI=[]; OR=mat('or',(.95,.42,.04),.6,var=0); PU=mat('pu',(.45,.22,.60),.6,var=0)
for _ in range(60000):
    x=R.uniform(-98,-18); y=R.uniform(-104,-54); z=hg(x,y)
    if z<1.5: continue
    h=R.uniform(.25,.8); a=R.uniform(0,6.28); w=.045; lx,ly=R.gauss(0,.2),R.gauss(0,.2); k=len(V); V+=[(x-w*math.cos(a),y-w*math.sin(a),z-.1),(x+w*math.cos(a),y+w*math.sin(a),z-.1),(x+lx,y+ly,z+h)]; F.append((k,k+1,k+2)); MI.append(0)
    if R.random()<.10: q=R.uniform(.10,.19); k=len(V); X,Y_,Z_=x+lx,y+ly,z+h; V+=[(X-q,Y_,Z_),(X,Y_-q,Z_+.04),(X+q,Y_,Z_),(X,Y_+q,Z_+.06),(X,Y_,Z_+q*1.4)]; F+=[(k,k+1,k+4),(k+1,k+2,k+4),(k+2,k+3,k+4),(k+3,k,k+4)]; MI+=[1 if R.random()<.7 else 2]*4
o=obj('gia',V,F,GRASS); o.data.materials.append(OR); o.data.materials.append(PU); o.data.polygons.foreach_set('material_index',MI)
# گەمییا ب بادبان
def sail(x,y,s,rot):
    def f():
        n=20; V=[]
        for z,k in((0,.75),(1.1,1)):
            for sg in(-1,1):
                for i in range(n+1): t=i/n; V.append((-4+8.4*t,sg*1.05*k*math.sin(math.pi*(t*.86+.02))**.7*(1 if t<.98 else .2),z))
        m=n+1; F=[(i,i+1,2*m+i+1,2*m+i) for i in range(n)]+[(m+i+1,m+i,3*m+i,3*m+i+1) for i in range(n)]+[(2*m+i,2*m+i+1,3*m+i+1,3*m+i) for i in range(n)]; obj('sl',V,F,WHT); lathe([(1,.09,0),(13,.05,0)],8,m=WHT,at=(.6,0,0)); box(-2.4,.8,-.5,.5,1.1,1.7,WHT,.08)
        for pts in(((.4,1.9),(-3.7,2.0),(.45,12.6)),((.8,1.6),(4.2,1.3),(.75,11.4))):
            V=[];F=[];g=10
            for i in range(g+1):
                for j in range(g+1-i): a,b=i/g,j/g; c=1-a-b; X=a*pts[0][0]+b*pts[1][0]+c*pts[2][0]; Z=a*pts[0][1]+b*pts[1][1]+c*pts[2][1]; V.append((X,-1.5*a*b*4-2.2*b*c,Z))
            idx=lambda i,j:sum(g+1-q for q in range(i))+j
            for i in range(g):
                for j in range(g-i):
                    F.append((idx(i,j),idx(i+1,j),idx(i,j+1)))
                    if j<g-i-1: F.append((idx(i+1,j),idx(i+1,j+1),idx(i,j+1)))
            obj('sv',V,F,WHT,True)
    place(f,(x,y,0),rot,s)
sail(22,-50,.9,.25); sail(96,0,1.0,2.9); sail(150,60,1.1,.4); sail(-60,140,1.1,.2)
water(-200,310,(.02,.15,.24),0,900,.55,(.4,1.1))
end()
