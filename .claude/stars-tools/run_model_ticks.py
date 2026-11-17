import subprocess,sys,os,time
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.abspath(os.path.join(here,'..','..'))
subprocess.check_call([sys.executable,os.path.join(here,'symtcl.py'),os.path.join(here,'tpl_model_ticks.tcl'),os.path.join(here,'test_model_ticks.tcl')])
p=subprocess.Popen([r'C:\Program Files\openMSX\openmsx.exe','-machine','Panasonic_FS-A1','-cart',os.path.join(root,'ShootingStars2026.rom'),'-romtype','ASCII16','-script',os.path.join(here,'test_model_ticks.tcl')],stdout=open(os.path.join(root,'omsx.out'),'w'),stderr=open(os.path.join(root,'omsx.err'),'w'))
t=time.time()
while p.poll() is None and time.time()-t<60: time.sleep(1)
if p.poll() is None: p.kill(); print('killed')
rows=[l.split() for l in open(os.path.join(here,'shots','model_ticks.log'))]
prev=None; out=[]
for t_,n in rows:
    n=int(n)
    if prev is not None: out.append((float(t_),n-prev))
    prev=n
print(' '.join('%s:%d'%(round(a,1),b) for a,b in out))
