# -*- coding: utf-8 -*-
"""목록 표(INVENTORY.md)의 줄을 채운다.

python3 apple/parity/fill.py "<묶음 제목 앞부분>" <줄 번호> "<Swift>" "<찍기>" "<상태>"
줄 번호 자리에 `3-7`처럼 범위를, `3,5,9`처럼 여럿을 줄 수 있다.
"""
import io, os, re, sys

path = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'INVENTORY.md')
group, rows, swift, shot, status = sys.argv[1:6]
want = set()
for part in rows.split(','):
    if '-' in part:
        a, b = part.split('-'); want.update(range(int(a), int(b) + 1))
    else:
        want.add(int(part))
lines = io.open(path, encoding='utf-8').read().split('\n')
inside, done = False, 0
for i, line in enumerate(lines):
    if line.startswith('## '):
        inside = line[3:].startswith(group)
        continue
    if not inside or not line.startswith('| '):
        continue
    cells = line.split(' | ')
    m = re.match(r'\| (\d+)$', cells[0])
    if not m or int(m.group(1)) not in want:
        continue
    # 칸: # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
    cells[-3], cells[-2], cells[-1] = swift, shot, status + ' |'
    lines[i] = ' | '.join(cells)
    done += 1
io.open(path, 'w', encoding='utf-8').write('\n'.join(lines))
print('filled', done)
