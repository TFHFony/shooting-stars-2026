# usage: run_video.py TAG:SEED [TAG:SEED ...]   (add --rec to record triplesize AVIs into <project>/video)
# runs the sessions in parallel (own openMSX processes only), hard time limit per batch
import os, sys, re, math, time, subprocess
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
VID = os.path.join(ROOT, 'video'); os.makedirs(VID, exist_ok=True)
sym = {}
for l in open(os.path.join(ROOT, 'src', 'main.sym')):
    m = re.match(r'(\S+): EQU 0x([0-9A-Fa-f]+)', l)
    if m: sym[m.group(1)] = int(m.group(2), 16)
sine = ' '.join(str(int(round(127 * math.sin(2 * math.pi * i / 256)))) for i in range(256))
rec = '--rec' in sys.argv
limit = 3600
procs = []
for a in [x for x in sys.argv[1:] if x != '--rec']:
    tag, seed = a.split(':')
    s = open(os.path.join(HERE, os.environ.get('TPL','tpl_play.tcl'))).read()
    avi = os.path.join(VID, 'ShootingStars2026_%s.avi' % tag).replace('\\', '/')
    for k, v in (('TAG', tag), ('REC', '1' if rec else '0'), ('DIR', HERE.replace('\\', '/')), ('AVI', avi), ('SEED', seed), ('SINETAB', sine), ('PLAYING', '0x%X' % sym['SG.PLAYING'])):
        s = s.replace('@%s@' % k, v)
    s = re.sub(r'@(\w+)@', lambda m: '0x%X' % sym[m.group(1)], s)
    tcl = os.path.join(HERE, 'run_%s.tcl' % tag); open(tcl, 'w').write(s)
    log = os.path.join(HERE, 'log_%s.txt' % tag)
    if os.path.exists(log): os.remove(log)
    procs.append((tag, subprocess.Popen([r'C:\Program Files\openMSX\openmsx.exe', '-machine', 'Panasonic_FS-A1', '-cart',
                  os.path.join(ROOT, 'ShootingStars2026.rom'), '-romtype', 'ASCII16', '-script', tcl],
                  stdout=subprocess.DEVNULL, stderr=open(os.path.join(HERE, 'err_%s.txt' % tag), 'w'))))
t0 = time.time()
while any(p.poll() is None for _, p in procs) and time.time() - t0 < limit: time.sleep(3)
for tag, p in procs:
    if p.poll() is None: p.kill(); print('killed', tag)
print('done in %d s' % (time.time() - t0))
for tag, p in procs:
    log = os.path.join(HERE, 'log_%s.txt' % tag)
    L = open(log).read().split('\n') if os.path.exists(log) else []
    lv = [l for l in L if ' level ' in l and 'result' in l]
    print(tag, 'levels won', sum(' result 0 ' in l for l in lv), 'attempts', len(lv), [l.split(None, 1)[1] for l in L if 'VICTORY' in l or 'win tune' in l or 'GAME OVER' in l or 'ERR' in l or 'timeout' in l][:6])
