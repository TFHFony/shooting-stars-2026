import subprocess,sys,os,time
here=os.path.dirname(os.path.abspath(__file__)); rom=sys.argv[1]; tags=sys.argv[2:]
ps=[subprocess.Popen([r'C:\Program Files\openMSX\openmsx.exe','-machine','Panasonic_FS-A1','-cart',rom,'-romtype','ASCII16','-script',os.path.join(here,'test_bot_%s.tcl'%t)],stdout=subprocess.DEVNULL,stderr=open(os.path.join(here,'bot_%s.err'%t),'w')) for t in tags]
t0=time.time()
while any(p.poll() is None for p in ps) and time.time()-t0<420: time.sleep(2)
for p in ps:
    if p.poll() is None: p.kill(); print('killed')
print('done in %d s'%(time.time()-t0))
