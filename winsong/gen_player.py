# Builds winsong/player.inc for the 4-version test ROM: the game's replay routine (with the fast arpeggio)
# from .claude/stars-tools/make_song.py, plus the note table and the chord table.
import os,sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..'))
sys.path.insert(0,os.path.join(ROOT,'.claude','stars-tools'))
import make_song
out=make_song.player_module(make_song.notes_text()+'        INCLUDE "chords.inc"\n')
open(os.path.join(HERE,'player.inc'),'w').write(out)
print('player.inc written',len(out),'chars')
