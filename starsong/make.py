import subprocess, os
here = os.path.dirname(os.path.abspath(__file__))
FR = 1789773
notes = [round(FR / (16 * 440 * 2 ** ((m - 69) / 12))) for m in range(33, 97)]  # n=1 -> midi 33
N = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}


def m(s):
    n = N[s[0]]
    i = 1
    if s[i] == '#':
        n += 1
        i += 1
    return 12 * (int(s[i:]) + 1) + n


TR = 0
ECHO = False


def nn(midi):
    return midi - 32 + TR


BARS = []   # [lead, arp, bass, drums, echo, root_midi_with_TR, third]
std = {0: 1, 2: 3, 4: 2, 6: 3, 8: 1, 10: 3, 12: 2, 14: 3}
fill = {0: 1, 2: 3, 4: 2, 6: 3, 8: 1, 10: 3, 12: 2, 13: 2, 14: 2, 15: 2}
chords = {'Am': (45, 3, [57, 60, 64, 69]), 'G': (43, 4, [55, 59, 62, 67]), 'F': (41, 4, [53, 57, 60, 65]),
          'E': (40, 4, [56, 59, 64, 68])}


def mk(ch, lead, drums=std, arpon=True):
    root, third, arp = chords[ch]
    L = [0] * 16; A = [0] * 16; D = [0] * 16
    for r, s, ln in lead:
        L[r] = nn(m(s))
    if arpon:
        for r in range(0, 16, 2):
            A[r] = nn(arp[(0, 1, 2, 1)[r // 2 % 4]])
    for r, d in drums.items():
        D[r] = d
    BARS.append([L, A, [0] * 16, D, ECHO, root + TR, third])


mk('Am', [], {}, arpon=True)
mk('E', [(12, 'A6', 1), (13, 'E6', 1), (14, 'C6', 1), (15, 'A5', 1)], {12: 2}, arpon=True)
loop_bar = len(BARS)


def A_sec():
    hook = [(0, 'A5', 4), (4, 'A5', 2), (6, 'C6', 2), (8, 'E6', 4), (12, 'D6', 2), (14, 'C6', 2)]
    mk('Am', hook)
    mk('G', [(0, 'B5', 4), (4, 'B5', 2), (6, 'D6', 2), (8, 'B5', 4), (12, 'G5', 4)])
    mk('F', [(0, 'A5', 4), (4, 'A5', 2), (6, 'C6', 2), (8, 'A5', 4), (12, 'G5', 2), (14, 'F5', 2)])
    mk('E', [(0, 'E5', 4), (4, 'G#5', 4), (8, 'B5', 4), (12, 'D6', 2), (14, 'B5', 2)])
    mk('Am', hook)
    mk('G', [(0, 'B5', 4), (4, 'B5', 2), (6, 'D6', 2), (8, 'B5', 4), (12, 'G5', 4)])
    mk('F', [(0, 'C6', 4), (4, 'A5', 2), (6, 'F5', 2), (8, 'A5', 4), (12, 'C6', 4)])
    mk('E', [(0, 'B5', 4), (4, 'G#5', 4), (8, 'E5', 8)], fill)


def B_sec():
    global ECHO
    ECHO = True
    mk('F', [(0, 'C6', 6), (6, 'A5', 2), (8, 'C6', 4), (12, 'D6', 4)])
    mk('G', [(0, 'D6', 6), (6, 'B5', 2), (8, 'D6', 4), (12, 'E6', 4)])
    mk('Am', [(0, 'E6', 4), (4, 'D6', 2), (6, 'C6', 2), (8, 'A5', 8)])
    mk('E', [(0, 'B5', 4), (4, 'G#5', 4), (8, 'B5', 8)])
    mk('F', [(0, 'C6', 6), (6, 'A5', 2), (8, 'C6', 4), (12, 'D6', 4)])
    mk('G', [(0, 'D6', 6), (6, 'B5', 2), (8, 'D6', 4), (12, 'E6', 4)])
    mk('Am', [(0, 'C6', 2), (2, 'E6', 2), (4, 'A6', 4), (8, 'E6', 8)])
    mk('E', [(0, 'B5', 4), (4, 'G#5', 2), (6, 'B5', 2), (8, 'E6', 8)], fill)
    ECHO = False


A_sec(); B_sec(); A_sec()


def run(ch, ns, drums):
    mk(ch, [(2 * i, s, 2) for i, s in enumerate(ns)], drums)


roll = {0: 1, 2: 3, 4: 2, 6: 3, 8: 2, 9: 3, 10: 2, 11: 3, 12: 2, 13: 2, 14: 2, 15: 2}
# finale: climbing runs, a big top, a rising E7 pickup back into the hook
run('F', ['F5', 'A5', 'C6', 'F6', 'C6', 'A5', 'C6', 'F6'], std)
run('G', ['G5', 'B5', 'D6', 'G6', 'D6', 'B5', 'D6', 'G6'], std)
mk('Am', [(0, 'C6', 2), (2, 'E6', 2), (4, 'A6', 4), (8, 'E6', 2), (10, 'A6', 2), (12, 'A6', 4)], roll)
mk('E', [(0, 'B5', 2), (2, 'G#5', 2), (4, 'E6', 6), (12, 'E5', 1), (13, 'G#5', 1), (14, 'B5', 1), (15, 'D6', 1)],
   {0: 1, 4: 2, 8: 1, 12: 2, 13: 2, 14: 2, 15: 2})

# echo: arp channel repeats the lead 3 rows later
flat = [x for b in BARS for x in b[0]]
for bi, b in enumerate(BARS):
    if b[4]:
        for r in range(16):
            j = bi * 16 + r - 3
            b[1][r] = flat[j] if j >= 0 and flat[j] else 0

# pumping bass: root on the beat, octave on the off-beat
for b in BARS:
    for row in range(0, 16, 2):
        b[2][row] = b[5] - 32 + (12 if row % 4 == 2 else 0)

out = ['SONG:']
for L, A, B, D, _e, _r, _t in BARS:
    for r in range(16):
        out.append('        DB %d,%d,%d,%d' % (L[r], A[r], B[r], D[r]))
out.append('        DB 0FEH')
out.append('        DW SONG+%d' % (loop_bar * 64))
out.append('        DB 0')
out.append('NOTES:  DW ' + ','.join(str(p) for p in notes))
open(os.path.join(here, 'song.inc'), 'w').write('\n'.join(out) + '\n')
r = subprocess.run(['D:/MSX/_PC/z80/pasmo.exe', '--bin', 'star.asm', 'star.rom'], cwd=here,
                   capture_output=True, text=True)
print(r.stdout, r.stderr)
d = open(os.path.join(here, 'star.rom'), 'rb').read()
print(len(d), 'rom bytes; used', len(d.rstrip(b'\xff')))
