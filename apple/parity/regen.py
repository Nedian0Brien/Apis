# -*- coding: utf-8 -*-
"""목록 표를 다시 뽑고, 이미 채운 칸(Swift, 찍기, 상태)을 같은 줄(묶음, 무엇, 시안의 자리)로 옮겨 적는다.
python3 apple/parity/regen.py [design 작업 폴더]  → 새로 생긴 줄을 출력한다."""
import io, os, re, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__))
design = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser('~/design/works/2026-11-apis-logo')
path = os.path.join(here, 'INVENTORY.md')
old = io.open(path, encoding='utf-8').read().split('\n')
new = subprocess.run([sys.executable, os.path.join(here, 'inventory.py'), design], capture_output=True, text=True).stdout.split('\n')
def rows(lines):
    g = None; out = {}
    for l in lines:
        if l.startswith('## '): g = l[3:]; continue
        if g and re.match(r'\| \d+ \| ', l):
            c = l.split(' | ')
            out.setdefault((g, c[2], c[3]), c[-3:])
    return out
o = rows(old); g = None; res = []; fresh = []
for l in new:
    if l.startswith('## '): g = l[3:]
    if g and re.match(r'\| \d+ \| ', l):
        c = l.split(' | ')
        k = (g, c[2], c[3])
        if k in o: c[-3:] = o[k]
        else: fresh.append((g, c[0][2:], c[2]))
        l = ' | '.join(c)
    res.append(l)
io.open(path, 'w', encoding='utf-8').write('\n'.join(res))
print('new', len(fresh))
for f in fresh: print(f[0][:24], '|', f[1], '|', f[2][:90])
