# Python port of Pletter v0.5c1 compressor (XL2S / O.T.G.) + reference decoder (mirrors unpack.asm)
MAXLEN=[128,128+128,512+128,1024+128,2048+128,4096+128,8192+128]
def varcost_table():
    vc=[0]*65537; v=1; b=1; r=1
    while r!=65536:
        for j in range(r):
            if v<65537: vc[v]=b
            v+=1
        b+=2; r*=2
    return vc
VC=varcost_table()
def metadata(d):
    n=len(d); dd=bytes(d)+b'\0'
    last={}; prev=[-1]*(n+1)
    for i in range(n):
        key=dd[i]+dd[i+1]*256
        prev[i]=last.get(key,-1); last[key]=i
    reeks=[0]*(n+1); r=-1; t=0
    for i in range(n-1,-1,-1):
        if dd[i]==r: t+=1; reeks[i]=t
        else: r=dd[i]; t=1; reeks[i]=1
    clen=[[0]*(n+1) for _ in range(7)]; cpos=[[0]*(n+1) for _ in range(7)]
    for bl in range(7):
        cl=clen[bl]; cp=cpos[bl]
        if bl: pcl=clen[bl-1]; pcp=cpos[bl-1]
        mx=MAXLEN[bl]
        for i in range(n):
            if bl:
                cl[i]=pcl[i]; cp[i]=pcp[i]; p=i-cp[i]
            else: p=i
            best=cl[i]
            while True:
                p=prev[p]
                if p==-1: break
                if i-p>mx: break
                l=0
                while dd[p+l]==dd[i+l] and (i+l)<n:
                    if reeks[i+l]>1:
                        j=reeks[i+l]
                        if reeks[p+l]<j: j=reeks[p+l]
                        l+=j
                    else: l+=1
                if l>best: best=l; cl[i]=l; cp[i]=i-p
    return clen,cpos
def getlen(n,clen,cpos,mode):
    cost=[0]*(n+2); pm=[0]*(n+1); pl=[0]*(n+1)
    cost[n]=0
    c0=clen[0]; cm=clen[mode]
    for i in range(n-1,-1,-1):
        kmode=0; kl=0; kc=9+cost[i+1]
        j=c0[i]
        while j>1:
            cc=9+VC[j-1]+cost[i+j]
            if cc<kc: kc=cc; kmode=1; kl=j
            j-=1
        j=cm[i]
        ccc=9 if mode==1 else 9+mode
        while j>1:
            cc=ccc+VC[j-1]+cost[i+j]
            if cc<kc: kc=cc; kmode=2; kl=j
            j-=1
        cost[i]=kc; pm[i]=kmode; pl[i]=kl
    return cost[0],pm,pl
class Out:
    def __init__(s): s.buf=bytearray(); s.ep=0; s.e=0; s.p=0
    def bit(s,b):
        if s.p==0: s.ep=len(s.buf); s.buf.append(0)
        s.e=s.e*2+(1 if b else 0); s.p+=1
        if s.p==8: s.buf[s.ep]=s.e; s.e=0; s.p=0
    def var(s,i):
        j=0x8000
        while not (i&j): j>>=1
        while j!=1:
            j>>=1; s.bit(1); s.bit(1 if i&j else 0)
        s.bit(0)
    def done(s):
        if s.p:
            while s.p!=8: s.e*=2; s.p+=1
            s.buf[s.ep]=s.e
        return bytes(s.buf)
def compress(d):
    n=len(d); clen,cpos=metadata(d)
    best=None
    for mode in range(1,7):
        c,pm,pl=getlen(n,clen,cpos,mode)
        if best is None or c<best[0]: best=(c,mode,pm,pl)
    c,mode,pm,pl=best
    o=Out()
    for b in ((mode-1)>>2&1,(mode-1)>>1&1,(mode-1)&1): o.bit(b)
    o.buf.append(d[0]); i=1
    while i<n:
        if pm[i]==0:
            o.bit(0); o.buf.append(d[i]); i+=1
        elif pm[i]==1:
            o.bit(1); o.var(pl[i]-1); j=cpos[0][i]-1; assert j<=127; o.buf.append(j); i+=pl[i]
        else:
            o.bit(1); o.var(pl[i]-1); j=cpos[mode][i]-1; assert j>=128
            o.buf.append(128|(j&127)); j-=128
            for sh in (12,11,10,9,8,7)[6-mode if mode>=2 else 6:] if mode>=2 else ():
                o.bit(j&(1<<sh))
            i+=pl[i]
    for _ in range(34): o.bit(1)
    return o.done(),mode
def decompress(data):
    src=0; cur=0; cnt=0
    def bit():
        nonlocal src,cur,cnt
        if cnt==0: cur=data[src]; src+=1; cnt=8
        cnt-=1; return (cur>>cnt)&1
    mode=(bit()<<2|bit()<<1|bit())+1
    out=bytearray([data[src]]); src+=1
    while True:
        if bit()==0: out.append(data[src]); src+=1; continue
        nn=1
        while bit():
            nn=nn*2+bit()
            if nn>=65536: return bytes(out)
        ln=nn+1
        c=data[src]; src+=1
        if c&0x80==0: off=c+1
        else:
            low=c&127; extra=0
            nb=0 if mode==1 else mode
            for _ in range(nb): extra=extra*2+bit()
            off=low+128*(extra+1)+1
        for _ in range(ln): out.append(out[-off])
def job(a):
    f,nchunk=a
    d=open('../../Current/%s.SC5'%f,'rb').read()[7:7+27136]
    rows=212; per=(rows+nchunk-1)//nchunk
    res=[]
    for ci in range(nchunk):
        part=d[ci*per*128:min(rows,(ci+1)*per)*128]
        c,m=compress(part); assert decompress(c)==part
        res.append(len(c))
    return f,nchunk,res
if __name__=='__main__':
    import sys,time
    from multiprocessing import Pool
    nchunk=int(sys.argv[1])
    t=time.time()
    with Pool(8) as p:
        for r in p.imap(job,[(f,nchunk) for f in ['SCREEN51','SCREEN52','SCREEN53','SCREEN54','SHSTARS']]): print(r,sum(r[2]),flush=True)
    print(time.time()-t)
