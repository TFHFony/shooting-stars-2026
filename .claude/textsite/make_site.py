# builds index.html from the level texts in gen_levels.py and the game font in src/font.inc
import re, json, os
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.path.abspath(os.path.join(HERE,'..','..'))
g=open(os.path.join(ROOT,'.claude','stars-tools','gen_levels.py')).read()
tx=re.findall(r't1="([^"]*)"\s*,\s*t2="([^"]*)"',g); nt=re.findall(r'\bn=(\d+),\s*t=(\d+)',g)
levels=[{'level':i+1,'t1':a,'t2':b,'stars':int(nt[i][0]),'time':int(nt[i][1])} for i,(a,b) in enumerate(tx)]
font=[]
for l in open(os.path.join(ROOT,'src','font.inc')):
    if l.strip().startswith('DB'): font+=[int(v.strip()[1:],16) for v in l.split('DB')[1].split(',')]
html=open(os.path.join(HERE,'template.html'),encoding='utf-8').read().replace('/*LEVELS*/[]',json.dumps(levels)).replace('/*FONT*/[]',json.dumps(font))
open(os.path.join(HERE,'index.html'),'w',encoding='utf-8').write(html); print(len(levels),'levels')
