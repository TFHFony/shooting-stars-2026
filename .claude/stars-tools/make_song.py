# Builds the replay routine as a Z80 module and the tunes of the game.
#
# The player is the one from ../../starsong/star.asm (3 PSG channels), extended with
#   * a fast arpeggio on channel B: an arp-column byte >= $80 starts "chord id & $7F", which then cycles
#     through the 3 notes of the chord on every frame until another arp byte (note, $FF = off) arrives
#   * a per-tune speed (first byte of a tune = frames per row, the player takes the address of that byte)
#   * an end marker ($FD) that silences the player and clears SG.PLAYING
#
# `python make_song.py` writes src/song.asm: player + title tune (version 1 of introsong/songs.inc) + win tune
# (version 2 of winsong/songs.inc). winsong/gen_player.py uses player_module() for the 4-version test ROM.
import os,re,sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..')); SRC=os.path.join(ROOT,'src')
FR=1789773

def base_body():
    star=open(os.path.join(ROOT,'starsong','star.asm')).read()
    body=star[star.index('TICK:'):]
    body=body[:body.index('        INCLUDE "song.inc"')]
    cnt=[0]
    def chn(m):
        per,vol,svol,st=[x.strip() for x in m.group(1).split(',')]; cnt[0]+=1; k=cnt[0]
        return f'''        LD A,(HL)
        INC HL
        OR A
        JR Z,CD{k}
        INC A
        JR Z,CO{k}
        DEC A
        PUSH HL
        LD L,A
        LD H,0
        ADD HL,HL
        LD DE,NOTES-2
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        LD ({per}),DE
        LD A,{svol}
        LD ({vol}),A
        XOR A
        LD ({st}),A
        POP HL
        JR CD{k}
CO{k}:  XOR A
        LD ({vol}),A
CD{k}:'''
    def envc(m):
        cv,floor,mask=[x.strip() for x in m.group(1).split(',')]; cnt[0]+=1; k=cnt[0]
        return f'''        LD A,(FRM)
        AND {mask}
        JR NZ,EN{k}
        LD A,({cv})
        CP {floor}+1
        JR C,EN{k}
        DEC A
        LD ({cv}),A
EN{k}:'''
    def chn_line(m):
        pre=(m.group(1)+chr(10)) if m.group(1) else ''
        return pre+chn(re.match(r'(.*)',m.group(2)))
    body=re.sub(r'^(\w+:)?[ \t]+CHN[ \t]+(.*)$',chn_line,body,flags=re.M)
    body=re.sub(r'^\s+ENVC\s+(.*)$',envc,body,flags=re.M)
    return body

def extend(body):
    def rep(old,new):
        nonlocal body
        assert old in body, old[:70]
        body=body.replace(old,new,1)
    # no envelope on channel B while the fast arpeggio runs; arpeggio update; per-tune row length
    rep('''        LD A,(FRM)
        AND 0
        JR NZ,EN5''','''        LD A,(ARPON)
        OR A
        JR NZ,EN5
        LD A,(FRM)
        AND 0
        JR NZ,EN5''')
    rep('        CALL BUILD\n','        CALL ARPUPD\n        CALL BUILD\n')
    rep('''        LD A,(FRM)
        INC A
        CP 5
        JR C,T1
        XOR A
T1:     LD (FRM),A
        RET''','''        LD A,(ROWFR)
        DEC A
        LD B,A
        LD A,(FRM)
        CP B
        JR NC,T0
        INC A
        JR T1
T0:     XOR A
T1:     LD (FRM),A
        RET''')
    # end marker
    rep('''ROW:    LD HL,(SPTR)
        LD A,(HL)
        CP 0FEH''','''ROW:    LD HL,(SPTR)
        LD A,(HL)
        CP 0FDH
        JR NZ,RJ0
        XOR A                   ; end of the tune: silence
        LD (CV),A
        LD (CV+1),A
        LD (CV+2),A
        LD (ARPON),A
        LD (PLAYING),A
        LD (DT),A
        RET
RJ0:    CP 0FEH''')
    # arp column: >= $80 starts the fast arpeggio
    rep('''CD1:
        LD A,(HL)
        INC HL
        OR A
        JR Z,CD2
        INC A
        JR Z,CO2
        DEC A
        PUSH HL''','''CD1:
        LD A,(HL)
        INC HL
        OR A
        JR Z,CD2
        INC A
        JR Z,CO2
        DEC A
        CP 80H
        JR NC,ARPST
        PUSH HL''')
    rep('''        LD (PER+2),DE
        LD A,11''','''        LD (PER+2),DE
        XOR A
        LD (ARPON),A
        LD A,11''')
    rep('''CO2:  XOR A
        LD (CV+1),A
CD2:''','''        JR CD2
ARPST:  AND 7FH                 ; chord id
        LD (ARPC),A
        LD A,1
        LD (ARPON),A
        XOR A
        LD (ARPI),A
        LD A,0FFH
        LD (STB),A              ; no start zap
        LD A,9
        LD (CV+1),A
        JR CD2
CO2:  XOR A
        LD (CV+1),A
        LD (ARPON),A
CD2:''')
    # packed rows (mask byte + the columns that are not 0), patterns: $FC addr = call, $FB = return
    rep('''ROW:    LD HL,(SPTR)
        LD A,(HL)
        CP 0FDH''','''ROW:    LD HL,(SPTR)
RW0:    LD A,(HL)
        CP 0FDH''')
    rep('''RJ0:    CP 0FEH
        JR NZ,R1
        INC HL
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
R1:''','''RJ0:    CP 0FEH
        JR NZ,RJ1
        INC HL
        LD A,(HL)
        INC HL
        LD H,(HL)
        LD L,A
        JR RW0
RJ1:    CP 0FCH
        JR NZ,RJ2
        INC HL
        LD E,(HL)
        INC HL
        LD D,(HL)
        INC HL
        LD (RETP),HL
        EX DE,HL
        JR RW0
RJ2:    CP 0FBH
        JR NZ,RJ3
        LD HL,(RETP)
        JR RW0
RJ3:    INC HL                  ; packed row: A = mask, then the columns that are not 0
        LD C,A
        LD DE,ROWBUF
        LD B,4
RU1:    SRL C
        LD A,0
        JR NC,RU2
        LD A,(HL)
        INC HL
RU2:    LD (DE),A
        INC DE
        DJNZ RU1
        LD (SPTR),HL
        LD HL,ROWBUF
R1:''')
    rep('R2:     LD (SPTR),HL','R2:')
    return body

HEAD='''; generated by make_song.py -- do not edit
        MODULE SG
FRM     EQU 0C400H
DT      EQU 0C401H
DC      EQU 0C402H
SPTR    EQU 0C403H
CV      EQU 0C410H
STA     EQU 0C408H
STB     EQU 0C409H
STC     EQU 0C40AH
PER     EQU 0C420H
RB      EQU 0C430H
ARPON   EQU 0C440H
ARPC    EQU 0C441H
ARPI    EQU 0C442H
ROWFR   EQU 0C443H
PLAYING EQU 0C444H
RETP    EQU 0C445H             ; return address of a pattern call
ROWBUF  EQU 0C447H             ; the 4 columns of the row that is being played (unpacked)

; START: HL = tune (first byte = frames per row, then the rows)
START:  PUSH HL
        LD HL,0C400H
        LD DE,0C401H
        LD BC,79
        LD (HL),0
        LDIR
        POP HL
        LD A,(HL)
        LD (ROWFR),A
        INC HL
        LD (SPTR),HL
        LD A,1
        LD (PLAYING),A
        RET

; STOP: silence at once
STOP:   XOR A
        LD (PLAYING),A
        LD (ARPON),A
        LD (CV),A
        LD (CV+1),A
        LD (CV+2),A
        LD (DT),A
        LD E,0
        LD A,8
        OUT (0A0H),A
        LD A,E
        OUT (0A1H),A
        LD A,9
        OUT (0A0H),A
        LD A,E
        OUT (0A1H),A
        LD A,10
        OUT (0A0H),A
        LD A,E
        OUT (0A1H),A
        RET

; ARPUPD: fast arpeggio -- every frame channel B takes the next note of the chord
ARPUPD: LD A,(ARPON)
        OR A
        RET Z
        LD A,(ARPI)
        INC A
        CP 3
        JR C,AU1
        XOR A
AU1:    LD (ARPI),A
        LD E,A
        LD A,(ARPC)
        LD D,A
        ADD A,A
        ADD A,D
        ADD A,E
        LD E,A
        LD D,0
        LD HL,CHORDS
        ADD HL,DE
        LD A,(HL)               ; note number
        LD L,A
        LD H,0
        ADD HL,HL
        LD DE,NOTES-2
        ADD HL,DE
        LD E,(HL)
        INC HL
        LD D,(HL)
        LD (PER+2),DE
        LD A,9
        LD (CV+1),A
        RET

'''
def notes_text():
    notes=[round(FR/(16*440*2**((m-69)/12))) for m in range(33,97)]
    return 'NOTES:  DW '+','.join(str(p) for p in notes)+'\n'
def player_module(extra):
    return HEAD+extend(base_body())+'\n'+extra+'        ENDMODULE\n'

def win_tune(which=2):
    s=open(os.path.join(ROOT,'winsong','songs.inc')).read()
    a=s.index('SONG%d:'%which)
    nxt='SONG%d:'%(which+1)
    b=s.index(nxt) if nxt in s else s.index('SONGTAB')
    return s[a:b].replace('SONG%d:'%which,'WIN:',1)

def intro_tune(which=1):
    s=open(os.path.join(ROOT,'introsong','songs.inc')).read()
    a=s.index('INTRO%d:'%which)
    nxt='INTRO%d:'%(which+1)
    b=s.index(nxt) if nxt in s else s.index('SONGTAB')
    return s[a:b].replace('INTRO%d'%which,'TITLE')       # label and the loop address

def long_title():
    sys.path.insert(0,os.path.join(ROOT,'longsong'))
    import make_long
    return make_long.game_tune(open(os.path.join(ROOT,'winsong','chords.inc')).read())

if __name__=='__main__':
    chords=open(os.path.join(ROOT,'winsong','chords.inc')).read()
    title,xchords=long_title()
    NL=chr(10)
    import packsong
    title_p,tsz,tk,tn=packsong.build(title,'TITLE')
    win_p,wsz,wk,wn=packsong.build(win_tune(2),'WIN')
    print('title tune %d bytes (bars of %d rows, %d patterns), win tune %d bytes (bars of %d rows, %d patterns)'%(tsz,tk,tn,wsz,wk,wn))
    extra=('; title tune (version 2 of longsong/: the Star Run tune, repeated a semitone higher, loops forever), packed by packsong.py'+NL
           +title_p+NL+notes_text()+NL+chords+xchords+NL+'; win tune (version 2 of winsong/, intro style), packed'+NL+win_p)
    out=player_module(extra)
    open(os.path.join(SRC,'song.asm'),'w').write(out)
    print('song.asm written',len(out),'chars')
