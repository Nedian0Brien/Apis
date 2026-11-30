# -*- coding: utf-8 -*-
"""대화 줄 대조 페이지: 화면 구성·작업대가 쓰는 채팅 부품(src/chat_kit)으로 대화 기둥 하나를 그린다.

python3 chatref.py <design 작업 폴더> <출력 html> <예시: scenario|tools|live> <단계: 1|2|3> <너비> <테마: light|dark> [펼친 카드: 0,3]

줄마다 위치를 뜨는 식은 DUMP에 있다: node cdp2.mjs file://<출력> 800 "$(python3 chatref.py --dump)" shot.png
"""
import io, os, re, sys

DUMP = r'''JSON.stringify((function(){var col=document.getElementById("col"),o=col.getBoundingClientRect(),out=[];
document.querySelectorAll("#col .ch-r").forEach(function(n){var r=n.getBoundingClientRect();if(!r.height)return;for(var f=n.parentElement;f&&f!==col;f=f.parentElement){if(f.classList.contains("ch-fold")&&f.getBoundingClientRect().height<.5)return;}
out.push({c:n.className.replace(/ch-/g,"").replace(/\b(r|ok|turn|land|run|mv|wait|enter|live)\b/g,"").replace(/\s+/g," ").trim(),y:+(r.top-o.top).toFixed(2),h:+r.height.toFixed(2)});});
out.push({c:"END",y:0,h:+o.height.toFixed(2)});return out;})())'''

if sys.argv[1:] == ['--dump']:
    print(DUMP); sys.exit(0)

design, out, fixture, level, width, look = sys.argv[1:7]
full = sys.argv[7] if len(sys.argv) > 7 else ''
sys.path.insert(0, os.path.join(design, 'src'))
import chat_kit


def read(name): return io.open(os.path.join(design, name), encoding='utf-8').read()


def blocks(text):
    """토큰 블록(밝은 것, 어두운 것) 원문."""
    return '\n'.join(m.group(0) for m in re.finditer(r'(?:^|\n)(:root, \.page\[data-look="light"\]|@media \(prefers-color-scheme:dark\)|:root\[data-theme="dark"\], \.page\[data-look="dark"\])\s*\{(?:[^{}]|\{[^{}]*\})*\}', text))


tokens = blocks(read('chat-input.html')) + '\n' + blocks(read('src/canvas_hand.css'))
# 접는 움직임의 이징은 확대 단계 시안의 값이다(합친 화면에는 --ease가 정의되어 있지 않다)
ease = re.search(r'--ease:[^;]+;', read('chat-levels.html')).group(0)
tools = read('chat-tools.html')
steps = chat_kit.part(tools, '  var STEPS = [', '\n  ];') + '\n  ];\n'
script = chat_kit.js() + read('src/scenario.js') + steps + u'''
  var col = document.getElementById("col"), level = %(level)s, fixture = "%(fixture)s", full = "%(full)s".split(",").filter(Boolean).map(Number);
  var turns = fixture === "tools" ? [{ id: "tools", request: "서버에서 요약 API가 500 오류를 내. 고쳐 줘.", time: "1분 42초", tokens: "18.2k 토큰", steps: STEPS }] : SCENARIO;
  turns.forEach(function (turn, i) {
    var last = i === turns.length - 1;
    var opts = { view: last || level === 3 ? "O" : level === 2 ? "M" : "A" };
    // live: 마지막 턴이 여섯째 걸음까지 와서 일하는 중
    if (fixture === "live" && last) opts.upto = 6;
    col.appendChild(Chat.turnOf(turn, opts));
  });
  var cards = col.querySelectorAll(".ch-tb");
  full.forEach(function (i) { var more = cards[i] && cards[i].querySelector(".ch-more"); if (more) more.click(); });
''' % {'level': level, 'fixture': fixture, 'full': full}
html = u'''<!doctype html><html><head><meta charset="utf-8"><style>
%s
:root{%s --text:-apple-system,BlinkMacSystemFont,"SF Pro Text","Apple SD Gothic Neo","Segoe UI",sans-serif; --mono:ui-monospace,"SF Mono",Menlo,monospace;}
*{box-sizing:border-box}
html,body{margin:0}
body{background:var(--panel);color:var(--fg);font-family:-apple-system,BlinkMacSystemFont,"SF Pro Text","Apple SD Gothic Neo","Segoe UI",sans-serif;font-size:15.5px;line-height:1.62}
svg{display:block}
code{font-family:ui-monospace,"SF Mono",Menlo,monospace}
.page{background:var(--panel);color:var(--fg);padding:30px 0}
#col{--rail:68px;--mk:54px;width:%spx;margin-left:40px;font-size:15.5px;line-height:1.62}
.ch-fold,.ch-req::after,.ch-work::after,.ch-answer::after{transition:none!important}
%s
</style></head><body><div class="page" data-look="%s"><div id="col"></div></div>
<script>(function(){
%s
})();</script></body></html>''' % (tokens, ease, width, chat_kit.css(False), look, script)
io.open(out, 'w', encoding='utf-8').write(html)
