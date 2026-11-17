# Minimal Z80 interpreter for the ZX0 decoder only (the opcodes the unpacker uses): runs the assembled decoder from
# src/code.bin on a packed chunk, compares with the raw data, and counts T-states (documented timings, no MSX wait states).
import sys,os,re,pickle
HERE=os.path.dirname(os.path.abspath(__file__))
ROOT=os.path.abspath(os.path.join(HERE,'..','..'))
sym={}
for l in open(os.path.join(ROOT,'src','main.sym')):
    m=re.match(r'(\S+): EQU 0x([0-9A-Fa-f]+)',l)
    if m: sym[m.group(1)]=int(m.group(2),16)
code=open(os.path.join(ROOT,'src','code.bin'),'rb').read()

class CPU:
    def __init__(s,packed):
        s.m=bytearray(65536); s.m[0x4000:0x8000]=code
        s.pk=0x8000; s.m[0x8000:0x8000+len(packed)]=packed
        s.a=s.b=s.c=s.h=s.l=s.d=s.e=0; s.fc=0; s.fz=0; s.sp=0xF000; s.t=0
        s.a2=s.c2=s.z2=0
        s.iy=sym['ZX_L1']; s.tracing=False; s.prof=None; s.lastpc=None
        s.m[sym['UP_IYV']]=s.iy&255; s.m[sym['UP_IYV']+1]=s.iy>>8
    @property
    def bc(s): return s.b<<8|s.c
    @bc.setter
    def bc(s,v): v&=0xFFFF; s.b=v>>8; s.c=v&255
    @property
    def de(s): return s.d<<8|s.e
    @de.setter
    def de(s,v): v&=0xFFFF; s.d=v>>8; s.e=v&255
    @property
    def hlp(s): return s.h<<8|s.l
    @hlp.setter
    def hlp(s,v): v&=0xFFFF; s.h=v>>8; s.l=v&255
    def rb(s,a): return s.m[a&0xFFFF]
    def wb(s,a,v): s.m[a&0xFFFF]=v&255
    def rw(s,a): return s.rb(a)|s.rb(a+1)<<8
    def ww(s,a,v): s.wb(a,v); s.wb(a+1,v>>8)
    def run(s,entry,maxsteps=20000000):
        s.hlp=s.pk; s.de=0xC800
        pc=entry; ret=0xFFFE; s.sp-=2; s.ww(s.sp,ret)
        n=0; m=s.m; s.trace=[]
        while pc!=ret:
            n+=1
            if n>maxsteps: raise Exception('runaway pc=%04X'%pc)
            op=m[pc]
            if s.tracing: s.trace.append((pc,s.de,s.hlp,s.bc,s.a,s.fc))
            if s.prof is not None:
                if s.lastpc is not None: s.prof[s.lastkey]=s.prof.get(s.lastkey,0)+s.t-s.lastt
                s.lastkey=('ED %02X'%m[pc+1]) if op in (0xED,0xCB,0xFD) else '%02X'%op; s.lastt=s.t; s.lastpc=pc
            nn=m[(pc+1)&0xFFFF]|m[(pc+2)&0xFFFF]<<8
            if op==0xED:
                o2=m[pc+1]
                if o2==0xA0:
                    s.wb(s.de,s.rb(s.hlp)); s.hlp+=1; s.de+=1; s.bc-=1; pc+=2; s.t+=16
                elif o2==0xB0:
                    while True:
                        s.wb(s.de,s.rb(s.hlp)); s.hlp+=1; s.de+=1; s.bc-=1
                        if s.bc==0: s.t+=16; break
                        s.t+=21
                    pc+=2
                elif o2==0x43: s.ww(m[pc+2]|m[pc+3]<<8,s.bc); pc+=4; s.t+=20
                elif o2==0x44:
                    s.fc=1 if s.a else 0; s.a=(-s.a)&255; s.fz=1 if s.a==0 else 0; pc+=2; s.t+=8
                else: raise Exception('ED %02X at %04X'%(o2,pc))
            elif op==0xFD:
                o2=m[pc+1]
                if o2==0x2A: s.iy=s.rw(m[pc+2]|m[pc+3]<<8); pc+=4; s.t+=20
                elif o2==0xE9: pc=s.iy; s.t+=8
                else: raise Exception('FD %02X at %04X'%(o2,pc))
            elif op==0x01: s.bc=nn; pc+=3; s.t+=10
            elif op==0x3E: s.a=m[pc+1]; pc+=2; s.t+=7
            elif op==0x06: s.b=m[pc+1]; pc+=2; s.t+=7
            elif op==0x87:
                r=s.a*2; s.fc=r>>8; s.a=r&255; s.fz=1 if s.a==0 else 0; pc+=1; s.t+=4
            elif op in (0x20,0x28,0x30,0x38,0x18):
                cond={0x20:not s.fz,0x28:bool(s.fz),0x30:not s.fc,0x38:bool(s.fc),0x18:True}[op]
                d=m[pc+1]; d-=256 if d>127 else 0
                if cond: pc=pc+2+d; s.t+=12
                else: pc+=2; s.t+=7
            elif op in (0xC3,0xD2,0xDA,0xCA):
                cond={0xC3:True,0xD2:not s.fc,0xDA:bool(s.fc),0xCA:bool(s.fz)}[op]
                pc=nn if cond else pc+3; s.t+=10
            elif op==0x7E: s.a=s.rb(s.hlp); pc+=1; s.t+=7
            elif op==0x23: s.hlp+=1; pc+=1; s.t+=6
            elif op==0x03: s.bc+=1; pc+=1; s.t+=6
            elif op==0x17:
                c=s.fc; s.fc=s.a>>7; s.a=((s.a<<1)|c)&255; pc+=1; s.t+=4
            elif op==0x2A: s.hlp=s.rw(nn); pc+=3; s.t+=16
            elif op==0x19: r=s.hlp+s.de; s.fc=r>>16; s.hlp=r; pc+=1; s.t+=11
            elif op==0xE5: s.sp-=2; s.ww(s.sp,s.hlp); pc+=1; s.t+=11
            elif op==0xE1: s.hlp=s.rw(s.sp); s.sp+=2; pc+=1; s.t+=10
            elif op==0x60: s.h=s.b; pc+=1; s.t+=4
            elif op==0x69: s.l=s.c; pc+=1; s.t+=4
            elif op==0x47: s.b=s.a; pc+=1; s.t+=4
            elif op==0x4E: s.c=s.rb(s.hlp); pc+=1; s.t+=7
            elif op==0x37: s.fc=1; pc+=1; s.t+=4
            elif op==0x3F: s.fc^=1; pc+=1; s.t+=4
            elif op==0xB7: s.fc=0; s.fz=1 if s.a==0 else 0; pc+=1; s.t+=4
            elif op==0xAF: s.a=0; s.fc=0; s.fz=1; pc+=1; s.t+=4
            elif op==0x91:
                r=s.a-s.c; s.fc=1 if r<0 else 0; s.a=r&255; s.fz=1 if s.a==0 else 0; pc+=1; s.t+=4
            elif op==0x08:
                s.a,s.a2=s.a2,s.a; s.fc,s.c2=s.c2,s.fc; s.fz,s.z2=s.z2,s.fz; pc+=1; s.t+=4
            elif op==0xCB:
                o2=m[pc+1]
                if o2==0x19: c=s.fc; s.fc=s.c&1; s.c=((s.c>>1)|(c<<7))&255; s.fz=1 if s.c==0 else 0
                elif o2==0x18: c=s.fc; s.fc=s.b&1; s.b=((s.b>>1)|(c<<7))&255; s.fz=1 if s.b==0 else 0
                elif o2==0x11: c=s.fc; s.fc=s.c>>7; s.c=((s.c<<1)|c)&255; s.fz=1 if s.c==0 else 0
                elif o2==0x10: c=s.fc; s.fc=s.b>>7; s.b=((s.b<<1)|c)&255; s.fz=1 if s.b==0 else 0
                else: raise Exception('CB %02X at %04X'%(o2,pc))
                pc+=2; s.t+=8
            elif op==0xCD: s.sp-=2; s.ww(s.sp,pc+3); pc=nn; s.t+=17
            elif op==0xC9: pc=s.rw(s.sp); s.sp+=2; s.t+=10
            elif op==0xD8:
                if s.fc: pc=s.rw(s.sp); s.sp+=2; s.t+=11
                else: pc+=1; s.t+=5
            elif op==0xC8:
                if s.fz: pc=s.rw(s.sp); s.sp+=2; s.t+=11
                else: pc+=1; s.t+=5
            else: raise Exception('opcode %02X at %04X'%(op,pc))
        return s.t

if __name__=='__main__':
    sys.path.insert(0,HERE)
    import gen_assets as g
    d=pickle.load(open(os.path.join(HERE,'chunks_zx0.pkl'),'rb'))
    k=0; tt=0; bad=0
    only=int(sys.argv[1]) if len(sys.argv)>1 else None
    for f in g.IMGS:
        r,cc,b=g.SPEC[f]; src=g.src_bytes(f)
        for ci in range(g.nchunks(f)):
            raw=src[ci*cc*128:min(r,(ci+1)*cc)*128]
            if only is None or only==k:
                c=CPU(d[k])
                try:
                    t=c.run(sym['UNPACK'])
                    got=bytes(c.m[0xC800:0xC800+len(raw)])
                    ok=got==raw and c.de==0xC800+len(raw)
                    first=next((i for i in range(len(raw)) if got[i]!=raw[i]),-1) if not ok else -1
                except Exception as e:
                    t=0; ok=False; first=str(e)
                tt+=t
                print('%-9s chunk %d  %s  %7d T  (%.1f ms) %s'%(f,ci,'OK ' if ok else 'BAD',t,t/3579.545,first if not ok else ''),flush=True)
                if not ok: bad+=1
            k+=1
    print('total %d T = %.0f ms at 3.58 MHz; bad chunks %d'%(tt,tt/3579.545,bad))
