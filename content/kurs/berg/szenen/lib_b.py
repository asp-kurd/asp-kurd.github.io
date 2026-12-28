exec(open('/home/claude/work/b3/lib_a.py',encoding='utf-8').read())
rng=np.random.default_rng(4)
def fbm(n,beta,seed):
    r=np.random.default_rng(seed); f=np.fft.fftfreq(n)[:,None]**2+np.fft.rfftfreq(n)[None]**2; f[0,0]=1; a=np.fft.irfft2(np.fft.rfft2(r.standard_normal((n,n)))*f**(-beta/4),s=(n,n)); return (a-a.mean())/a.std()
Nz=fbm(512,3.2,9); nz_=lambda x,y,s:Nz[(np.floor(y*s).astype(int))%512,(np.floor(x*s).astype(int))%512]
def stones(items,m,bev=.035):   # items: (ناڤەراست, نیڤ‌مەزناهی, سوڕین ل دۆر y)
    V=[];F=[]
    for (cx,cy,cz),(a,b,c),t in items:
        k=len(V); ct,st=math.cos(t),math.sin(t)
        for sx in(-1,1):
            for sy in(-1,1):
                for sz in(-1,1): X,Zz=sx*a,sz*c; V.append((cx+X*ct+Zz*st,cy+sy*b,cz-X*st+Zz*ct))
        F+=[tuple(k+i for i in q) for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3))]
    o=obj('st',V,F,m); b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=2; return o
def rocks(P,m):
    bm=bmesh.new()
    for x,y,z,s in P:
        k=len(bm.verts); r=bmesh.ops.create_icosphere(bm,subdivisions=2,radius=s,matrix=Matrix.Translation((x,y,z))@Matrix.Rotation(R.uniform(0,6),4,'Z')@Matrix.Diagonal((R.uniform(.8,1.4),R.uniform(.8,1.2),R.uniform(.5,.75),1)))
        sd=Vector((R.uniform(0,99),)*3)
        from mathutils import noise as mn
        for v in r['verts']: v.co+=(v.co-Vector((x,y,z)))*mn.noise(v.co*1.1/s*.8+sd)*.45
    me=bpy.data.meshes.new('r'); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new('r',me); col.objects.link(o); me.materials.append(m)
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
def pin(x,y,z,h,r=.35,m=None): m=m or STONE; lathe([(0,r,0),(h*.45,r,0),(h*.47,r*1.35,0),(h*.52,r*1.35,0),(h*.55,r*.85,0),(h*.93,r*.12,0),(h*.94,r*.3,0),(h*.97,r*.3,0),(h,.0,0)],8,m=m,at=(x,y,z),smooth=False)
def pyr(cx,cy,z0,z1,a0,a1,m): obj('p',[(cx+sx*a,cy+sy*a,z) for z,a in((z0,a0),(z1,a1)) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],m)
def lamp(x,y,h=5.2):
    lathe([(0,.32,0),(.15,.34,0),(.2,.24,0),(.55,.2,0),(.65,.25,0),(.75,.13,0),(1.2,.1,0),(1.25,.14,0),(1.3,.085,0),(h-.9,.06,0),(h-.85,.11,0),(h-.8,.06,0),(h-.35,.05,0),(h-.3,.16,0),(h-.25,.2,0)],24,m=IRON,at=(x,y,0))
    box(x-.42,x+.42,y-.035,y+.035,h-1.05,h-.98,IRON,.01)
    lathe([(0,.15,0),(.02,.16,0),(.62,.27,0),(.63,.0,0)],6,m=GLOW,at=(x,y,h-.22),smooth=False)
    for k in range(6): a=k*math.pi/3; c,s=math.cos(a),math.sin(a); p=[(x+c*.17,y+s*.17,h-.24),(x+c*.29,y+s*.29,h+.42)]; v=[]; 
    lathe([(0,.36,0),(.04,.36,0),(.22,.16,0),(.3,.14,0),(.34,.05,0),(.5,.0,0)],6,m=IRON,at=(x,y,h+.4),smooth=False)
    l=bpy.data.lights.new('p','POINT'); l.energy=60; l.color=(1,.52,.2); l.shadow_soft_size=.25; o=bpy.data.objects.new('p',l); o.location=(x,y-.0,h+.95); col.objects.link(o)
def pave(y0=-150,y1=400):
    # ── ئەرد: بەرێن تەڕ
    gm=bpy.data.materials.new('ground'); gm.use_nodes=True; N=gm.node_tree.nodes; L=gm.node_tree.links; b=next(x for x in N if x.type=='BSDF_PRINCIPLED'); tc=N.new('ShaderNodeTexCoord')
    br=N.new('ShaderNodeTexBrick'); br.inputs['Scale'].default_value=1; br.inputs['Brick Width'].default_value=.62; br.inputs['Row Height'].default_value=.4; br.inputs['Mortar Size'].default_value=.028; br.inputs['Mortar Smooth'].default_value=.5; br.inputs['Color1'].default_value=(.17,.16,.15,1); br.inputs['Color2'].default_value=(.30,.28,.255,1); br.inputs['Mortar'].default_value=(.05,.047,.045,1)
    nz=N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value=.16; nz.inputs['Detail'].default_value=7; nd=N.new('ShaderNodeTexNoise'); nd.inputs['Scale'].default_value=9; nd.inputs['Detail'].default_value=8; nl=N.new('ShaderNodeTexNoise'); nl.inputs['Scale'].default_value=1.7
    for q in(br,nz,nd,nl): L.new(tc.outputs['Object'],q.inputs['Vector'])
    cr=N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].position=.40; cr.color_ramp.elements[0].color=(.05,)*3+(1,); cr.color_ramp.elements[1].position=.62; cr.color_ramp.elements[1].color=(.42,)*3+(1,); L.new(nz.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],b.inputs['Roughness']); L.new(br.outputs['Color'],b.inputs['Base Color'])
    mx=N.new('ShaderNodeMath'); mx.operation='MULTIPLY_ADD'; L.new(br.outputs['Fac'],mx.inputs[0]); mx.inputs[1].default_value=-1.0; L.new(nd.outputs[0],mx.inputs[2]); m2=N.new('ShaderNodeMath'); m2.operation='MULTIPLY_ADD'; L.new(nl.outputs[0],m2.inputs[0]); m2.inputs[1].default_value=1.3; L.new(mx.outputs[0],m2.inputs[2])
    mw=N.new('ShaderNodeMath'); mw.operation='MULTIPLY'; L.new(m2.outputs[0],mw.inputs[0]); L.new(cr.outputs[0],mw.inputs[1]); bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=1.0; bp.inputs['Distance'].default_value=.05; L.new(mw.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
    obj('ground',[(-400,y0,0),(400,y0,0),(400,y1,0),(-400,y1,0)],[(0,1,2,3)],gm)

DRK=mat('drk',(.10,.11,.12),.5,.2,5,.2,metal=.3); GOLD=mat('gold',(.95,.62,.16),.28,.1,5,0,metal=1); BLK=mat('blk',(.02,.03,.07),.3,var=0); GLS=mat('gls',(.03,.05,.07),.05,var=0); LIT=mat('lit',(1,.8,.5),.4,var=0,emit=(1,.72,.38),es=1.4); WHT=mat('wht',(.8,.78,.72),.5,var=0); RED=mat('red',(.72,.02,.02),.25,var=0)
ROCK=mat('rock',(.46,.42,.36),.9,.8,2,.25); GRASS=mat('grass',(.17,.26,.05),.8,.4,1,.35); COPPER=mat('copper',(.16,.42,.34),.55,.3,4,.25,metal=.2); SLATE=mat('slate',(.12,.13,.15),.6,.3,6,.25); TILE=mat('tile',(.50,.17,.08),.8,.6,7,.3)
def boxes(items,m,bev=0):   # گەلەک سندۆق د ئێک مێش دا: (x0,x1,y0,y1,z0,z1)
    V=[];F=[]
    for x0,x1,y0,y1,z0,z1 in items:
        k=len(V); V+=[(x,y,z) for x in(x0,x1) for y in(y0,y1) for z in(z0,z1)]; F+=[tuple(k+i for i in q) for q in((0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3))]
    if not V: return
    o=obj('bx',V,F,m)
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=1
    return o
def arch(cx,y,z0,w,h,d,m,n=9,point=1.0):   # پەنجەرا ب کەڤان: w پانی، h بلنداهیا راست، point>1 = گۆتیک
    P=[(cx-w/2,z0),(cx+w/2,z0)]
    for i in range(n+1): a=math.pi*i/n; P.append((cx+w/2*math.cos(a)*(1 if point==1 else (1-.12*math.sin(a))),z0+h+w/2*point*max(0,math.sin(a))**(1 if point==1 else 1.25)))
    k=len(P); V=[(x,y,z) for x,z in P]+[(x,y+d,z) for x,z in P]; F=[tuple(range(k)),tuple(range(2*k-1,k-1,-1))]+[(i,(i+1)%k,k+(i+1)%k,k+i) for i in range(k)]; return obj('ar',V,F,m)
def water(y0=-150,y1=400,col_=(.012,.13,.20),z=0,x=500,amp=.42,sc=(.55,1.5)):
    wm=bpy.data.materials.new('av'); wm.use_nodes=True; N=wm.node_tree.nodes; L=wm.node_tree.links; b=next(q for q in N if q.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(*col_,1); b.inputs['Roughness'].default_value=.05; b.inputs['IOR'].default_value=1.33
    tc=N.new('ShaderNodeTexCoord'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(*sc,1); q1=N.new('ShaderNodeTexNoise'); q1.inputs['Scale'].default_value=1.1; q1.inputs['Detail'].default_value=5; bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=amp; bp.inputs['Distance'].default_value=.10; L.new(tc.outputs['Object'],mp.inputs[0]); L.new(mp.outputs[0],q1.inputs['Vector']); L.new(q1.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
    obj('av',[(-x,y0,z),(x,y0,z),(x,y1,z),(-x,y1,z)],[(0,1,2,3)],wm)
def place(fn,loc=(0,0,0),rot=0,s=1):   # تشتەکی چێکە، پاشی بگوهێزە
    n0=set(col.objects); fn(); bpy.context.view_layer.update(); M_=Matrix.Translation(loc)@Matrix.Rotation(rot,4,'Z')@Matrix.Scale(s,4)
    for o in set(col.objects)-n0: o.matrix_world=M_@o.matrix_world
def house(x0,x1,y0,h,m,roof=TILE,dep=9,fl=4,wn=3,gable=True,win=None,rh=None):
    box(x0,x1,y0,y0+dep,0,h,m); W_=[];S_=[]; w=(x1-x0)/wn
    for j in range(fl):
        for i in range(wn):
            c=x0+w*(i+.5); z=1.1+(h-1)*j/fl; W_.append((c-w*.2,c+w*.2,y0-.04,y0+.1,z,z+h/fl*.5)); S_.append((c-w*.27,c+w*.27,y0-.12,y0+.05,z-.12,z)); S_.append((c-w*.27,c+w*.27,y0-.10,y0+.05,z+h/fl*.5,z+h/fl*.5+.12)); S_.append((c-.04,c+.04,y0-.07,y0+.05,z,z+h/fl*.5))
    boxes([q for q in W_ if R.random()>.16],GLS); boxes([q for q in W_ if R.random()<.10],LIT); boxes(S_,WHT)
    rh=rh or (x1-x0)*(.75 if gable else .4); c=(x0+x1)/2; e=.25
    if gable: obj('rf',[(x0-e,y0-e,h),(x1+e,y0-e,h),(c,y0-e,h+rh),(x0-e,y0+dep,h),(x1+e,y0+dep,h),(c,y0+dep,h+rh)],[(1,4,5,2),(3,0,2,5)],roof); obj('gb',[(x0,y0,h-.02),(x1,y0,h-.02),(c,y0,h+rh-.35)],[(0,1,2)],m); boxes([(c-w*.18,c+w*.18,y0-.05,y0+.1,h+.6,h+.6+h/fl*.45)],GLS)
    else: obj('rf',[(x0-e,y0-e,h),(x1+e,y0-e,h),(x1+e,y0+dep+e,h),(x0-e,y0+dep+e,h),(x0,y0+dep*.5,h+rh),(x1,y0+dep*.5,h+rh)],[(0,1,5,4),(2,3,4,5),(1,2,5),(3,0,4)],roof)
def end(): exec(open('/home/claude/work/b3/lib_z.py',encoding='utf-8').read(),globals())
