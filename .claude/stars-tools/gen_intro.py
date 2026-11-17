# FONY PRESENTS intro assets: FONY logo (from the old disk, 8 colours) + a clean self-made PRESENTS.
# Outputs: fonylogo.raw (70 rows x 128 bytes), presents.raw (PH rows x 128 bytes), intro_pal.json, previews.
import sys,re,json,os
from PIL import Image, ImageDraw, ImageFont
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..'))
sys.path.insert(0,HERE)
FONT=sys.argv[1] if len(sys.argv)>1 else 'bahnschrift.ttf'
FSIZE=int(sys.argv[2]) if len(sys.argv)>2 else 22
TRACK=int(sys.argv[3]) if len(sys.argv)>3 else 3
def col(f):
    t=open(f,'rb').read().decode('latin1'); v=[int(x) for x in re.findall(r'-?\d+',t)]
    return [tuple(v[i*3:i*3+3]) for i in range(16)]
# ---- FONY ----
d=open(ROOT+'/Current/FONY.TFH','rb').read(); w=d[0]|d[1]<<8; h=d[2]|d[3]<<8; body=d[4:]
pal=col(ROOT+'/Current/FONY.COL')
fi=Image.new('RGB',(w,h)); px=fi.load()
for y in range(h):
    for x in range(w):
        p=y*w+x; b=body[p//2]; v=(b>>4) if p%2==0 else b&15
        r,g,bl=pal[v]; px[x,y]=(r*255//7,g*255//7,bl*255//7)
q=fi.quantize(colors=8,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
qp=q.getpalette()[:24]; cols=[(qp[i*3],qp[i*3+1],qp[i*3+2]) for i in range(8)]
# 3-bit colours, black first
def c3(c): return tuple(min(7,round(v*7/255)) for v in c)
cols3=[c3(c) for c in cols]
order=sorted(range(8),key=lambda i:sum(cols3[i]))   # darkest (black) first
remap={old:new for new,old in enumerate(order)}
FONY_PAL=[cols3[i] for i in order]
FH=70   # 66 rows + 4 black rows so a blit erases its own trail
qpx=q.load()
minx=min(x for y in range(h) for x in range(w) if remap[qpx[x,y]]!=0)
maxx=max(x for y in range(h) for x in range(w) if remap[qpx[x,y]]!=0)
xoff=(256-(maxx-minx+1))//2-minx          # centre the visible logo on the 256-pixel screen
print('FONY content x',minx,maxx,'-> offset',xoff,'margins',minx+xoff,256-(maxx+xoff+1))
pix=[[0]*256 for _ in range(FH)]
for y in range(h):
    for x in range(w): pix[y][x+xoff]=remap[qpx[x,y]]
fony=bytearray(FH*128)
for y in range(FH):
    for x in range(0,256,2): fony[y*128+x//2]=pix[y][x]<<4|pix[y][x+1]
# ---- PRESENTS (clean, self-made) ----
S=4   # supersample
font=ImageFont.truetype('C:/Windows/Fonts/'+FONT,FSIZE*S)
txt='PRESENTS'
widths=[font.getlength(c) for c in txt]
TW=int(sum(widths)/S+TRACK*(len(txt)-1))+6
PHH=FSIZE+8
big=Image.new('L',(TW*S,PHH*S),0); bd=ImageDraw.Draw(big)
x=3*S
for c,wd in zip(txt,widths):
    bd.text((x,2*S),c,font=font,fill=255); x+=wd+TRACK*S
sm=big.resize((TW,PHH),Image.LANCZOS)
sp=sm.load()
# flat colours: 0 black, 1 outer glow (dark purple), 2 body shade (purple), 3 highlight (light lilac)
fill=[[1 if sp[x,y]>150 else 0 for x in range(TW)] for y in range(PHH)]
out=[[0]*TW for _ in range(PHH)]
for y in range(PHH):
    for x in range(TW):
        if fill[y][x]:
            out[y][x]=3 if (y<PHH//2) else 2        # two-tone: light top half, purple bottom half
for y in range(PHH):
    for x in range(TW):
        if out[y][x]==0:
            for dx,dy in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,-1),(1,-1),(-1,1)):
                xx,yy=x+dx,y+dy
                if 0<=xx<TW and 0<=yy<PHH and fill[yy][xx]: out[y][x]=1; break
PW=TW
pres=bytearray(PHH*128)
x0=(256-PW)//2//2*2
for y in range(PHH):
    for x in range(PW):
        xx=x0+x
        v=out[y][x]+7 if out[y][x] else 0      # PRESENTS uses palette entries 8..10 (FONY uses 0..7)
        if xx%2==0: pres[y*128+xx//2]|=v<<4
        else: pres[y*128+xx//2]|=v
PRES_PAL=[(0,0,0),(3,0,2),(5,3,4),(7,7,7)]   # the FONY logo colours: dark magenta, pink, white
open(os.path.join(HERE,'fonylogo.raw'),'wb').write(fony)
open(os.path.join(HERE,'presents.raw'),'wb').write(pres)
json.dump({'fony':FONY_PAL,'pres':PRES_PAL,'fh':FH,'ph':PHH,'pw':PW,'px0':x0,'fw':w},open(os.path.join(HERE,'intro_pal.json'),'w'))
pv=Image.new('RGB',(256,FH+PHH+10),(30,30,30)); p2=pv.load()
for y in range(FH):
    for x in range(256):
        b=fony[y*128+x//2]; v=b>>4 if x%2==0 else b&15; r,g,bl=FONY_PAL[v]; p2[x,y]=(r*255//7,g*255//7,bl*255//7)
for y in range(PHH):
    for x in range(256):
        b=pres[y*128+x//2]; v=b>>4 if x%2==0 else b&15; r,g,bl=PRES_PAL[v-7 if v else 0]; p2[x,FH+10+y]=(r*255//7,g*255//7,bl*255//7)
pv.resize((256*3,(FH+PHH+10)*3),Image.NEAREST).save(os.path.join(HERE,'intro_preview.png'))
import pletter
def psz(buf,rows,chunk):
    t=0
    for i in range(0,rows,chunk): t+=len(pletter.compress(bytes(buf[i*128:min(rows,i+chunk)*128]))[0])
    return t
print('FONY packed',psz(fony,FH,35),'PRESENTS packed',psz(pres,PHH,PHH),'size',PW,PHH)
