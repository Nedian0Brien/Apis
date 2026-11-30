# -*- coding: utf-8 -*-
"""Swift로 옮길 목록을 디자인 시안 파일에서 기계적으로 뽑는다.

python3 apple/parity/inventory.py [design 작업 폴더] > apple/parity/INVENTORY.md

시안의 스타일(CSS)은 설명 주석 하나가 이끄는 규칙 묶음을, 코드(JS)는 설명 주석이 붙은 함수를 한 줄로 뽑는다.
주석은 시안을 만들 때 디자인 결정을 적어 둔 곳이라, 이 표의 한 줄이 옮겨야 할 한 가지가 된다.
기준은 지금의 시안 파일이다(README는 바뀐 결정이 섞인 이력이라 쓰지 않는다).
"""
import io, os, re, sys

DESIGN = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser('~/design/works/2026-11-apis-logo')

# [묶음, 시안 파일, 종류]. 종류: html(스타일과 코드가 한 파일), css, js, py(빌더 안의 스타일과 코드)
SOURCES = [
    ('마크', 'mark-alive.html', 'html'),
    ('대화 줄: 확대 단계와 접기', 'chat-levels.html', 'html'),
    ('대화 줄: 도구 기록', 'chat-tools.html', 'html'),
    ('대화 줄: 움직임', 'chat-motion.html', 'html'),
    ('입력 영역', 'chat-input.html', 'html'),
    ('대화 줄 공용 부품의 덧붙임', 'src/chat_kit.css', 'css'),
    ('대화 줄 공용 부품의 조립', 'src/chat_kit.js', 'js'),
    ('작업대 캔버스', 'src/canvas.css', 'css'),
    ('작업대 캔버스: 손과 표시', 'src/canvas_hand.css', 'css'),
    ('작업대 캔버스: 대화 줄', 'src/canvas_chat.css', 'css'),
    ('작업대 캔버스: 동작', 'src/canvas.js', 'js'),
    ('칸반', 'src/board.css', 'css'),
    ('칸반: 동작', 'src/board.js', 'js'),
    ('오른쪽 칸의 탭', 'src/panes.css', 'css'),
    ('오른쪽 칸의 탭: 그리기', 'src/panes.js', 'js'),
    ('창 틀과 사이드바', 'src/window.css', 'css'),
    ('화면 구성', 'src/build_layout.py', 'py'),
    ('화면 구성: 작업대 칸', 'src/layout_bench.js', 'js'),
    ('예시 대화와 티켓', 'src/scenario.js', 'js'),
    ('예시 티켓', 'src/tickets.js', 'js'),
    ('칸반 시안 페이지', 'src/build_kanban.py', 'py'),
    ('작업대 시안 페이지', 'src/build_workbench.py', 'py'),
    ('칸반 시안 페이지: 동작', 'src/kanban_page.js', 'js'),
]


def read(name):
    return io.open(os.path.join(DESIGN, name), encoding='utf-8').read()


def first_sentence(text):
    text = re.sub(r'\s+', ' ', text).strip()
    m = re.match(r'(.+?[.다])(\s|$)', text)
    s = m.group(1) if m else text
    return s[:140] + ('…' if len(s) > 140 else '')


def css_blocks(css):
    """설명 주석과 그 뒤의 규칙들(다음 주석까지)을 묶는다."""
    out = []
    parts = re.split(r'(/\*.*?\*/)', css, flags=re.S)
    note = None
    for part in parts:
        if part.startswith('/*'):
            note = part[2:-2].strip()
            continue
        sels = re.findall(r'(?:^|})\s*([^{}@][^{}]*?)\s*\{', part)
        sels = [s.strip() for s in sels if s.strip() and not s.strip().startswith('from') and not s.strip().startswith('to') and not re.match(r'^\d+%', s.strip())]
        if note and sels:
            out.append((first_sentence(note), sels))
            note = None
        elif sels and out:
            out[-1] = (out[-1][0], out[-1][1] + sels)
    return out


def js_functions(js):
    """설명 주석이 붙은 함수(또는 주요 변수)를 뽑는다."""
    out = []
    lines = js.split('\n')
    note = []
    for line in lines:
        t = line.strip()
        if t.startswith('//'):
            note.append(t[2:].strip())
            continue
        m = re.match(r'(?:function\s+([A-Za-z_]\w*)|var\s+([A-Z_][A-Z0-9_]*|[a-z]\w*)\s*=\s*(?:\{|\[|function|\(function|Board|Chat))', t)
        if m and note:
            out.append((first_sentence(' '.join(note)), m.group(1) or m.group(2)))
        if t:
            note = []
    return out


def html_parts(text):
    css = ''.join(re.findall(r'<style>(.*?)</style>', text, flags=re.S))
    js = ''.join(re.findall(r'<script>(.*?)</script>', text, flags=re.S))
    return css, js


def py_parts(text):
    # 빌더 안의 스타일 묶음: 마크업이나 코드가 없는 u''' 문자열 전부(주석으로 시작하지 않는 것도)
    blocks = re.findall(r"u'''(.*?)'''", text, flags=re.S)
    css = ''.join(b for b in blocks if '{' in b and '<' not in b and 'function' not in b and 'var ' not in b)
    js = ''.join(re.findall(r"<script>(.*?)</script>", text, flags=re.S))
    return css, js


print('# Swift로 옮길 목록')
print()
print('디자인 시안 파일에서 `apple/parity/inventory.py`로 뽑은 표다. 한 줄이 옮겨야 할 한 가지(설명 주석이 붙은 스타일 묶음이나 함수)다.')
print('「Swift」에는 옮긴 파일, 「찍기」에는 대조할 때 쓰는 실행 인자, 「상태」에는 옮김 / 일부 / 아직 / 뺌(이유)을 적는다.')
print('기준: design 레포 `works/2026-11-apis-logo`의 지금 파일.')
print()
total = 0
for group, name, kind in SOURCES:
    text = read(name)
    if kind == 'html': css, js = html_parts(text)
    elif kind == 'py': css, js = py_parts(text)
    elif kind == 'css': css, js = text, ''
    else: css, js = '', text
    rows = []
    for note, sels in css_blocks(css):
        shown = ', '.join(sels[:4]) + (' 외 %d' % (len(sels) - 4) if len(sels) > 4 else '')
        rows.append(('스타일', note, '`' + shown.replace('|', '\\|') + '`'))
    for note, fn in js_functions(js):
        rows.append(('코드', note, '`' + fn + '`'))
    if not rows: continue
    print('## %s (`%s`)' % (group, name))
    print()
    print('| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |')
    print('|---|---|---|---|---|---|---|')
    for i, (k, note, where) in enumerate(rows, 1):
        print('| %d | %s | %s | %s |  |  | 아직 |' % (i, k, note.replace('|', '\\|'), where))
    print()
    total += len(rows)
print('합계 %d줄.' % total)
