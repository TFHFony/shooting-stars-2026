# builds test ROMs from the current sources into this folder (leaves src/main.sym, the release ROM and WinScherm.rom alone)
# game.rom = the normal game, win.rom = boots straight into the win screen
import os, subprocess, sys
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..','..','..')); os.chdir(root)
rel=os.path.relpath(here,root).replace(os.sep,'/')
for name,defs in (('game',[]),('win',['-DWINONLY'])):
    r=subprocess.run([os.path.join(root,'sjasmplus.exe'),'src/main.asm','--raw=%s/%s.bin'%(rel,name),'--sym=%s/%s.sym'%(rel,name),'--nologo','--msg=err']+defs)
    if r.returncode: sys.exit('BUILD FAILED')
    rom=open('%s/%s.bin'%(rel,name),'rb').read()+open('src/gfx.bin','rb').read(); rom+=b'\xff'*(65536-len(rom))
    open('%s/%s.rom'%(rel,name),'wb').write(rom)
print('ok')
