exec(open('/home/claude/work/b3/lib_b.py',encoding='utf-8').read())
# ── کەلا هەولێرێ: گر، دیوارێ خانیان، دەرگەهێ مەزن، پارک و فسکیە
BR=[mat(f'br{i}',c,.92,.6,6,.16) for i,c in enumerate(((.66,.44,.25),(.72,.51,.31),(.60,.39,.22),(.76,.57,.37),(.68,.47,.30)))]; MUD=mat('mud',(.56,.42,.26),.95,.9,2.2,.22); DBR=mat('dbr',(.42,.27,.15),.9,.6,6,.2); CRM=mat('crm',(.80,.68,.50),.85,.3,5,.1); WD=mat('wd',(.22,.12,.06),.7,.4,8,.3); GRN=mat('grn',(.03,.33,.10),.6,var=0); SUNY=mat('suny',(.95,.65,.05),.6,var=0); MAR=mat('mar',(.78,.74,.68),.25,.08,2,.08)
Rb,Rt,Hh=78,62,24     # گر: نیڤ‌تیر بن/سەر، بلنداهی
CYc=80
nA,nZ=260,26; V=[];F=[]; Nz=fbm(512,2.6,3)
for j in range(nZ+1):
    t=j/nZ
    for i in range(nA+1):
        a=math.pi+math.pi*i/nA; r=Rb+(Rt-Rb)*t**.85+Nz[(j*9)%512,(i*7)%512]*.55*math.sin(math.pi*min(1,t*1.02)); V.append((1.35*r*math.cos(a),CYc+r*math.sin(a),Hh*t))
for j in range(nZ):
    for i in range(nA): k=j*(nA+1)+i; F.append((k,k+1,k+nA+2,k+nA+1))
obj('gir',V,F,MUD,True)
def ew(a,rr=Rt): return Vector((1.35*rr*math.cos(a),CYc+rr*math.sin(a),Hh))
# خانی ل دۆر لێڤێ
def facade(w,h,m,i):
    dp=9; box(-w/2,w/2,0,dp,-2.5,h,m); g=[];d=[];l=[]
    n=max(2,int(w/2.1)); st=w/n; fl=2
    for j in range(fl):
        z=1.0+j*(h-1.4)/fl; hh=(h-1.4)/fl
        for q in range(n):
            c=-w/2+st*(q+.5); ww=st*.46
            arch(c,-.18,z+.25,ww+.34,hh*.42,.2,CRM if (i+j)%3 else DBR,10,1.25); arch(c,-.22,z+.35,ww,hh*.40,.2,GLS if R.random()>.12 else LIT,10,1.25); d+=[(c-.035,c+.035,-.28,-.2,z+.35,z+.35+hh*.42+ww*.5),(c-ww/2,c+ww/2,-.28,-.2,z+.35+hh*.40,z+.41+hh*.40)]; l.append((c-ww*.62,c+ww*.62,-.34,0,z+.05,z+.24))
        l.append((-w/2,w/2,-.16,.1,z+hh-.12,z+hh+.08))
    for q in range(n+1): c=-w/2+st*q; l.append((c-.13,c+.13,-.14,.1,-1,h))
    l+=[(-w/2-.1,w/2+.1,-.3,.4,h-.25,h+.05),(-w/2-.1,w/2+.1,-.2,.3,h+.55,h+.7)]; l+=[(-w/2+k*.42,-w/2+k*.42+.2,-.12,.15,h+.05,h+.55) for k in range(int(w/.42))]
    boxes(d,WD); boxes(l,m if i%2 else CRM,.02)
    if i%4==1:   # شەناشیل
        box(-1.7,1.7,-1.5,0,h*.52,h*.52+3.0,WD); boxes([(-1.55+k*.45,-1.55+k*.45+.3,-1.56,-1.45,h*.52+.8,h*.52+2.6) for k in range(7)],GLS); box(-1.9,1.9,-1.75,0,h*.52+3,h*.52+3.2,WD); boxes([(-1.4,-1.2,-1.3,0,h*.52-.7,h*.52),(1.2,1.4,-1.3,0,h*.52-.7,h*.52)],WD)
GA=math.pi*1.5; i=0
for sg in(-1,1):
    a=GA+sg*9.2/(1.35*Rt)
    while abs(a-GA)<math.pi*.47:
        w=R.uniform(7,11.5); da=w/(math.hypot(1.35*Rt*math.sin(a),Rt*math.cos(a))); m=a+sg*da/2; p=ew(m); tn=Vector((-1.35*Rt*math.sin(m),Rt*math.cos(m),0)); k_=i
        place(lambda:facade(w+.15,R.uniform(7.5,11.5),BR[k_%5],k_),tuple(p),math.atan2(tn.y,tn.x),1); i+=1; a+=sg*da
# دەرگەهێ مەزن
def gate():
    box(-9.5,9.5,0,9,-6,12.6,BR[1]); 
    for s in(-1,1): box(s*8.1-1.7,s*8.1+1.7,-.8,2,-8,14.2,BR[3]); arch(s*8.1,-.95,1,1.9,8.4,.2,DBR,12,1.25); arch(s*8.1,-1.0,1.3,1.3,3,.2,GLS,12,1.25); arch(s*8.1,-1.0,6.6,1.3,2.5,.2,GLS,12,1.25); boxes([(s*8.1-1.9,s*8.1+1.9,-1.05,0,13.2,13.5),(s*8.1-1.8,s*8.1+1.8,-.95,0,4.9,5.2)],CRM,.03)
    arch(0,-.35,-6,11,10.4,.5,CRM,26,1.2); arch(0,-.5,-6,9.8,10.0,.5,DBR,26,1.2); arch(0,-.62,-6,8.2,9.0,.5,BR[0],26,1.2); arch(0,-.72,-6,5.4,7.4,.5,WD,26,1.2); boxes([(-.05,.05,-.82,-.7,-6,4),(-.09,.09,-.86,-.7,-6,4.4)],DBR); boxes([(sx*q-.07,sx*q+.07,-.84,-.7,z-.07,z+.07) for sx in(-1,1) for q in(.5,1.1,1.7,2.3) for z in np.arange(-5.4,1.5,.75)],GOLD)
    for s in(-1,1):
        for z in(1.8,7.2): arch(s*5.4,-.1,z,1.2,2.4,.2,GLS,10,1.25)
    boxes([(-9.7,9.7,-.4,.4,12.3,12.8)]+[(-9.4+k*.8,-9.4+k*.8+.45,-.2,.4,12.8,13.7) for k in range(24)]+[(s*8.1-1.7+k*.8,s*8.1-1.7+k*.8+.45,-.8,-.3,14.2,15.1) for s in(-1,1) for k in range(5)],CRM,.03)
    for q in range(9): x=-3.6+q*.9; arch(x,-.15,10.9,.5,.7,.1,DBR,8,1.2)
gp=ew(GA); place(gate,(0,gp.y-3.5,Hh),0,1)
# رێکا سەرکەفتنێ
V=[];F=[];n=40
for k in range(n+1):
    t=k/n; y=CYc-Rb-16+(gp.y-3.4-(CYc-Rb-16))*t; z=max(.2,(Hh-5.8)*max(0,(t-.18)/.82)); w=6.6-2.2*t; V+=[(-w,y,z),(w,y,z),(-w,y,z+1.0),(w,y,z+1.0),(-w-.5,y,z+1.0),(w+.5,y,z+1.0),(-w-.5,y,-1),(w+.5,y,-1)]
for k in range(n): a_=8*k; F+=[(a_,a_+1,a_+9,a_+8),(a_,a_+8,a_+10,a_+2),(a_+1,a_+3,a_+11,a_+9),(a_+2,a_+10,a_+12,a_+4),(a_+3,a_+5,a_+13,a_+11),(a_+4,a_+12,a_+14,a_+6),(a_+5,a_+7,a_+15,a_+13)]
obj('rk',V,F,CRM)
# ئالایا کوردستانێ
lathe([(0,.16,0),(19,.08,0),(19.1,.2,0),(19.4,.0,0)],12,m=WHT,at=(17,gp.y+3,Hh+8))
fw_,fh=11,6.4; nx,nz=40,24
for z0,z1,m in((0,1/3,GRN),(1/3,2/3,WHT),(2/3,1,RED)):
    V=[];F=[]
    for j in range(9):
        for i_ in range(nx+1): u=i_/nx; v=z0+(z1-z0)*j/8; V.append((17+u*fw_,gp.y+3+.75*math.sin(u*8+v)*u,Hh+20.6+v*fh-.5*u*u+.18*math.sin(u*7)))
    for j in range(8):
        for i_ in range(nx): k=j*(nx+1)+i_; F.append((k,k+1,k+nx+2,k+nx+1))
    obj('fl',V,F,m,True)
u=.5; c=Vector((17+u*fw_,gp.y+3+.75*math.sin(u*8+.5)*u-.12,Hh+20.6+.5*fh-.5*u*u+.18*math.sin(u*7))); V=[tuple(c)];F=[]
for k in range(42): a_=2*math.pi*k/42; r=1.25 if k%2 else .82; V.append((c.x+r*math.cos(a_),c.y,c.z+r*math.sin(a_)))
F=[(0,1+k,1+(k+1)%42) for k in range(42)]; obj('su',V,F,SUNY)
# پارکا شار: حەوز، فسکیە، رواق ب کەڤان، دار
pave(-150,40)
def arcade(x0,x1,y,h=6.2):
    n=int((x1-x0)/4.2); st=(x1-x0)/n
    box(x0,x1,y,y+4,h-.9,h+.6,CRM); boxes([(x0-.2,x1+.2,y-.25,y+4.2,h+.6,h+.95)],BR[3],.05)
    for i in range(n+1): x=x0+st*i; box(x-.42,x+.42,y,y+4,0,h,BR[1]); box(x-.55,x+.55,y-.12,y+4.1,0,.6,CRM); box(x-.55,x+.55,y-.12,y+4.1,h*.52,h*.52+.3,CRM)
    for i in range(n):
        c=x0+st*(i+.5); w=st-.84; V=[];F=[]; k=14
        for q in range(k+1): b=math.pi*q/k; V+=[(c+w/2*math.cos(b),y+.25,h*.55+w/2*1.12*math.sin(b)),(c+w/2*math.cos(b),y+.25,h-.8)]
        F=[(2*q,2*q+1,2*q+3,2*q+2) for q in range(k)]; obj('ac',V,F,BR[3])
arcade(-64,-15,-11); arcade(15,120,-11)
PLX=((-13,13),(24,62))
for x0,x1 in PLX:
    y0,y1=-62,-24; 
    for b in((x0-.9,x1+.9,y0-.9,y0),(x0-.9,x1+.9,y1,y1+.9),(x0-.9,x0,y0,y1),(x1,x1+.9,y0,y1)): box(*b,0,.75,MAR)
water(-61.9,-24.1,(.02,.24,.30),.55,13,.30,(1.2,1.6))
SP=bpy.data.materials.new('sp'); SP.use_nodes=True; b=next(q for q in SP.node_tree.nodes if q.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(.92,.96,1,1); b.inputs['Roughness'].default_value=.3; b.inputs['Alpha'].default_value=.62
def jet(x,y,h,n=420,r=1.5):
    bm=bmesh.new()
    for _ in range(n):
        t=R.random(); a_=R.uniform(0,6.28); q=t*2; z=.55+h*(1-(1-q)**2) if q<1 else .55+h*(1-(q-1)**2); rr=(.04+.10*q)*1 if q<1 else .14+(r-.14)*(q-1)**.8; bmesh.ops.create_icosphere(bm,subdivisions=1,radius=R.uniform(.025,.075),matrix=Matrix.Translation((x+rr*math.cos(a_),y+rr*math.sin(a_),z)))
    me=bpy.data.meshes.new('j'); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new('j',me); col.objects.link(o); me.materials.append(SP)
for x in(-9.5,9.5):
    for y in(-29,-36,-43): jet(x,y,4.6+.3*(y+36)/7,520,1.2)
for x in(-4.5,0,4.5): jet(x,-27,5.4 if x==0 else 4.4,520,1.1)
for q,(x,y,h) in enumerate(((-21,-19,9),(-30,-21,10),(-40,-18,10.5),(-51,-21,10),(20.5,-20,9),(29,-18.5,10),(39,-20,10.5),(50,-18,10),(61,-20,11),(73,-19,10.5),(85,-21,11),(97,-18,10.5),(-20,-37,8.5),(110,-20,11),(-62,-18,10))): tree(x,y,h,20+q%6); box(x-1.3,x+1.3,y-1.3,y+1.3,0,.7,MAR)
for x,y in((-17,-31),(17,-31),(-17,-50),(17.5,-50),(33,-34),(47,-30),(64,-34)): lamp(x,y,5)
end()
