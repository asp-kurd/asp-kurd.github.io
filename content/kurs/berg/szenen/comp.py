import cv2,numpy as np,sys
B='/home/claude/work/b3/'; SC=sys.argv[1]; SP=float(sys.argv[2]); O=sys.argv[3]; PAL=sys.argv[4].split(',')
f32=np.float32; M=300/25.4
BL=round(3*M)   # زێدەهیا چاپێ (bleed)
def rd(n):
    a=cv2.imread(B+n+'.png')
    if n!='flat': a[-6:]=0; a[:,:4]=0; a[:,-4:]=0
    else: a[-6:]=255
    return cv2.copyMakeBorder(a,BL,BL,BL,BL,cv2.BORDER_REPLICATE)[...,::-1].astype(f32)/255
gm,wm=rd('gold')[...,0],rd('white')[...,0]; fl=rd('flat'); H,W=gm.shape
bg=cv2.resize(cv2.imread(SC),(W,H),interpolation=cv2.INTER_LANCZOS4)[...,::-1].astype(f32)/255
bg=np.clip(bg+(bg-cv2.GaussianBlur(bg,(0,0),2.2))*.45,0,1)
y,x=np.mgrid[0:H,0:W].astype(f32)-BL; TH=H-2*BL; hx=lambda h:np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],f32)
FW=176*M; s0,s1=FW,FW+SP*M
# ئاسمانێ شینتر ل سەری دا ناڤ ڕۆهن دیار بیت
a=np.clip(1-y/(TH*.42),0,1)**.8*.62; bg=bg*(1-a[...,None])+(bg*.55+.45)*hx(PAL[0])*1.05*a[...,None]
lo=np.clip((y/TH-.80)/.2,0,1)[...,None]*.42; bg=bg*(1-lo)+bg*hx(PAL[1])*lo*1.1
# جامێ سپی ل پاشیێ
def rr(x0,y0,x1,y1,r,soft=1.2):
    dx=np.maximum(np.abs(x-(x0+x1)/2)-(x1-x0)/2+r,0); dy=np.maximum(np.abs(y-(y0+y1)/2)-(y1-y0)/2+r,0); return np.clip(.5-(np.hypot(dx,dy)-r)/soft,0,1)
px0,px1=s1+20*M,s1+(176-20)*M
for (t0,t1) in ((24*M,146*M),(187*M,235*M)):
    m=rr(px0,t0,px1,t1,5*M); sh=cv2.GaussianBlur(rr(px0,t0+2*M,px1,t1+2*M,5*M),(0,0),2.6*M)[...,None]*.34*(1-m[...,None]); bg=bg*(1-sh)+hx('0d2f63')*sh
    bl=cv2.GaussianBlur(bg,(0,0),3*M); gl=bl*.10+.90*hx('fffdf8'); m=m[...,None]; bg=bg*(1-m)+gl*m
    ed=(rr(px0,t0,px1,t1,5*M)-rr(px0+.45*M,t0+.45*M,px1-.45*M,t1-.45*M,4.6*M))[...,None]; bg=bg*(1-ed)+hx('d9a441')*ed
# پشتملی (spine)
n=cv2.GaussianBlur(np.random.default_rng(3).standard_normal((H,W)).astype(f32),(0,0),1.1)
ins=((x>=s0)&(x<s1))[...,None]; q=np.clip((x-s0)/(s1-s0),0,1); base=hx(PAL[2])*(.86+.28*np.sin(np.pi*q))[...,None]+n[...,None]*.02; bg=np.where(ins,base,bg)
for e in(s0-3.4*M,s1+3.4*M): bg*=1-(np.exp(-((x-e)/(.35*M))**2)*.20)[...,None]; bg+=(np.exp(-((x-e-.7*M)/(.35*M))**2)*.05)[...,None]
# دیسکێ میدالیایێ
def poly(P_,dy=0):
    m=np.zeros((H,W),np.uint8); cv2.fillPoly(m,[np.round(np.array([(a*M+BL,(b+dy)*M+BL if b>=0 else 0) for a,b in P_])*16).astype(np.int32)],255,cv2.LINE_AA,4); return m.astype(f32)/255
RB=[(129.5,-3),(161.5,-3),(161.5,79),(145.5,70),(129.5,79)]
sh=cv2.GaussianBlur(poly([(a+.8,b) for a,b in RB],1.8),(0,0),2.2*M)[...,None]*.5; bg=bg*(1-sh)+hx(PAL[3])*sh
m=poly(RB)[...,None]; u=np.clip((x/M-129.5)/32,0,1); cl=hx(PAL[2])*(.80+.34*np.exp(-((u-.32)/.22)**2)+.10*np.exp(-((u-.85)/.1)**2)-.22*np.clip(y/(75*M),0,1))[...,None]+n[...,None]*.012; bg=bg*(1-m)+cl*m
lx,ly=150.5*M,224.5*M; sh=cv2.GaussianBlur(((np.abs(x-lx)<9*M)&(np.abs(y-ly-1.2*M)<9*M)).astype(f32),(0,0),1.8*M)[...,None]*.5; bg=bg*(1-sh)+hx(PAL[3])*sh
e=np.exp(-(((x-112*M)/(34*M))**4+((y-225*M)/(12*M))**4))[...,None]*.5; bg=bg*(1-e)+hx(PAL[3])*e
# فۆیل: بەرجەستەکرن
def emboss(mask,ramp,depth,strength,shadow,col):
    global bg
    u=(mask>.5).astype(np.uint8); dt=np.minimum(cv2.distanceTransform(u,cv2.DIST_L2,5),depth); h=cv2.GaussianBlur(np.sin(dt/depth*np.pi/2)*depth,(0,0),1.1)
    gx=cv2.Sobel(h,cv2.CV_32F,1,0,ksize=3)/8; gy=cv2.Sobel(h,cv2.CV_32F,0,1,ksize=3)/8; nz=1/np.sqrt(1+(gx*strength)**2+(gy*strength)**2); nx,ny=-gx*strength*nz,-gy*strength*nz
    li=np.clip(.5+.5*(-nx*.55-ny*.83),0,1); sweep=.5+.5*np.sin((x*.8+y*1.5)/M/11+np.sin(x/M/23)*.8); v=np.clip(li*.74+sweep*.30+n*.012-.02,0,1)
    k=np.linspace(0,1,len(ramp)); c=np.stack([np.interp(v,k,[hx(r)[i] for r in ramp]) for i in range(3)],-1).astype(f32); sp=np.clip(li-.80,0,1)[...,None]*1.6*(nz<.97)[...,None]; c=np.clip(c+sp,0,1)
    for dy,bl,op in shadow: s=cv2.GaussianBlur(np.roll(mask,int(dy*M),0),(0,0),bl*M)[...,None]*op; bg=bg*(1-s)+hx(col)*s
    a=mask[...,None]; bg=bg*(1-a)+c*a
G=['6e430a','b67a1c','e6b140','ffdf7e','fff4c4','ffd65f','fff9df']; P=['7fa3d6','c9d9ef','ffffff','f4f8ff','ffffff','ffffff','ffffff']
emboss(gm,G,7,1.5,((.5,.35,.55),(1.1,1.4,.34)),'0a2a5c'); emboss(wm,P,9,1.5,((.6,.4,.55),(1.5,1.9,.42)),'0a2a5c')
nv=rd('navy')[...,0]; s=np.clip(cv2.GaussianBlur(nv,(0,0),1.5*M)*2.1,0,1)[...,None]*.62; bg=bg*(1-s)+s; bg=bg*(1-nv[...,None])+hx(PAL[4])*nv[...,None]
rw_=rd('row'); rw=rw_[...,0][...,None]; bg=bg*(1-rw)+rw*.99; dk=np.clip(rw_[...,2]-rw_[...,0],0,1)[...,None]; bg=bg*(1-dk)+hx(PAL[3])*dk
bk=((x>=s1))[...,None]; sp_=((x>=s0)&(x<s1)&(y>225*M)&(y<233*M))[...,None]
bg=np.where(bk,bg*fl,bg); 
sxx=(s0+s1)/2; zl=min(6,SP-1.1)*.48*M; lm=rr(sxx-zl,229*M-zl,sxx+zl,229*M+zl,zl*.47)[...,None]; bg=bg*(1-lm)+fl*lm
lm=rr(lx-9.14*M,ly-9.14*M,lx+9.14*M,ly+9.14*M,float(4.3*M))[...,None]; bg=bg*(1-lm)+fl*lm
bg=np.clip(bg,0,1); out=(bg[...,::-1]*255+.5).astype(np.uint8); cv2.imwrite(B+O+'.png',out); T_=out[BL:H-BL,BL:W-BL]; cv2.imwrite(B+O+'_t.png',T_,[16,1]); cv2.imwrite(B+O+'_s.jpg',cv2.resize(T_,None,fx=.42,fy=.42,interpolation=3),[1,92])
