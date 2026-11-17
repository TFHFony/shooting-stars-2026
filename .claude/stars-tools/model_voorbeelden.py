import gen_model_quant as q
from PIL import Image,ImageDraw
from multiprocessing import Pool
V=[('A  FS 0.8, 14 kl',(14,'fs',0.8,0,6,60,1.0,1.0)),
   ('B  FS 0.6 zacht, 14 kl',(14,'fs',0.6,0,6,60,1.0,1.0)),
   ('C  FS 1.0 scherp, 14 kl',(14,'fs',1.0,0,6,0,1.0,1.0)),
   ('D  Bayer-patroon, 14 kl',(14,'bayer',1.0,0,6,0,1.0,1.0)),
   ('E  FS 0.8, 10 kl',(10,'fs',0.8,0,6,60,1.0,1.0)),
   ('F  FS 0.8, meer contrast',(14,'fs',0.8,0,6,60,0.9,1.2))]
if __name__=='__main__':
    with Pool(6) as p: R=p.map(q.job,[v[1] for v in V])
    S=Image.new('RGB',(3*330,2*290),(25,25,25)); d=ImageDraw.Draw(S)
    for i,((n,a),r) in enumerate(zip(V,R)):
        tag='d2_'+'_'.join(str(x) for x in a)
        im=Image.open(tag+'.png').resize((320,256),Image.NEAREST)
        x=(i%3)*330;y=(i//3)*290; S.paste(im,(x,y+22)); d.text((x+4,y+4),'%s  (%d B)'%(n,r[2]),fill=(255,255,0))
    S.save('model_voorbeelden.png'); print([r[2] for r in R])
