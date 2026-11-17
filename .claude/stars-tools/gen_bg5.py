# Generates the fifth level background (used by the quake levels): screen55.raw (SCREEN 5, 256x212, 27136 bytes) + preview.
# Same look as the four old backgrounds: black + the 7 gradient colours 9..15 (shade 9 darkest .. 15 brightest), soft nebula
# blobs, "bubble" planets with a bright rim on the lit side, a thin ring, sparkling stars. Kept sparse and free of dithering so
# that it packs into about 1.7 KB (the old backgrounds take 5-7 KB each).
# usage: python gen_bg5.py [seed]
import sys,os,math,random
import numpy as np
from PIL import Image,ImageFilter
HERE=os.path.dirname(os.path.abspath(__file__))
seed=int(sys.argv[1]) if len(sys.argv)>1 else 7
rnd=random.Random(seed); W,H=256,212
img=np.zeros((H,W),dtype=np.uint8)

# ---- nebula: very smooth noise cut into 3 levels (long horizontal runs pack well) ----
def noise(sx,sy,s):
    r=np.random.RandomState(s).rand(H//sy+3,W//sx+3)*255
    im=Image.fromarray(r.astype(np.uint8)).resize((W+sx*3,H+sy*3),Image.BICUBIC)
    return np.asarray(im.crop((sx,sy,sx+W,sy+H)),dtype=float)
f=noise(44,36,seed)*0.62+noise(22,18,seed+1)*0.38
for lvl,idx in ((168,9),):
    img[f>lvl]=idx

# ---- planets ----
def planet(cx,cy,r,light=(-0.62,-0.55),tone=0):
    lx,ly=light; n=math.hypot(lx,ly); lx,ly=lx/n,ly/n
    for y in range(int(cy-r)-1,int(cy+r)+2):
        for x in range(int(cx-r)-1,int(cx+r)+2):
            if not(0<=x<W and 0<=y<H): continue
            dx=(x+0.5-cx)/r; dy=(y+0.5-cy)/r; d=math.hypot(dx,dy)
            if d>1: continue
            nz=math.sqrt(max(0,1-d*d))
            lit=dx*lx+dy*ly                      # +1 on the lit rim, -1 on the far rim
            rim=d**5*max(0,lit)                  # bright crescent at the lit edge
            v=0.18+0.26*max(0,lit)*nz+0.80*rim   # dark body, a little glow, bright rim
            idx=9+int(max(0,min(0.999,v))*7)
            if d>0.93 and lit<0: idx=min(idx,9)   # dark thin edge on the shadow side
            img[y,x]=idx+0 if idx>=9 else 9
def ring(cx,cy,rx,ry,col=12,tilt=-0.35,front_only=None):
    for t in np.linspace(0,2*math.pi,900):
        x=rx*math.cos(t); y=ry*math.sin(t)
        X=cx+x*math.cos(tilt)-y*math.sin(tilt); Y=cy+x*math.sin(tilt)+y*math.cos(tilt)
        xi,yi=int(round(X)),int(round(Y))
        if 0<=xi<W and 0<=yi<H:
            # the far half of the ring goes behind the planet
            if math.sin(t)<0 and img[yi,xi]>=10 and front_only: continue
            img[yi,xi]=col
planet(72,64,27)
ring(72,64,46,10,col=12)
planet(190,138,20,light=(-0.5,-0.7))
planet(48,168,13,light=(-0.7,-0.5))

# ---- stars: small sparkles (plus shaped) and single pixels ----
def sparkle(x,y,arm):
    img[y,x]=15
    for k in range(1,arm+1):
        c=14 if k<=arm//2 or arm==1 else 12
        for xx,yy in ((x+k,y),(x-k,y),(x,y+k),(x,y-k)):
            if 0<=xx<W and 0<=yy<H: img[yy,xx]=c
for x,y,a in ((124,30,4),(160,96,3),(30,106,3),(110,176,4),(168,192,2),(236,190,3)):
    sparkle(x,y,a)
for _ in range(16):
    x=rnd.randrange(2,W-2); y=rnd.randrange(8,H-6)
    if img[y,x]<=10: img[y,x]=rnd.choice((11,12,13,14,15))

out=bytearray()
for y in range(H):
    for x in range(0,W,2): out.append(int(img[y,x])<<4|int(img[y,x+1]))
open(os.path.join(HERE,'screen55.raw'),'wb').write(bytes(out))

# ---- size (ZX0, 4 chunks of 53 rows) and preview with two hues ----
sys.path.insert(0,HERE)
import zx0
tot=0
for i in range(0,H,53):
    tot+=len(bytes(zx0.zx0_compress(bytes(out[i*128:(i+53)*128]))[0]))
print('ZX0 bytes',tot)
import colorsys
base=[(1,1,0),(4,1,1),(6,2,1),(7,3,1),(7,4,2),(6,6,4),(7,6,3)]
fixed=[(0,0,0),(7,7,7),(7,6,0),(7,1,1),(0,6,2),(0,6,7),(4,4,4),(2,3,7),(1,1,2)]
def pal(h):
    p=list(fixed)
    for r,g,b in base:
        hh,s,v=colorsys.rgb_to_hsv(r/7,g/7,b/7); hh=(hh+h/360)%1
        p.append(tuple(min(7,int(round(x*7))) for x in colorsys.hsv_to_rgb(hh,s,v)))
    return p
sheet=Image.new('RGB',(1024,424))
for k,h in enumerate((285,170)):
    p=pal(h); im=Image.new('RGB',(W,H)); px=im.load()
    for y in range(H):
        for x in range(W): px[x,y]=tuple(c*255//7 for c in p[img[y,x]])
    sheet.paste(im.resize((512,424),Image.NEAREST),(k*512,0))
sheet.save(os.path.join(HERE,'screen55_preview.png'))
