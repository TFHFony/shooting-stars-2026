# Writes introsong/songs.inc: 4 looping versions of the title tune ("Star Run") with a fast arpeggio.
# The notes, hook, bass and drums are the original ones from starsong/make.py; the versions differ in where the
# plucked arpeggio / echo of the original is replaced by the fast arpeggio (a chord that cycles through its 3
# notes on every frame, see .claude/stars-tools/make_song.py).
import os,re
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..'))
N={'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'B':11}
def midi(s):
    n=N[s[0]]; i=1
    if s[i]=='#': n+=1; i+=1
    return 12*(int(s[i:])+1)+n
def nn(s): return midi(s)-32
# chord ids of the fast arpeggio come from winsong/chords.inc (same order as the game)
ids=[l.split(';')[1].strip() for l in open(os.path.join(ROOT,'winsong','chords.inc')) if ';' in l]
# original chords: root (bass), plucked arpeggio notes
CH={'Am':(45,[57,60,64,69]),'G':(43,[55,59,62,67]),'F':(41,[53,57,60,65]),'E':(40,[56,59,64,68])}
STD={0:1,2:3,4:2,6:3,8:1,10:3,12:2,14:3}
FILL={0:1,2:3,4:2,6:3,8:1,10:3,12:2,13:2,14:2,15:2}
ROLL={0:1,2:3,4:2,6:3,8:2,9:3,10:2,11:3,12:2,13:2,14:2,15:2}
class Tune:
    def __init__(self,name,frames,policy):
        self.name=name; self.frames=frames; self.policy=policy; self.bars=[]; self.loop_bar=None
    def bar(self,sect,idx,ch,lead,drums=STD,echo=False):
        """sect: 'intro','A','B','fin'; idx: bar number inside the section."""
        mode=self.policy(sect,idx)            # 'pluck', 'fast' or 'echo'
        if echo and mode!='fast': mode='echo'
        L=[0]*16; A=[0]*16; B=[0]*16; D=[0]*16
        root,tones=CH[ch]
        for r,s in lead: L[r]=nn(s)
        if mode=='fast': A[0]=0x80+ids.index(ch)
        elif mode in ('pluck','echo'):
            for r in range(0,16,2): A[r]=tones[(0,1,2,1)[r//2%4]]-32
        for r,d in drums.items(): D[r]=d
        for r in range(0,16,2): B[r]=root-32+(12 if r%4==2 else 0)
        self.bars.append([L,A,B,D,mode=='echo'])
    def out(self):
        # echo: the arp channel repeats the lead 3 rows later (as in the original B section)
        flat=[x for b in self.bars for x in b[0]]
        for bi,b in enumerate(self.bars):
            if b[4]:
                for r in range(16):
                    j=bi*16+r-3
                    b[1][r]=flat[j] if j>=0 and flat[j] else 0
        o=['%s:'%self.name,'        DB %d'%self.frames]
        for L,A,B,D,_ in self.bars:
            for r in range(16): o.append('        DB %d,%d,%d,%d'%(L[r],A[r],B[r],D[r]))
        o.append('        DB 0FEH')
        o.append('        DW %s+%d'%(self.name,1+self.loop_bar*64))
        return '\n'.join(o)

def compose(t):
    t.bar('intro',0,'Am',[],{})
    t.bar('intro',1,'E',[(12,'A6'),(13,'E6'),(14,'C6'),(15,'A5')],{12:2})
    t.loop_bar=len(t.bars)
    def A_sec():
        hook=[(0,'A5'),(4,'A5'),(6,'C6'),(8,'E6'),(12,'D6'),(14,'C6')]
        t.bar('A',0,'Am',hook)
        t.bar('A',1,'G',[(0,'B5'),(4,'B5'),(6,'D6'),(8,'B5'),(12,'G5')])
        t.bar('A',2,'F',[(0,'A5'),(4,'A5'),(6,'C6'),(8,'A5'),(12,'G5'),(14,'F5')])
        t.bar('A',3,'E',[(0,'E5'),(4,'G#5'),(8,'B5'),(12,'D6'),(14,'B5')])
        t.bar('A',4,'Am',hook)
        t.bar('A',5,'G',[(0,'B5'),(4,'B5'),(6,'D6'),(8,'B5'),(12,'G5')])
        t.bar('A',6,'F',[(0,'C6'),(4,'A5'),(6,'F5'),(8,'A5'),(12,'C6')])
        t.bar('A',7,'E',[(0,'B5'),(4,'G#5'),(8,'E5')],FILL)
    def B_sec():
        t.bar('B',0,'F',[(0,'C6'),(6,'A5'),(8,'C6'),(12,'D6')],echo=True)
        t.bar('B',1,'G',[(0,'D6'),(6,'B5'),(8,'D6'),(12,'E6')],echo=True)
        t.bar('B',2,'Am',[(0,'E6'),(4,'D6'),(6,'C6'),(8,'A5')],echo=True)
        t.bar('B',3,'E',[(0,'B5'),(4,'G#5'),(8,'B5')],echo=True)
        t.bar('B',4,'F',[(0,'C6'),(6,'A5'),(8,'C6'),(12,'D6')],echo=True)
        t.bar('B',5,'G',[(0,'D6'),(6,'B5'),(8,'D6'),(12,'E6')],echo=True)
        t.bar('B',6,'Am',[(0,'C6'),(2,'E6'),(4,'A6'),(8,'E6')],echo=True)
        t.bar('B',7,'E',[(0,'B5'),(4,'G#5'),(6,'B5'),(8,'E6')],FILL,echo=True)
    A_sec(); B_sec(); A_sec()
    def run(i,ch,ns,drums): t.bar('fin',i,ch,[(2*k,s) for k,s in enumerate(ns)],drums)
    run(0,'F',['F5','A5','C6','F6','C6','A5','C6','F6'],STD)
    run(1,'G',['G5','B5','D6','G6','D6','B5','D6','G6'],STD)
    t.bar('fin',2,'Am',[(0,'C6'),(2,'E6'),(4,'A6'),(8,'E6'),(10,'A6'),(12,'A6')],ROLL)
    t.bar('fin',3,'E',[(0,'B5'),(2,'G#5'),(4,'E6'),(12,'E5'),(13,'G#5'),(14,'B5'),(15,'D6')],
          {0:1,4:2,8:1,12:2,13:2,14:2,15:2})
    return t

# version 1: fast arpeggio in the intro and the A sections (the B sections keep the original echo)
def pol1(sect,idx): return 'pluck' if sect=='B' else 'fast'
# version 2: plucks like the original, but the B section gets the fast arpeggio instead of the echo, and the finale too
def pol2(sect,idx): return 'fast' if sect in ('B','fin') else 'pluck'
# version 3: call and response -- plucked/echoed bars alternate with fast-arpeggio bars
def pol3(sect,idx): return 'fast' if idx%2==1 else 'pluck'
# version 4: faster tempo (4 frames per row), fast arpeggio everywhere
def pol4(sect,idx): return 'fast'

tunes=[compose(Tune('INTRO1',5,pol1)),compose(Tune('INTRO2',5,pol2)),compose(Tune('INTRO3',5,pol3)),compose(Tune('INTRO4',4,pol4))]
with open(os.path.join(HERE,'songs.inc'),'w') as f:
    f.write('; generated by make_intro.py\n')
    for t in tunes: f.write(t.out()+'\n')
    f.write('SONGTAB: DW INTRO1,INTRO2,INTRO3,INTRO4\n')
for t in tunes:
    rows=len(t.bars)*16
    print(t.name,len(t.bars),'bars,',t.frames,'frames/row; one pass of the loop %.1f s at 50 Hz'%((rows-t.loop_bar*16)*t.frames/50),', fast-arp bars:',sum(1 for b in t.bars if b[1][0]>=128))
