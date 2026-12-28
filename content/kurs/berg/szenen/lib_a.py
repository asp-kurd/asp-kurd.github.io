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
def meta(n,els,m,res=.055):
    bm=bmesh.new()
    for (x,y,z),r in els: bmesh.ops.create_icosphere(bm,subdivisions=2,radius=r,matrix=Matrix.Translation((x,y,z)))
    me=bpy.data.meshes.new(n); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(n,me); col.objects.link(o); me.materials.append(m)
    q=o.modifiers.new('r','REMESH'); q.mode='VOXEL'; q.voxel_size=res; q.use_smooth_shade=True; s=o.modifiers.new('s','SMOOTH'); s.iterations=5; s.factor=.5
    return o
def cap(a,b,r0,r1,n=7): a,b=Vector(a),Vector(b); n=max(n,int((b-a).length/(min(r0,r1)*.45))+1); return [(tuple(a.lerp(b,i/(n-1))),r0+(r1-r0)*i/(n-1)) for i in range(n)]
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
