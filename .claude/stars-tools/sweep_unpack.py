# tries decoder variants: python sweep_unpack.py "7 7 7 7" "15 7 15 7" ...  -> bytes of the decoder and total T over all chunks (z80mini)
import sys,os,subprocess,pickle,re
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..'))
sys.path.insert(0,HERE)
for v in sys.argv[1:]:
    subprocess.check_call([sys.executable,os.path.join(HERE,'gen_unpack.py')]+v.split(),stdout=subprocess.DEVNULL)
    r=subprocess.run([os.path.join(ROOT,'sjasmplus.exe'),'src/main.asm','--raw=src/code.bin','--lst=src/main.lst','--sym=src/main.sym'],cwd=ROOT,capture_output=True,text=True)
    if r.returncode: print(v,'ASM FAIL',r.stdout[-400:]); continue
    out=subprocess.check_output([sys.executable,os.path.join(HERE,'z80mini.py')],cwd=HERE,env=dict(os.environ,PYTHONPATH=os.path.join(HERE,'zx0')),text=True)
    last=out.strip().split('\n')[-1]
    sym={}
    for l in open(os.path.join(ROOT,'src','main.sym')):
        m=re.match(r'(\S+): EQU 0x([0-9A-Fa-f]+)',l)
        if m: sym[m.group(1)]=int(m.group(2),16)
    print(v,'decoder bytes',sym['ZM_END']-sym['UNPACK'],last,flush=True)
