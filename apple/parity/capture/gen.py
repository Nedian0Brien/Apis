# -*- coding: utf-8 -*-
# 화면 구성 시안의 상태별 페이지를 만든다: python3 gen.py <원본> <폴더>. 한 줄에 "이름 폭 높이"를 낸다.
import io, os, sys
src_path, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
head = u'<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head><body><script>window.setTimeout=function(){return 0};window.setInterval=function(){return 0};</script>'
src = io.open(src_path, encoding='utf-8').read()
pre = u'history.replaceState(null,"","#still");window.onerror=function(m,u,l){document.title="ERR "+m+" @"+l};function pick(k,v){document.querySelector(\'.seg[data-key="\'+k+\'"] button[data-v="\'+v+\'"]\').click()}'
hide = u'for(const q of [".bar","h1",".lead"])document.querySelector(q).style.display="none";document.querySelector(".wrap").style.cssText="max-width:none;padding:0";document.querySelector(".fit").style.cssText="border:0;border-radius:0;box-shadow:none";'
SIZE = {'1728': (1728, 1080), '1440': (1440, 900), '1180': (1180, 780)}
cases = {}
for tab in ['pick', 'browser', 'files', 'changes', 'term', 'chat', 'none']:
    cases['t-' + tab] = [('right', tab)]
cases['t-mini'] = [('right', 'changes'), ('rail', 'mini')]
cases['t-dark'] = [('right', 'changes'), ('look', 'dark')]
cases['t-dark2'] = [('right', 'browser'), ('look', 'dark')]
for tab in ['browser', 'files', 'changes', 'term', 'chat']:
    cases['t-1180-' + tab] = [('right', tab), ('size', '1180'), ('look', 'dark')]
cases['t-state'] = [('right', 'files'), ('group', 'state')]
for scene in ['work', 'ask', 'pin', 'back']:
    for size in ['1728', '1440', '1180']:
        for look in ['light', 'dark']:
            cases['b-%s-%s-%s' % (scene, size, look)] = [('right', 'bench'), ('bench', scene), ('size', size), ('look', look)]
    cases['b-%s-mini' % scene] = [('right', 'bench'), ('bench', scene), ('rail', 'mini')]
for size in ['1728', '1440', '1180']:
    for look in ['light', 'dark']:
        cases['k-%s-%s' % (size, look)] = [('right', 'bench'), ('bench', 'work'), ('level', '0'), ('size', size), ('look', look)]
cases['k-idle'] = [('right', 'none'), ('level', '0')]
for lv in ['2', '3']:
    cases['b-level%s' % lv] = [('right', 'bench'), ('bench', 'pin'), ('level', lv)]
    cases['t-level%s' % lv] = [('right', 'none'), ('level', lv)]
has_level = u'data-key="level"' in src
for n, ps in cases.items():
    if not has_level and any(p[0] == 'level' for p in ps): continue
    d = dict(ps)
    size = d.get('size', '1440')
    js = u''.join(u'pick("%s","%s");' % p for p in ps if p[0] != 'size')
    if 'look' not in d: js += u'pick("look","light");'
    js += u'pick("size","%s");' % size
    io.open(os.path.join(out, n + '.html'), 'w', encoding='utf-8').write(head + src + u'<script>' + pre + hide + js + u'window.dispatchEvent(new Event("resize"));document.querySelector(\'.seg[data-key="size"] button[data-v="%s"]\').click();if(!/ERR/.test(document.title))document.title="ok"</script></body></html>' % size)
    print(n, SIZE[size][0], SIZE[size][1])
