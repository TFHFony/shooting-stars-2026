# Builds Overview-levels.png and Overview-mission-screens.png from the test screenshots
import os, sys
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from gen_levels import LEVELS
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..'))
def font(sz,bold=False):
    for n in (('arialbd.ttf' if bold else 'arial.ttf'),'segoeui.ttf'):
        try: return ImageFont.truetype(n,sz)
        except Exception: pass
    return ImageFont.load_default()
HUES=['orange','red','green','blue','purple','yellow','cyan','violet']
PATH=['straight down','sine wave','zigzag']
def special(l):
    s=[]
    if l['ice']: s.append('ice: the craft slides')
    if l['bomb']: s.append('bombs %d%%'%round(l['bomb']*100/256))
    if l['quake']: s.append('spacequake %d'%l['quake'])
    if l['rule']==2: s.append('only %s stars count'%['yellow','cyan','green'][l['good']])
    if l['flags']&1: s.append('left and right reversed')
    if l['flags']&2: s.append('everything upside down')
    if l['flags']&4: s.append('controls flip after every caught star')
    if l['mmode']==1: s.append('stars switch yellow/red')
    if l['mmode']==2: s.append('stars change colour')
    return ', '.join(s) if s else 'nothing special'
def crop(f):
    im=Image.open(f).convert('RGB'); w,h=im.size
    return im.crop((int(w*0.04),int(h*0.055),int(w*0.96),int(h*0.945)))
def sheet(prefix,out,title,captions):
    cols,tw,th=3,480,330; cap=78; pad=14; head=60
    rows=7
    W=cols*(tw+pad)+pad; H=head+rows*(th+cap+pad)+pad
    im=Image.new('RGB',(W,H),(14,16,30)); d=ImageDraw.Draw(im)
    d.text((pad,14),title,font=font(30,True),fill=(255,214,64))
    for i in range(21):
        f=os.path.join(HERE,'shots','%s%02d.png'%(prefix,i))
        t=crop(f).resize((tw,th),Image.LANCZOS)
        x=pad+(i%cols)*(tw+pad); y=head+(i//cols)*(th+cap+pad)
        im.paste(t,(x,y))
        for k,line in enumerate(captions(i)):
            d.text((x+2,y+th+6+k*22),line,font=font(17,k==0),fill=(255,255,255) if k==0 else (170,200,255))
    im.save(os.path.join(ROOT,out)); print(out,im.size)
def cap_levels(i):
    l=LEVELS[i]
    return ['Level %d  -  %d stars in %d s (colour: %s)'%(i+1,l['n'],l['t'],HUES[l['hue']]),
            '%s, speed %.2f px/frame, %d at a time'%(PATH[l['path']],l['spd'],l['maxobj']),
            special(l)]
def cap_missions(i):
    l=LEVELS[i]
    return ['Level %d'%(i+1), l['t1'], l['t2'] or '-']
sheet('pb','Overview-levels.png','Shooting Stars 2026 - the 21 levels',cap_levels)
sheet('m','Overview-mission-screens.png','Shooting Stars 2026 - the 21 mission screens',cap_missions)
