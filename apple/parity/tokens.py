# -*- coding: utf-8 -*-
"""시안의 색 토큰(CSS 변수)을 두 테마 값 그대로 Swift 상수로 만든다.

python3 apple/parity/tokens.py [design 작업 폴더] > apple/Prototype/Tokens.swift

라이트 값은 `:root, .page[data-look="light"]` 블록, 다크 값은 `:root[data-theme="dark"], .page[data-look="dark"]` 블록에서 읽는다.
색(#rrggbb, rgba)은 `ThemeColor`로, 그림자(box-shadow 목록)는 `ThemeShadow`로 만든다. 숫자 토큰(--mark-metal 등)은 뺀다.
"""
import io, os, re, sys

DESIGN = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser('~/design/works/2026-11-apis-logo')
# 읽는 차례가 곧 우선순위다(뒤에 오는 파일이 같은 이름을 덮는다)
FILES = ['chat-input.html', 'src/chat_kit.css', 'src/canvas.css', 'src/canvas_hand.css']


def blocks(text, head):
    out = {}
    for m in re.finditer(re.escape(head) + r'\s*\{(.*?)\}', text, flags=re.S):
        for name, value in re.findall(r'--([\w-]+)\s*:\s*([^;]+);?', m.group(1)):
            out[name] = value.strip()
    return out


def camel(name):
    parts = name.split('-')
    s = parts[0] + ''.join(p[:1].upper() + p[1:] for p in parts[1:])
    return {'in': 'inner', 'default': 'defaultColor'}.get(s, s)


def num(x):
    x = x.strip()
    if x.startswith('-.'): return '-0' + x[1:]
    return '0' + x if x.startswith('.') else x


def color(v):
    v = v.strip()
    m = re.match(r'^#([0-9a-fA-F]{6})$', v)
    if m: return 'Color(hex: 0x%s)' % m.group(1).lower()
    m = re.match(r'^rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)$', v)
    if m:
        r, g, b, a = m.groups()
        return 'Color(.sRGB, red: %s / 255, green: %s / 255, blue: %s / 255, opacity: %s)' % (r, g, b, num(a))
    return None


def shadow(v):
    items = []
    for part in re.split(r',(?![^()]*\))', v):
        m = re.match(r'^\s*(-?[\d.]+)(?:px)?\s+(-?[\d.]+)(?:px)?\s+(-?[\d.]+)(?:px)?(?:\s+(-?[\d.]+)px)?\s+(rgba\([^)]*\)|#[0-9a-fA-F]{6})\s*$', part)
        if not m: return None
        x, y, blur, spread, c = m.groups()
        items.append('.init(x: %s, y: %s, blur: %s, color: %s)' % (num(x), num(y), num(blur), color(c)))
    return '[' + ', '.join(items) + ']'


light, dark, origin = {}, {}, {}
for f in FILES:
    t = io.open(os.path.join(DESIGN, f), encoding='utf-8').read()
    for k, v in blocks(t, ':root, .page[data-look="light"]').items(): light[k] = v; origin[k] = f
    for k, v in blocks(t, ':root[data-theme="dark"], .page[data-look="dark"]').items(): dark[k] = v

print('// 이 파일은 apple/parity/tokens.py가 만든다. 손으로 고치지 말고 시안을 고친 뒤 다시 만든다.')
print('// 출처: design 레포 works/2026-11-apis-logo의 %s' % ', '.join(FILES))
print('import SwiftUI')
print()
print('/// 시안의 색 토큰. 이름은 CSS 변수 이름을 낙타 꼴로 바꾼 것이다(--accent-text → accentText).')
print('enum Tok {')
for k in light:
    lv, dv = light[k], dark.get(k, light[k])
    lc, dc = color(lv), color(dv)
    if lc and dc:
        print('    /// --%s (%s)' % (k, origin[k]))
        print('    static let %s = ThemeColor(light: %s, dark: %s)' % (camel(k), lc, dc))
        continue
    ls, ds = shadow(lv), shadow(dv)
    if ls and ds:
        print('    /// --%s (%s)' % (k, origin[k]))
        print('    static let %s = ThemeShadow(light: %s, dark: %s)' % (camel(k), ls, ds))
print('}')
