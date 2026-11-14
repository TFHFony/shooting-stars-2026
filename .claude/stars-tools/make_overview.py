# Builds Overzicht-levels.png and Overzicht-opdrachtschermen.png from the test screenshots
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
HUES=['oranje','rood','groen','blauw','paars','geel','cyaan','violet']
PATH=['recht naar beneden','sinus (golvend)','zigzag']
def special(l):
    s=[]
    if l['ice']: s.append('ijs: de kar glijdt')
    if l['rule']==1 or (l['rule']==3 and l['bomb']) or (l['rule']==1): pass
    if l['bomb']: s.append('bommen %d%%'%round(l['bomb']*100/256))
    if l['rule']==2: s.append('alleen %s sterren tellen'%['gele','cyaan','groene'][l['good']])
    if l['mmode']==1: s.append('sterren wisselen geel/rood')
    if l['mmode']==2: s.append('sterren wisselen van kleur')
    return ', '.join(s) if s else 'geen bijzonderheden'
def crop(f):
    im=Image.open(f).convert('RGB'); w,h=im.size
    return im.crop((int(w*0.04),int(h*0.055),int(w*0.96),int(h*0.945)))
def sheet(prefix,out,title,captions):
    cols,tw,th=3,480,330; cap=78; pad=14; head=60
    rows=4
    W=cols*(tw+pad)+pad; H=head+rows*(th+cap+pad)+pad
    im=Image.new('RGB',(W,H),(14,16,30)); d=ImageDraw.Draw(im)
    d.text((pad,14),title,font=font(30,True),fill=(255,214,64))
    for i in range(12):
        f=os.path.join(HERE,'shots','%s%02d.png'%(prefix,i))
        t=crop(f).resize((tw,th),Image.LANCZOS)
        x=pad+(i%cols)*(tw+pad); y=head+(i//cols)*(th+cap+pad)
        im.paste(t,(x,y))
        for k,line in enumerate(captions(i)):
            d.text((x+2,y+th+6+k*22),line,font=font(17,k==0),fill=(255,255,255) if k==0 else (170,200,255))
    im.save(os.path.join(ROOT,out)); print(out,im.size)
def cap_levels(i):
    l=LEVELS[i]
    return ['Level %d  -  %d sterren in %d s (kleur: %s)'%(i+1,l['n'],l['t'],HUES[l['hue']]),
            '%s, snelheid %.2f px/frame, %d tegelijk'%(PATH[l['path']],l['spd'],l['maxobj']),
            special(l)]
def cap_missions(i):
    l=LEVELS[i]
    return ['Level %d'%(i+1), l['t1'], l['t2'] or '-']
sheet('pb','Overzicht-levels.png','Shooting Stars 2026 - overzicht van de 12 levels',cap_levels)
sheet('m','Overzicht-opdrachtschermen.png','Shooting Stars 2026 - de 12 opdrachtschermen',cap_missions)
