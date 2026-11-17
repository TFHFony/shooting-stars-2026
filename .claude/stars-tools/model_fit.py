import sys,pickle
import gen_model_quant as q, gen_model as g
from multiprocessing import Pool
def job(a):
    q.setsize(*a); img=q.prep(6,60,0.9,1.2); cen=q.palette(img,13,0); idx=q.dither(img,cen,'fs',0.8)
    g.RB=a[0]//2; d=g.pack(idx); r,last=g.split(d,[137,69,1796])
    return a,(sum(len(p[2]) for p in r) if r else None),last
if __name__=='__main__':
    with Pool(6) as p:
        for r in p.imap(job,[(88,70),(88,69),(88,68),(86,70),(86,69),(90,70)]): print(r,flush=True)
