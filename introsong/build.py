# Builds ../IntroSongs.rom: 16 KB test ROM with 4 looping versions of the title tune with a fast arpeggio.
# The menu code is the one of winsong/win.asm with other texts.
import subprocess, sys, os, shutil
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..'))
os.chdir(here)
subprocess.check_call([sys.executable,os.path.join(root,'winsong','make_win.py')],cwd=os.path.join(root,'winsong'))   # chords.inc
shutil.copy(os.path.join(root,'winsong','chords.inc'),'chords.inc')
subprocess.check_call([sys.executable,'make_intro.py'])
sys.path.insert(0,os.path.join(root,'.claude','stars-tools'))
import make_song
open('player.inc','w').write(make_song.player_module(make_song.notes_text()+'        INCLUDE "chords.inc"\n'))
s=open(os.path.join(root,'winsong','win.asm')).read()
def sub(old,new):
    global s
    assert old in s, old
    s=s.replace(old,new)
sub('; WINSONGS -- test ROM with 4 versions of the "WIN" tune for Shooting Stars 2026','; INTROSONGS -- test ROM with 4 looping versions of the title tune for Shooting Stars 2026')
sub('"SHOOTING STARS - WIN TUNE TEST"','"SHOOTING STARS - TITLE TUNE TEST"')
sub('"1  FANFARE - A MAJOR, FAST ARPEGGIO"','"1  FAST ARP IN THE A PARTS, ECHO KEPT"')
sub('"2  INTRO STYLE - HOOK, MINOR>MAJOR"','"2  PLUCKS, FAST ARP INSTEAD OF ECHO"')
sub('"3  SPARKLY - FASTER, RUNNING SCALES"','"3  PLUCK AND FAST ARP ALTERNATE"')
sub('"4  EPIC - SLOW, BIG DRUM ROLL END"','"4  FASTER TEMPO, FAST ARP ALL OVER"')
sub('T_PLAYING: DB "NOW PLAYING: ",0','T_PLAYING: DB "NOW PLAYING (LOOPS): ",0')
sub('LD HL,18*40+3+13','LD HL,18*40+3+20')
open('intro.asm','w').write(s)
r=subprocess.run([os.path.join(root,'sjasmplus.exe'),'intro.asm','--raw=intro.bin','--lst=intro.lst','--sym=intro.sym'])
if r.returncode: sys.exit('BUILD FAILED')
d=open('intro.bin','rb').read()
assert len(d)==16384,len(d)
open(os.path.join(root,'IntroSongs.rom'),'wb').write(d)
print('Built IntroSongs.rom',len(d),'bytes; used',len(d.rstrip(b'\xff')))
