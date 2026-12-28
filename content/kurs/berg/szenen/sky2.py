"""ئاسمان: ئەورێن راستەقینە ب نۆیزێ (fbm) ل سەر تەختێ ئەورا د پەرسپێکتیڤێ دا. sky.png 16bit"""
import numpy as np, cv2, sys
W,H,HZ,SX=2132,1476,float(sys.argv[1]),float(sys.argv[2])   # HZ = ئاسۆ (٠..١ ژ سەری)، SX = جهێ رۆژێ (٠..١)
rng=np.random.default_rng(11)
def noise(n,beta,seed):
    r=np.random.default_rng(seed); f=np.fft.fftfreq(n)[:,None]**2+np.fft.rfftfreq(n)[None]**2; f[0,0]=1
    a=np.fft.irfft2(np.fft.rfft2(r.standard_normal((n,n)))*f**(-beta/4),s=(n,n)); a[...]=(a-a.mean())/a.std(); return a.astype(np.float32)
N=2048; n1=noise(N,3.1,1); n2=noise(N,3.0,2); w1=noise(N,3.6,3); w2=noise(N,3.6,4)
S=lambda t,u,v:cv2.remap(t,(u%N).astype(np.float32),(v%N).astype(np.float32),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
y,x=np.mgrid[0:H,0:W].astype(np.float32); X=(x/W-.5)*W/H; e=np.clip((HZ*H-y)/H,0,None)   # e = بلنداهی ژ ئاسۆیێ
hz=e+.075
def layer(t,sc,off,warp,stretch=1.0):
    u=X/hz*sc*stretch+off; v=sc*1.0/hz+off*1.7
    du=S(w1,u*.6,v*.6)*warp; dv=S(w2,u*.6,v*.6)*warp
    return lambda ax,ay:S(t,u+du+ax,v+dv+ay)
def dens(f,ax,ay,c,s): return 1/(1+np.exp(-(f(ax,ay)-c)*s))
sx=(SX-.5)*W/H; ds=np.sqrt(((X-sx)*.72)**2+(e*1.25)**2); near=np.exp(-ds*3.0); core=np.exp(-ds*9)
hexc=lambda h:np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)**2.2
st=[(0,'ffd9a0'),(.05,'ffdcae'),(.12,'f3e3cc'),(.21,'bfe0f2'),(.36,'74bdee'),(.6,'2f8ddb'),(1,'0f62b8')]
E=np.stack([np.interp(e,[a for a,_ in st],[hexc(c)[k] for _,c in st]) for k in range(3)],-1).astype(np.float32)
E=E+near[...,None]*hexc('ffbf6a')*.30+core[...,None]*hexc('fff0c8')*.55
C=E.copy()
for t,sc,off,wp,cv,sh,op in ((n2,64,300,30,.75,1.7,.6),(n1,104,900,44,.62,3.0,.97),(n2,170,2100,40,.9,3.0,.85)):
    f=layer(t,sc,off,wp); d=dens(f,0,0,cv,sh*1.6); g=np.zeros_like(d)
    for k in (5,11,20): g+=dens(f,-np.sign(X-sx+1e-3)*np.minimum(np.abs(X-sx)*2,1)*k*.8,k,cv,sh*1.6)
    sh_=np.clip(g/3*d,0,1)[...,None]; edge=np.clip((d-g/3)*2.4,0,1)[...,None]
    white=hexc('fffaf0')*1.12; shade=hexc('a9bdd6')*(1-low_)+hexc('f0bd94')*low_ if False else hexc('b4c4dc')*(1-np.exp(-e*4.5)[...,None])+hexc('f7cfa6')*np.exp(-e*4.5)[...,None]
    c=white*(1-sh_*.72)+shade*sh_*.72; c=c*(1-edge*.5)+hexc('fff1d6')*1.25*edge*.5
    a=(d*op*np.clip(e*8,0,1)*np.clip(1.32-e*.95,.25,1))[...,None]; C=C*(1-a)+c*a
C=cv2.GaussianBlur(C,(0,0),.8)
top=np.clip((e-.5)*2,0,1)[...,None]; C*=1-.18*top
C=np.clip(C,0,None);  cv2.imwrite('sky.exr' if 0 else 'sky2.png',(np.clip(C/2,0,1)[...,::-1]**(1/2.2)*65535).astype(np.uint16)); cv2.imwrite('sky2_v.jpg',(np.clip(C,0,1)[...,::-1]**(1/2.2)*255).astype(np.uint8))
