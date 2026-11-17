# Title-screen model picture, step 1: quantise + dither ModelD10.png to 80x64 pixels, 13 colours + black (python gen_model_quant.py
# final -> model_final.pkl, read by gen_model.py / gen_assets.py; no argument = parameter search)
import sys,os,pickle
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE)
import numpy as np
from PIL import Image,ImageFilter
W,H=80,64; RB=W//2
def setsize(w,h):
    global W,H,RB
    W,H=w,h; RB=w//2
SRC=Image.open(os.path.join(HERE,'..','..','ModelD10.png')).convert('RGB')
WT=np.array([2,4,1.]); LW=np.array([.3,.59,.11])
BAYER4=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16.-0.5
def prep(top=6,sharp=0,gamma=1.0,contrast=1.0):
    ch=min(212-top,round(256*H/W)); c=SRC.crop((0,top,256,top+ch)).resize((W,H),Image.LANCZOS)
    if sharp: c=c.filter(ImageFilter.UnsharpMask(1,sharp,0))
    a=np.asarray(c).astype(float)/255
    a=np.clip((a-.5)*contrast+.5,0,1)**gamma
    return a*7                       # 0..7 per channel
def palette(img,k,seed=0,it=40):
    px=img.reshape(-1,3); px9=np.round(px)
    rng=np.random.default_rng(seed); cen=px9[rng.choice(len(px9),k,replace=False)].astype(float)
    for _ in range(it):
        a=(((px[:,None,:]-cen[None])**2)*WT).sum(2).argmin(1)
        for i in range(k):
            m=a==i
            if m.any(): cen[i]=px[m].mean(0)
    cen=np.clip(np.round(cen),0,7)
    cen=np.unique(np.vstack([cen,[[0,0,0]]]),axis=0)
    return cen[np.argsort(cen@LW)]
def dither(img,cen,mode,strength=1.0):
    h,w,_=img.shape; out=np.zeros((h,w),int); work=img.copy()
    if mode=='none':
        return (((img.reshape(-1,1,3)-cen[None])**2*WT).sum(2).argmin(1)).reshape(h,w)
    if mode=='bayer':
        for y in range(h):
            for x in range(w):
                v=img[y,x]+BAYER4[y%4,x%4]*strength*2.2
                out[y,x]=(((v-cen)**2)*WT).sum(1).argmin()
        return out
    # Floyd-Steinberg, serpentine
    for y in range(h):
        xs=range(w) if y%2==0 else range(w-1,-1,-1); d=1 if y%2==0 else -1
        for x in xs:
            v=work[y,x]; i=(((v-cen)**2)*WT).sum(1).argmin(); out[y,x]=i
            e=(v-cen[i])*strength
            for dx,dy,f in ((d,0,7/16),(-d,1,3/16),(0,1,5/16),(d,1,1/16)):
                xx,yy=x+dx,y+dy
                if 0<=xx<w and yy<h: work[yy,xx]+=e*f
    return out
def pack(idx):
    o=bytearray()
    for y in range(idx.shape[0]):
        for x in range(0,W,2): o.append(int(idx[y,x])<<4|int(idx[y,x+1]))
    return bytes(o)
def render(idx,cen):
    return Image.fromarray((cen[idx]*255/7).astype(np.uint8))
def job(a):
    k,mode,st,seed,top,sharp,gam,con=a[:8]
    if len(a)>8: setsize(a[8],a[9])
    img=prep(top,sharp,gam,con); cen=palette(img,k-1,seed)
    idx=dither(img,cen,mode,st); d=pack(idx)
    import gen_model; c=gen_model.comp(d); gen_model.RB=RB
    tag='d2_%d_%s_%.2f_%d_%d_%.1f_%.2f_%.2f'%a if False else 'd2_'+'_'.join(str(x) for x in a)
    render(idx,cen).save(os.path.join(HERE,tag+'.png'))
    return a,len(cen),len(c)
if __name__=='__main__' and len(sys.argv)>1 and sys.argv[1]=='final':
    if len(sys.argv)>3: setsize(int(sys.argv[2]),int(sys.argv[3]))
    img=prep(6,60,0.9,1.2); cen=palette(img,13,0); idx=dither(img,cen,'fs',0.8)
    pickle.dump((idx,[tuple(int(v) for v in c) for c in cen]),open(os.path.join(HERE,'model_final.pkl'),'wb'))
    print('model_final.pkl:',len(cen),'colours',W,'x',H)
elif __name__=='__main__':
    from multiprocessing import Pool
    sizes=[(84,67),(86,69),(88,70),(90,72),(92,73),(94,75)]
    jobs=[(14,'fs',0.8,0,6,60,0.9,1.2,w,h) for w,h in sizes]
    with Pool(6) as p:
        for r in p.imap(job,jobs): print(r[0][8:],r[1],r[2],flush=True)
