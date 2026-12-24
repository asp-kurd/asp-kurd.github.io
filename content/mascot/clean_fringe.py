# 🧼 پاقژکرنا وێنەیێن کاراکتەران: پارچێن سپی یێن مایی + لێڤا سپی ل دۆرێ
import numpy as np, cv2, os, sys, subprocess, io
from PIL import Image
from scipy import ndimage as nd
R="/home/claude/asp-kurd.github.io"; D=R+"/assets/mascot/"
ids="hawraz shaho poya abusafin safin nazdar hani banu shahyan warxaz hene dile avin hajya".split()
K=["base","blink","talk","happy","sad","think","full","happy_full","fly_full","land_full"]
KEEP={("shahyan","sad"):[(135,275,60,60)]}
def fix(c,n):
    raw=subprocess.run(["git","-C",R,"show",f"HEAD:assets/mascot/{c}_{n}.webp"],capture_output=True).stdout
    a=np.array(Image.open(io.BytesIO(raw)).convert("RGBA")); rgb=a[...,:3].astype(int); al=a[...,3].astype(float)
    mn=rgb.min(2); neutral=rgb.max(2)-mn<12
    w=((mn>238)&neutral&(al>120)).astype(np.uint8)
    out=nd.binary_dilation(al<60,iterations=3)
    k,l,st,_=cv2.connectedComponentsWithStats(w,connectivity=4)
    kill=np.zeros(al.shape,bool)
    for i in range(1,k):
        x,y,ww,hh,s=st[i]; m=l==i
        big=s>150
        if (c,n)==("shahyan","sad") and big and x<200 : 
            continue
        touch=(m&out).sum()>=3
        pure=mn[m].mean()>249
        shoe=n.endswith("full") and y+hh/2>al.shape[0]*.86 and n!="land_full"
        if big or (s>=14 and touch and pure and not shoe): kill|=m
    H,W=al.shape; yy,xx=np.mgrid[0:H,0:W]
    # عەرد ل بن پێیان + پارچێن بچووکتر
    if n in("land_full","full"):
        f=((mn>196)&(rgb.max(2)-mn<16)&(al>60)&(yy>H*(.87 if n=="land_full" else .955)))
        if n=="full" and c not in("hene","dile","abusafin"): f[:]=False
        if c=="shahyan": f&=~(xx>W*.79)
        if c=="nazdar": f&=~(xx>W*.8)
        if c in("hawraz","shaho","banu","poya","hajya","safin"): f[:]=False
        k,l,st,_=cv2.connectedComponentsWithStats(f.astype(np.uint8))
        for i in range(1,k):
            if st[i,4]>=20 and ((l==i)&out).sum()>=2: kill|=l==i
    if c in("safin","banu","nazdar","hani","warxaz","dile","abusafin") or n=="fly_full":
        f=((mn>228)&(rgb.max(2)-mn<14)&(al>100)&(yy<H*.8))
        k,l,st,_=cv2.connectedComponentsWithStats(f.astype(np.uint8))
        for i in range(1,k):
            m=l==i
            ear=c=="hani" and st[i,4]<120
            if st[i,4]>=12 and (m&out).sum()>=2 and not ear and not(c=="warxaz" and n not in("sad","land_full")): kill|=m
    if kill.any():
        g=nd.binary_dilation(kill,iterations=3)
        soft=np.clip((mn-120)/110,0,1)*(rgb.max(2)-mn<45)       # نیڤ سپی ل لێڤێ
        al=np.where(kill,0,np.where(g,al*(1-soft),al))
    # defringe: رەنگێ لێڤێ ژ ناڤدا
    solid=nd.binary_erosion(al>200,iterations=3)
    if solid.any():
        idx=nd.distance_transform_edt(~solid,return_distances=False,return_indices=True)
        near=rgb[idx[0],idx[1]]; band=(al>0)&~solid
        diff=rgb.mean(2)-near.mean(2)
        t=np.clip((diff-14)/40,0,1)*band*(neutral|(rgb.max(2)-mn<60))
        rgb=(rgb*(1-t[...,None])+near*t[...,None])
    o=np.dstack([np.clip(rgb,0,255),np.clip(al,0,255)]).round().astype(np.uint8)
    return a,o,int(kill.sum())
if __name__=="__main__":
    out=sys.argv[1]; os.makedirs(out,exist_ok=True); tot=0
    for c in ids:
        for n in K:
            a,o,s=fix(c,n); tot+=s>0
            Image.fromarray(o).save(f"{out}/{c}_{n}.webp",quality=88,alpha_quality=95,method=6)
    print("patched",tot)
    tiles=[]
    for c in ids:
        row=[]
        for n in K[3:]:
            i=Image.open(f"{out}/{c}_{n}.webp").convert("RGBA"); v=Image.new("RGB",i.size,(20,40,80)); v.paste(i,(0,0),i)
            row.append(np.array(v.resize((int(i.width*270/i.height),270),3)))
        tiles.append(np.concatenate(row,1))
    W=max(t.shape[1] for t in tiles); tiles=[np.pad(t,((0,4),(0,W-t.shape[1]),(0,0))) for t in tiles]
    Image.fromarray(np.concatenate(tiles[:7],0)).save("w1.png"); Image.fromarray(np.concatenate(tiles[7:],0)).save("w2.png")
