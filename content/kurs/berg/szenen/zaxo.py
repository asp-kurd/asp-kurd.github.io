exec(open('/home/claude/work/b3/lib_a.py',encoding='utf-8').read())
rng=np.random.default_rng(4)
LIME=mat('lime',(.70,.60,.44),.9,.7,5,.2); LIME2=mat('lime2',(.55,.46,.33),.92,.7,5,.22); JOINT=mat('joint',(.26,.21,.15),.95,.5,6,.2); ROCK=mat('rock',(.46,.42,.36),.9,.8,2,.25); GRASS=mat('grass',(.17,.26,.05),.75,0,1,.35); POP=mat('poppy',(.75,.05,.02),.6,var=0); YEL=mat('yel',(.85,.6,.05),.6,var=0)
def fbm(n,beta,seed):
    r=np.random.default_rng(seed); f=np.fft.fftfreq(n)[:,None]**2+np.fft.rfftfreq(n)[None]**2; f[0,0]=1; a=np.fft.irfft2(np.fft.rfft2(r.standard_normal((n,n)))*f**(-beta/4),s=(n,n)); return (a-a.mean())/a.std()
Nz=fbm(512,3.2,9); nz_=lambda x,y,s:Nz[(np.floor(y*s).astype(int))%512,(np.floor(x*s).astype(int))%512]
# ── پرا دەلال
HW=2.4
def top(x): return 4.6+10.9*math.exp(-(abs(x)/15.5)**1.75)
ARCH=[(0,8.6,2.6,1.13),(-17.2,3.3,1.7,1.05),(17.2,3.3,1.7,1.05),(-27,2.4,1.2,1.0),(27,2.4,1.2,1.0),(-35,1.8,.8,1),(35,1.8,.8,1)]
def under(x):
    for c,r,sp,k in ARCH:
        if abs(x-c)<r: return sp+k*math.sqrt(max(r*r-(x-c)**2,0))
    return None
dx=.1; xs=np.arange(-62,62,dx); V=[];F=[]
for x in xs:
    u0,u1=under(x+dx*.5),under(x+dx*.5); lo=-2 if u0 is None else u0; z0,z1=top(x)-.02,top(x+dx)-.02; k=len(V)
    V+= [(x,-HW,lo),(x+dx,-HW,lo),(x+dx,-HW,z1),(x,-HW,z0),(x,HW,lo),(x+dx,HW,lo),(x+dx,HW,z1),(x,HW,z0)]; F+=[(k,k+1,k+2,k+3),(k+5,k+4,k+7,k+6),(k+4,k+5,k+1,k),(k+3,k+2,k+6,k+7)]
    if u0 is None:
        for o_,fl in((under(x-dx*.5),0),(under(x+dx*1.5),1)):
            if o_ is not None: m=k+fl; F.append((m,m+4,m+7 if not fl else m+5-0,m+3-0) if not fl else (k+1,k+5,k+6,k+2))
obj('core',V,F,JOINT)
def stones(items,m,bev=.035):   # items: (ناڤەراست, نیڤ‌مەزناهی, سوڕین ل دۆر y)
    V=[];F=[]
    for (cx,cy,cz),(a,b,c),t in items:
        k=len(V); ct,st=math.cos(t),math.sin(t)
        for sx in(-1,1):
            for sy in(-1,1):
                for sz in(-1,1): X,Zz=sx*a,sz*c; V.append((cx+X*ct+Zz*st,cy+sy*b,cz-X*st+Zz*ct))
        F+=[tuple(k+i for i in q) for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3))]
    o=obj('st',V,F,m); b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=2; return o
I1,I2=[],[]
for c,r,sp,k in ARCH:   # بەرێن کەڤانان
    n=int(math.pi*r/.42)
    for i in range(n):
        a=math.pi*(i+.5)/n; q=r+.36; I1.append(((c+q*math.cos(a),-HW-.04-R.uniform(0,.05),sp+k*q*math.sin(a)),(.36,.12,.42*r/r*.47),-(math.pi/2-a)+math.pi/2 if False else -a))
    for s in(-1,1):
        z=-.3
        while z<sp: I1.append(((c+s*(r+.36),-HW-.04,z+.2),(.36,.12,.19),0)); z+=.4
z=-.4; row=0
while z<15.6:
    h=R.uniform(.30,.44); x=-60+R.uniform(0,.6)
    while x<60:
        w=R.uniform(.45,1.05); cx_,cz_=x+w/2,z+h/2
        ok=cz_+h/2<min(top(x),top(x+w))-.05
        for c,r,sp,k in ARCH:
            for X in(x,cx_,x+w):
                if abs(X-c)<r+.62 and (cz_-h/2<sp or ((X-c)/(r+.62))**2+((cz_-h/2-sp)/(k*(r+.62)))**2<1): ok=False
        if ok: (I1 if R.random()<.62 else I2).append(((cx_,-HW-R.uniform(-.02,.055),cz_),(w/2-.018,.1,h/2-.018),R.uniform(-.012,.012)))
        x+=w
    z+=h
x=-60
while x<60:   # دیوارێ سەری
    w=R.uniform(.7,1.2); s=(top(x+w)-top(x))/w; t=-math.atan(s)
    for y in(-HW+.12,HW-.12): I1.append(((x+w/2,y,(top(x)+top(x+w))/2+.33),(w/2*math.hypot(1,s)-.02,.2,.36+R.uniform(-.03,.05)),t))
    x+=w
stones(I1,LIME); stones(I2,LIME2)
# ── ئەرد و رووبار
n1,n2=420,300; gx=np.linspace(-150,150,n1); gy=np.concatenate([np.linspace(-46,60,200),np.linspace(62,420,100)])
G,Yg=np.meshgrid(gx,gy); mid=6*np.sin(Yg/70)+Yg*.02; wd=np.where(Yg<20,14.5+np.clip(-Yg-6,0,60)*.10,14.5); dd=np.abs(G-mid)-wd
rgh=nz_(G+300,Yg+300,1.7)*.35+nz_(G+300,Yg+300,.5)*.8
Zt=np.where(dd>0,.25+1.9*(1-np.exp(-dd/6))+dd*.05,np.maximum(dd*.35,-3))+rgh*np.clip(dd/5+.4,0,1.6)*.8
obj('erd',[tuple(p) for p in np.stack([G,Yg,Zt],-1).reshape(-1,3)],[(j*n1+i,j*n1+i+1,(j+1)*n1+i+1,(j+1)*n1+i) for j in range(n2-1) for i in range(n1-1)],mat('soil',(.24,.25,.09),.95,.8,4,.35),True)
def hgt(x,y): i=int(np.clip(np.searchsorted(gx,x),0,n1-1)); j=int(np.clip(np.searchsorted(gy,y),0,n2-1)); return float(Zt[j,i])
wm=bpy.data.materials.new('av'); wm.use_nodes=True; N=wm.node_tree.nodes; L=wm.node_tree.links; b=next(q for q in N if q.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(.012,.20,.20,1); b.inputs['Roughness'].default_value=.05; b.inputs['IOR'].default_value=1.33
tc=N.new('ShaderNodeTexCoord'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(.55,1.5,1); q1=N.new('ShaderNodeTexNoise'); q1.inputs['Scale'].default_value=1.1; q1.inputs['Detail'].default_value=5; bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=.42; bp.inputs['Distance'].default_value=.10; L.new(tc.outputs['Object'],mp.inputs[0]); L.new(mp.outputs[0],q1.inputs['Vector']); L.new(q1.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
obj('av',[(-150,-60,0),(150,-60,0),(150,420,0),(-150,420,0)],[(0,1,2,3)],wm)
def rocks(P,m):
    bm=bmesh.new()
    for x,y,z,s in P:
        k=len(bm.verts); r=bmesh.ops.create_icosphere(bm,subdivisions=2,radius=s,matrix=Matrix.Translation((x,y,z))@Matrix.Rotation(R.uniform(0,6),4,'Z')@Matrix.Diagonal((R.uniform(.8,1.4),R.uniform(.8,1.2),R.uniform(.5,.75),1)))
        sd=Vector((R.uniform(0,99),)*3)
        from mathutils import noise as mn
        for v in r['verts']: v.co+=(v.co-Vector((x,y,z)))*mn.noise(v.co*1.1/s*.8+sd)*.45
    me=bpy.data.meshes.new('r'); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new('r',me); col.objects.link(o); me.materials.append(m)
P=[]
for _ in range(1500):
    y=R.uniform(-40,45); s=R.choice((-1,1)); j=6*math.sin(y/70); wd=14.5+max(-y-6,0)*.10; x=j+s*(wd+R.gauss(.8,1.6)); q=abs(R.gauss(0,.33))+.12; P.append((x,y,max(hgt(x,y),-.1)+q*.1,q))
for s in(-1,1):
    for c in(8.6+.7,14): 
        for _ in range(26): P.append((s*(c+R.gauss(0,1.2)),-HW-R.uniform(-1,1.6),R.uniform(-.1,.3),R.uniform(.3,.8)))
rocks(P,ROCK)
# گیا + گول
V=[];F=[];MI=[]
for _ in range(52000):
    y=-40+75*R.random()**1.3; s=R.choice((-1,1)); j=6*math.sin(y/70); wd=14.5+max(-y-6,0)*.10; x=j+s*(wd+1.2+abs(R.gauss(0,13))); z=hgt(x,y)
    if z<.35 or (abs(y)<3 and abs(x)<45): continue
    h=R.uniform(.2,.62); a=R.uniform(0,6.28); w=.03; lx,ly=R.gauss(0,.14),R.gauss(0,.14); k=len(V); V+=[(x-w*math.cos(a),y-w*math.sin(a),z-.08),(x+w*math.cos(a),y+w*math.sin(a),z-.08),(x+lx,y+ly,z+h)]; F.append((k,k+1,k+2)); MI.append(0)
    if R.random()<.05:
        q=R.uniform(.06,.11); k=len(V); X,Y_,Z_=x+lx,y+ly,z+h; V+=[(X-q,Y_,Z_),(X,Y_-q,Z_+.03),(X+q,Y_,Z_),(X,Y_+q,Z_+.05),(X,Y_,Z_+q*1.3)]; F+=[(k,k+1,k+4),(k+1,k+2,k+4),(k+2,k+3,k+4),(k+3,k,k+4)]; MI+=[1 if R.random()<.7 else 2]*4
o=obj('gia',V,F,GRASS); o.data.materials.append(POP); o.data.materials.append(YEL); o.data.polygons.foreach_set('material_index',MI)
# دار
for i,(x,y,h) in enumerate(((-25,9,9),(-33,14,12),(-43,8,11),(24.5,10,8),(31,-13,8.5),(39,-16,10),(47,-13,9),(56,-17,10.5),(36,14,13),(48,18,14),(60,12,13),(-22,-22,5),(70,-12,11))): tree(x,y,h,40+i)
for i in range(46):
    x=R.uniform(-140,140); y=R.uniform(48,170)
    if abs(x-6*math.sin(y/70))>20: tree(x,y,R.uniform(7,13),70+i%5)
# ── چیا
def ridge_(n,seed):
    r=np.random.default_rng(seed); out=0; amp=1; 
    for k,b in enumerate((3.4,3.0,2.8)): a=1-np.abs(fbm(n,b,seed+k))/1.6; out=out+amp*np.clip(a,-1,1); amp*=.42
    return out
def mtn(y0,y1,hmax,seed,m,w=1500):
    n=512; Rr=ridge_(n,seed); nx,ny=420,150; X=np.linspace(-w,w,nx); Yy=np.linspace(y0,y1,ny); ix=((X+w)/(2*w)*n*.98).astype(int); iy=(np.linspace(0,.42,ny)*n).astype(int); H=Rr[np.ix_(iy,ix)]; H=(H-H.min())/(H.max()-H.min()); env=np.sin(np.linspace(0,1,ny)*math.pi)[:,None]**.8; xx=X/w; ev=.62+.38*np.cos(xx*9+seed)*1+.0; Zm=(H**1.5)*env*hmax*ev-6
    GX,GY=np.meshgrid(X,Yy); obj('m',[tuple(p) for p in np.stack([GX,GY,Zm],-1).reshape(-1,3)],[(j*nx+i,j*nx+i+1,(j+1)*nx+i+1,(j+1)*nx+i) for j in range(ny-1) for i in range(nx-1)],m,True)
def mm(name,g,rk,snow):
    m=bpy.data.materials.new(name); m.use_nodes=True; N=m.node_tree.nodes; L=m.node_tree.links; b=next(q for q in N if q.type=='BSDF_PRINCIPLED'); b.inputs['Roughness'].default_value=.95
    ge=N.new('ShaderNodeNewGeometry'); sp=N.new('ShaderNodeSeparateXYZ'); L.new(ge.outputs['Position'],sp.inputs[0]); no=N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value=.02; no.inputs['Detail'].default_value=10; L.new(ge.outputs['Position'],no.inputs['Vector'])
    ma=N.new('ShaderNodeMath'); ma.operation='MULTIPLY_ADD'; L.new(no.outputs[0],ma.inputs[0]); ma.inputs[1].default_value=90; L.new(sp.outputs[2],ma.inputs[2]); mr=N.new('ShaderNodeMapRange'); mr.inputs[1].default_value=45; mr.inputs[2].default_value=45+snow; L.new(ma.outputs[0],mr.inputs[0])
    cr=N.new('ShaderNodeValToRGB'); e=cr.color_ramp.elements; e[0].color=(*g,1); e[0].position=.15; e[1].color=(*rk,1); e[1].position=.5; q=e.new(.80); q.color=(*rk,1); q=e.new(.87); q.color=(.62,.68,.78,1); L.new(mr.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],b.inputs['Base Color']); return m
mtn(330,760,150,31,mm('m1',(.13,.17,.05),(.34,.30,.22),260)); mtn(620,868,330,57,mm('m2',(.20,.22,.12),(.40,.38,.35),210))
exec(open('/home/claude/work/b3/lib_z.py',encoding='utf-8').read())
