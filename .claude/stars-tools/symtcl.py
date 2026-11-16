# usage: symtcl.py template.tcl out.tcl  -- fills @NAME@ with the address from src/main.sym (AT_GO is +5: the LD (LEVEL),A after RANDRANGE)
import re,sys,os
root=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
sym={}
for l in open(os.path.join(root,'src','main.sym')):
    m=re.match(r'(\S+): EQU 0x([0-9A-Fa-f]+)',l)
    if m: sym[m.group(1)]=int(m.group(2),16)
s=open(sys.argv[1]).read()
s=re.sub(r'@([\w.]+)(\+\d+)?@',lambda m:'0x%X'%(sym[m.group(1)]+int((m.group(2) or '+0')[1:])),s)
open(sys.argv[2],'w').write(s)
