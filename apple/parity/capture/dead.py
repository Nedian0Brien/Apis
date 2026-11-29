# -*- coding: utf-8 -*-
# 화면 구성 시안의 스타일에서, 모든 상태를 돌려 봐도 어떤 요소에도 닿지 않는 선택자를 찾는다. dead.json에 쓴다.
import io, re, json, subprocess, sys
h = io.open('../layout_try.html', encoding='utf-8').read()
a = h.index(u'/* 창을 페이지 폭에 맞춰 줄여 보인다 */'); b = h.index(u'</style>', a)
css = re.sub(r'/\*.*?\*/', u'', h[a:b], flags=re.S)
sels = []
for m in re.finditer(r'([^{}]+)\{[^{}]*\}', css):
    head = m.group(1).strip()
    if head.startswith(u'@') or head in (u'from', u'to') or head.endswith(u'%'): continue
    for s in head.split(u','):
        s = s.strip()
        if s and u'.page' not in s and not s.startswith(u':root'): sels.append(s)
sels = sorted(set(sels))
js = u'''
window.onerror=function(m,u,l){document.title="ERR "+m+" @"+l};
(function () {
  var SELS = %s, hit = {}, n = 0;
  function pick(k, v) { document.querySelector('.seg[data-key="' + k + '"] button[data-v="' + v + '"]').click(); }
  function base(s) { return s.replace(/::?(before|after|placeholder)/g, "").replace(/:(hover|focus-visible|focus|active)/g, ""); }
  ["pick", "bench", "browser", "files", "changes", "term", "chat", "none"].forEach(function (right) {
    pick("right", right);
    (right === "bench" ? ["work", "pin", "back"] : ["work"]).forEach(function (scene) {
      pick("bench", scene);
      ["1", "2", "3"].forEach(function (level) { pick("level", level);
        ["open", "mini"].forEach(function (rail) { pick("rail", rail);
          ["project", "state"].forEach(function (group) { pick("group", group);
            ["1728", "1440", "1180"].forEach(function (size) { pick("size", size); n++;
              SELS.forEach(function (s) { if (hit[s]) return; try { if (document.querySelector(base(s))) hit[s] = 1; } catch (e) { hit[s] = 1; } });
            }); }); }); });
    });
  });
  var dead = SELS.filter(function (s) { return !hit[s]; });
  var pre = document.createElement("pre"); pre.id = "dead"; pre.textContent = JSON.stringify(dead); document.body.appendChild(pre);
  if (!/ERR/.test(document.title)) document.title = "states " + n + " selectors " + SELS.length + " dead " + dead.length;
})();
''' % json.dumps(sels, ensure_ascii=False)
head = u'<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head><body>'
io.open('dead.html', 'w', encoding='utf-8').write(head + h + u'<script>' + js + u'</script></body></html>')
out = subprocess.run(["/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", "--headless=new", "--disable-gpu", "--window-size=1440,900", "--virtual-time-budget=20000", "--dump-dom", "file://" + __import__('os').getcwd() + "/dead.html"], capture_output=True, text=True).stdout
print(re.search(r'<title>([^<]*)</title>', out).group(1))
dead = json.loads(__import__('html').unescape(re.search(r'<pre id="dead">(.*?)</pre>', out, flags=re.S).group(1)))
io.open('dead.json', 'w', encoding='utf-8').write(json.dumps(dead, ensure_ascii=False, indent=0))
print(dead)
