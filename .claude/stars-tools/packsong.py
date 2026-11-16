# Packs a tune (text of "DB a,b,c,d" rows) for the player of make_song.py.
#  * a row = 1 mask byte (bit n = column n is not 0) + the columns that are not 0
#  * bars (K rows) that occur more than once become patterns: token $FC + address calls it, $FB returns
#  * $FE addr = jump (loop), $FD = end (as before)
import re
def num(s):
    s=s.strip()
    return int(s[:-1],16) if s.upper().endswith('H') else int(s)
def parse(text,label):
    """-> speed, rows [(a,b,c,d)], loop_row or None, ends (True when $FD)"""
    speed=None; rows=[]; loop=None; end=False
    lines=[l.split(';')[0].strip() for l in text.splitlines()]
    i=0
    while i<len(lines):
        l=lines[i]; i+=1
        m=re.match(r'DB\s+(.*)$',l)
        if not m: continue
        v=[num(x) for x in m.group(1).split(',')]
        if speed is None and len(v)==1: speed=v[0]; continue
        if len(v)==4: rows.append(tuple(v)); continue
        if v==[0xFE]:
            d=lines[i]; i+=1
            m2=re.match(r'DW\s+%s\+(\d+)'%label,d); assert m2,d
            off=int(m2.group(1)); assert (off-1)%4==0
            loop=(off-1)//4; continue
        if v==[0xFD]: end=True; continue
        raise ValueError(l)
    return speed,rows,loop,end
def pack_row(r):
    m=0; out=[]
    for i,v in enumerate(r):
        if v: m|=1<<i; out.append(v)
    return [m]+out
def build(text,label):
    speed,rows,loop,end=parse(text,label)
    best=None
    for K in (1,2,3,4,5,6,8,10,12,16,20,24,32):
        if loop is not None and loop%K: continue
        blocks=[tuple(rows[i:i+K]) for i in range(0,len(rows),K)]
        pk={b:[x for r in b for x in pack_row(r)] for b in set(blocks)}
        cnt={}
        for b in blocks: cnt[b]=cnt.get(b,0)+1
        pat=[b for b in pk if cnt[b]>1 and len(pk[b])+1+3*cnt[b]<len(pk[b])*cnt[b]]
        size=1+sum(3*cnt[b] if b in pat else len(pk[b]) for b in blocks)+sum(len(pk[b])+1 for b in pat)+(3 if loop is not None else 1)
        if best is None or size<best[0]: best=(size,K,blocks,pk,pat)
    size,K,blocks,pk,pat=best
    pid={b:i for i,b in enumerate(sorted(pat,key=lambda b:min(i for i,x in enumerate(blocks) if x==b)))}
    L=[label+':','        DB %d'%speed]
    for bi,b in enumerate(blocks):
        if loop is not None and bi*K==loop: L.append('%s_LOOP:'%label)
        if b in pid: L.append('        DB 0FCH'); L.append('        DW %s_P%d'%(label,pid[b]))
        else:
            for k in range(0,len(pk[b]),16): L.append('        DB '+','.join(str(x) for x in pk[b][k:k+16]))
    if loop is not None: L.append('        DB 0FEH'); L.append('        DW %s_LOOP'%label)
    else: L.append('        DB 0FDH')
    for b,i in pid.items():
        L.append('%s_P%d:'%(label,i))
        for k in range(0,len(pk[b]),16): L.append('        DB '+','.join(str(x) for x in pk[b][k:k+16]))
        L.append('        DB 0FBH')
    return '\n'.join(L)+'\n',size,K,len(pat)
def unpack(stream_rows_text):
    raise NotImplementedError
