# Generates src/unpack_mega.inc: the unrolled ZX0 decoder (bitstream = standard ZX0 v2, unchanged).
# Idea: every Elias-gamma code is read with a decision tree (one ADD A,A + a branch per bit, the "buffer empty" test
# only on the 1-branch, the refill code sits out of line), the lengths up to VMAX are leaves with the right number of
# LDI instructions in line, bigger values go through a loop (GAM).
# usage: python gen_unpack.py [VMAX_L VMAX_R VMAX_N VMAX_M]   (defaults below)
import sys,os
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
V=[int(x) for x in sys.argv[1:5]] if len(sys.argv)>=5 else [2,3,7,3]
VL,VR,VN,VM=V
INLINE_L1=True      # copy of the "after literals" selector at the end of the one-literal leaf
INLINE_M=(2,)       # N lengths whose leaf ends with a copy of the "after a match" selector
INLINE_RM=(1,)      # same for R lengths

_id=[0]
def uid(p='ZM'):
    _id[0]+=1; return '%s%d'%(p,_id[0])
def size(lines): return sum(s for _,s in lines)
def L(t,s): return [(t,s)]
def j(op,lab,cond=None,near=None):
    # JR/JP; near=None -> JP (always safe), True -> JR
    if cond is None:
        return L('        %s      %s'%('JR' if near else 'JP',lab),2 if near else 3)
    return L('        %s      %s,%s'%('JR' if near else 'JP',cond,lab),2 if near else 3)
def label(n): return [(n+':',0)]
def stub(rf,zl,ol):
    # refill: the carry after RLA is the new bit (the Z flag is stale here): 0 -> zero branch, 1 -> one branch
    return (label(rf)+L('        LD      A,(HL)',1)+L('        INC     HL',1)+L('        RLA',1)+
            L('        JP      NC,%s'%zl,3)+L('        JP      %s'%ol,3))

# ---- node: read a bit, 0 -> zero branch, 1 -> one branch (falls through), refill out of line
def node(one,zero):
    lab=uid(); rf=lab+'r'; z=lab+'z'; o=lab+'o'
    d=3+size(one)+8               # distance of the JR NC to the zero branch
    out=label(lab)+L('        ADD     A,A',1)
    out+=L('        JR      NC,%s'%z,2) if d<=125 else L('        JP      NC,%s'%z,3)
    far=size(one)>110
    out+=L('        JP      Z,%s'%rf,3) if far else L('        JR      Z,%s'%rf,2)
    out+=label(o)+one
    out+=stub(rf,z,o)
    out+=label(z)+zero
    return out

# ---- the gamma tree: F(p) reads the stop flag, D(p) the data bit
def F(p,vmax,leaf,generic,pfx):
    one=label('%s_L%d'%(pfx,p))+leaf(p)
    zero=D(p,vmax,leaf,generic,pfx) if 2*p<=vmax else generic(p,True)
    return node(one,zero)
def D(p,vmax,leaf,generic,pfx):
    lab=uid()
    # stored bit 1 (fall through) -> value bit 0 -> 2p ; stored bit 0 (jump) -> value bit 1 -> 2p+1
    l1=label('%s_D%d'%(pfx,p)) if False else []
    n=node(F(2*p,vmax,leaf,generic,pfx) if 2*p<=vmax else generic(2*p,False),
           F(2*p+1,vmax,leaf,generic,pfx) if 2*p+1<=vmax else generic(2*p+1,False))
    return label('%s_D%d'%(pfx,p))+n

def ldis(n): return L('        LDI',2)*n
# ---- selectors
def sel_m_inline():     # after a match: 0 -> literals, 1 -> new offset
    lab=uid(); rf=lab+'r'
    return (L('        ADD     A,A',1)+L('        JP      NC,ZM_LIT',3)+L('        JR      Z,%s'%rf,2)+
            L('        JP      ZM_NEW',3)+stub(rf,'ZM_LIT','ZM_NEW'))
def sel_l_inline():     # after literals: 1 -> new offset, 0 -> repeat offset
    lab=uid(); rf=lab+'r'
    return (L('        ADD     A,A',1)+L('        JP      NC,ZM_REP',3)+L('        JR      Z,%s'%rf,2)+
            L('        JP      ZM_NEW',3)+stub(rf,'ZM_REP','ZM_NEW'))

# ---- fields
def leaf_L(p):
    r=ldis(p)
    if p==1 and INLINE_L1: return r+sel_l_inline()
    return r+j('JP','ZM_SELL')
def gen_L(p,fl): return L('        LD      BC,%d'%p,3)+L('        CALL    %s'%('ZM_GAM' if fl else 'ZM_GAMF'),3)+L('        LDIR',2)+j('JP','ZM_SELL')

def end_m(n,inl): return sel_m_inline() if n in inl else j('JP','ZM_SELM')
def leaf_R(p):
    return (L('        PUSH    HL',1)+L('        LD      HL,(UP_OFF)',3)+L('        ADD     HL,DE',1)+ldis(p)+L('        POP     HL',1)+end_m(p,INLINE_RM))
def gen_R(p,fl):
    return (L('        LD      BC,%d'%p,3)+L('        CALL    %s'%('ZM_GAM' if fl else 'ZM_GAMF'),3)+L('        PUSH    HL',1)+L('        LD      HL,(UP_OFF)',3)+
            L('        ADD     HL,DE',1)+L('        LDIR',2)+L('        POP     HL',1)+j('JP','ZM_SELM'))
def leaf_N(p):          # length n = p+1, BC = -offset
    n=p+1
    return (L('        PUSH    HL',1)+L('        LD      (UP_OFF),BC',4)+L('        LD      H,B',1)+L('        LD      L,C',1)+
            L('        ADD     HL,DE',1)+ldis(n)+L('        POP     HL',1)+end_m(n,INLINE_M))
def gen_N(p,fl):
    return (L('        LD      (UP_OFF),BC',4)+L('        LD      BC,%d'%p,3)+L('        CALL    %s'%('ZM_GAM' if fl else 'ZM_GAMF'),3)+L('        INC     BC',1)+
            L('        PUSH    HL',1)+L('        LD      HL,(UP_OFF)',3)+L('        ADD     HL,DE',1)+L('        LDIR',2)+
            L('        POP     HL',1)+j('JP','ZM_SELM'))
def after_lsb(): return L('        RR      C',2)+j('JP','ZM_NL_1','C')+j('JP','ZMN_D1')
def leaf_M(m):          # offset MSB m (1..): B = -m>>1 (arithmetic), the carry in = bit 0 of m
    hi=((-m)&0xFF); hi=(hi>>1)|(hi&0x80)
    r=L('        LD      B,%d'%hi,2)+L('        LD      C,(HL)',1)+L('        INC     HL',1)
    r+=L('        SCF' if m&1 else '        OR      A',1)
    return r+after_lsb()
def gen_M(p,fl):       # BC = m; the bit buffer A is kept in AF' while -m is computed (carry = 1 = the stop flag)
    return (L('        LD      BC,%d'%p,3)+L('        CALL    %s'%('ZM_GAM' if fl else 'ZM_GAMF'),3)+L("        EX      AF,AF'",1)+L('        XOR     A',1)+
            L('        SUB     C',1)+L('        RET     Z                       ; end marker',1)+L('        LD      B,A',1)+L("        EX      AF,AF'",1)+
            L('        LD      C,(HL)',1)+L('        INC     HL',1)+L('        RR      B',2)+after_lsb())

lines=[]
def add(x): lines.extend(x)
add(L('; generated by .claude/stars-tools/gen_unpack.py (VMAX L/R/N/M = %d/%d/%d/%d) -- do not edit'%(VL,VR,VN,VM),0))
add(label('UNPACK'))
add(L('        LD      IY,(UP_IYV)',4))
add(L('        LD      BC,$FFFF',3)); add(L('        LD      (UP_OFF),BC',4))
add(L('        LD      A,$80                   ; bit buffer: only the sentinel',2))
add(label('ZM_LIT')+L('        JP      (IY)                    ; ZX_L1, or ZX_POLL while the tune plays',2))
add(label('ZX_L1'))
add(F(1,VL,leaf_L,gen_L,'ZML'))
# after literals
add(label('ZM_SELL'))
add(sel_l_inline())
# repeat offset
add(label('ZM_REP'))
add(F(1,VR,leaf_R,gen_R,'ZMR'))
# after a match
rf='ZM_SMR'
add(stub(rf,'ZM_LIT','ZM_NEW'))
add(label('ZM_SELM')+L('        ADD     A,A',1)+L('        JP      NC,ZM_LIT',3)+L('        JR      Z,%s'%rf,2))
# new offset: the MSB of the offset
add(label('ZM_NEW'))
add(F(1,VM,leaf_M,gen_M,'ZMM'))
# the length after a new offset: the first bit (stop flag) came from the offset LSB
add(label('ZM_NL_1')+leaf_N(1))
nd=D(1,VN,leaf_N,gen_N,'ZMN')
# D(1) label is ZMN_D1; alias
add(nd)
# generic gamma loop: BC = value so far; ZM_GAM: the 0 flag has just been read, ZM_GAMF: the flag is still to be read; returns BC = value
add(label('ZM_GAMF')+L('        ADD     A,A',1)+L('        JR      Z,ZM_GRF',2)+label('ZM_GFC')+L('        RET     C',1))
add(label('ZM_GAM')+L('        ADD     A,A',1)+L('        JR      Z,ZM_GRD',2)+label('ZM_GDC')+L('        CCF',1)+L('        RL      C',2)+L('        RL      B',2)+L('        JR      ZM_GAMF',2))
add(label('ZM_GRF')+L('        LD      A,(HL)',1)+L('        INC     HL',1)+L('        RLA',1)+L('        JR      ZM_GFC',2))
add(label('ZM_GRD')+L('        LD      A,(HL)',1)+L('        INC     HL',1)+L('        RLA',1)+L('        JR      ZM_GDC',2))
add(L('ZM_END:',0))
txt='\n'.join(t for t,_ in lines)+'\n'
tot=size(lines)
open(os.path.join(ROOT,'src','unpack_mega.inc'),'w',newline='').write(txt.replace('\n','\r\n'))
print('bytes (estimated)',tot)
