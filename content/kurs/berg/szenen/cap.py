exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── U.S. Capitol, Washington
MR=mat('mr',(.64,.61,.55),.62,.15,4,.06); MR2=mat('mr2',(.72,.69,.63),.55,.1,4,.04)
def col_(x,y,z,h,r=.42): lathe([(0,r*1.35,0),(.2,r*1.35,0),(.25,r*1.1,0),(.4,r,0),(h-.9,r*.86,0),(h-.85,r*.98,0),(h-.35,r*1.3,0),(h-.3,r*1.45,0),(h,r*1.45,0)],20,m=MR2,at=(x,y,z))
def bal(x0,x1,y,z):  boxes([(x0+i*.55,x0+i*.55+.26,y-.15,y+.15,z,z+.8) for i in range(int((x1-x0)/.55))]+[(x0,x1,y-.22,y+.22,z+.8,z+1.02),(x0,x1,y-.22,y+.22,z-.12,z+.05)],MR2)
def wing(x0,x1,y0,h,n,dep=20,z=3):
    box(x0,x1,y0,y0+dep,0,z+h,MR,.04); w=(x1-x0)/n; g=[];s=[]
    for i in range(n):
        c=x0+w*(i+.5); arch(c,y0-.1,1.0,w*.34,1.6,.2,GLS,8); g+=[(c-w*.17,c+w*.17,y0-.06,y0+.1,z+1.3,z+4.4),(c-w*.17,c+w*.17,y0-.06,y0+.1,z+6.0,z+8.2)]; s+=[(c-w*.24,c+w*.24,y0-.25,y0,z+1.0,z+1.3),(c-w*.26,c+w*.26,y0-.35,y0,z+4.7,z+5.05),(c-w*.23,c+w*.23,y0-.2,y0,z+5.75,z+6.0),(c-.05,c+.05,y0-.12,y0,z+1.3,z+4.4),(c-.05,c+.05,y0-.12,y0,z+6,z+8.2),(c-w*.5-.3,c-w*.5+.3,y0-.3,y0,z,z+h-1.2)]
    boxes(g,GLS); boxes(s+[(x0-.3,x1+.3,y0-.45,y0+dep+.3,z+h-1.2,z+h-.5),(x0-.7,x1+.7,y0-.85,y0+dep+.7,z+h-.5,z+h),(x0-.2,x1+.2,y0-.35,y0+.1,z-.4,z)],MR2,.03); bal(x0,x1,y0-.3,z+h)
def portico(cx,w,y0,n,h,z=3,ped=True):
    box(cx-w/2-.8,cx+w/2+.8,y0,y0+8,0,z,MR2,.04)
    for i in range(n): col_(cx-w/2+w*i/(n-1),y0+.9,z,h,.46)
    box(cx-w/2-.8,cx+w/2+.8,y0+.1,y0+8,z+h,z+h+1.3,MR2,.04); box(cx-w/2-1.3,cx+w/2+1.3,y0-.4,y0+8,z+h+1.3,z+h+1.7,MR2,.03); a=w/2+1.3; t=z+h+1.7
    if ped: obj('pd',[(cx-a,y0-.4,t),(cx+a,y0-.4,t),(cx,y0-.4,t+a*.30),(cx-a,y0+9,t),(cx+a,y0+9,t),(cx,y0+9,t+a*.30)],[(0,1,2),(5,4,3),(0,2,5,3),(1,4,5,2)],MR2); obj('pd2',[(cx-a+1.6,y0-.42,t+.25),(cx+a-1.6,y0-.42,t+.25),(cx,y0-.42,t+a*.30-.55)],[(0,1,2)],MR)
def stair(cx,w,y1,z,n=16,run=9):
    for i in range(n): box(cx-w/2,cx+w/2,y1-run*(1-i/n),y1+.1,z*i/n,z*(i+1)/n,MR2,0)
    for s in(-1,1): box(cx+s*(w/2+.6)-.6,cx+s*(w/2+.6)+.6,y1-run*.62,y1,0,z,MR2,.04); box(cx+s*(w/2+.6)-.8,cx+s*(w/2+.6)+.8,y1-run-.4,y1-run*.6,0,1.6,MR2,.04)
def capitol():
    H1=11
    wing(-17,17,2,H1,10,22); wing(-33,-17,5,H1-1,5,16); wing(17,33,5,H1-1,5,16); wing(-41,-33,8,H1-2.2,3,10); wing(33,41,8,H1-2.2,3,10); wing(-62,-41,0,H1+.4,7,28); wing(41,62,0,H1+.4,7,28)
    portico(0,19,-6,8,8.6); stair(0,17,-6,3); portico(-51.5,15,-6.5,8,8.8); stair(-51.5,15,-6.5,3); portico(51.5,15,-6.5,8,8.8); stair(51.5,15,-6.5,3)
    for i in range(6): 
        for s in(-1,1): col_(s*(11+i*1.1),1.2,3,8.4,.36) if i in(1,3,5) else None
    # دۆمێن بچووک ل سەر باڵان
    for s in(-1,1): lathe([(H1+3,4.6,0),(H1+5,4.6,0),(H1+5.2,5.0,0),(H1+5.6,5.0,0),(H1+6.6,4.1,0),(H1+7.7,2.4,0),(H1+8.1,1.1,0),(H1+9.4,1.0,0),(H1+9.9,.1,0)],40,m=MR2,at=(s*25,13,0))
    # دۆما مەزن
    cy=13; z=H1+3; box(-10.5,10.5,cy-10.5,cy+10.5,z-.5,z+2.2,MR,.05); lathe([(z+2.2,10.6,0),(z+4.4,10.6,0),(z+4.6,11.2,0),(z+5.1,11.2,0),(z+5.2,8.1,0)],72,m=MR2,at=(0,cy,0),smooth=False)
    lathe([(z+5.1,7.9,0),(z+13.6,7.9,0)],72,m=MR,at=(0,cy,0))
    n=36
    for k in range(n):
        a=2*math.pi*k/n; x,y=10.0*math.cos(a),cy+10.0*math.sin(a)
        if y<cy+4: col_(x,y,z+5.1,7.2,.36)
        if k%1==0:
            def f(): arch(0,-8.05,z+6.0,.8,3.6,.2,GLS,8)
            place(f,(0,cy,0),a+math.pi/n) if math.sin(a+math.pi/n-math.pi/2)<.35 else None
    lathe([(z+12.3,9.4,0),(z+12.3,10.6,0),(z+12.9,10.6,0),(z+13.0,11.1,0),(z+13.5,11.2,0),(z+13.6,8.4,0)],72,m=MR2,at=(0,cy,0),smooth=False)
    for k in range(108): a=2*math.pi*k/108; x,y=10.7*math.cos(a),cy+10.7*math.sin(a); y<cy+3 and box(x-.1,x+.1,y-.1,y+.1,z+13.5,z+14.3,MR2,0)
    lathe([(z+14.3,10.9,0),(z+14.55,10.9,0),(z+14.55,10.5,0)],72,m=MR2,at=(0,cy,0))
    lathe([(z+13.5,8.3,0),(z+18.4,8.1,0),(z+18.5,8.6,0),(z+19.1,8.7,0),(z+19.2,8.0,0),(z+20.4,7.9,0),(z+20.5,8.2,0),(z+20.8,8.2,0)],72,m=MR,at=(0,cy,0))
    for k in range(36):
        a=2*math.pi*k/36
        def f(): arch(0,-8.3,z+14.6,.75,2.3,.2,GLS,8); boxes([(.62,.84,-8.65,-8.1,z+13.6,z+18.5)],MR2)
        place(f,(0,cy,0),a) if math.cos(a)>-.3 else None
    zb=z+20.8; r0=7.9; hh=9.6; prof=lambda t:(zb+hh*math.sin(t*math.pi/2*.93),r0*math.cos(t*math.pi/2*.93)**.92)
    lathe([(*prof(i/26),0) for i in range(27)],96,m=MR2,at=(0,cy,0))
    for k in range(36):
        a=2*math.pi*k/36
        if math.sin(a)>.4: continue
        V=[]; 
        for i in range(25):
            zz,q=prof(i/26)
            for s in(-1,1): V.append(((q+.24)*math.cos(a)-s*.13*math.sin(a),cy+(q+.24)*math.sin(a)+s*.13*math.cos(a),zz))
            for s in(-1,1): V.append(((q-.1)*math.cos(a)-s*.13*math.sin(a),cy+(q-.1)*math.sin(a)+s*.13*math.cos(a),zz))
        F=[]
        for i in range(24): q=4*i; F+=[(q,q+1,q+5,q+4),(q+1,q+3,q+7,q+5),(q+2,q,q+4,q+6)]
        obj('ri',V,F,MR2)
        for t in(.12,.30,.47): 
            zz,q=prof(t); am=a+math.pi/36
            bpy.ops.mesh.primitive_uv_sphere_add(segments=10,ring_count=6,radius=.30*(1-t*.5),location=((q+.02)*math.cos(am),cy+(q+.02)*math.sin(am),zz)); bpy.context.object.data.materials.append(GLS)
    zt=zb+hh*math.sin(math.pi/2*.93)-.1; lathe([(zt-.4,2.3,0),(zt+.3,2.6,0),(zt+.7,2.6,0),(zt+.75,1.5,0),(zt+4.0,1.45,0),(zt+4.1,2.1,0),(zt+4.6,2.2,0),(zt+4.7,1.6,0),(zt+5.6,1.3,0),(zt+6.4,.7,0),(zt+7.4,.6,0),(zt+7.5,.85,0),(zt+7.8,.85,0),(zt+7.9,.3,0)],36,m=MR2,at=(0,cy,0))
    for k in range(12): a=2*math.pi*k/12; col_(1.95*math.cos(a),cy+1.95*math.sin(a),zt+.7,3.4,.17); box(1.5*math.cos(a+.26)-.16,1.5*math.cos(a+.26)+.16,cy+1.5*math.sin(a+.26)-.16,cy+1.5*math.sin(a+.26)+.16,zt+1.2,zt+3.4,GLS,0)
    e=cap((0,cy,zt+7.8),(0,cy,zt+10.2),.5,.34,8)+cap((0,cy,zt+10.2),(0,cy,zt+11.3),.36,.26,5)+[((0,cy,zt+11.9),.25),((0,cy,zt+12.2),.2)]+cap((.3,cy,zt+11.1),(.6,cy-.1,zt+10.0),.13,.1,5)+cap((-.3,cy,zt+11.1),(-.6,cy-.1,zt+10.1),.13,.1,5); meta('fr',e,BRONZE,.06)
place(capitol,(0,0,1.6),math.radians(0),1)
def flag_(x,y,z,h):
    lathe([(0,.12,0),(h,.06,0),(h+.05,.16,0),(h+.3,0,0)],10,m=WHT,at=(x,y,z)); nx=26; W_,H_=5.4,2.9
    BL=mat('usb',(.03,.06,.28),.6,var=0)
    for s in range(13):
        V=[];F=[]
        for j in(0,1):
            for i in range(nx+1): u=i/nx; V.append((x+u*W_,y+.4*math.sin(u*7+s*.1)*u,z+h-.1-(s+j)*H_/13-.25*u*u+.08*math.sin(u*8)))
        for i in range(nx): F.append((i,i+1,nx+2+i,nx+1+i))
        obj('st',V,F,RED if s%2==0 else WHT,True)
    V=[];F=[];n=10
    for j in(0,1):
        for i in range(n+1): u=.4*i/n; V.append((x+u*W_,y+.4*math.sin(u*7)*u-.06,z+h-.1-j*7*H_/13-.25*u*u+.08*math.sin(u*8)))
    obj('cn',V,[(i,i+1,n+2+i,n+1+i) for i in range(n)],BL); dots=[]
    for r in range(5):
        for c in range(6): u=.4*(c+.5)/6; X,Z=x+u*W_,z+h-.1-(r+.5)*7*H_/13/5-.25*u*u+.08*math.sin(u*8); dots.append((X-.07,X+.07,y+.4*math.sin(u*7)*u-.1,y+.4*math.sin(u*7)*u-.07,Z-.07,Z+.07))
    boxes(dots,WHT)
flag_(-25,14,21.8,7); flag_(25,14,21.8,7)
# ── پێشی: حەوز، گیا، دار، رێک
GR=mat('gr',(.12,.24,.045),.85,.6,9,.25)
box(-400,400,-22,300,-1,1.6,GR,.2); box(-9,9,-40,-4,-1,1.66,BLDG,.05); box(-60,60,-23.2,-21.8,-1,2.0,MR2,.05); bal(-60,60,-22.5,2.0)
box(-400,400,-46,-22,-1,.55,GR,.1); box(-400,400,-50,-45.6,-1,.9,MR2,.08)
V=[];F=[]
for _ in range(42000):
    x=R.uniform(-90,130); y=R.uniform(-45,-10); z=1.6 if y>-21.6 else .55
    if abs(x)<9.3 or -23.4<y<-21.6: continue
    h=R.uniform(.12,.3); a=R.uniform(0,6.28); w=.03; k=len(V); V+=[(x-w*math.cos(a),y-w*math.sin(a),z-.02),(x+w*math.cos(a),y+w*math.sin(a),z-.02),(x+R.gauss(0,.08),y+R.gauss(0,.08),z+h)]; F.append((k,k+1,k+2))
obj('g',V,F,GRASS)
BLM=mat('blm',(.86,.50,.58),.6,0,1.2,.2); LG=LEAF
def cherry(x,y,h,s):
    global LEAF; LEAF=BLM; tree(x,y,h,s); LEAF=LG
for q,(x,y,h) in enumerate(((-23,-15,7.5),(-31,-13,8.5),(-39,-16,7.5),(23,-15,7.5),(31,-13,8.5),(39,-16,8),(70,-12,9),(79,-15,8.5),(88,-12,9.5),(-70,-12,9),(98,-15,8.5),(108,-12,9.5),(-78,-14,8.5))): (cherry if q%3!=1 else tree)(x,y,h,20+q%6)
for q,(x,y,h) in enumerate(((68,22,14),(77,28,15),(87,24,14),(97,30,16),(108,25,15),(120,28,15),(-68,22,14),(-76,28,15),(-87,25,14),(132,30,16),(145,27,15))): tree(x,y,h,20+q%6)
for x,y in((-13,-30),(13,-30),(-13,-42),(13,-42),(34,-43),(55,-43),(76,-43),(-34,-43),(97,-43)): lamp(x,y,4.8)
water(-170,-49.5,(.02,.13,.20),.2)
end()
