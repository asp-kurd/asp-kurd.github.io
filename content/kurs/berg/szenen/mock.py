import sys; sys.argv+=['pct=50'] if not any('pct' in a for a in sys.argv) else []
exec(open('/home/claude/work/b3/lib_a.py',encoding='utf-8').read())
import json
SPW=9; TW=2*176+SPW
def texmat(f):
    m=bpy.data.materials.new('c'); m.use_nodes=True; N=m.node_tree.nodes; L=m.node_tree.links; b=next(q for q in N if q.type=='BSDF_PRINCIPLED'); t=N.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(f); L.new(t.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.32; b.inputs['Coat Weight'].default_value=.35; b.inputs['Coat Roughness'].default_value=.12; return m
PAP=bpy.data.materials.new('pap'); PAP.use_nodes=True; N=PAP.node_tree.nodes; L=PAP.node_tree.links; b=next(q for q in N if q.type=='BSDF_PRINCIPLED'); tc=N.new('ShaderNodeTexCoord'); mp=N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(.2,160,.2); no=N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value=2; cr=N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].color=(.62,.58,.50,1); cr.color_ramp.elements[1].color=(.93,.90,.84,1); cr.color_ramp.elements[0].position=.35; cr.color_ramp.elements[1].position=.6; L.new(tc.outputs['Object'],mp.inputs[0]); L.new(mp.outputs[0],no.inputs['Vector']); L.new(no.outputs[0],cr.inputs[0]); L.new(cr.outputs[0],b.inputs['Base Color']); b.inputs['Roughness'].default_value=.9
def book(tex,x,y,rot,lean=0,back=False):
    w,h,t=1.76,2.5,.09; m=texmat(tex); u1,u2=176/TW,(176+SPW)/TW
    # پێش ل -y؛ پشتملی ل لایێ راستێ (+x) — کتێبا راست بۆ چەپ
    v=[(-w/2,0,0),(w/2,0,0),(w/2,0,h),(-w/2,0,h),(-w/2,t,0),(w/2,t,0),(w/2,t,h),(-w/2,t,h)]
    f=[(0,1,2,3),(1,5,6,2),(5,4,7,6),(3,2,6,7),(1,0,4,5),(4,0,3,7)]
    o=obj('bk',v,f,m); o.data.materials.append(PAP); uv=o.data.uv_layers.new()
    UV=[(0,0),(u1,0),(u1,1),(0,1), (u1,0),(u2,0),(u2,1),(u1,1), (u2,0),(1,0),(1,1),(u2,1)]
    for i,c in enumerate(UV): uv.data[i].uv=c
    for i in(3,4,5): o.data.polygons[i].material_index=1
    # لاپەڕ هندەکێ ژۆرتر
    bv=o.modifiers.new('b','BEVEL'); bv.width=.006; bv.segments=3
    o.location=(x,y,0); o.rotation_euler=(lean,0,rot+(math.pi if back else 0)); return o
S=json.loads(A['books']) if 'books' in A else []
for q in S: book(*q)
TBL=mat('tbl',(.80,.74,.65),.55,.12,3,.06); WAL=mat('wal',(.80,.78,.74),.95,.25,2,.04)
# دیوار + مێز ب گۆشەیەکا نەرم
pts=[(-3.2,0)]+[(2.6+0,0)]+[(2.6+.9*math.sin(a),.9-.9*math.cos(a)) for a in np.linspace(0,math.pi/2,16)]+[(3.5,9)]
V=[(x,y,z) for y,z in [(-9,0)]+pts for x in(-14,14)]; F=[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(pts))]; obj('cyc',V,F,WAL,True)
if 'leaf' in A:   # سیبەرا بەلگان
    nb=set(col.objects); tree(0,0,5.2,int(A['leaf'])); bpy.context.view_layer.update()
    for o in set(col.objects)-nb: o.matrix_world=Matrix.Translation((-8.2,-4.6,1.4))@Matrix.Scale(1.0,4)@o.matrix_world
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); col.objects.link(co); sc.camera=co; cam.lens=float(A.get('lens',62)); cam.sensor_width=36
cp=Vector(eval(A.get('cam','(-1.6,-8.6,2.0)'))); tg=Vector(eval(A.get('tgt','(0,0,1.18)'))); co.location=cp; co.rotation_euler=(tg-cp).to_track_quat('-Z','Y').to_euler(); cam.dof.use_dof=True; cam.dof.focus_distance=(tg-cp).length-.2; cam.dof.aperture_fstop=float(A.get('f',5.6))
wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; bg=next(x for x in wd.node_tree.nodes if x.type=='BACKGROUND'); bg.inputs[0].default_value=(.80,.88,1,1); bg.inputs[1].default_value=.62
def sun(az,el,en,c,ang):
    l=bpy.data.lights.new('s','SUN'); l.energy=en; l.color=c; l.angle=math.radians(ang); o=bpy.data.objects.new('s',l); d_=Vector((math.sin(az)*math.cos(el),math.cos(az)*math.cos(el),math.sin(el))); o.rotation_euler=d_.to_track_quat('Z','Y').to_euler(); col.objects.link(o)
sun(math.radians(float(A.get('az',-152))),math.radians(float(A.get('el',36))),float(A.get('su',2.3)),(1,.86,.68),1.2)
def area(loc,to,sz,en,c=(1,1,1)):
    l=bpy.data.lights.new('a','AREA'); l.size=sz; l.energy=en; l.color=c; o=bpy.data.objects.new('a',l); o.location=loc; o.rotation_euler=(Vector(loc)-Vector(to)).to_track_quat('Z','Y').to_euler(); col.objects.link(o)
area((5,-6,5),(0,0,1),4,170,(.95,.97,1))
r=sc.render; r.engine='CYCLES'; r.resolution_x=int(A.get('w',3000)); r.resolution_y=int(A.get('h',2250)); r.resolution_percentage=PCT; sc.cycles.samples=SPP; sc.cycles.use_adaptive_sampling=True; sc.cycles.adaptive_threshold=.02; sc.cycles.max_bounces=6; sc.cycles.use_denoising=True
sc.view_settings.view_transform='Standard'; sc.view_settings.exposure=float(A.get('ex',0)); r.image_settings.file_format='PNG'; r.filepath=f'/home/claude/work/b3/{OUT}.png'
import time; t0=time.time(); bpy.ops.render.render(write_still=True); print('done',time.time()-t0)
