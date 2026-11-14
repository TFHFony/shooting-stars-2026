# Procedural "synthwave" victory screen, 256x212 -> victory.raw (SC5 body) + victory_pal.json (upper+lower palette) + preview.
# Colour split: rows < SPLIT use the UPPER palette, rows >= SPLIT use the LOWER palette (changed by a line-interrupt poll).
import random, math, json, os
from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__))
random.seed(2026)
W,H=256,212; HOR=132; SPLIT=138
UP=[(0,0,1),(0,0,3),(2,0,4),(4,0,5),(6,1,5),   # 0-4 sky bands top -> horizon (navy > violet > magenta)
    (7,7,2),(7,4,0),(7,1,2),                    # 5-7 sun yellow / orange / red
    (1,0,2),                                    # 8 skyline silhouette
    (7,3,2),(5,0,4),(3,7,6),(5,7,7),            # 9 horizon coral, 10 sun magenta, 11 mint stripes, 12 horizon glow
    (0,4,6),(6,6,7),(7,7,7)]                    # 13 planet teal, 14 pale (ring/text), 15 white
SHADES=[(0,6,7),(5,2,7),(7,2,5),(2,3,7)]         # rotating neon grid shades: cyan, violet, pink, blue
LOW=[(0,0,1),(7,6,0),(7,7,3),(7,4,0),           # 0 navy, 1 gold, 2 light yellow, 3 orange
     (4,4,7),(0,0,0),(2,2,5),(0,6,7),           # 4 hull light, 5 BLACK, 6 hull dark, 7 cyan glass
     (1,0,2),                                   # 8 floor
     SHADES[0],SHADES[1],SHADES[2],SHADES[3],   # 9-12 grid shades (cycled at run time)
     (7,1,5),(6,6,7),(7,7,7)]                   # 13 magenta, 14 pale hull light/text, 15 white
im=Image.new('P',(W,H),0); d=ImageDraw.Draw(im)
bands=[(0,30,0),(30,58,1),(58,80,2),(80,100,3),(100,116,4),(116,HOR,9)]
for y0,y1,c in bands: d.rectangle((0,y0,W-1,y1-1),fill=c)
for _ in range(70):
    x=random.randrange(W); y=random.randrange(0,100)
    d.point((x,y),fill=15 if random.random()<0.6 else 14)
for x,y in ((20,12),(210,30),(120,60),(236,78),(70,22)):
    d.point((x,y),fill=15); d.point((x-1,y),fill=14); d.point((x+1,y),fill=14); d.point((x,y-1),fill=14); d.point((x,y+1),fill=14)
for x0,y0,ln in ((22,8,26),(190,52,22),(96,34,16)):
    for i in range(ln): d.point((x0+i,y0+i//2),fill=14 if i<ln-3 else 15)
    d.point((x0+ln,y0+ln//2),fill=15); d.point((x0+ln+1,y0+ln//2),fill=15)
d.ellipse((222,18,230,26),fill=14); d.ellipse((225,18,231,25),fill=2)
SX,SY,R=160,HOR-22,46
for y in range(SY-R,HOR):
    dy=y-SY; w=int(math.sqrt(max(0,R*R-dy*dy)))
    t=(y-(SY-R))/(2*R)
    c=5 if t<0.30 else (6 if t<0.50 else (7 if t<0.70 else 10))
    gap = y>SY-16 and ((y-(SY-16))%9)<(1+(y-(SY-16))//9)
    if not gap: d.line((SX-w,y,SX+w,y),fill=c)
PX,PY,PR=48,92,20
d.ellipse((PX-PR,PY-PR,PX+PR,PY+PR),fill=13)
for k,off in enumerate((-12,-5,2,9)):
    y=PY+off; w=int(math.sqrt(max(0,PR*PR-off*off)))
    if k%2==0: d.line((PX-w,y,PX+w,y),fill=11)
rx,ry=38,8
for a in range(0,360,1):
    x=PX+rx*math.cos(math.radians(a)); y=PY+3+ry*math.sin(math.radians(a))+(x-PX)*0.12
    if math.sin(math.radians(a))>0 or abs(x-PX)>PR: d.point((int(x),int(y)),fill=14)
x=0
while x<W:
    w=random.choice((6,8,10,12)); h=random.choice((6,8,12,16,10,20,7,14))
    d.rectangle((x,HOR-h,x+w-1,HOR-1),fill=8)
    if h>=18 and random.random()<0.6: d.line((x+w//2,HOR-h-6,x+w//2,HOR-h),fill=8)
    x+=w
# horizon glow (upper palette), dark band rows (index 0 is identical in both palettes), floor
d.line((0,HOR,W-1,HOR),fill=12)
d.rectangle((0,HOR+1,W-1,SPLIT-1),fill=0)
d.rectangle((0,SPLIT,W-1,H-1),fill=8)
VX=128
for k in range(-9,10):
    x0=VX+k*6; x1=VX+k*46
    ya=SPLIT; yb=H-1
    xa=x0+(x1-x0)*(ya-HOR)/(H-1-HOR)
    d.line((int(xa),ya,x1,yb),fill=11)
ys=[]; t=0.2
while True:
    y=int(HOR+80*(t*t))
    if y>=H: break
    if y>=SPLIT+2 and (not ys or y>ys[-1]): ys.append(y)
    t+=0.13
for i,y in enumerate(ys): d.line((0,y,W-1,y),fill=9+(i%4))
# ---- star pile (left) ----
def star(cx,cy,r,rot,fill,outline):
    pts=[]
    for i in range(10):
        a=math.radians(-90+rot+i*36); rad=r if i%2==0 else r*0.42
        pts.append((cx+rad*math.cos(a),cy+rad*math.sin(a)))
    d.polygon(pts,fill=fill,outline=outline)
rows=[(190,5,22),(179,4,31.5),(168,3,41),(157,2,50.5)]
for (y,n,x0) in rows:
    for i in range(n):
        cx=x0+19*i+random.uniform(-1.5,1.5); cy=y+random.uniform(-1,1)
        star(cx,cy,10,random.uniform(-14,14),random.choice([1,3,13,7,2,1,3,13]),5)
        d.point((int(cx-2),int(cy-3)),fill=15); d.point((int(cx-1),int(cy-3)),fill=15); d.point((int(cx-3),int(cy-2)),fill=15)
for (x,y) in ((26,184),(58,173),(70,162),(88,184),(44,168),(94,196)): d.point((x,y),fill=15)
# a few loose stars next to the pile
star(112,176,6,10,13,5); star(16,158,5,-12,7,5)
# ---- hover craft (right) ----
CX=207
d.ellipse((CX-37,194,CX+37,199),fill=0)                     # ground shadow
for nx in (CX-18,CX+18):                                      # thruster flames
    d.polygon([(nx-5,181),(nx+5,181),(nx,195)],fill=3)
    d.polygon([(nx-3,181),(nx+3,181),(nx,189)],fill=2)
    d.rectangle((nx-4,177,nx+4,181),fill=6,outline=5)
d.polygon([(CX-40,150),(CX+40,150),(CX+22,166),(CX-22,166)],fill=4,outline=14)   # catcher dish (bowl)
d.ellipse((CX-40,145,CX+40,155),fill=6,outline=14)                                  # dish rim / opening
star(CX-10,150,4,0,1,5); star(CX+8,149,3,20,2,5)                                    # caught stars
d.ellipse((CX-38,160,CX+38,181),fill=4,outline=6)                                   # hull
d.line((CX-26,177,CX+26,177),fill=13)
d.line((CX-22,179,CX+22,179),fill=7)
for a in range(195,346,2):
    px_=CX+37*math.cos(math.radians(a)); py_=170.5+10*math.sin(math.radians(a))
    d.point((int(px_),int(py_)),fill=14)
d.ellipse((CX-9,164,CX+9,176),fill=7,outline=6); d.point((CX-4,167),fill=15); d.point((CX-3,166),fill=15)   # cockpit window
for x in (CX-30,CX-22,CX+22,CX+30): d.point((x,172),fill=13); d.point((x+1,172),fill=13)
# ---- tiny black "FONY" between the grid lines, below the shadow ----
GL={'F':['###','#..','##.','#..','#..'],'O':['.#.','#.#','#.#','#.#','.#.'],'N':['#..#','##.#','#.##','#..#','#..#'],'Y':['#.#','#.#','.#.','.#.','.#.']}
ty=202   # rows 200..207 are free: shadow ends at 199, next horizontal grid line is at 208
assert not any(200<=y<=207 for y in ys), ys
xx=233   # FONY and the two circles share the right grid cell (x 218..248)
for ch in 'FONY':
    for r,row in enumerate(GL[ch]):
        for c,pc in enumerate(row):
            if pc=='#': d.point((xx+c,ty+r),fill=5)
    xx+=len(GL[ch][0])+1
# two small circles with a dot in the middle, black, left of FONY, in the same grid cell
CIRC=['.###.','#...#','#.#.#','#...#','.###.']
for ox in (218,224):
    for r,row in enumerate(CIRC):
        for c,pc in enumerate(row):
            if pc=='#': d.point((ox+c,ty+r),fill=5)
# ---- pack ----
px=im.load(); body=bytearray()
for y in range(H):
    for x in range(0,W,2): body.append((px[x,y]<<4)|px[x+1,y])
open(os.path.join(HERE,'victory.raw'),'wb').write(body)
json.dump({'up':UP,'low':LOW,'split':SPLIT,'shades':SHADES},open(os.path.join(HERE,'victory_pal.json'),'w'))
pv=Image.new('RGB',(W,H)); p2=pv.load()
for y in range(H):
    pal=UP if y<SPLIT else LOW
    for x in range(W):
        r,g,b=pal[px[x,y]]; p2[x,y]=(r*255//7,g*255//7,b*255//7)
pv.resize((W*3,H*3),Image.NEAREST).save(os.path.join(HERE,'victory_preview.png'))
if __name__=='__main__':
    import pletter
    tot=0
    for ci in range(4):
        part=bytes(body[ci*53*128:(ci+1)*53*128]); c,m=pletter.compress(part); tot+=len(c); print('chunk',ci,len(c))
    print('total packed',tot)
