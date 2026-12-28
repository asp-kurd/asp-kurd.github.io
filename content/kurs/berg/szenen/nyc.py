exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── نیویۆرک: Empire State، Chrysler، پرا بروکلین، رووبار
LS=mat('ls',(.66,.60,.50),.8,.3,4,.1); LS2=mat('ls2',(.76,.70,.60),.75,.25,4,.08); STE=mat('ste',(.60,.63,.67),.22,.1,6,.05,metal=.9); GR=mat('grn_',(.48,.40,.30),.92,.7,4,.2); BK=[mat(f'bk{i}',c,.85,.3,3,.12) for i,c in enumerate(((.50,.30,.20),(.60,.46,.33),(.44,.36,.30),(.66,.58,.48),(.55,.38,.27),(.40,.42,.44)))]
GL=[mat(f'gl{i}',c,.09,.03,2,.05,metal=.6) for i,c in enumerate(((.26,.42,.56),(.36,.50,.60),(.20,.32,.46),(.42,.52,.58)))]
W_=[];S_=[]
def tier(cx,cy,w,d,z0,z1,m,st=1.5,fh=2.4,strips=True):
    box(cx-w,cx+w,cy-d,cy+d,z0,z1,m,.06)
    n=max(2,int(2*w/st)); q=2*w/n; nz_=max(1,int((z1-z0)/fh))
    for i in range(n):
        c=cx-w+q*(i+.5)
        for j in range(nz_): z=z0+(z1-z0)*(j+.22)/nz_; W_.append((c-q*.27,c+q*.27,cy-d-.05,cy-d+.05,z,z+(z1-z0)/nz_*.56))
        if strips: S_.append((c-q*.5-.09,c-q*.5+.09,cy-d-.22,cy-d,z0,z1))
    n=max(2,int(2*d/st)); q=2*d/n
    for i in range(n):
        c=cy-d+q*(i+.5)
        for sx in(-1,1):
            for j in range(nz_): z=z0+(z1-z0)*(j+.22)/nz_; W_.append((cx+sx*w-.05,cx+sx*w+.05,c-q*.27,c+q*.27,z,z+(z1-z0)/nz_*.56))
    S_.append((cx-w-.15,cx+w+.15,cy-d-.25,cy+d+.15,z1-.25,z1+.35))
def fl(m2=LS2):
    boxes([q for q in W_ if R.random()>.10],GLS); boxes([q for q in W_ if R.random()<.09],LIT); boxes(S_,m2); W_.clear(); S_.clear()
def empire(x,y,s):
    def f():
        T=[(9,7,0,8),(7.6,6,8,27),(6.6,5.4,27,33),(5.4,4.6,33,76),(4.7,4.0,76,82),(3.9,3.4,82,87)]
        for w,d,a,b in T: tier(0,0,w,d,a,b,LS,1.35,2.2)
        for sx in(-1,1): box(sx*5.4-.5,sx*5.4+.5,-4.95,-3.6,33,72,LS2,.05); box(sx*2.6-.35,sx*2.6+.35,-4.9,-4.4,33,80,LS2,.04)
        fl(); lathe([(87,2.6,0),(88.5,2.6,0),(88.6,2.1,0),(95.4,1.75,0),(95.5,2.1,0),(96.3,2.1,0),(96.4,1.7,0),(97.6,1.5,0),(98.6,.9,0),(99.2,.5,0),(99.3,.34,0),(108,.2,0),(116,.05,0)],20,m=STE)
        for k in range(4): 
            def g(): box(-.45,.45,-3.0,-1.7,87,93.6,STE,.05); box(-.3,.3,-2.45,-1.7,93.6,95.4,STE,.05); boxes([(-1.25,-.6,-2.12,-1.9,88.8,95),(.6,1.25,-2.12,-1.9,88.8,95)],LIT)
            place(g,(0,0,0),k*math.pi/2)
    place(f,(x,y,0),math.radians(-16),s)
def chrysler(x,y,s):
    def f():
        for w,d,a,b in((7,7,0,20),(5.6,5.6,20,30),(4.2,4.2,30,66)): tier(0,0,w,d,a,b,LS2,1.3,2.2)
        fl(LS); 
        for k in range(4):
            def g():
                for j in range(7):
                    r=4.1*(1-j*.125); z=66+j*2.0; V=[];n=16
                    for yy in(-r*1.0,r*.2):
                        for i in range(n+1): a=math.pi*i/n; V.append((r*math.cos(a),yy,z+r*1.15*math.sin(a)))
                    F=[tuple(range(n+1))]+[(i,n+1+i,n+2+i,i+1) for i in range(n)]; obj('cr',V,F,STE)
                    for i in range(5):
                        a=math.pi*(i+1)/6; c=Vector((r*.80*math.cos(a),-r-.06,z+r*.92*math.sin(a))); u=Vector((math.cos(a),0,math.sin(a)*1.1)).normalized()*.62*(1-j*.10); w=Vector((-u.z,0,u.x))*.45; obj('tw',[c+u,c-u*.6+w,c-u*.6-w],[(0,1,2)],LIT)
            place(g,(0,0,0),k*math.pi/2)
        for sx in(-1,1):
            for sy in(-1,1): e=cap((sx*4.1,sy*4.1,62),(sx*5.6,sy*5.6,62.6),.5,.22,5); meta('eg',e,STE,.09)
        lathe([(80,1.5,0),(84,.75,0),(90,.3,0),(103,.04,0)],8,m=STE,smooth=False)
    place(f,(x,y,0),math.radians(-16),s)
def glass(x,y,w,d,h,m,rot=-.28,tip=None):
    def f():
        box(-w,w,-d,d,0,h,m,.05); g=[(-w-.06,w+.06,-d-.06,d+.06,z,z+.28) for z in np.arange(3,h,2.6)]+[(-w+2*w*k/9-.07,-w+2*w*k/9+.07,-d-.12,-d,0,h) for k in range(10)]+[(-w-.12,-w,-d+2*d*k/7-.07,-d+2*d*k/7+.07,0,h) for k in range(8)]; boxes(g,LS2)
        if tip: obj('tp',[(-w,-d,h),(w,-d,h),(w,d,h),(-w,d,h),(-w*.2,d*.3,h+tip)],[(0,1,4),(1,2,4),(2,3,4),(3,0,4)],m); lathe([(h+tip-1,.3,0),(h+tip+9,.05,0)],8,m=STE,at=(-w*.2,d*.3,0))
    place(f,(x,y,0),rot,1)
box(-600,600,18,500,-3,1.8,BLDG,.1); box(-600,600,17.3,18.4,1.8,2.7,GR,.05)
empire(-14,70,.80); chrysler(38,84,.74)
glass(66,98,7,7,60,GL[0],-.28,9); glass(-46,95,6.5,6.5,54,GL[2]); glass(94,104,8,7,50,GL[1]); glass(-72,100,6,7,60,GL[1],-.28,6); glass(16,120,6,6,56,GL[3]); glass(128,118,7,7,64,GL[2],-.28,8); glass(158,112,8,8,46,GL[0]); glass(-104,118,7,7,50,GL[0]); glass(188,120,7,7,56,GL[1]); glass(-132,112,8,8,42,GL[3]); glass(112,80,5.5,6,38,GL[3])
def brick(x,y,w,d,h,m):
    def f():
        k=R.random()
        if k<.5: tier(0,0,w,d,0,h*.62,m,1.7,2.5,False); tier(0,0,w*.78,d*.78,h*.62,h*.86,m,1.7,2.5,False); tier(0,0,w*.5,d*.5,h*.86,h,m,1.7,2.5,False)
        else: tier(0,0,w,d,0,h,m,1.7,2.5,False)
        fl()
        if R.random()<.55: X=R.uniform(-w*.3,w*.3); lathe([(h+.3,.1,0),(h+1.6,.1,0),(h+1.6,1.05,0),(h+3.8,1.05,0),(h+3.9,1.15,0),(h+5.0,.05,0)],14,m=BARK,at=(X,0,0),smooth=False); boxes([(X+a-.07,X+a+.07,b-.07,b+.07,h,h+1.7) for a in(-.7,.7) for b in(-.7,.7)],IRON)
    place(f,(x,y,0),R.uniform(-.02,.02)-.0,1)
for row,(y,h0,h1,wm) in enumerate(((30,8,15,5.5),(44,13,24,6),(60,20,34,6.5))):
    x=-190+row*4
    while x<230: w=R.uniform(wm*.65,wm*1.1); brick(x+w,y+R.uniform(-1.5,1.5),w,6,R.uniform(h0,h1),R.choice(BK)); x+=2*w+R.uniform(.2,1.2 if row else .5)
for q,x in enumerate(range(-120,190,8)): tree(x+R.uniform(-2,2),21+R.uniform(0,1.5),R.uniform(5.5,7.5),20+q%6)
for x in range(-110,190,14): lamp(x,19.4,4.6)
# ── پرا بروکلین ل لایێ راستێ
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
def brooklyn():
    H_=33; DZ=12; hw=7.6
    def tw(x):
        # روویێ بەرفرەهـ ل سەر y (رێک ب رەخ x)
        dp=2.3
        for y in(-hw+1.3,0,hw-1.3): box(x-dp,x+dp,y-1.35,y+1.35,-4,H_,GR,.08); box(x-dp-.35,x+dp+.35,y-.7,y+.7,-4,H_-3,GR,.06)
        box(x-dp-.5,x+dp+.5,-hw-.4,hw+.4,-4,DZ-1.5,GR,.1)
        for c in(-(hw-1.3)/2,(hw-1.3)/2):    # کەڤانێن گۆتیک
            w=(hw-1.3)-2.7; V=[];F=[];k=14
            for s in(-dp,dp):
                for i in range(k+1): t=-1+2*i/k; z=H_-9.5+5.2*(1-abs(t)**1.6); V+=[(x+s,c+t*w/2,z),(x+s,c+t*w/2,H_-2)]
            m=2*(k+1)
            for i in range(k): F+=[(2*i,2*i+1,2*i+3,2*i+2),(m+2*i,m+2*i+2,m+2*i+3,m+2*i+1),(2*i,2*i+2,m+2*i+2,m+2*i)]
            obj('ga',V,F,GR)
        box(x-dp-.5,x+dp+.5,-hw-.5,hw+.5,H_-2.2,H_,GR,.06); box(x-dp-.9,x+dp+.9,-hw-.9,hw+.9,H_,H_+.8,GR,.06); box(x-dp-.4,x+dp+.4,-hw-.4,hw+.4,H_+.8,H_+1.6,GR,.06)
    SP=92; tw(0); tw(SP); L=[];S=[]; f=lambda t:DZ+1.8+(H_-DZ-1.4)*(2*t-1)**2
    for y in(-hw+.6,-2,2,hw-.6):
        n=46
        for i in range(n): a,b=i/n,(i+1)/n; L.append(((SP*a,y,f(a)),(SP*b,y,f(b)),.20)); S.append(((SP*a,y,DZ),(SP*a,y,f(a)),.045))
        for s,xs in((-1,0),(1,SP)):
            g=lambda t:H_+.4-(H_-DZ-1)*(1.45*t-.45*t*t)
            for i in range(26): a,b=i/26,(i+1)/26; L.append(((xs+s*50*a,y,g(a)),(xs+s*50*b,y,g(b)),.20)); S.append(((xs+s*50*a,y,DZ),(xs+s*50*a,y,g(a)),.045))
        for xs in(0,SP):
            for s in(-1,1):
                for i in range(1,12): S.append(((xs,y,H_-1),(xs+s*i*2.9,y,DZ+.4),.045))
    flush(L,IRON,8); flush(S,IRON,4); box(-50,SP+50,-hw-.4,hw+.4,DZ-.6,DZ,GR,.03); D_=[]
    for y in(-hw,hw):
        D_+=[((-50,y,DZ+1.6),(SP+50,y,DZ+1.6),.13),((-50,y,DZ-.7),(SP+50,y,DZ-.7),.16)]
        for i in range(96): a=-50+2*i; D_+=[((a,y,DZ-.7),(a,y,DZ+1.6),.08),((a,y,DZ-.7),(a+2,y,DZ+1.6),.05),((a+2,y,DZ-.7),(a,y,DZ+1.6),.05)]
    flush(D_,IRON)
place(brooklyn,(71,-9.5,0),math.radians(-33),1)
# گەمییا زەر (water taxi)
TX=mat('tx',(.92,.62,.02),.3,var=0)
def boat():
    n=24; pr=[]
    for i in range(n+1): t=i/n; pr.append((-8+16*t,1.8*math.sin(math.pi*min(1,max(.0,t*.93+.07)))**.45))
    V=[(x,s*w,z) for z,k in((-.3,.86),(1.5,1)) for s in(-1,1) for x,w in[(a*(1 if z>0 else .95),b*k) for a,b in pr]]; m=n+1; F=[(i,i+1,2*m+i+1,2*m+i) for i in range(n)]+[(m+i+1,m+i,3*m+i,3*m+i+1) for i in range(n)]+[(2*m+i,2*m+i+1,3*m+i+1,3*m+i) for i in range(n)]
    obj('hl',V,F,TX); box(-6,4.6,-1.5,1.5,1.5,3.6,TX); boxes([(-5.6+i*1.45,-5.6+i*1.45+1.15,-1.56,-1.45,2.1,3.2) for i in range(7)],GLS); box(-6.2,5,-1.7,1.7,3.6,3.8,WHT); box(1.4,4,-1.2,1.2,3.8,5.2,TX); box(1.3,4.1,-1.25,1.25,4.2,5.0,GLS,0); boxes([(-7.6+i*.5,-7.35+i*.5,-1.93,-1.8,1.0,1.25) for i in range(0,30,2)],BLK); lathe([(5.2,.05,0),(7.6,.03,0)],6,m=IRON,at=(2.6,0,0))
place(boat,(-17,-34,0),math.radians(5),1.0)
water(-170,18,(.02,.13,.21))
end()
