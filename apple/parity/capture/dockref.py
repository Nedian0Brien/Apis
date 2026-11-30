# -*- coding: utf-8 -*-
"""입력 영역 대조 페이지: 합친 화면이 쓰는 채팅 부품의 받침(src/chat_kit의 dockNode)을 상태별로 그린다.

python3 dockref.py <design 작업 폴더> <출력 html> <상태: rest|work|more|pick|perm> <너비> <테마: light|dark>
요소마다 위치를 뜨는 식은 DUMP에 있다: node cdp2.mjs file://<출력> 800 "$(python3 dockref.py --dump)" shot.png
"""
import io, os, re, sys

DUMP = r'''JSON.stringify((function(){var col=document.getElementById("col"),o=col.getBoundingClientRect(),out={};
["dock","obj","head","dq","cap","halt","blank","inner","queue","qi","atts","row","ib","send","picks","what","choose","choice"].forEach(function(n){
 var all=col.querySelectorAll(".ch-"+n);if(!all.length)return;out[n]=[].map.call(all,function(e){var r=e.getBoundingClientRect();return [+(r.left-o.left).toFixed(2),+(r.top-o.top).toFixed(2),+r.width.toFixed(2),+r.height.toFixed(2)]});});
var ta=col.querySelector("textarea");if(ta){var r=ta.getBoundingClientRect();out.textarea=[[+(r.left-o.left).toFixed(2),+(r.top-o.top).toFixed(2),+r.width.toFixed(2),+r.height.toFixed(2)]];}
return out;})())'''

if sys.argv[1:] == ['--dump']:
    print(DUMP); sys.exit(0)

design, out, state, width, look = sys.argv[1:6]
sys.path.insert(0, os.path.join(design, 'src'))
import chat_kit


def read(name): return io.open(os.path.join(design, name), encoding='utf-8').read()


def blocks(text):
    return '\n'.join(m.group(0) for m in re.finditer(r'(?:^|\n)(:root, \.page\[data-look="light"\]|@media \(prefers-color-scheme:dark\)|:root\[data-theme="dark"\], \.page\[data-look="dark"\])\s*\{(?:[^{}]|\{[^{}]*\})*\}', text))


tokens = blocks(read('chat-input.html')) + '\n' + blocks(read('src/canvas_hand.css'))
script = chat_kit.js() + read('src/scenario.js') + u'''
  var col = document.getElementById("col"), state = "%(state)s";
  var dock = Chat.dock({ question: "무엇을 할까요?", caption: ["Fable 5.2", " · Claude Code · 고칠 때 묻지 않음"], placeholder: "지시를 적거나 말하세요" });
  col.appendChild(dock);
  var PERM = { kind: "perm", q: "이 명령을 실행해도 될까요?", where: "~/project/summary-api", code: "./scripts/publish-docs.sh --prod" };
  if (state === "work") dock.working(true);
  if (state === "more") { dock.working(true, "덧붙일 말이 있나요?"); dock.queued(["단추 옆 안내 문구도 같은 말로 맞춰 줘."]); }
  if (state === "pick") { dock.working(true); dock.ask(SCENARIO_ASK_PICK, function () {}); }
  if (state === "perm") { dock.working(true); dock.ask(PERM, function () {}); }
  dock.classList.remove("ch-drawing");
  dock.trace();
''' % {'state': state}
html = u'''<!doctype html><html><head><meta charset="utf-8"><style>
%s
:root{--text:-apple-system,BlinkMacSystemFont,"SF Pro Text","Apple SD Gothic Neo","Segoe UI",sans-serif; --mono:ui-monospace,"SF Mono",Menlo,monospace;}
*{box-sizing:border-box}
html,body{margin:0}
body{background:var(--panel);color:var(--fg);font-family:var(--text);font-size:15.5px;line-height:1.62}
svg{display:block}
.page{background:var(--panel);color:var(--fg);padding:30px 0 40px}
#col{--rail:68px;--mk:54px;width:%spx;margin-left:40px;font-size:15.5px;line-height:1.62}
.ch-dock *{animation:none!important}
%s
</style></head><body><div class="page" data-look="%s"><div id="col"></div></div>
<script>(function(){
%s
})();</script></body></html>''' % (tokens, width, chat_kit.css(False), look, script)
io.open(out, 'w', encoding='utf-8').write(html)
