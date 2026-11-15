# Mock-up of the story screen (before a level starts, also in attract mode)
import os
from PIL import Image, ImageDraw
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..'))
W,H=640,464; SX=W/256; SY=H/212
font=bytearray()
for l in open(os.path.join(ROOT,'src','font.inc')):
    if l.strip().startswith('DB'): font+=bytes(int(v.strip()[1:],16) for v in l.split('DB')[1].split(','))
im=Image.new('RGB',(W,H),(0,0,0)); d=ImageDraw.Draw(im)
t=Image.open(os.path.join(ROOT,'docs','title.png')).convert('RGB').resize((W,H),Image.LANCZOS)
im.paste(t.crop((0,20,W,100)),(0,20))
def rect(x,y,w,h,c): d.rectangle([round(x*SX),round(y*SY),round((x+w)*SX)-1,round((y+h)*SY)-1],fill=c)
def text(s,y):
    x0=(256-len(s)*8)//2
    for i,ch in enumerate(s):
        o=(ord(ch)-32)*8
        for r in range(8):
            for b in range(8):
                if font[o+r]&(0x80>>b):
                    rect(x0+i*8+b+1,y+r+1,1,1,(10,10,40))
    for i,ch in enumerate(s):
        o=(ord(ch)-32)*8
        for r in range(8):
            for b in range(8):
                if font[o+r]&(0x80>>b):
                    rect(x0+i*8+b,y+r,1,1,(235,240,255) if r<4 else (30,160,240))
ms=Image.open(os.path.join(ROOT,'docs','mission.png')).convert('RGB')
star_y=ms.crop((352,320,390,356)); star_g=ms.crop((252,320,290,356))
def star(x,y,g=False):
    s=(star_g if g else star_y).resize((int(38*0.8),int(36*0.8))); 
    m=s.convert('L').point(lambda v:255 if v>95 else 0)
    im.paste(s,(round(x*SX),round(y*SY)),m)
def bomb(x,y):
    cx,cy=round((x+8)*SX),round((y+9)*SY); r=int(7*SX)
    d.ellipse([cx-r,cy-r,cx+r,cy+r],fill=(70,70,80),outline=(150,150,170),width=2)
    d.ellipse([cx-r//2-3,cy-r//2-3,cx-r//2+4,cy-r//2+4],fill=(190,190,205))
    d.line([cx+r//2,cy-r//2-2,cx+r,cy-r-6],fill=(200,160,80),width=3)
    d.ellipse([cx+r-2,cy-r-12,cx+r+8,cy-r-2],fill=(255,90,30))
P=[("SAVE FUTURE EARTH FROM","FATAL ERROR IN 2048."),
   ("MR. ERROR IS SHOOTING","HIGH-ENERGY STARS TOWARDS","THE PLANET AND YOU HAVE","TO CATCH THEM ALL!"),
   ("BUT BEWARE! HE IS ALSO","DROPPING BOMBS THAT WILL","CAUSE AN ILLEGAL FUNCTION","CALL AND COST YOU TIME!"),
   ("SIXTEEN ATTACK WAVES WILL","COME YOUR WAY!","SAVE EARTH... SAVE THE GALAXY!")]
y=54
for p in P:
    for ln in p: text(ln,y); y+=9
    y+=6
star(6,60); star(232,66,True); star(8,98); bomb(228,100); star(232,134); bomb(6,138); star(100,196); bomb(140,194)
im.save(os.path.join(HERE,'shots','story_mock.png'))
