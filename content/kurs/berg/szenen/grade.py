import OpenEXR,numpy as np,cv2,sys
f,out=sys.argv[1:3]; ex=float(sys.argv[3]) if len(sys.argv)>3 else 1.0
E=OpenEXR.File(f); ch=None; Z=None
for p in E.parts:
    for k,c in p.channels.items():
        a=c.pixels
        if a.ndim==3 and a.shape[2]>=3 and ch is None and 'ombined' in k: ch=a[...,:3].astype(np.float32)
        if k.endswith('.Z') or k=='Z' or 'Depth' in k: Z=a.astype(np.float32) if a.ndim==2 else a[...,0].astype(np.float32)
if ch is None or Z is None: print([ (k,c.pixels.shape) for p in E.parts for k,c in p.channels.items()]); sys.exit()
H,W=Z.shape; y,x=np.mgrid[0:H,0:W].astype(np.float32); hz=.8*H; sx=.40*W
hexc=lambda h:np.array([int(h[i:i+2],16)/255 for i in(0,2,4)],np.float32)**2.2
sky=Z>780; near=np.exp(-np.hypot((x-sx)/H*.8,(y-hz)/H*1.3)*3.2)[...,None]
# تەم: دویر پتر، نێزیکی ئەردی پتر
hgt=np.clip((hz-y)/H,0,1); m=1-np.exp(-np.clip(Z-48,0,700)/190); m=m*(.30+.45*np.exp(-hgt*6)); m=np.where(sky,0,m)[...,None]
fog=hexc('cfe0ee')*.80*(1-near)+hexc('ffdfae')*.95*near
I=ch*(1-m)+fog*m
low=np.exp(-((y-hz*1.0)/H/.035)**2)*np.where(Z<48,.0,1)*.07; I=I*(1-low[...,None])+fog*1.05*low[...,None]
I*=ex
b=cv2.GaussianBlur(np.clip(I-.85,0,6),(0,0),H*.006)*.35+cv2.GaussianBlur(np.clip(I-.80,0,6),(0,0),H*.03)*.35; I=I+b
I=I*(1+.0)/(1+np.maximum(I-.72,0)*.62)       # نەرمکرنا رۆناهیێ
g=np.clip(I,0,1)**(1/2.2); L=g@np.array([.3,.59,.11],np.float32)
g=g+(np.array([-.004,.002,.012])*(1-L[...,None])**3); g=np.clip(g,0,1); g=g*g*(3-2*g)*.42+g*.58; L=(g@np.array([.3,.59,.11],np.float32))[...,None]; g=L+(g-L)*1.16
r=np.random.default_rng(1); n=cv2.GaussianBlur(r.standard_normal((H,W)).astype(np.float32),(0,0),.7)*1.6; g=np.clip(g+n[...,None]*.006*(1-.5*L),0,1)
cv2.imwrite(out,(g[...,::-1]*255+.5).astype(np.uint8))
