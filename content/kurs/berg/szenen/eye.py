exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── لەندەن: London Eye، County Hall، Shard
WS=mat('ws',(.86,.88,.90),.3,.03,3,.04,metal=.15); CAP=mat('cap',(.55,.72,.82),.04,0,2,.04,metal=.35); STR=mat('str',(.70,.62,.48),.9,.6,4,.2); STR2=mat('str2',(.80,.73,.60),.9,.5,4,.15)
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
RR=27; HC=33.5
def eye():
    P=lambda t,r,y:(r*math.cos(t),y,HC+r*math.sin(t)); L=[];C_=[];n=64
    for i in range(n):
        a,b=2*math.pi*i/n,2*math.pi*(i+1)/n; m=(a+b)/2
        for y in(-1.1,1.1): L.append((P(a,RR,y),P(b,RR,y),.24)); L.append((P(a,RR,y),P(m,RR-2.4,0),.10)); L.append((P(b,RR,y),P(m,RR-2.4,0),.10))
        L.append((P(m,RR-2.4,0),P(m+2*math.pi/n,RR-2.4,0),.22)); L.append((P(a,RR,-1.1),P(a,RR,1.1),.10)); L.append((P(a,RR,-1.1),P(b,RR,1.1),.07))
        C_.append((P(m,RR-2.4,0),P(m+.06*(-1)**i,1.0,-1.6 if i%2 else 1.6),.045))
    flush(L,WS); flush(C_,WS,5)
    for i in range(32):
        a=2*math.pi*(i+.5)/32; c=P(a,RR+2.15,-.0); pr=[]
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=14,radius=1,location=c); o=bpy.context.object; o.scale=(1.18,2.15,1.12); o.data.materials.append(CAP); o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons))
        for y in(-1.25,1.25): bpy.ops.mesh.primitive_torus_add(location=(c[0],y,c[2]),rotation=(math.pi/2,0,0),major_radius=1.0,minor_radius=.10,major_segments=28,minor_segments=6); bpy.context.object.data.materials.append(WS)
        box(c[0]-.75,c[0]+.75,-1.5,1.5,c[2]-.62,c[2]-.5,WS,.02)
    L=[((0,-3.4,HC),(0,9.5,HC),.95)]; 
    for s in(-1,1): L.append(((0,5,HC),(s*11.5,17,0),.85)); L.append(((0,9.5,HC),(s*4,34,1.5),.09)); L.append(((0,9.5,HC),(s*7,34,1.5),.09))
    flush(L,WS,20); lathe([(-3.5,1.5,0),(-1.4,1.9,0),(1.4,1.9,0),(3.5,1.5,0)],28,m=WS,at=(0,0,0)); o=list(col.objects)[-1]; o.matrix_world=Matrix.Translation((0,0,HC))@Matrix.Rotation(math.pi/2,4,'X')
    box(-15,15,-4.2,4.2,.8,2.0,WS); boxes([(-15+i*1.0,-14.92+i*1.0,-4.2,-4.1,2,3.1) for i in range(31)]+[(-15,15,-4.22,-4.08,3.1,3.2)],WS); box(-9,9,-3,3,2,3.6,GLS)
place(eye,(-1,0,2.0),math.radians(-13),1.0)
# ── County Hall
def block(x0,x1,y0,h,m,fl,n,roof=TILE,rh=6,dep=20):
    box(x0,x1,y0,y0+dep,0,h,m); w=(x1-x0)/n; g=[];s=[]
    for j in range(fl):
        for i in range(n): c=x0+w*(i+.5); z=3+(h-3.4)*j/fl; q=(h-3)/fl; g.append((c-w*.2,c+w*.2,y0-.05,y0+.1,z,z+q*.58)); s+=[(c-w*.28,c+w*.28,y0-.2,y0,z-.18,z),(c-w*.26,c+w*.26,y0-.16,y0,z+q*.58,z+q*.58+.2),(c-.05,c+.05,y0-.1,y0,z,z+q*.58)]
    boxes([q for q in g if R.random()>.12],GLS); boxes([q for q in g if R.random()<.12],LIT); boxes(s+[(x0-.3,x1+.3,y0-.5,y0,h-.2,h+.5),(x0-.2,x1+.2,y0-.35,y0,5.6,6.1)],STR2,.03)
    obj('mr',[(x0-.3,y0-.3,h+.4),(x1+.3,y0-.3,h+.4),(x1-3,y0+6,h+rh),(x0+3,y0+6,h+rh),(x0-.3,y0+dep,h+.4),(x1+.3,y0+dep,h+.4)],[(0,1,2,3),(0,3,4),(1,5,2),(3,2,5,4)],roof)
    for c in np.arange(x0+5,x1-4,7.5): box(c-1.1,c+1.1,y0+1.5,y0+4,h+.4,h+3.2,STR2,.04); box(c-.6,c+.6,y0+1.42,y0+1.6,h+1.0,h+2.6,GLS,0); box(c+2.6,c+4.0,y0+7,y0+8.4,h+rh-2.2,h+rh+2.8,mat('ch',(.5,.3,.2),.9,.4,5,.2),.05)
box(-400,400,24,330,-3,2.2,BLDG,.1); box(-400,400,23.4,24.4,2.2,3.2,STR2,.05); boxes([(-300+i*6,-299.2+i*6,23.2,24.6,2.2,3.9) for i in range(100)],STR2,.05)
block(30,56,48,19,STR,5,9); block(56,84,52,21,STR2,5,10); block(84,112,48,19,STR,5,9)
lathe([(26,3.4,0),(26.5,3.6,0),(31,3.2,0),(31.4,3.7,0),(32,3.4,0),(35,2,0),(38,.3,0),(41,.05,0)],8,m=COPPER,at=(70,60,0),smooth=False)
for k in range(9): x=57.5+k*3.1; column(x,51.2,13,.62,5)
# ── Shard + باژێر
GL=[mat(f'gl{i}',c,.10,.03,2,.05,metal=.55) for i,c in enumerate(((.30,.44,.55),(.38,.50,.58),(.26,.36,.48)))]
def pyr(cx,cy,z0,z1,a0,a1,m): obj('p',[(cx+sx*a,cy+sy*a,z) for z,a in((z0,a0),(z1,a1)) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],m)
def glassy(x,y,w,h,m,k=9):
    pyr(x,y,0,h,w,w,m); g=[(x-w-.1,x+w+.1,y-w-.12,y-w,z,z+.35) for z in np.arange(3.4,h,3.4)]+[(x-w+2*w*q/k-.1,x-w+2*w*q/k+.1,y-w-.14,y-w,0,h) for q in range(k+1)]; boxes(g,WS)
def shard(x,y,h,w):
    for s,dx in((-1,-.16),(1,.16)): 
        V=[(x+(-w if s<0 else 0),y-w,0),(x+(0 if s<0 else w),y-w-(1.2 if s>0 else 0),0),(x+w*.7*s,y+w,0),(x+dx*2,y-1,h if s<0 else h*.965),(x+dx*9,y-.6,h*.955)]; obj('sh',V,[(0,1,3),(0,3,4) if s<0 else (1,4,3),(1,2,3) if s<0 else (1,2,4),(2,0,3)],GL[1 if s<0 else 0])
    g=[]
    for z in np.arange(4,h*.95,3.5): q=w*(1-z/h); g.append((x-q,x+q,y-w*(1-z/h)-1.35*(1-z/h)-.06,y-w*(1-z/h)-1.2*(1-z/h)*.0,z,z+.22))
    boxes(g,WS)
shard(84,190,112,14)
for x,y,w,h,m in((-92,190,9,30,0),(-70,205,8,40,1),(-116,205,10,46,2),(112,205,9,40,2),(122,190,8,34,0),(142,210,10,52,1),(165,195,9,38,2),(38,215,9,36,2),(-140,190,9,34,1)): glassy(x,y,w,h,GL[m])
QC=[mat(f'q{i}',c,.9,.25,3,.12) for i,c in enumerate(((.62,.44,.30),(.70,.62,.50),(.55,.36,.26),(.66,.56,.44)))]
x=-190; i=0
while x<200:
    w=R.uniform(16,24)
    if x+w<28 or x>114: block(x,x+w,62,R.uniform(11,16),QC[i%4],4,int(w/3),SLATE if i%2 else TILE,4.5,16)
    x+=w+.4; i+=1
for q,x in enumerate(range(-150,170,10)): 
    if abs(x)>14: tree(x+R.uniform(-2,2),31+R.uniform(-1,2),R.uniform(8,11),20+q%6)
for x in range(-140,170,13): lamp(x,25.6,5.4)
# پەیاسێ ل پێشیێ
def boat():
    n=24; pr=[]
    for i in range(n+1): t=i/n; pr.append((-11+22*t,1.9*math.sin(math.pi*min(1,max(.0,t*.93+.07)))**.45))
    V=[(x,s*w,z) for z,k in((-.3,.86),(1.5,1)) for s in(-1,1) for x,w in[(a*(1 if z>0 else .95),b*k) for a,b in pr]]; m=n+1; F=[(i,i+1,2*m+i+1,2*m+i) for i in range(n)]+[(m+i+1,m+i,3*m+i,3*m+i+1) for i in range(n)]+[(2*m+i,2*m+i+1,3*m+i+1,3*m+i) for i in range(n)]
    obj('hl',V,F,WHT); box(-8,7.4,-1.55,1.55,1.5,3.5,WHT); box(-7.6,7.0,-1.6,1.6,2.0,3.1,GLS,0); box(-8.3,8,-1.8,1.8,3.5,3.7,WHT); box(3.6,6.6,-1.2,1.2,3.7,5.2,WHT); box(3.4,6.7,-1.25,1.25,4.1,4.9,GLS,0); boxes([(-8+i*.6,-7.95+i*.6,-1.75,-1.7,3.7,4.5) for i in range(19)]+[(-8,3.4,-1.77,-1.68,4.5,4.56)],WHT); box(-10.6,10.2,-1.98,-1.9,1.05,1.3,RED,0)
place(boat,(-14,-38,0),math.radians(4),.85)
water(-170,24,(.02,.13,.20))
end()
