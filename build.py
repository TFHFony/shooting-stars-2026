# Build: assets (cached) -> sjasmplus (code bank) -> + graphics banks -> shootingstars.rom (64 KB)
import subprocess, sys, os
here=os.path.dirname(os.path.abspath(__file__)); os.chdir(here)
tools=os.path.join(here,'.claude','stars-tools')
if '--assets' in sys.argv or not os.path.exists('src/gfx.bin'):
    subprocess.check_call([sys.executable,os.path.join(tools,'gen_assets.py')],cwd=tools)
subprocess.check_call([sys.executable,os.path.join(tools,'gen_levels.py')],cwd=tools)
subprocess.check_call([sys.executable,os.path.join(here,'winsong','make_win.py')],cwd=os.path.join(here,'winsong'))   # win tunes
subprocess.check_call([sys.executable,os.path.join(here,'introsong','make_intro.py')],cwd=os.path.join(here,'introsong'))   # title tunes
subprocess.check_call([sys.executable,os.path.join(tools,'make_song.py')],cwd=tools)   # title-screen song from starsong/
WIN='winonly' in sys.argv
r=subprocess.run([os.path.join(here,'sjasmplus.exe'),'src/main.asm','--raw=src/code.bin','--lst=src/main.lst','--sym=src/main.sym']+(['-DWINONLY'] if WIN else []))
if r.returncode: sys.exit('BUILD FAILED')
# the high-score modules (hsmod.asm, hsbonus.asm) are assembled against the symbols of the main code and put into the free tails of ROM banks 2 / 3
import re
equ=open('src/equ.asm').read()
MODS=[('hsmod','HSM'),('hsbonus','HSB')]
for f,pfx in MODS:
    r=subprocess.run([os.path.join(here,'sjasmplus.exe'),'src/%s.asm'%f,'--raw=src/%s.bin'%f,'--lst=src/%s.lst'%f])
    if r.returncode: sys.exit('BUILD FAILED (%s)'%f)
code=open('src/code.bin','rb').read()
assert len(code)==16384,len(code)
gfx=open('src/gfx.bin','rb').read()
gfx=bytearray(gfx)
for f,pfx in MODS:
    bank=int(re.search(pfx+r'_BANK EQU (\d+)',equ).group(1)); org=int(re.search(pfx+r'_ORG EQU \$([0-9A-Fa-f]+)',equ).group(1),16)
    mod=open('src/%s.bin'%f,'rb').read()
    off=(bank-1)*16384+(org-0x8000)
    assert org+len(mod)<=0xC000,'%s does not fit in its bank (%d bytes, %d free)'%(f,len(mod),0xC000-org)
    assert not any(gfx[off:off+len(mod)]),'%s overlaps graphics data: move %s_ORG up (equ.asm)'%(f,pfx)
    gfx[off:off+len(mod)]=mod
    print('%s: %d bytes in bank %d at $%04X, %d bytes left'%(f,len(mod),bank,org,0xC000-org-len(mod)))
gfx=bytes(gfx)
rom=code+gfx
rom+=bytes([0xFF])*(65536-len(rom)) if len(rom)<65536 else b''
name='WinScherm.rom' if WIN else 'ShootingStars2026.rom'
open(name,'wb').write(rom)
print('Built',name,len(rom),'bytes')
# the main ROM is also copied to the test site folder (overwrites the previous copy; skipped when the drive is missing)
if not WIN:
    dst=r'G:\Websites\test.file-hunter.com'
    if os.path.isdir(dst):
        import shutil
        shutil.copyfile(name,os.path.join(dst,name)); print('Copied',name,'to',dst)
