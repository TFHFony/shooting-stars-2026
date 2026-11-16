# Measures ZX0 against the Pletter size of every graphics chunk (the sizes of gen_assets.py, cached in chunks.pkl).
# usage: PYTHONPATH=<folder with the zx0 package> python measure_zx0.py
import os,sys,pickle
from multiprocessing import Pool
import gen_assets as g
import zx0
def job(a):
    f,ci=a
    r,c,b=g.SPEC[f]
    d=g.src_bytes(f)
    part=d[ci*c*128:min(r,(ci+1)*c)*128]
    out,delta=zx0.zx0_compress(part)
    return len(out),len(part)
if __name__=='__main__':
    jobs=[(f,ci) for f in g.IMGS for ci in range(g.nchunks(f))]
    pl=pickle.load(open(os.path.join(g.HERE,'chunks.pkl'),'rb'))
    with Pool(8) as p: zr=p.map(job,jobs)
    tp=tz=traw=0; per={}
    for (f,ci),cc,(zl,raw) in zip(jobs,pl,zr):
        per.setdefault(f,[0,0,0]); per[f][0]+=len(cc); per[f][1]+=zl; per[f][2]+=raw
        tp+=len(cc); tz+=zl; traw+=raw
    for f,(a,b,c) in per.items(): print('%-9s raw %6d  pletter %6d  zx0 %6d  (%+.1f%%)'%(f,c,a,b,100.0*(b-a)/a))
    print('TOTAL raw %d  pletter %d  zx0 %d  saving %d bytes (%.1f%%)'%(traw,tp,tz,tp-tz,100.0*(tp-tz)/tp))
