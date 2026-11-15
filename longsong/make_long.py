# Writes longsong/songs.inc + chords.inc: 4 longer, looping versions of the title tune ("Star Run").
# The original tune (introsong version 1: fast arpeggio in intro/A parts, echo in the B parts) is played once,
# then repeated in another key / mode before a short finale in the original key brings it back to the loop start:
#   1 = repeat a whole tone higher (A minor -> B minor)      2 = repeat a semitone higher (A minor -> B flat minor)
#   3 = repeat in A Lydian colours (C>C#, F>F#, G>G#, D>D#; chords A, B, F#m, E)
#   4 = combination: original, semitone higher, then Lydian a whole tone higher
import os
HERE=os.path.dirname(os.path.abspath(__file__))
N={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def midi(s):
    n=N[s[0]]; i=1
    if s[i]=='#': n+=1; i+=1
    return 12*(int(s[i:])+1)+n
NAMES=['C','C#','D','D#','E','F','F#','G','G#','A','A#','B']
ORIG={'Am':(9,'m'),'G':(7,''),'F':(5,''),'E':(4,'')}
LYD ={'Am':(9,''),'G':(11,''),'F':(6,'m'),'E':(4,'')}
STD={0:1,2:3,4:2,6:3,8:1,10:3,12:2,14:3}
FILL={0:1,2:3,4:2,6:3,8:1,10:3,12:2,13:2,14:2,15:2}
ROLL={0:1,2:3,4:2,6:3,8:2,9:3,10:2,11:3,12:2,13:2,14:2,15:2}
CHORDS=[]          # registry: (rootpc,quality) -> id, in order of first use
def chord_id(c):
    if c not in CHORDS: CHORDS.append(c)
    return CHORDS.index(c)
def pcs(c):
    r,q=c; return [r,(r+(3 if q=='m' else 4))%12,(r+7)%12]
def ascending(c,start,count):
    out=[]; m=start
    while len(out)<count:
        if m%12 in pcs(c): out.append(m)
        m+=1
    return out
class Tune:
    def __init__(self,name): self.name=name; self.bars=[]; self.loop_bar=None
    def bar(self,sect,ch,lead,drums=STD,shift=0,lyd=False):
        c=(LYD if lyd else ORIG)[ch]; c=((c[0]+shift)%12,c[1])
        echo=(sect=='B')                      # B parts: plucked arpeggio + echo; the rest: fast arpeggio
        L=[0]*16; A=[0]*16; B=[0]*16; D=[0]*16
        for r,s in lead:
            m=midi(s)
            if lyd and m%12 in (0,2,5,7): m+=1
            m+=shift
            assert 33<=m<=96,(s,shift); L[r]=m-32
        if not echo: A[0]=0x80+chord_id(c)
        else:
            t=ascending(c,53,3); t.append(t[0]+12)
            for r in range(0,16,2): A[r]=t[(0,1,2,1)[r//2%4]]-32
        root=ascending((c[0],'x'),40,1)[0] if False else next(m for m in range(40,52) if m%12==c[0])
        for r in range(0,16,2): B[r]=root-32+(12 if r%4==2 else 0)
        for r,d in drums.items(): D[r]=d
        self.bars.append([L,A,B,D,echo])
    def out(self,frames=5):
        flat=[x for b in self.bars for x in b[0]]
        for bi,b in enumerate(self.bars):
            if b[4]:
                for r in range(16):
                    j=bi*16+r-3
                    b[1][r]=flat[j] if j>=0 and flat[j] else 0
        o=['%s:'%self.name,'        DB %d'%frames]
        for L,A,B,D,_ in self.bars:
            for r in range(16): o.append('        DB %d,%d,%d,%d'%(L[r],A[r],B[r],D[r]))
        o.append('        DB 0FEH')
        o.append('        DW %s+%d'%(self.name,1+self.loop_bar*64))
        return '\n'.join(o)
def A_sec(t,s,l):
    hook=[(0,'A5'),(4,'A5'),(6,'C6'),(8,'E6'),(12,'D6'),(14,'C6')]
    k=dict(shift=s,lyd=l)
    t.bar('A','Am',hook,**k)
    t.bar('A','G',[(0,'B5'),(4,'B5'),(6,'D6'),(8,'B5'),(12,'G5')],**k)
    t.bar('A','F',[(0,'A5'),(4,'A5'),(6,'C6'),(8,'A5'),(12,'G5'),(14,'F5')],**k)
    t.bar('A','E',[(0,'E5'),(4,'G#5'),(8,'B5'),(12,'D6'),(14,'B5')],**k)
    t.bar('A','Am',hook,**k)
    t.bar('A','G',[(0,'B5'),(4,'B5'),(6,'D6'),(8,'B5'),(12,'G5')],**k)
    t.bar('A','F',[(0,'C6'),(4,'A5'),(6,'F5'),(8,'A5'),(12,'C6')],**k)
    t.bar('A','E',[(0,'B5'),(4,'G#5'),(8,'E5')],FILL,**k)
def B_sec(t,s,l):
    k=dict(shift=s,lyd=l)
    t.bar('B','F',[(0,'C6'),(6,'A5'),(8,'C6'),(12,'D6')],**k)
    t.bar('B','G',[(0,'D6'),(6,'B5'),(8,'D6'),(12,'E6')],**k)
    t.bar('B','Am',[(0,'E6'),(4,'D6'),(6,'C6'),(8,'A5')],**k)
    t.bar('B','E',[(0,'B5'),(4,'G#5'),(8,'B5')],**k)
    t.bar('B','F',[(0,'C6'),(6,'A5'),(8,'C6'),(12,'D6')],**k)
    t.bar('B','G',[(0,'D6'),(6,'B5'),(8,'D6'),(12,'E6')],**k)
    t.bar('B','Am',[(0,'C6'),(2,'E6'),(4,'A6'),(8,'E6')],**k)
    t.bar('B','E',[(0,'B5'),(4,'G#5'),(6,'B5'),(8,'E6')],FILL,**k)
def full(t,s=0,l=False): A_sec(t,s,l); B_sec(t,s,l); A_sec(t,s,l)
def compose(name,passes):
    t=Tune(name)
    t.bar('intro','Am',[],{})
    t.bar('intro','E',[(12,'A6'),(13,'E6'),(14,'C6'),(15,'A5')],{12:2})
    t.loop_bar=len(t.bars)
    for s,l in passes: full(t,s,l)
    def run(ch,ns,drums): t.bar('fin',ch,[(2*k,x) for k,x in enumerate(ns)],drums)
    run('F',['F5','A5','C6','F6','C6','A5','C6','F6'],STD)
    run('G',['G5','B5','D6','G6','D6','B5','D6','G6'],STD)
    t.bar('fin','Am',[(0,'C6'),(2,'E6'),(4,'A6'),(8,'E6'),(10,'A6'),(12,'A6')],ROLL)
    t.bar('fin','E',[(0,'B5'),(2,'G#5'),(4,'E6'),(12,'E5'),(13,'G#5'),(14,'B5'),(15,'D6')],{0:1,4:2,8:1,12:2,13:2,14:2,15:2})
    return t
def main():
    tunes=[compose('LONG1',[(0,False),(2,False)]),
           compose('LONG2',[(0,False),(1,False)]),
           compose('LONG3',[(0,False),(0,True)]),
           compose('LONG4',[(0,False),(1,False),(2,True)])]
    with open(os.path.join(HERE,'songs.inc'),'w') as f:
        f.write('; generated by make_long.py\n')
        for t in tunes: f.write(t.out()+'\n')
        f.write('SONGTAB: DW LONG1,LONG2,LONG3,LONG4\n')
    with open(os.path.join(HERE,'chords.inc'),'w') as f:
        f.write('CHORDS:\n')
        for c in CHORDS:
            f.write('        DB %s ; %s%s\n'%(','.join(str(m-32) for m in ascending(c,65,3)),NAMES[c[0]],c[1]))
    for t in tunes:
        print(t.name,len(t.bars),'bars; loop pass %.1f s at 50 Hz'%((len(t.bars)-t.loop_bar)*16*5/50),'bytes',len(t.bars)*64)
    print(len(CHORDS),'chords')

def game_tune(winchords):
    """Version 2 as the title tune of the game. The chord ids continue the table of winsong/chords.inc (the win tune
    uses that table); returns (tune text labelled TITLE, extra chord lines to append to that table)."""
    del CHORDS[:]
    known=[]
    for l in winchords.splitlines():
        if ';' in l:
            n=l.split(';')[1].strip(); q='m' if n.endswith('m') else ''
            r=NAMES.index(n[:-1] if q else n); known.append((r,q)); CHORDS.append((r,q))
    t=compose('TITLE',[(0,False),(1,False)])
    extra=''.join('        DB %s ; %s%s\n'%(','.join(str(m-32) for m in ascending(c,65,3)),NAMES[c[0]],c[1]) for c in CHORDS[len(known):])
    return t.out(),extra

if __name__=='__main__': main()
