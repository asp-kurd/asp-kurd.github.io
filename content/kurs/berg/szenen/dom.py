exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── کاتێدرالا کۆلنێ (Kölner Dom)
DOM=mat('dom',(.36,.32,.27),.9,.7,5,.25); DOM2=mat('dom2',(.47,.42,.35),.9,.6,5,.2)
def gable(cx,y,z,w,h,m,d=.3):
    obj('g',[(cx-w/2,y,z),(cx+w/2,y,z),(cx,y,z+h),(cx-w/2,y+d,z),(cx+w/2,y+d,z),(cx,y+d,z+h)],[(0,1,2),(5,4,3),(0,2,5,3),(1,4,5,2)],m); pin(cx,y+d/2,z+h-.3,1.6,.13,m)
def spire(cx,cy):
    S=4.6
    tiers=((0,9.5,S),(9.5,19,S*.97),(19,27.5,S*.92))
    for z0,z1,a in tiers:
        box(cx-a,cx+a,cy-a,cy+a,z0,z1,DOM)
        for sx in(-1,1):
            for sy in(-1,1): box(cx+sx*a-.95,cx+sx*a+.95,cy+sy*a-.95,cy+sy*a+.95,z0,z1+.6,DOM2); pin(cx+sx*(a+.55),cy+sy*(a+.55),z1+.3,5.0,.55,DOM2)
        for face in range(4):
            def f(): 
                for u in(-a*.42,a*.42):
                    arch(u,-a-.12,z0+1.6,a*.52,(z1-z0)*.52,.2,GLS,10,1.7); boxes([(u-.07,u+.07,-a-.22,-a,z0+1.5,z1-1.6),(u-a*.13-.05,u-a*.13+.05,-a-.2,-a,z0+1.5,z1-2.4),(u+a*.13-.05,u+a*.13+.05,-a-.2,-a,z0+1.5,z1-2.4)],DOM2)
                    gable(u,-a-.35,z1-2.2,a*.72,3.4,DOM2)
                for u in(-a*.84,0,a*.84): box(u-.24,u+.24,-a-.55,-a+.1,z0,z1+.2,DOM2); pin(u,-a-.35,z1,2.6,.24,DOM2)
                boxes([(-a,a,-a-.35,-a,z1-.1,z1+.35),(-a,a,-a-.28,-a,z0+.9,z0+1.15)],DOM2,.03)
                boxes([(-a+.25+i*.62,-a+.42+i*.62,-a-.3,-a-.15,z1+.35,z1+1.2) for i in range(int(2*a/.62))]+[(-a,a,-a-.34,-a-.12,z1+1.2,z1+1.35)],DOM2)
            place(f,(cx,cy,0),face*math.pi/2)
    # هەشت‌گۆشە
    o=3.35; lathe([(27.5,o,0),(37,o*.95,0)],8,m=DOM,at=(cx,cy,0),smooth=False)
    for k in range(8):
        def f():
            r=o*.93; arch(0,-r-.05,28.6,1.35,5.4,.25,GLS,10,1.7); boxes([(-.05,.05,-r-.12,-r,28.6,34.6)],DOM2); gable(0,-r-.3,34.4,2.3,4.2,DOM2)
        place(f,(cx,cy,0),k*math.pi/4)
        a=(k+.5)*math.pi/4; x,y=cx+math.cos(a-math.pi/2)*o*1.04,cy+math.sin(a-math.pi/2)*o*1.04; box(x-.28,x+.28,y-.28,y+.28,27.5,37.2,DOM2); pin(x,y,37,4.2,.3,DOM2)
    # نیزە: ئاڤاهییا ڤەکری
    zb,zt=37.2,56; 
    for k in range(8):
        a=(k+.5)*math.pi/4; P=lambda t:Vector((cx+math.cos(a)*3.0*(1-t)**1.05,cy+math.sin(a)*3.0*(1-t)**1.05,zb+(zt-zb)*t)); q=[P(i/14) for i in range(15)]
        for i in range(14):
            meshcyl(q[i],q[i+1],.20*(1-i/20),DOM2)
            c=q[i].lerp(q[i+1],.5); d=Vector((math.cos(a),math.sin(a),.5)); meshcyl(c,c+d*.42*(1-i/22),.10,DOM2)
        for i in range(1,13):
            a2=(k+1.5)*math.pi/4; P2=lambda t:Vector((cx+math.cos(a2)*3.0*(1-t)**1.05,cy+math.sin(a2)*3.0*(1-t)**1.05,zb+(zt-zb)*t)); meshcyl(P(i/14),P2(i/14),.09,DOM2); 
            if i<9: meshcyl(P(i/14),P2((i+1)/14),.05,DOM2); meshcyl(P2(i/14),P((i+1)/14),.05,DOM2)
    lathe([(zt-1.4,.35,0),(zt-.6,.9,0),(zt-.3,.5,0),(zt+.4,.7,0),(zt+.8,.2,0),(zt+2.2,.06,0)],10,m=DOM2,at=(cx,cy,0))
CY=[]
def meshcyl(a,b,r,m): CY.append((Vector(a),Vector(b),r))
def flush(m,n=5):
    V=[];F=[]
    for a,b,r in CY:
        d=(b-a)
        if d.length<1e-5: continue
        d.normalize(); u=d.orthogonal().normalized(); w=d.cross(u); k=len(V)
        for p in(a,b):
            for i in range(n): t=2*math.pi*i/n; V.append(p+(u*math.cos(t)+w*math.sin(t))*r)
        F+=[(k+i,k+(i+1)%n,k+n+(i+1)%n,k+n+i) for i in range(n)]
    CY.clear(); obj('cy',V,F,m)
def roof(x0,x1,cy,w,z,h,m,ax='x'):
    v=[(x0,cy-w,z),(x1,cy-w,z),(x1,cy,z+h),(x0,cy,z+h),(x0,cy+w,z),(x1,cy+w,z)]
    if ax=='y': v=[(b,a,c) for a,b,c in v]
    obj('rf',v,[(0,1,2,3),(5,4,3,2),(0,3,4),(1,5,2)],m)
def dom():
    spire(-6.4,0) if False else None
    # بورج ل پێشیێ (رۆژئاڤا = -x): y=±5.6
    spire(0,-5.8); spire(0,5.8); flush(DOM2)
    box(-4,4,-2.2,2.2,0,24,DOM); 
    # ناڤا مەزن
    X0,X1=4,50; n=11; box(X0,X1,-4.2,4.2,0,17.2,DOM); box(X0,X1,-11.2,11.2,0,8.2,DOM); roof(X0,X1,0,4.6,17.2,7.2,SLATE); 
    for s in(-1,): 
        roof(X0,X1,-7.7,3.6,8.2,2.2,SLATE)
    st=(X1-X0)/n
    for i in range(n+1):
        x=X0+st*i
        box(x-.42,x+.42,-13.4,-11.1,0,11.5,DOM2); pin(x,-12.6,11.3,5.4,.55,DOM2); pin(x,-4.5,17.2,3.2,.3,DOM2); box(x-.3,x+.3,-4.9,-4.1,8,17.4,DOM2)
        for zz in(10.6,14.2):   # کەڤانێن فرین
            for q in range(9): 
                a,b=q/9,(q+1)/9; f=lambda t:(x,-12.4+7.8*t,zz-1.2+3.0*t-1.2*math.sin(t*math.pi)*.5); meshcyl(f(a),f(b),.26,DOM2)
        if i<n:
            c=x+st/2; arch(c,-11.4,1.7,st*.58,3.4,.4,GLS,10,1.6); gable(c,-11.55,7.6,st*.8,3.2,DOM2); arch(c,-4.45,9.8,st*.56,4.2,.4,GLS,10,1.6); gable(c,-4.6,16.3,st*.72,2.8,DOM2); boxes([(c-.06,c+.06,-11.5,-11.2,1.7,6.2),(c-.06,c+.06,-4.55,-4.2,9.8,15.4)],DOM2)
    boxes([(X0,X1,-11.5,-11.1,8.1,8.5),(X0,X1,-4.6,-4.1,17.1,17.6)],DOM2,.03); boxes([(X0+i*.7,X0+i*.7+.16,-11.5,-11.3,8.5,9.3) for i in range(int(46/.7))]+[(X0,X1,-11.52,-11.28,9.3,9.45)],DOM2)
    # باسک (transept)
    tx=27; box(tx-4.2,tx+4.2,-15,15,0,17.2,DOM); roof(-15,15,tx,4.6,17.2,7.2,SLATE,'y'); arch(tx,-15.2,8.2,4.6,4.4,.4,GLS,14,1.5); gable(tx,-15.3,17.0,8.6,7.8,DOM2); arch(tx,-15.2,.4,2.6,3.4,.4,BLK,12,1.6); gable(tx,-15.6,4.8,4.4,3.6,DOM2)
    boxes([(tx+q-.07,tx+q+.07,-15.35,-15,8.2,14.6) for q in(-1.5,-.75,0,.75,1.5)],DOM2)
    for s in(-1,1): box(tx+s*4.2-.7,tx+s*4.2+.7,-15.8,-14.4,0,18.4,DOM2); pin(tx+s*4.2,-15.1,18.2,6.5,.7,DOM2)
    for q in(-3,3): box(tx+q-.2,tx+q+.2,-15.5,-15,0,17,DOM2)
    lathe([(23.5,1.5,0),(28,1.4,0),(28.4,1.7,0),(29,1.2,0),(40,.05,0)],8,m=COPPER,at=(tx,0,0),smooth=False)
    for k in range(8): a=k*math.pi/4; pin(tx+1.5*math.cos(a),1.5*math.sin(a),28,3,.14,COPPER)
    lathe([(0,11.2,0),(8.2,11.2,0),(9.8,7,0)],14,m=DOM,at=(X1,0,0),smooth=False); lathe([(0,4.3,0),(17.2,4.3,0),(24.3,.1,0)],12,m=DOM,at=(X1,0,0),smooth=False)
    for k in range(9): a=-math.pi/2+k*math.pi/8; x,y=X1+12.4*math.cos(a),12.4*math.sin(a); box(x-.5,x+.5,y-.5,y+.5,0,11,DOM2); pin(x,y,10.8,4.6,.5,DOM2)
    flush(DOM2)
place(dom,(-3,2,3.2),math.radians(-24))
# ── لایێ ڕووبارێ: دیوار، خانیێن رەنگین، دار
QY=-46; box(-260,260,QY,60,-3,1.6,BLDG,.1); box(-260,260,QY-.4,QY+.6,1.6,2.0,WHT,.05); box(-30,90,-22,60,1.5,3.4,BLDG,.1)
CL=[mat(f'c{i}',c,.9,.25,3,.12) for i,c in enumerate(((.78,.55,.28),(.70,.34,.22),(.82,.74,.58),(.38,.50,.46),(.80,.62,.42),(.62,.24,.18),(.55,.60,.66)))]
x=-120
i=0
while x<130:
    w=R.uniform(4.6,6.6); 
    if not(-30<x<24): house(x,x+w,-34+R.uniform(-.3,.3),R.uniform(9,13),CL[i%7],TILE if i%3 else SLATE,9,4,3,i%4!=3)
    elif x<-8.5 or x>9: house(x,x+w,-35,R.uniform(6.5,8.5),CL[(i*3)%7],TILE if i%2 else SLATE,8,3,3,True)
    x+=w+.05; i+=1
for q,(x,h) in enumerate(((-27,5.5),(-20,6),(-13,5.2),(-5,4.6),(2.5,4.4),(9,5),(17,6),(25,6.2),(33,6),(41,6.6),(50,6),(58,6.4),(-35,6.4),(-43,6),(66,6.2),(75,6))): tree(x,-41.5,h+1.6,20+q%6)
for x in range(-60,100,11): lamp(x,-44.8,4.2)
# گەمییا سپی
def boat():
    n=24; pr=[]
    for i in range(n+1): t=i/n; pr.append((-11+22*t,1.9*math.sin(math.pi*min(1,max(.0,t*.93+.07)))**.45))
    V=[(x,s*w,z) for z,k in((-.3,.86),(1.5,1)) for s in(-1,1) for x,w in[(a*(1 if z>0 else .95),b*k) for a,b in pr]]; m=n+1; F=[(i,i+1,2*m+i+1,2*m+i) for i in range(n)]+[(m+i+1,m+i,3*m+i,3*m+i+1) for i in range(n)]+[(2*m+i,2*m+i+1,3*m+i+1,3*m+i) for i in range(n)]
    obj('hl',V,F,WHT); box(-8,7.4,-1.55,1.55,1.5,3.5,WHT); box(-7.6,7.0,-1.6,1.6,2.0,3.1,GLS,0); box(-8.3,8,-1.8,1.8,3.5,3.7,WHT); box(3.6,6.6,-1.2,1.2,3.7,5.2,WHT); box(3.4,6.7,-1.25,1.25,4.1,4.9,GLS,0); boxes([(-8+i*.6,-7.95+i*.6,-1.75,-1.7,3.7,4.5) for i in range(19)]+[(-8,3.4,-1.77,-1.68,4.5,4.56)],WHT); box(-10.6,10.2,-1.98,-1.9,1.05,1.3,RED,0)
place(boat,(-12.5,-66,0),math.radians(3),1.0)
water(-170,-45,(.015,.14,.22))
end()
