import sys
for i in range(1,5):
    rows=[l.split() for l in open('psg%d.log'%i)]
    t=[float(r[0]) for r in rows]
    vol=[(int(r[5]),int(r[6]),int(r[7])) for r in rows]
    act=[k for k,v in enumerate(vol) if max(v)>0]
    start=t[act[0]]; end=t[act[-1]]
    B=[(r[2],int(r[6])) for r in rows]
    chg=[k for k in range(1,len(B)) if B[k][0]!=B[k-1][0] and B[k][1]>0]
    per=set(r[2] for r in rows if int(r[6])>0)
    best=max(sum(1 for k in chg if s<=t[k]<s+1) for s in range(0,int(t[-1])))
    tail=vol[act[-1]+1:]
    print('song',i,': plays %.1f s'%(end-start),'| arp B: %d distinct periods, up to %d changes/s'%(len(per),best),'| max volume after end:',max(max(v) for v in tail) if tail else 'n/a')
