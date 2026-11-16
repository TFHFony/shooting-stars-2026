# decodes the packed tunes the way the player does and compares them with the original rows
import sys,re
sys.path.insert(0,'.')
import make_song as m, packsong as p
def assemble(text):
    labels={}; out=[]; fix=[]
    for l in text.splitlines():
        l=l.split(';')[0].strip()
        if not l: continue
        mm=re.match(r'(\w+):$',l)
        if mm: labels[mm.group(1)]=len(out); continue
        mm=re.match(r'DB\s+(.*)$',l)
        if mm:
            for x in mm.group(1).split(','): out.append(p.num(x))
            continue
        mm=re.match(r'DW\s+(\w+)$',l)
        if mm: fix.append((len(out),mm.group(1))); out+= [0,0]; continue
        raise ValueError(l)
    for pos,lab in fix: out[pos]=labels[lab]&255; out[pos+1]=labels[lab]>>8
    return out
def decode(b,maxrows=100000):
    sp=b[0]; pc=1; ret=None; rows=[]
    while len(rows)<maxrows:
        t=b[pc]
        if t==0xFD: return sp,rows,None
        if t==0xFE:
            tgt=b[pc+1]|(b[pc+2]<<8)
            return sp,rows,tgt   # loop target (byte offset)
        if t==0xFC: ret=pc+3; pc=b[pc+1]|(b[pc+2]<<8); continue
        if t==0xFB: pc=ret; continue
        pc+=1; r=[]
        for k in range(4):
            if t&(1<<k): r.append(b[pc]); pc+=1
            else: r.append(0)
        rows.append(tuple(r))
    return sp,rows,None
for name,text,label in (('title',m.long_title()[0],'TITLE'),('win',m.win_tune(2),'WIN')):
    sp0,rows0,loop0,end0=p.parse(text,label)
    packed,size,K,np=p.build(text,label)
    b=assemble(packed)
    sp,rows,tgt=decode(b)
    assert sp==sp0 and rows==rows0,name
    if loop0 is not None:
        # the loop target must be the token that starts row loop0: decode up to it and count rows consumed
        # count rows decoded when pc reaches tgt
        pc=1; ret=None; n=0
        while pc!=tgt:
            t=b[pc]
            if t==0xFC: ret=pc+3; pc=b[pc+1]|(b[pc+2]<<8); continue
            if t==0xFB: pc=ret; continue
            pc+=1+bin(t).count('1'); n+=1
        assert n==loop0,(n,loop0)
    print(name,'OK',len(rows),'rows',size,'bytes')
