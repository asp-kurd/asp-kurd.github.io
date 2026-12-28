exec(open('/home/claude/work/b3/lib_a.py',encoding='utf-8').read())
HON=mat('hon',(.74,.56,.32),.85,.5,4,.16); DRK=mat('drk',(.10,.11,.12),.5,.2,5,.2,metal=.3); GOLD=mat('gold',(.95,.62,.16),.28,.1,5,0,metal=1); FACE=mat('face',(.92,.90,.82),.35,var=0,emit=(1,.95,.8),es=.35); BLK=mat('blk',(.02,.03,.07),.3,var=0); RED=mat('red',(.72,.02,.02),.22,var=0); GLS=mat('gls',(.03,.05,.07),.05,var=0); WHT=mat('wht',(.8,.78,.72),.5,var=0); TYR=mat('tyr',(.015,.015,.017),.8,var=0); LIT=mat('lit',(1,.8,.5),.4,var=0,emit=(1,.72,.38),es=1.4)
def pin(x,y,z,h,r=.35,m=HON): lathe([(0,r,0),(h*.45,r,0),(h*.47,r*1.35,0),(h*.52,r*1.35,0),(h*.55,r*.85,0),(h*.93,r*.12,0),(h*.94,r*.3,0),(h*.97,r*.3,0),(h,.0,0)],8,m=m,at=(x,y,z),smooth=False)
def pyr(cx,cy,z0,z1,a0,a1,m): obj('p',[(cx+sx*a,cy+sy*a,z) for z,a in((z0,a0),(z1,a1)) for sx,sy in((-1,-1),(1,-1),(1,1),(-1,1))],[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7),(4,5,6,7)],m)
# ── بورجا Elizabeth (Big Ben)
def tower(cx,cy,S=6.1,B=54):
    box(cx-S,cx+S,cy-S,cy+S,0,B,HON); box(cx-S-.5,cx+S+.5,cy-S-.5,cy+S+.5,0,3,HON)
    for k in range(4):   # چار لا
        a=k*math.pi/2; c,s=round(math.cos(a)),round(math.sin(a)); P=lambda u,v:(cx+u*c-v*s,cy+u*s+v*c)   # v=-S پێش
        def bx(u0,u1,v0,v1,z0,z1,m=HON,bv=.03): p,q=P(u0,v0),P(u1,v1); box(min(p[0],q[0]),max(p[0],q[0]),min(p[1],q[1]),max(p[1],q[1]),z0,z1,m,bv)
        for u in (-S+.35,S-.35): bx(u-.75,u+.75,-S-.55,-S+.2,0,B)
        n=7
        for i in range(n+1): u=-S+1.4+(2*S-2.8)*i/n; bx(u-.16,u+.16,-S-.32,-S+.1,3,B-1)
        for z in np.arange(3,B-6,8.2):
            bx(-S,S,-S-.42,-S+.1,z,z+.45); bx(-S,S,-S-.36,-S+.1,z+1.4,z+1.6)
            for i in range(n): u=-S+1.4+(2*S-2.8)*(i+.5)/n; bx(u-.32,u+.32,-S-.05,-S+.05,z+2.1,z+7.2,GLS if 1<=i<=5 else HON,0); bx(u-.5,u+.5,-S-.22,-S+.05,z+7.2,z+7.6)
        # سەعەت
        bx(-S-1.0,S+1.0,-S-1.0,-S,B-1.2,B); bx(-S-.9,S+.9,-S-.9,-S+.2,B,B+11.2)
        for u in(-S-.55,S+.55): bx(u-.55,u+.55,-S-1.25,-S,B-1,B+11.6)
        v=-S-.92; X_,Y_=P(0,v); rot=(math.pi/2,0,a); nrm=Vector((s,-c,0)); C0=Vector((X_,Y_,B+5.6))
        def disc(r,d,m,off): bpy.ops.mesh.primitive_cylinder_add(vertices=96,radius=r,depth=d,location=C0+nrm*off,rotation=rot); bpy.context.object.data.materials.append(m)
        def ring(r,t,m,off): bpy.ops.mesh.primitive_torus_add(location=C0+nrm*off,rotation=rot,major_radius=r,minor_radius=t,major_segments=96); bpy.context.object.data.materials.append(m)
        bx(-4.75,4.75,v-.12,v+.05,B+.85,B+10.35,GOLD); bx(-4.45,4.45,v-.16,v,B+1.15,B+10.05,HON)
        disc(4.15,.2,BLK,.14); disc(3.95,.2,FACE,.2); ring(4.1,.13,GOLD,.26); ring(3.05,.05,BLK,.3); ring(3.85,.05,BLK,.3); ring(1.4,.04,BLK,.3)
        def hand(ang,l0,l1,w,m,off):
            d_=Vector((c,s,0))*math.sin(ang)+Vector((0,0,1))*math.cos(ang); e_=Vector((c,s,0))*math.cos(ang)-Vector((0,0,1))*math.sin(ang); p=C0+nrm*off; q=[p+d_*l0-e_*w,p+d_*l0+e_*w,p+d_*l1+e_*w*.45,p+d_*l1-e_*w*.45]; qq=[x+nrm*.06 for x in q]; obj('h',[tuple(x) for x in q+qq],[(0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],m)
        for i in range(12): hand(i*math.pi/6,3.12,3.75,.12,BLK,.31)
        for i in range(60): hand(i*math.pi/30,3.7,3.82,.03,BLK,.31)
        for i in range(24): hand(i*math.pi/12,1.4,3.0,.018,BLK,.30)
        hand(math.radians(305),-.6,2.3,.2,BLK,.36); hand(math.radians(60),-.9,3.5,.13,BLK,.42)
        # سەری
        bx(-S-1.3,S+1.3,-S-1.3,-S,B+11.2,B+12.0); 
        for i in range(9): u=-S-.6+(2*S+1.2)*i/8; pin(*P(u,-S-1.0),B+12,1.9,.16,GOLD)
        for i in range(7): u=-4.2+8.4*i/6; bx(u-.22,u+.22,-5.3,-4.9,B+12,B+17.5)
        bx(-5,5,-5.2,-4.6,B+12,B+13); bx(-5.2,5.2,-5.35,-4.7,B+17.2,B+18.2)
        for i in range(3): u=-3+3*i; bx(u-.45,u+.45,-5.0+1.1,-3.0,B+19.6,B+21.4,GOLD,.02)
    for sx in(-1,1):
        for sy in(-1,1): pin(cx+sx*(S+.6),cy+sy*(S+.6),B+11.6,7.2,.62); 
    box(cx-4.3,cx+4.3,cy-4.3,cy+4.3,B+12,B+17.5,BLK,0); pyr(cx,cy,B+18.2,B+25,5.3,2.9,DRK); box(cx-3.1,cx+3.1,cy-3.1,cy+3.1,B+25,B+25.5,GOLD); 
    for sx in np.linspace(-2.7,2.7,5):
        for q in((sx,-2.7),(sx,2.7),(-2.7,sx),(2.7,sx)): box(cx+q[0]-.16,cx+q[0]+.16,cy+q[1]-.16,cy+q[1]+.16,B+25.5,B+28.6,GOLD,0)
    box(cx-2,cx+2,cy-2,cy+2,B+25.5,B+28.6,LIT,0); box(cx-3.1,cx+3.1,cy-3.1,cy+3.1,B+28.6,B+29.1,GOLD); pyr(cx,cy,B+29.1,B+39,2.9,.22,DRK); lathe([(0,.25,0),(1,.12,0),(1.2,.45,0),(1.6,.5,0),(2,.1,0),(4.6,.05,0),(4.7,.0,0)],12,m=GOLD,at=(cx,cy,B+39))
    for sx in(-1,1):
        for sy in(-1,1): pin(cx+sx*2.9,cy+sy*2.9,B+25.5,5.5,.25,GOLD)
tower(0,30,6.6,33)
# ── پەرلەمان
def wing(x0,x1,y0,h,seed):
    box(x0,x1,y0,y0+22,0,h,HON); n=int((x1-x0)/3.4)
    for z in(5.2,10.6,16): 
        if z<h: box(x0,x1,y0-.35,y0+.1,z,z+.5,HON)
    for i in range(n+1):
        x=x0+(x1-x0)*i/n; box(x-.38,x+.38,y0-.8,y0+.1,0,h+.6,HON); pin(x,y0-.4,h+.4,4.4,.36)
        if i<n:
            for j,z in enumerate((1.2,6.3,11.6,16.8)):
                if z+3.4<h:
                    for q in(-1,0,1): xx=x+(x1-x0)/n*(.5+q*.24); box(xx-.3,xx+.3,y0-.06,y0+.1,z,z+3.3,LIT if R.random()<.06 else GLS,0)
            box(x+.4,x+(x1-x0)/n-.4,y0-.2,y0+.1,h,h+.9,HON)
    pyrh=h+7; obj('rf',[(x0,y0+1.5,h),(x1,y0+1.5,h),(x1,y0+20,h),(x0,y0+20,h),(x0+3,y0+11,pyrh),(x1-3,y0+11,pyrh)],[(0,1,5,4),(2,3,4,5),(1,2,5),(3,0,4)],DRK)
wing(9,64,28,19,1); wing(64,190,34,22,2)
def tw(cx,cy,a,h):
    box(cx-a,cx+a,cy-a,cy+a,0,h,HON)
    for z in np.arange(4,h-3,6): 
        box(cx-a-.2,cx+a+.2,cy-a-.2,cy+a+.2,z,z+.4,HON)
        for u in np.linspace(-a*.6,a*.6,4): box(cx+u-.35,cx+u+.35,cy-a-.06,cy-a+.1,z+1.2,z+5,GLS,0)
    for sx in(-1,1):
        for sy in(-1,1): lathe([(0,1.1,0),(h+2,1.1,0),(h+2.2,1.4,0),(h+3,1.1,0),(h+8,.1,0)],8,m=HON,at=(cx+sx*a,cy+sy*a,0),smooth=False)
tw(66,40,6,34); tw(104,58,9,62); tw(40,58,4.5,46)
pyr(40,58,46,66,4.5,.2,DRK)
for x0,x1,h in((-75,-52,20),(-52,-34,17),(-34,-14,21)): 
    box(x0,x1,44,70,0,h,BLDG)
    for i in range(7):
        for j in range(4): x=x0+(x1-x0)*(i+.5)/7; box(x-.7,x+.7,43.95,44.1,2+j*4.4,4.9+j*4.4,WIN if R.random()<.1 else DGL,0); box(x-.95,x+.95,43.8,44.1,4.9+j*4.4,5.2+j*4.4,BLDG,0)
# ── پاسا سۆر یا دو نهۆم
def bus(cx,cy,ang):
    M_=Matrix.Translation((cx,cy,0))@Matrix.Rotation(ang,4,'Z'); n0=set(col.objects)
    box(-5.6,5.6,-1.27,1.27,.45,4.35,RED,.22); box(-5.62,5.62,-1.29,1.29,2.28,2.42,WHT,.01)
    for z0,z1 in((1.25,2.15),(2.8,3.75)):
        for i in range(7): x=-5.1+i*1.47; box(x,x+1.33,-1.31,1.31,z0,z1,GLS,.03)
        box(-5.66,-5.5,-1.1,1.1,z0,z1,GLS,.03); box(5.5,5.66,-1.1,1.1,z0,z1,GLS,.03)
    box(-5.68,-5.5,-.8,.8,2.2,2.62,BLK,.01); box(3.9,4.9,-1.33,-1.2,.55,2.2,GLS,.03)
    for x in(-3.7,3.3):
        for y in(-1.28,1.28):
            bpy.ops.mesh.primitive_cylinder_add(vertices=40,radius=.52,depth=.34,location=(x,y,.52),rotation=(math.pi/2,0,0)); bpy.context.object.data.materials.append(TYR)
            bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.25,depth=.38,location=(x,y,.52),rotation=(math.pi/2,0,0)); bpy.context.object.data.materials.append(WHT)
    for y in(-.95,.95):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=.13,location=(-5.62,y,.85)); bpy.context.object.data.materials.append(LIT)
    bpy.context.view_layer.update()
    for o in set(col.objects)-n0: o.matrix_world=M_@o.matrix_world
bus(6.6,-80,math.radians(-9))
def booth(x,y):
    box(x-.5,x+.5,y-.5,y+.5,0,.2,RED); box(x-.42,x+.42,y-.42,y+.42,.2,2.25,GLS,0)
    for s in(-1,1):
        for q in(-1,1): box(x+s*.42-.07,x+s*.42+.07,y+q*.42-.07,y+q*.42+.07,.2,2.3,RED,.01)
    for i in range(1,6): z=.55+i*.29; box(x-.45,x+.45,y-.46,y+.46,z,z+.035,RED,0)
    box(x-.46,x+.46,y-.46,y+.46,.2,.6,RED); box(x-.5,x+.5,y-.5,y+.5,2.2,2.5,RED); box(x-.36,x+.36,y-.52,y+.52,2.27,2.43,WHT,0); pyr(x,y,2.5,2.72,.46,.2,RED)
booth(-10.2,-82); 
for i,(x,y,h) in enumerate(((-24,6,15),(-38,2,16),(-52,8,17),(-15.5,10,13),(30,8,14),(44,4,15),(60,8,16),(78,2,17),(96,6,16),(114,2,17),(132,6,17),(24,-46,8.5),(38,-52,9.5),(53,-48,10),(-24,-52,9))): tree(x,y,h,20+i%6)
CH=open('/home/claude/work/b3/tor.py',encoding='utf-8').read(); a=CH.index('# ── چرایێن کەڤن'); b=CH.index('for x,y in((-19.5'); exec(CH[a:b])
for x,y in((-6.6,-78),(-14,-40),(15,-40),(21,-74),(33,-70),(46,-66)): lamp(x,y,4.6)
a=CH.index('# ── ئەرد: بەرێن تەڕ'); b=CH.index('# ── کامێرا'); exec(CH[a:b].replace('-90,0)','-150,0)'))
exec(open('/home/claude/work/b3/lib_z.py',encoding='utf-8').read())
