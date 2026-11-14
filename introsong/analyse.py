import os
exp={1:44.8,2:44.8,3:44.8,4:35.8}
for i in range(1,5):
    rows=[l.split() for l in open('psg%d.log'%i)]
    t=[float(r[0]) for r in rows]
    vol=[(int(r[5]),int(r[6]),int(r[7])) for r in rows]
    # lead (channel A) note change sequence with times
    ch=[]; last=None
    for k,r in enumerate(rows):
        if int(r[5])==0: continue
        if r[1]!=last: ch.append((t[k],r[1])); last=r[1]
    seq=[p for _,p in ch]
    # find the repeat length: the 60 changes starting at t>=10 s must reappear later
    k0=next(k for k,(tt,_) in enumerate(ch) if tt>=10)
    pat=seq[k0:k0+60]
    rep=[k for k in range(k0+40,len(seq)-60) if seq[k:k+60]==pat]
    P=None
    if rep: P=ch[rep[0]][0]-ch[k0][0]
    # fast arpeggio: channel B changes per second while sounding
    B=[(r[2],int(r[6])) for r in rows]
    chg=[k for k in range(1,len(B)) if B[k][0]!=B[k-1][0] and B[k][1]>0]
    best=max(sum(1 for k in chg if s<=t[k]<s+1) for s in range(0,int(t[-1])))
    still=max(max(v) for v in vol[-300:])
    print('tune %d: log %.0f s | loop repeats after %s s (expected %.1f) | arp B up to %d changes/s | still sounding at the end: %s'%(i,t[-1],('%.1f'%P) if P else 'NOT FOUND',exp[i],best,'yes' if still>0 else 'no'))
