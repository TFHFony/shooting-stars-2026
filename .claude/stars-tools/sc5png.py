import sys
from PIL import Image
def load(f, pal=None):
    d=open(f,'rb').read()
    body=d[7:7+27136]
    if pal is None:
        p=d[7+0x7680:7+0x76a0]
        pal=[((p[2*i]>>4)&7,p[2*i]&7,p[2*i+1]&7) if False else (((p[2*i]>>4)&7),(p[2*i+1]&7),(p[2*i]&7)) for i in range(16)]
    im=Image.new('RGB',(256,212))
    px=im.load()
    for y in range(212):
        for x in range(128):
            b=body[y*128+x]
            for k,v in enumerate((b>>4,b&15)):
                r,g,bl=pal[v]; px[x*2+k,y]=(r*255//7,g*255//7,bl*255//7)
    return im
if __name__=='__main__':
    load(sys.argv[1]).resize((512,424),Image.NEAREST).save(sys.argv[2])
