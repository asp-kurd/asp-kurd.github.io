# ── کامێرا: ستوونێن راست (shift)
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',cam); col.objects.link(co); sc.camera=co
D=float(A.get('D',66)); cxo=float(A.get('cx',-6)); co.location=(cxo,-D,float(A.get('cz',1.75))); co.rotation_euler=(math.pi/2,0,0); fw=float(A.get("fw",98))   # پانیا دیمەنی ل سەر دەروازەی
cam.sensor_width=36; cam.lens=36*(D-float(A.get('fy',4)))/fw; cam.clip_end=2000
HZ=float(A.get('hz',.80)); cam.shift_y=(HZ-.5)*H/W; cam.shift_x=(.5-(88/361+.012))-(-cxo/fw)*-1*0+(cxo*-1)/fw*-1+0
# ناڤەراستا دەروازەی (x=0) بلا بکەڤیتە ناڤەراستا بەرگێ پێش
cam.shift_x=.5-(88/361)+(0-cxo)/fw
# ئاسمان: پەردەیا پاش
d=900; w=d*36/cam.lens/1; hh=w*H/W; cxw=cxo+cam.shift_x*w; cz=float(A.get('cz',1.75))+cam.shift_y*w
im=bpy.data.images.load('/home/claude/work/b3/'+A.get('sky','sky2')+'.png'); sm=bpy.data.materials.new('sky'); sm.use_nodes=True; N=sm.node_tree.nodes; L=sm.node_tree.links; N.clear(); t=N.new('ShaderNodeTexImage'); t.image=im; t.extension='EXTEND'; e=N.new('ShaderNodeEmission'); e.inputs[1].default_value=2.0*2.2/2.2; o=N.new('ShaderNodeOutputMaterial'); L.new(t.outputs[0],e.inputs[0]); L.new(e.outputs[0],o.inputs[0])
ob=obj('skyp',[(cxw-w/2,d-D,cz-hh/2),(cxw+w/2,d-D,cz-hh/2),(cxw+w/2,d-D,cz+hh/2),(cxw-w/2,d-D,cz+hh/2)],[(0,1,2,3)],sm); uv=ob.data.uv_layers.new(); 
for i,c in enumerate(((0,0),(1,0),(1,1),(0,1))): uv.data[i].uv=(1-c[0],c[1]) if A.get('fl') else c
wd=bpy.data.worlds.new('w'); sc.world=wd; wd.use_nodes=True; bg=next(x for x in wd.node_tree.nodes if x.type=='BACKGROUND'); bg.inputs[0].default_value=(.42,.62,1,1); bg.inputs[1].default_value=.62
def sun(az,el,en,c,ang):
    l=bpy.data.lights.new('s','SUN'); l.energy=en; l.color=c; l.angle=math.radians(ang); o=bpy.data.objects.new('s',l); d_=Vector((math.sin(az)*math.cos(el),math.cos(az)*math.cos(el),math.sin(el))); o.rotation_euler=d_.to_track_quat('Z','Y').to_euler(); col.objects.link(o)
sun(math.radians(float(A.get('az',-128))),math.radians(float(A.get('el',24))),5.2,(1,.74,.44),.9)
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
