# Builds ../LongSongs.rom: 32 KB test ROM (plain ROM at 4000h) with 4 longer looping versions of the title tune.
# The menu code is the one of winsong/win.asm with other texts.
import subprocess, sys, os
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..'))
os.chdir(here)
subprocess.check_call([sys.executable,'make_long.py'])
sys.path.insert(0,os.path.join(root,'.claude','stars-tools'))
import make_song
open('player.inc','w').write(make_song.player_module(make_song.notes_text()+'        INCLUDE "chords.inc"\n'))
s=open(os.path.join(root,'winsong','win.asm')).read()
def sub(old,new):
    global s
    assert old in s, old
    s=s.replace(old,new)
sub('; WINSONGS -- test ROM with 4 versions of the "WIN" tune for Shooting Stars 2026','; LONGSONGS -- test ROM with 4 longer looping versions of the title tune for Shooting Stars 2026')
sub('"SHOOTING STARS - WIN TUNE TEST"','"SHOOTING STARS - LONG TITLE TUNE TEST"')
sub('"1  FANFARE - A MAJOR, FAST ARPEGGIO"','"1  LONGER, REPEAT A WHOLE TONE HIGHER"')
sub('"2  INTRO STYLE - HOOK, MINOR>MAJOR"','"2  LONGER, REPEAT A SEMITONE HIGHER"')
sub('"3  SPARKLY - FASTER, RUNNING SCALES"','"3  LONGER, REPEAT IN LYDIAN COLOURS"')
sub('"4  EPIC - SLOW, BIG DRUM ROLL END"','"4  COMBI: SEMITONE UP, THEN LYDIAN +2"')
sub('T_PLAYING: DB "NOW PLAYING: ",0','T_PLAYING: DB "NOW PLAYING (LOOPS): ",0')
sub('LD HL,18*40+3+13','LD HL,18*40+3+20')
sub('DS 8000H-$,0FFH','DS 0C000H-$,0FFH')
# a 32 KB ROM: the cartridge slot is only selected for page 1 by the BIOS, so switch page 2 to it too
sub('INIT:   DI\n        LD SP,0F380H\n','''INIT:   DI
        LD SP,0F380H
        CALL 0138H                      ; RSLREG
        RRCA
        RRCA
        AND 3
        LD C,A
        LD HL,0FCC1H
        ADD A,L
        LD L,A
        LD A,(HL)
        AND 80H
        OR C
        LD C,A
        INC L
        INC L
        INC L
        INC L
        LD A,(HL)
        AND 0CH
        OR C
        LD H,80H
        CALL 0024H                      ; ENASLT: page 2 = this cartridge
''')
open('long.asm','w').write(s)
r=subprocess.run([os.path.join(root,'sjasmplus.exe'),'long.asm','--raw=long.bin','--lst=long.lst','--sym=long.sym'])
if r.returncode: sys.exit('BUILD FAILED')
d=open('long.bin','rb').read()
assert len(d)==32768,len(d)
open(os.path.join(root,'LongSongs.rom'),'wb').write(d)
print('Built LongSongs.rom',len(d),'bytes; used',len(d.rstrip(b'\xff')))
