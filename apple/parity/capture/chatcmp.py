# -*- coding: utf-8 -*-
"""대화 줄의 줄 위치를 시안과 Swift에서 견준다: python3 chatcmp.py <시안 json> <Swift json> [허용 pt]
차이가 허용보다 큰 줄만 적는다. 줄의 수나 종류가 다르면 그 자리에서 멈춘다."""
import json, sys
a, b = json.load(open(sys.argv[1])), json.load(open(sys.argv[2]))
tol = float(sys.argv[3]) if len(sys.argv) > 3 else 1.0
bad = 0
for i, (x, y) in enumerate(zip(a, b)):
    if x['c'] != y['c']:
        print('종류가 다름', i, x, y); bad += 1; break
    dy, dh = y['y'] - x['y'], y['h'] - x['h']
    if abs(dy) > tol or abs(dh) > tol:
        print('%2d %-11s 시안 y=%7.2f h=%6.2f  Swift y=%7.2f h=%6.2f  (%+.2f, %+.2f)' % (i, x['c'], x['y'], x['h'], y['y'], y['h'], dy, dh)); bad += 1
if len(a) != len(b): print('줄 수가 다름', len(a), len(b)); bad += 1
print('맞음' if not bad else '다름 %d' % bad)
