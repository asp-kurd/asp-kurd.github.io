import bpy, math, random, sys, numpy as np, bmesh
from mathutils import Vector, Matrix
A=dict(a.split('=') for a in sys.argv[1:]); PCT=int(A.get('pct',30)); SPP=int(A.get('spp',48)); OUT=A.get('out','r')
W,H=4264,2953  # بەرگێ تەمام: پێش | پشت‌ملی | پاش
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; col=sc.collection; R=random.Random(5)
def mat(n,base,rough=.85,bump=0,scale=3,var=.25,wet=False,metal=0,emit=None,es=1):
    m=bpy.data.materials.new(n); m.use_nodes=True; N=m.node_tree.nodes; L=m.node_tree.links; b=next(x for x in N if x.type=='BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value=(*base,1); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=(*emit,1); b.inputs['Emission Strength'].default_value=es
    if var:
        tc=N.new('ShaderNodeTexCoord'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(1,1,.22); no=N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value=scale*.35; no.inputs['Detail'].default_value=9; no.inputs['Roughness'].default_value=.65
        L.new(tc.outputs['Object'],mp.inputs[0]); L.new(mp.outputs[0],no.inputs['Vector']); cr=N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].position=.3; cr.color_ramp.elements[1].position=.72
        cr.color_ramp.elements[0].color=(*[c*(1-var*2) for c in base],1); cr.color_ramp.elements[1].color=(*[min(1,c*(1+var)) for c in base],1); L.new(no.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],b.inputs['Base Color'])
    if bump:
        n2=N.new('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value=scale*3; n2.inputs['Detail'].default_value=8; bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=bump; bp.inputs['Distance'].default_value=.05; tc=N.new('ShaderNodeTexCoord'); L.new(tc.outputs['Object'],n2.inputs['Vector']); L.new(n2.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
    return m
STONE=mat('stone',(.66,.52,.34),.88,.55,4.5,.15); IRON=mat('iron',(.02,.022,.022),.45,.2,20,.2,metal=.6); BRONZE=mat('bronze',(.13,.30,.23),.5,.3,6,.35,metal=.25); GLOW=mat('glow',(1,.7,.35),.5,var=0,emit=(1,.50,.18),es=9); BARK=mat('bark',(.10,.075,.055),.95,.5,8,.3); LEAF=mat('leaf',(.10,.20,.035),.6,0,1.2,.35); BLDG=mat('bldg',(.60,.50,.38),.9,.3,1,.3); WIN=mat('win',(1,.7,.4),.4,var=0,emit=(1,.62,.30),es=1.2); DGL=mat('dgl',(.03,.05,.08),.04,var=0)
def obj(n,v,f,m,smooth=False):
    me=bpy.data.meshes.new(n); me.from_pydata(v,[],f); me.update(); o=bpy.data.objects.new(n,me); col.objects.link(o); me.materials.append(m)
    if smooth: me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
    return o
def box(x0,x1,y0,y1,z0,z1,m=STONE,bev=.05):
    v=[(x,y,z) for x in(x0,x1) for y in(y0,y1) for z in(z0,z1)]
    o=obj('b',v,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],m)
    if bev: b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=2
    return o
def lathe(prof,n=48,flute=0,k=20,m=STONE,at=(0,0,0),smooth=True):
    v=[];f=[]
    for z,r,fl in prof:
        for i in range(n):
            a=2*math.pi*i/n; q=r*(1-(flute*fl*(1-abs(math.sin(a*k/2))**.7) if False else flute*fl*abs(math.sin(a*k/2))**.8)); v.append((at[0]+q*math.cos(a),at[1]+q*math.sin(a),at[2]+z))
    for j in range(len(prof)-1):
        for i in range(n): f.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
    return obj('l',v,f,m,smooth)
def column(x,y,h=13.6,r=.88,z=0):
    p=[(0,r*1.28,0),(.28,r*1.28,0),(.30,r*1.2,0),(.42,r*1.24,0),(.55,r*1.14,0),(.6,r*1.02,0),(.75,r,1)]+[(.75+(h-1.9)*t,r*(1-.17*t**1.6),1) for t in(.2,.4,.6,.8,1)]+[(h-1.1,r*.84,0),(h-1.0,r*.9,0),(h-.95,r*.84,0),(h-.75,r*.9,0),(h-.5,r*1.2,0),(h-.42,r*1.24,0)]
    lathe(p,160,.075,20,at=(x,y,z)); q=r*1.32; box(x-q,x+q,y-q,y+q,z+h-.42,z+h,bev=.03)
# ── دەروازە
XC=[-14.9,-9.3,-3.75,3.75,9.3,14.9]; YF=4.6
for x in XC:
    column(x,-YF); column(x,YF); box(x-.55,x+.55,-YF+1.1,YF-1.1,0,13.6)
    box(x-.72,x+.72,-YF+1.0,YF-1.0,0,1.1)
X=16.5; Y=YF+1.15
box(-X-.55,X+.55,-Y-.5,Y+.5,-.25,.12); box(-X,X,-Y,Y,13.6,14.9); box(-X-.12,X+.12,-Y-.12,Y+.12,14.9,15.12)
box(-X,X,-Y,Y,15.12,16.75)
n=30
for i in range(n+1):
    x=-X+.45+(2*X-.9)*i/n
    for k in(-1,0,1): box(x+k*.21-.075,x+k*.21+.075,-Y-.13,-Y+.02,15.2,16.62,bev=.02)
    if i<n:   # مێتۆپ: نەخشێن بەرجەستە
        xm=x+(2*X-.9)/n/2; 
        for q in range(3): box(xm-.2+q*.16+R.uniform(-.05,.05),xm-.1+q*.18,-Y-.06,-Y+.02,15.4,15.9+R.uniform(0,.5),bev=.03)
box(-X-.25,X+.25,-Y-.25,Y+.25,16.75,16.98); 
for i in range(70): x=-X+.1+(2*X-.2)*i/69; box(x-.13,x+.13,-Y-.75,-Y-.1,16.98,17.14,bev=.01)
box(-X-.95,X+.95,-Y-.95,Y+.95,17.14,17.5); box(-X-1.1,X+1.1,-Y-1.1,Y+1.1,17.5,17.78)
for k,(a,h) in enumerate(((15.6,.55),(14.2,1.1),(12.8,1.65))): box(-a,a,-Y+.2+k*.3,Y-.2-k*.3,17.78,17.78+h)
box(-11.2,11.2,-Y+.9,Y-.9,19.4,22.0); box(-11.6,11.6,-Y+.55,Y-.55,22.0,22.3); box(-12,12,-Y+.2,Y-.2,22.3,22.6)
for i in range(46):   # نەخشێ مەزن (relief)
    x=-10.4+i*.46+R.uniform(-.1,.1); h=R.uniform(1.2,1.75); lathe([(0,.0,0),(.02,.17,0),(h*.45,.13,0),(h*.7,.2,0),(h*.82,.07,0),(h*.9,.12,0),(h,.0,0)],10,at=(x,-Y+.88,19.75))
box(-5.4,5.4,-3.1,3.1,22.6,23.3); box(-4.9,4.9,-2.7,2.7,23.3,24.0)
# ── کوادریگا (metaballs)
def meta(n,els,m,res=.055):
    bm=bmesh.new()
    for (x,y,z),r in els: bmesh.ops.create_icosphere(bm,subdivisions=2,radius=r,matrix=Matrix.Translation((x,y,z)))
    me=bpy.data.meshes.new(n); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(n,me); col.objects.link(o); me.materials.append(m)
    q=o.modifiers.new('r','REMESH'); q.mode='VOXEL'; q.voxel_size=res; q.use_smooth_shade=True; s=o.modifiers.new('s','SMOOTH'); s.iterations=5; s.factor=.5
    return o
def cap(a,b,r0,r1,n=7): a,b=Vector(a),Vector(b); n=max(n,int((b-a).length/(min(r0,r1)*.45))+1); return [(tuple(a.lerp(b,i/(n-1))),r0+(r1-r0)*i/(n-1)) for i in range(n)]
Z0=24.0
for hi,(hx,lift) in enumerate(((-2.9,1),(-1.0,0),(1.0,0),(2.9,1))):
    an=(-.62,-.2,.2,.62)[hi]; g=lambda x,y,z:(hx+x*math.cos(an)-y*math.sin(an),x*math.sin(an)+y*math.cos(an),Z0+z); tw=.12*(-1 if hx<0 else 1)
    e=cap(g(0,-1.0,1.95),g(0,1.0,1.95),.50,.54,9)+cap(g(0,-1.15,2.15),g(tw,-1.75,3.25),.42,.24,7)+cap(g(tw,-1.75,3.3),g(tw*1.6,-2.35,2.8),.24,.13,6)+cap(g(tw-.1,-1.68,3.45),g(tw-.13,-1.68,3.72),.07,.04)+cap(g(tw+.1,-1.68,3.45),g(tw+.13,-1.68,3.72),.07,.04)+cap(g(0,-.75,2.6),g(tw,-1.5,3.5),.13,.1)
    for lx in(-.27,.27):
        up=(lx>0)==bool(lift)
        e+= cap(g(lx,-1.05,1.6),g(lx,-1.75,1.25),.21,.13,5)+cap(g(lx,-1.75,1.25),g(lx,-1.6,.55),.11,.08,5) if up else cap(g(lx,-1.05,1.6),g(lx,-1.1,.8),.21,.12,5)+cap(g(lx,-1.1,.8),g(lx,-1.08,.08),.1,.11,6)
        e+=cap(g(lx,1.05,1.6),g(lx,1.2,.9),.28,.14,5)+cap(g(lx,1.2,.9),g(lx,1.05,.08),.12,.11,6)
    e+=cap(g(0,1.45,2.1),g(0,1.75,.9),.2,.16,6); meta(f'h{hi}_',e,BRONZE)
g=lambda x,y,z:(x,y+2.3,Z0+z)
lathe([(0,1.25,0),(.1,1.3,0),(1.5,1.35,0),(1.6,1.45,0),(1.7,1.3,0)],32,m=BRONZE,at=(0,2.3,Z0+.5))
e=cap(g(0,0,1.6),g(0,0,3.2),.62,.45,8)+cap(g(0,0,3.2),g(0,0,4.1),.48,.42,5)+[(g(0,-.05,4.85),.36),(g(0,0,4.45),.22)]+cap(g(.35,0,4.1),g(1.0,-.4,4.0),.2,.13,6)+cap(g(-.35,0,4.1),g(-.8,-.6,3.4),.2,.13,6)
for s in(-1,1):
    for q in range(9): e+=cap(g(s*.25,.35,4.1-q*.10),g(s*(1.75-q*.13),.8,5.5-q*.40),.17,.12,8)
meta('vic',e,BRONZE)
lathe([(0,.055,0),(5.2,.045,0)],10,m=BRONZE,at=g(1.02,-.42,1.2))
bpy.ops.mesh.primitive_torus_add(location=g(1.02,-.42,6.95),rotation=(math.pi/2,0,0),major_radius=.52,minor_radius=.1); bpy.context.object.data.materials.append(BRONZE)
box(.98,1.06,1.83,1.91,Z0+6.6,Z0+7.3,BRONZE,0); box(.68,1.36,1.83,1.91,Z0+6.93,Z0+7.0,BRONZE,0)
e=cap(g(1.02,-.42,7.55),g(1.02,-.42,7.95),.2,.14,4)
for s in(-1,1): e+=cap(g(1.02,-.42,7.7),g(1.02+s*.75,-.42,8.0),.15,.08,6)
meta('eagle',e,BRONZE,.035)
# ── خانیێن لایان
def temple(cx,cy,w,d,h):
    for i in range(6): column(cx-w/2+w*i/5,cy-d/2,h,.48)
    box(cx-w/2-.2,cx+w/2+.2,cy-d/2+2.2,cy+d/2,0,h); w2=w/2+.9
    box(cx-w2,cx+w2,cy-d/2-.8,cy+d/2+.6,h,h+1.5); box(cx-w2-.35,cx+w2+.35,cy-d/2-1.15,cy+d/2+.9,h+1.5,h+1.85)
    a=w2+.35; y0,y1=cy-d/2-1.1,cy+d/2+.9; z=h+1.85
    o=obj('ped',[(cx-a,y0,z),(cx+a,y0,z),(cx,y0,z+2.3),(cx-a,y1,z),(cx+a,y1,z),(cx,y1,z+2.3)],[(0,1,2),(3,5,4),(0,3,4,1),(1,4,5,2),(2,5,3,0)],STONE)
for s in(-1,1): temple(s*24.6,-3.0,10.4,17,7.6); box(s*24.6-6,s*24.6+6,2,12,0,8)
# ── ئاڤاهیێن لایان (Haus Liebermann / Sommer) و یێن دوور
def haus(x0,x1,y0,y1,h,fl,wn,lit=.13):
    box(x0,x1,y0,y1,0,h,BLDG); box(x0-.4,x1+.4,y0-.4,y1,h,h+.5,BLDG); box(x0-.15,x1+.15,y0-.15,y1,4.6,4.9,BLDG)
    for j in range(fl):
        for i in range(wn):
            x=x0+(x1-x0)*(i+.5)/wn; z=1.4+(h-1.6)*j/fl; ww=(x1-x0)/wn*.24; hh=(h/fl)*.56
            box(x-ww,x+ww,y0-.03,y0+.2,z,z+hh,WIN if R.random()<lit else DGL,0); box(x-.05,x+.05,y0-.07,y0,z,z+hh,BLDG,0); box(x-ww,x+ww,y0-.07,y0,z+hh*.62,z+hh*.67,BLDG,0); box(x-ww-.18,x+ww+.18,y0-.16,y0+.1,z+hh,z+hh+.22,BLDG,0); box(x-ww-.14,x+ww+.14,y0-.2,y0+.1,z-.2,z,BLDG,0)
haus(33,62,-6,16,17.5,4,10); haus(-60,-33,-6,16,17.5,4,9); haus(62,95,-7,16,20,5,11); haus(-90,-62,-14,16,22,5,9); haus(95,130,-7,16,19,4,12); 
for i in range(26): x=-150+i*12+R.uniform(-4,4); box(x,x+R.uniform(8,14),130+R.uniform(0,40),190,0,R.uniform(9,17),BLDG,0)
# ── دار
def tree(x,y,h,seed,leaf=True):
    r=random.Random(seed); V=[];F=[];LV=[];LF=[]
    def seg(a,b,ra,rb):
        d=(b-a).normalized(); u=d.orthogonal().normalized(); w=d.cross(u); i0=len(V)
        for p,q in((a,ra),(b,rb)):
            for k in range(6): t=k*math.pi/3; V.append(p+(u*math.cos(t)+w*math.sin(t))*q)
        for k in range(6): F.append((i0+k,i0+(k+1)%6,i0+6+(k+1)%6,i0+6+k))
    def grow(p,d,l,ra,dep):
        n=3; q=p
        for i in range(n):
            d=(d+Vector((r.gauss(0,.12),r.gauss(0,.12),r.gauss(.07,.08)))).normalized(); t=q+d*l/n; seg(q,t,ra*(1-.25*i/n),ra*(1-.25*(i+1)/n)); q=t
            if dep>=3 and leaf:
                for _ in range(8):
                    c=q+Vector((r.gauss(0,.6),r.gauss(0,.6),r.gauss(0,.55))); a=Vector((r.gauss(0,1),r.gauss(0,1),r.gauss(0,1))).normalized()*r.uniform(.10,.2); b=a.orthogonal().normalized()*a.length*.7; k=len(LV); LV.extend((c-a,c+b,c+a,c-b)); LF.append((k,k+1,k+2,k+3))
        if dep in(1,2):
            for _ in range(2):
                ax=Vector((r.gauss(0,1),r.gauss(0,1),.1)).normalized(); grow(p.lerp(q,r.uniform(.35,.8)),(Matrix.Rotation(r.uniform(.7,1.1),3,ax)@d),l*.62,ra*.5,dep+2)
        if dep<6:
            for _ in range(3 if dep<5 else 2):
                ax=Vector((r.gauss(0,1),r.gauss(0,1),r.gauss(0,.4))).normalized(); grow(q,(Matrix.Rotation(r.uniform(.3,.75),3,ax)@d),l*r.uniform(.66,.84),ra*.62,dep+1)
    grow(Vector((x,y,0)),Vector((0,0,1)),h*.27,h*.021,0); obj('t',V,F,BARK); leaf and obj('tl',LV,LF,LEAF)
for i,(x,y,h) in enumerate(((37,-13,11.5),(47,-16,12.5),(57.5,-18,13.5),(68,-20,14),(79,-24,15),(-31.5,-22,12),(24,-11.5,7.5))): tree(x,y,h,20+i)
for i in range(30): tree(-140+i*10+R.uniform(-3,3),44+R.uniform(0,60),R.uniform(12,17),60+i%6)
# ── چرایێن کەڤن
def lamp(x,y,h=5.2):
    lathe([(0,.32,0),(.15,.34,0),(.2,.24,0),(.55,.2,0),(.65,.25,0),(.75,.13,0),(1.2,.1,0),(1.25,.14,0),(1.3,.085,0),(h-.9,.06,0),(h-.85,.11,0),(h-.8,.06,0),(h-.35,.05,0),(h-.3,.16,0),(h-.25,.2,0)],24,m=IRON,at=(x,y,0))
    box(x-.42,x+.42,y-.035,y+.035,h-1.05,h-.98,IRON,.01)
    lathe([(0,.15,0),(.02,.16,0),(.62,.27,0),(.63,.0,0)],6,m=GLOW,at=(x,y,h-.22),smooth=False)
    for k in range(6): a=k*math.pi/3; c,s=math.cos(a),math.sin(a); p=[(x+c*.17,y+s*.17,h-.24),(x+c*.29,y+s*.29,h+.42)]; v=[]; 
    lathe([(0,.36,0),(.04,.36,0),(.22,.16,0),(.3,.14,0),(.34,.05,0),(.5,.0,0)],6,m=IRON,at=(x,y,h+.4),smooth=False)
    l=bpy.data.lights.new('p','POINT'); l.energy=60; l.color=(1,.52,.2); l.shadow_soft_size=.25; o=bpy.data.objects.new('p',l); o.location=(x,y-.0,h+.95); col.objects.link(o)
for x,y in((-19.5,-26),(20.5,-17),(-13.5,-41),(31,-22),(43,-27),(62,-34)): lamp(x,y)
for x in (-12.1,-6.5,0,6.5,12.1):
    for y,en in ((-YF-2.6,330),(0,420)):
        l=bpy.data.lights.new('u','SPOT'); l.energy=en*1.2; l.color=(1,.60,.30); l.spot_size=math.radians(95); l.spot_blend=1; l.shadow_soft_size=.3; o=bpy.data.objects.new('u',l); o.location=(x,y-(1.6 if y else 0),.35); o.rotation_euler=(math.pi-(.32 if y else 0)*-1,0,0); col.objects.link(o)
for x in(-8,0,8):
    l=bpy.data.lights.new('u','SPOT'); l.energy=300; l.color=(1,.66,.38); l.spot_size=math.radians(70); l.spot_blend=1; l.shadow_soft_size=.4; o=bpy.data.objects.new('u',l); o.location=(x,-Y-.5,18.3); o.rotation_euler=(math.pi+.35,0,0); col.objects.link(o)
# ── ئەرد: بەرێن تەڕ
gm=bpy.data.materials.new('ground'); gm.use_nodes=True; N=gm.node_tree.nodes; L=gm.node_tree.links; b=next(x for x in N if x.type=='BSDF_PRINCIPLED'); tc=N.new('ShaderNodeTexCoord')
br=N.new('ShaderNodeTexBrick'); br.inputs['Scale'].default_value=1; br.inputs['Brick Width'].default_value=.62; br.inputs['Row Height'].default_value=.4; br.inputs['Mortar Size'].default_value=.028; br.inputs['Mortar Smooth'].default_value=.5; br.inputs['Color1'].default_value=(.17,.16,.15,1); br.inputs['Color2'].default_value=(.30,.28,.255,1); br.inputs['Mortar'].default_value=(.05,.047,.045,1)
nz=N.new('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value=.16; nz.inputs['Detail'].default_value=7; nd=N.new('ShaderNodeTexNoise'); nd.inputs['Scale'].default_value=9; nd.inputs['Detail'].default_value=8; nl=N.new('ShaderNodeTexNoise'); nl.inputs['Scale'].default_value=1.7
for q in(br,nz,nd,nl): L.new(tc.outputs['Object'],q.inputs['Vector'])
cr=N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].position=.40; cr.color_ramp.elements[0].color=(.05,)*3+(1,); cr.color_ramp.elements[1].position=.62; cr.color_ramp.elements[1].color=(.42,)*3+(1,); L.new(nz.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],b.inputs['Roughness']); L.new(br.outputs['Color'],b.inputs['Base Color'])
mx=N.new('ShaderNodeMath'); mx.operation='MULTIPLY_ADD'; L.new(br.outputs['Fac'],mx.inputs[0]); mx.inputs[1].default_value=-1.0; L.new(nd.outputs[0],mx.inputs[2]); m2=N.new('ShaderNodeMath'); m2.operation='MULTIPLY_ADD'; L.new(nl.outputs[0],m2.inputs[0]); m2.inputs[1].default_value=1.3; L.new(mx.outputs[0],m2.inputs[2])
mw=N.new('ShaderNodeMath'); mw.operation='MULTIPLY'; L.new(m2.outputs[0],mw.inputs[0]); L.new(cr.outputs[0],mw.inputs[1]); bp=N.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=1.0; bp.inputs['Distance'].default_value=.05; L.new(mw.outputs[0],bp.inputs['Height']); L.new(bp.outputs[0],b.inputs['Normal'])
obj('ground',[(-400,-90,0),(400,-90,0),(400,400,0),(-400,400,0)],[(0,1,2,3)],gm)
# ── کامێرا: ستوونێن راست (shift)
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); col.objects.link(co); sc.camera=co
D=66; cxo=-6.0; co.location=(cxo,-D,1.75); co.rotation_euler=(math.pi/2,0,0); fw=float(A.get("fw",98))   # پانیا دیمەنی ل سەر دەروازەی
cam.sensor_width=36; cam.lens=36*(D-4)/fw; cam.clip_end=2000
HZ=.80; cam.shift_y=(HZ-.5)*H/W; cam.shift_x=(.5-(88/361+.012))-(-cxo/fw)*-1*0+(cxo*-1)/fw*-1+0
# ناڤەراستا دەروازەی (x=0) بلا بکەڤیتە ناڤەراستا بەرگێ پێش
cam.shift_x=.5-(88/361)+(0-cxo)/fw
# ئاسمان: پەردەیا پاش
d=900; w=d*36/cam.lens/1; hh=w*H/W; cxw=cxo+cam.shift_x*w; cz=1.75+cam.shift_y*w
im=bpy.data.images.load('/home/claude/work/b3/sky2.png'); sm=bpy.data.materials.new('sky'); sm.use_nodes=True; N=sm.node_tree.nodes; L=sm.node_tree.links; N.clear(); t=N.new('ShaderNodeTexImage'); t.image=im; t.extension='EXTEND'; e=N.new('ShaderNodeEmission'); e.inputs[1].default_value=2.0*2.2/2.2; o=N.new('ShaderNodeOutputMaterial'); L.new(t.outputs[0],e.inputs[0]); L.new(e.outputs[0],o.inputs[0])
ob=obj('skyp',[(cxw-w/2,d-D,cz-hh/2),(cxw+w/2,d-D,cz-hh/2),(cxw+w/2,d-D,cz+hh/2),(cxw-w/2,d-D,cz+hh/2)],[(0,1,2,3)],sm); uv=ob.data.uv_layers.new(); 
for i,c in enumerate(((0,0),(1,0),(1,1),(0,1))): uv.data[i].uv=c
wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; bg=next(x for x in wd.node_tree.nodes if x.type=='BACKGROUND'); bg.inputs[0].default_value=(.42,.62,1,1); bg.inputs[1].default_value=.62
def sun(az,el,en,c,ang):
    l=bpy.data.lights.new('s','SUN'); l.energy=en; l.color=c; l.angle=math.radians(ang); o=bpy.data.objects.new('s',l); d_=Vector((math.sin(az)*math.cos(el),math.cos(az)*math.cos(el),math.sin(el))); o.rotation_euler=d_.to_track_quat('Z','Y').to_euler(); col.objects.link(o)
sun(math.radians(-128),math.radians(24),5.2,(1,.74,.44),.9)
r=sc.render; r.engine='CYCLES'; r.resolution_x=W; r.resolution_y=H; r.resolution_percentage=PCT; sc.cycles.samples=SPP; sc.cycles.use_adaptive_sampling=True; sc.cycles.adaptive_threshold=.03; sc.cycles.max_bounces=5; sc.cycles.use_denoising=True
sc.cycles.sample_clamp_indirect=4; r.threads_mode='AUTO'; r.use_persistent_data=False
vl=sc.view_layers[0]; vl.use_pass_z=True; sc.view_settings.view_transform='Standard'
s=r.image_settings; 
try: s.media_type='MULTI_LAYER_IMAGE'
except Exception as ex: print(ex)
s.file_format='OPEN_EXR_MULTILAYER'; s.color_depth='16'; r.filepath=f'/home/claude/work/b3/{OUT}.exr'
if 'b' in A:
    q=[float(v) for v in A['b'].split(',')]; r.use_border=True; r.use_crop_to_border=False; r.border_min_x,r.border_max_x,r.border_min_y,r.border_max_y=q
import time; t0=time.time(); bpy.ops.render.render(write_still=True); print('done',time.time()-t0)
im=bpy.data.images.load(r.filepath); print(im.size[:],im.type)
