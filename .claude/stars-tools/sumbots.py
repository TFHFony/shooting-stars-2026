import sys,glob,collections,re
pat=sys.argv[1]
att=collections.defaultdict(int);win=collections.defaultdict(int);tl=collections.defaultdict(list);gots=collections.defaultdict(list);runs=collections.defaultdict(list)
for f in glob.glob(pat):
    cur=collections.defaultdict(int)
    for l in open(f):
        m=re.match(r'level (\d+) result (\d) got (\d+) timeleft (\d+)',l)
        if not m: continue
        lv,r,g,t=map(int,m.groups()); att[lv]+=1; cur[lv]+=1
        if r==0: win[lv]+=1; tl[lv].append(t); runs[lv].append(cur[lv])
        else: gots[lv].append(g)
for lv in sorted(att):
    n=len(runs[lv]); 
    print('L%2d runs-won %d  attempts %2d  p=%.2f  tries/run %s  margin(s) %s  fail-got %s'%(lv,win[lv],att[lv],win[lv]/att[lv],sorted(runs[lv]),sorted(tl[lv]),sorted(gots[lv])[:8]))
