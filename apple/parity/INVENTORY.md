# Swift로 옮길 목록

디자인 시안 파일에서 `apple/parity/inventory.py`로 뽑은 표다. 한 줄이 옮겨야 할 한 가지(설명 주석이 붙은 스타일 묶음이나 함수)다.
「Swift」에는 옮긴 파일, 「찍기」에는 대조할 때 쓰는 실행 인자, 「상태」에는 옮김 / 일부 / 아직 / 뺌(이유)을 적는다.
기준: design 레포 `works/2026-11-apis-logo`의 지금 파일.

## 마크 (`mark-alive.html`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 배치: 위는 마크 하나가 서는 무대와 상태 단추, 아래는 마크가 일하는 대상 위를 날아다니는 장면. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"], :root 외 19` | Tokens.swift |  | 옮김(색 토큰). 무대 배치는 뺌(시안 페이지의 장치) |
| 2 | 스타일 | 채팅의 끝부분 | `.chat, .r, .r::before, .req::before 외 9` |  |  | 뺌(시안 페이지의 대화 견본, 대화 줄은 chat-levels 기준으로 2단계) |
| 3 | 스타일 | 마크: 두 테마의 그림을 겹쳐 두고 테마에 맞는 쪽만 보인다. | `.mark, .mark::before, .mark svg,.m-light, .m-metal 외 12` | ApisMark.swift | -marksheet | 옮김 |
| 4 | 스타일 | 듣는 중(제안): 글을 쓰거나 말하는 동안 입력창을 향한 면이 밝아진다 | `.mark[data-state="listening"] .glow.f1, .mark[data-state="listening"][data-live] .glow.f1, @keyframes hear` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 5 | 스타일 | 새로 생기는 줄은 높이로 열린다 | `.grow, .grow.open, .grow > div, h2` | ChatLayout(grow), ChatMotion.grow | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 6 | 스타일 | 마크의 몸: 자리(--bx, --by), 기울기(--tilt), 눈의 자리(--gx, --gy) | `.cr, .cr .mark` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 7 | 스타일 | 마크는 불투명한 물체다. | `.cr .mark::before, .cr .core, .cr.blink .core, .cr.nod .mark 외 16` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 8 | 스타일 | 가운데 눈 자리의 글자: 자는 중 zzz, 물어볼 것이 있음 ?, 실패 !, 말하는 중 점 세 개. | `.glyph, .cr[data-glyph] .glyph, .cr[data-glyph] .core, .glyph .dots 외 11` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 9 | 스타일 | 말하는 중: 가볍게 끄덕이며 점 세 개가 차례로 뛴다. | `.cr[data-mood="speak"] .mark` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 10 | 스타일 | 자는 중: 수면 모자를 쓰고 눈을 감은 채 느리게 숨 쉰다. | `.mark svg.nightcap, .cr[data-mood="sleep"] .mark svg.nightcap` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 11 | 스타일 | 모자의 색: 라이트는 페일 티타늄 마크에 맞춘 슬레이트 블루 천과 흰 단, 다크는 차콜 천과 밝은 회색 단. | `.nightcap, .nc-cast, .nc-crease, .nc-sheen 외 10` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 12 | 스타일 | 깨어 있음, 듣는 중, 마침: 숨 | `.cr[data-mood="awake"] .core,.cr[data-mood="listen"] .core,.cr[data-mood="done"] .core,.cr[data-mood="ask"] .core, @keyframes breath` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 13 | 스타일 | 생각하는 중: 위를 보며 눈을 굴린다 | `.cr[data-mood="think"] .mark, @keyframes muse, .cr[data-mood="think"] .core, @keyframes ponder` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 14 | 스타일 | 생성 중(생각하는 중, 말하는 중): 면이 물결처럼 차례로 솟았다 | `.cr[data-mood="think"] .mark,.cr[data-mood="speak"] .mark, .cr[data-mood="think"] .fc,.cr[data-mood="speak"] .fc, .cr[data-mood="think"] .glow,.cr[data-mood="speak"] .glow, @keyframes swell 외 1` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 15 | 스타일 | 일하는 중: 몸을 까딱인다. | `.cr[data-mood="work"] .mark, @keyframes bob` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 16 | 스타일 | 준비 중: 에이전트를 시작하거나 세션을 불러오는 동안 빛이 한 면씩 돈다. | `.cr[data-mood="prep"] .glow, @keyframes sweep` | Mood.prep, MarkMotion.sweep | -marksheet | 옮김 |
| 17 | 스타일 | 물어볼 것이 있음: 가끔 폴짝 뛰며 고개를 흔들어 부른다 | `.cr[data-mood="ask"] .mark, @keyframes hey` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 18 | 스타일 | 실패: 움찔한 뒤 고개를 떨군다 | `.cr[data-mood="fail"] .mark, @keyframes wince` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 19 | 스타일 | 움직이지 않는 쪽은 그 자세로 멈춘다 | `.cr.frozen,.cr.frozen *` | Creature.swift |  | 뺌(결정 바뀜: 마크는 저마다 움직임, 박자 어긋내기로 옮김) |
| 20 | 스타일 | 무대: 마크 하나 | `.states, .stand, .stand::after, .cap` |  |  | 뺌(시안 페이지의 무대와 상태 단추) |
| 21 | 스타일 | 일하는 모습: 왼쪽은 대화, 오른쪽은 에이전트가 보는 대상 | `.job, .jobhead, .desk, .talk 외 26` | Flyer, BenchPane(일하는 모습은 작업대에 합친 모습으로 옮김) | -livefilm 0.2~16초 | 옮김(마크 시안의 일하는 장면은 작업대 재생으로 합쳐짐) |
| 22 | 스타일 | 날아다니는 마크 | `.fly, .fly::after, .fly.away::after, .fly.moving::after 외 10` | Flyer, BenchPane(일하는 모습은 작업대에 합친 모습으로 옮김) | -livefilm 0.2~16초 | 옮김(마크 시안의 일하는 장면은 작업대 재생으로 합쳐짐) |
| 23 | 코드 | 마크. | `RANK` | ApisMark.swift | -marksheet | 옮김 |
| 24 | 코드 | 면 하나의 묶음. | `faceGroup` | ApisMark.swift | -marksheet | 옮김 |
| 25 | 코드 | 라이트 테마의 마크: 페일 티타늄. | `lightMark` | ApisMark.swift | -marksheet | 옮김 |
| 26 | 코드 | 상태마다: 이름, 마크의 상태(색과 빛), 눈이 쉬는 자리, 언제 이러는지. | `MOODS` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 27 | 코드 | quiet: 상태만 바꾸고 마침의 폴짝·훑는 빛 같은 한 번의 몸짓은 하지 않는다(칸반에 처음 놓을 때) | `feel` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 28 | 코드 | 깨어 있을 때 스스로 하는 짓. | `fidget` | Creature.swift | -marksheet -marktime 1.0 | 옮김 |
| 29 | 코드 | 날아가는 자리: 대상의 왼쪽 위 모서리 바깥. | `spot` | Flyer.spot(대상 왼쪽 위 바깥 -14,-8), BenchRun.apply | -livefilm | 옮김(작업대 재생) |
| 30 | 코드 | 요청을 받고, 화면을 살피고, 코드를 고치고, 다시 화면으로 확인한 뒤 돌아와 알린다. | `run` | Flyer.spot(대상 왼쪽 위 바깥 -14,-8), BenchRun.apply | -livefilm | 옮김(작업대 재생) |

## 대화 줄: 확대 단계와 접기 (`chat-levels.html`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 배치: 턴 접기 시안과 같은 한 기둥. | `:root, @media (prefers-color-scheme:dark), :root[data-theme="dark"]` | Tokens.swift, ChatMetrics | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 2 | 스타일 | 이 페이지의 테마 단추로 고른 모습. | `.page[data-look="light"], .page[data-look="dark"], *, html,body 외 6` | - | - | 뺌(시안 페이지의 장치: 테마·단계 단추는 -theme, 확대 값이 맡음) |
| 3 | 스타일 | 조작 줄 | `.bar, .pick, .pick > span, .seg 외 8` | - | - | 뺌(시안 페이지의 장치: 테마·단계 단추는 -theme, 확대 값이 맡음) |
| 4 | 스타일 | 선: 줄마다 | `.r, .r::before, .turn:first-child .req::before, .req 외 2` | TurnView.rail, RingNode, Bubble | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 5 | 스타일 | 작업 줄 | `.work` | WorkStrip, DotNode, RingNode | chatref ↔ -chatsheet, 줄 위치 ±0.5, -hover | 옮김 |
| 6 | 스타일 | 접힌 구간: 선은 그대로 이어지고, 선 왼쪽의 꺾쇠가 요청의 고리와 답의 점을 잇는다. | `.req::after,.work::after,.answer::after, .req::after, .work::after, .answer::after 외 1` | FoldBracket | chatref ↔ -chatsheet, 줄 위치 ±0.5 (단계 1) | 옮김 |
| 7 | 스타일 | 꺾쇠도 누를 수 있다. | `.upper, .hit, .upper > .hit, .answer > .hit 외 4` | ChatLayout.target(.bracket), TurnView 누르는 자리 바탕 | -hover t1 -hoverat bracket | 옮김 |
| 8 | 스타일 | 노드를 꺾쇠보다 | `.ring,.dot, .strip, .work:hover .strip, .work:focus-visible .strip 외 8` | WorkStrip, DotNode, RingNode | chatref ↔ -chatsheet, 줄 위치 ±0.5, -hover | 옮김 |
| 9 | 스타일 | 접히는 블록: 높이와 투명도가 함께 0.18초 | `.fold, .fold.on, .clip, .body 외 14` | FoldPin, ChatMetrics.foldCurve, TurnView.process, ToolRun | -film | 옮김 |
| 10 | 스타일 | 묶은 도구 줄(사이에 한 말 단계): 이어서 쓴 도구를 한 줄로 | `.pack, .mini, .mini svg, .mini .ic` | ToolRun.pack, HexBadge(22×24) | chatref ↔ -chatsheet, 줄 위치 ±0.5 (단계 2) | 옮김 |
| 11 | 스타일 | 답: 에이전트의 마지막 메시지. | `.answer, .answer .dot, .turn:last-of-type .answer, .end 외 15` | TurnView 답, ChatMetrics.answer* | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김(선 끝의 .end·.mark는 3단계 입력 영역) |
| 12 | 코드 | 걸음의 마지막 말이 그 턴의 답이다(에이전트의 작업 완료 보고). | `TURNS` | Scenario.turns | - | 뺌(합친 화면은 scenario.js의 예시를 쓴다) |
| 13 | 코드 | 라이트 테마의 마크: 페일 티타늄(T3). | `lightMark` | MarkRenderer.drawLight | 1단계 -marksheet | 옮김(1단계) |
| 14 | 코드 | 이어서 쓴 도구를 아이콘과 결과만 남겨 한 줄로 묶는다. | `packRow` | ToolRun.pack, HexBadge(22×24) | chatref ↔ -chatsheet, 줄 위치 ±0.5 (단계 2) | 옮김 |
| 15 | 코드 | 단계가 정하는 기본 모습. | `base` | ZoomModel.base·fold, -chatlevel | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |

## 대화 줄: 도구 기록 (`chat-tools.html`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 배치: 합의한 채팅의 한 턴을 과정까지 펼친 모습. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"], :root 외 45` | Tokens.swift, ChatMetrics | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 2 | 스타일 | 도구 한 번 | `.tool, .hex, .hex svg, .hex .ic 외 7` | HexBadge, ToolRun.list | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 3 | 스타일 | 대상은 꼬리표에 담는다: 옅은 바탕, 앞에 작은 그림. | `.tc, .tc .dir, .tc .nm,.tc .bin,.tc .q, .tc .gl` | ToolCard.target, targetParts | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 4 | 스타일 | 도구마다 | `.tool[data-kind="read"], .tool[data-kind="search"], .tool[data-kind="terminal"], .tool[data-kind="edit"] 외 1` | ToolKind.tint, ToolCard | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 5 | 스타일 | 색 꼬리표: 꼬리표의 바탕과 그림, 도구 이름, 선 위 육각형 안의 그림이 그 도구의 색을 띤다. | `.tc, .tc .gl,.tn, .tool:not(.fail) .hex, .ts 외 5` | ToolKind.tint, ToolCard | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 6 | 스타일 | 고친 줄 수를 다섯 칸으로 나눠 보인다 | `.sq, .sq i, .sq .p, .sq .m` | ToolCard.result | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 7 | 스타일 | 테스트의 통과와 실패 비율 | `.ratio, .ratio .p, .ratio .m, .tb 외 14` | ToolCard.meta·content, ChatLayout.cardBox(더 보기·줄이기) | chatref ↔ -chatsheet, 줄 위치 ±0.5, -full 1,2,3 | 옮김 |
| 8 | 스타일 | 도구마다 | `[data-style="b"] .tool, [data-style="b"] .t, [data-style="b"] .th, [data-style="b"] .tb 외 8` | ToolCard | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 9 | 코드 | 한 턴의 걸음. | `STEPS` | Scenario.toolsTurn | -chatfixture tools | 옮김 |
| 10 | 코드 | 라이트 테마의 마크: 페일 티타늄. | `lightMark` | MarkRenderer.drawLight | 1단계 -marksheet | 옮김(1단계) |
| 11 | 코드 | 내용 블록. | `block` | ToolCard.meta·content, ChatLayout.cardBox(더 보기·줄이기) | chatref ↔ -chatsheet, 줄 위치 ±0.5, -full 1,2,3 | 옮김 |
| 12 | 코드 | 대상. | `target` | ToolCard.target, targetParts | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |

## 대화 줄: 움직임 (`chat-motion.html`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 검은 바탕 한 가지 모습으로 고정한다. | `:root` | - | - | 뺌(시안 페이지의 장치: 검은 바탕 한 가지로 고정한 페이지) |
| 2 | 스타일 | 멀리서 빠르게 와서 천천히 멎는 이동 | `*, body, .wrap, h1 외 10` | ChatMotion.glide·soft | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 3 | 스타일 | 세로 선: 로고가 지나온 길. | `.trail, .trail::after, .turn.live .trail::after` | TurnView(live 빛) | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 4 | 스타일 | 로고 오브젝트 | `.head, .head::before, .head::after, .head[data-state="running"]::after 외 4` | MarkMotion.settle(움츠림), 레일 마크 | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김(마크 모습은 살아 있는 마크 시안) |
| 5 | 스타일 | 남겨진 흔적: 메시지는 작은 원, 도구는 아이콘이 든 육각형 | `.trace, .trace.on, .trace.dot, .trace.chip 외 9` | LandingDot, RailHex(물결) | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 6 | 스타일 | 글: 낱말마다 | `.row, .row.say, .row.say p, .w 외 1` | WordReveal, FlowWords | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 7 | 스타일 | 도구 줄: 실행하는 동안 명령 위로 빛이 지나간다 | `.row.tool, .row.tool.on, .row.tool code, .row.tool code::after 외 8` | ToolRun(enter), Shimmer, ToolCard(shown) | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 8 | 스타일 | 마크: 상태별 가운데 셀 색과 면에 얹는 빛 | `.mk, .mk svg, .mk[data-state="running"], .mk[data-state="attention"] 외 16` | MarkRenderer, CreatureView | 1단계 -marksheet | 옮김(1단계: 마크는 뒤의 결정인 mark-alive 시안으로) |
| 9 | 스타일 | 도구 아이콘은 선이 그려지며 나타난다 | `.ico *, .ico.draw *, .fast .head,.fast .trail,.fast .row,.fast .trace,.fast .row.tool span,.fast .w,.fast .user,.fast .ico *, .fast .trace.on::after,.fast .trace.chip.on .rp 외 2` | MarkRenderer.drawIcon, RailHex(trim) | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 10 | 코드 | 로고 오브젝트. | `Mark` | MarkRenderer, CreatureView | 1단계 -marksheet | 옮김(1단계: 마크는 뒤의 결정인 mark-alive 시안으로) |

## 입력 영역 (`chat-input.html`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 배치: 채팅의 끝부분과, 선 끝의 마크가 묻는 영역. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"], :root 외 19` | Tokens.swift, DockMetrics | dockref.py ↔ -docksheet, 앱 -snapshot | 옮김 |
| 2 | 스타일 | 채팅의 끝부분 | `.chat, .r, .r::before, .req::before 외 9` | - | - | 뺌(시안 페이지의 대화 견본) |
| 3 | 스타일 | 마크: 두 테마의 그림을 겹쳐 두고 테마에 맞는 쪽만 보인다. | `.mark, .mark::before, .mark svg,.m-light, .m-metal 외 12` | MarkRenderer(1단계) | 1단계 -marksheet | 옮김(1단계) |
| 4 | 스타일 | 듣는 중(제안): 글을 쓰거나 말하는 동안 입력창을 향한 면이 밝아진다 | `.mark[data-state="listening"] .glow.f1, .mark[data-state="listening"][data-live] .glow.f1, @keyframes hear` | Mood.listen(듣는 중), ZoomModel.railMood | -marksheet | 옮김 |
| 5 | 스타일 | 새로 생기는 줄은 높이로 열린다(채팅의 접기와 같은 움직임) | `.grow, .grow.open, .grow > div, .still .grow` | ChatMotion.grow | -livefilm(재생 중 받침) | 옮김 |
| 6 | 스타일 | 마크: 누를 수 있는 물체 | `.dock, .dock::before, .obj, .obj:active 외 4` | DockView(마크 자리), RailMark(포인터·누름), CreatureView.backCorner | 앱 -snapshot | 옮김 |
| 7 | 스타일 | 선 위: 마크의 물음. | `.head, .q, .q.soft, .q span 외 11` | DockView.head·question(낱말) | dockref.py ↔ -docksheet, 앱 -snapshot, -livefilm(재생 중 받침) | 옮김 |
| 8 | 스타일 | 선 아래: 채우는 자리 | `.blank, .blank[hidden], .inner` | DockView.tray·inner | dockref.py ↔ -docksheet, 앱 -snapshot | 옮김 |
| 9 | 스타일 | 받침: 마크가 빛의 선으로 그려 낸 판. | `.blank::before, .blank > .inner` | DockView.tray·inner | dockref.py ↔ -docksheet, 앱 -snapshot | 옮김 |
| 10 | 스타일 | 선: 마크(왼쪽 위 모서리)에서 나와 시계 방향으로 한 바퀴 돌아 마크로 돌아오는 선 하나다. | `.frame, .frame path, .ln, .hf 외 1` | DockLine.outline·halves | -livefilm(재생 중 받침) | 옮김 |
| 11 | 스타일 | 나올 때: 빛의 선이 한 획으로 윤곽을 그리고(0.6초), 선이 닫히면 그 안이 받침으로 차오른다. | `.drawing .ln, .drawing .blank::before` | DockMotion.draw, DockLine | -livefilm(재생 중 받침)(12.9초) | 옮김 |
| 12 | 스타일 | 전달할 때: 받침의 면이 걷혀 다시 선이 되고, 빛이 채운 것을 싣고 전달 단추 쪽에서 두 갈래로 마크에 감겨 들어간다 | `.reeling .blank::before, .reeling .hf,.reeling .lt, .reeling .inner, @keyframes draw 외 4` | DockMotion.reel, DockLine | -livefilm(재생 중 받침) -liveanswer 13.2,0 | 옮김 |
| 13 | 스타일 | 주소 끝의 #draw, #reel은 그 움직임의 중간에서 멈추고, #still은 움직임 없이 끝 모습이다 | `.hold-draw .drawing .ln, .hold-draw .drawing .blank::before, .hold-draw .drawing .q span,.hold-draw .drawing .cap,.hold-draw .drawing .inner, .hold-reel .reeling .hf,.hold-reel .reeling .lt 외 12` | - | - | 뺌(시안 페이지의 장치: 움직임 중간에 멈추기는 -livefilm이 맡음) |
| 14 | 스타일 | 전달: 채운 것을 마크에게 넘긴다 | `.send, .send:hover, .send svg, .send[disabled]` | DockView(전달 단추) | dockref.py ↔ -docksheet, 앱 -snapshot | 옮김 |
| 15 | 스타일 | 멈춤: 일하는 동안 선 위 오른쪽 끝, 늘 같은 자리에 있다. | `.halt, .halt svg, .halt:hover, .halt:focus-visible 외 1` | DockView.head(멈춤), ZoomModel.halt | dockref.py ↔ -docksheet, 앱 -snapshot | 옮김 |
| 16 | 스타일 | 받침 위에 쌓인 것: 일하는 동안 전달한 글. | `.queue, .queue:empty, .qi, .qi > span 외 8` | QueueRow, ZoomModel.enqueue | dockref.py ↔ -docksheet, 앱 -snapshot(more) | 옮김 |
| 17 | 스타일 | 답 받기: 마크가 고를 것을 받침에 올려 내민다. | `.asking .ln,.asking .lt, .asking .queue, .picks, .picks + .queue + .atts + textarea,.picks + .queue + .atts:empty + textarea` | PicksView, DockLine(모래색) | dockref.py ↔ -docksheet, 앱 -snapshot(pick·perm) | 옮김 |
| 18 | 스타일 | 실행 허가: 실행할 것을 그대로 올린다. | `.what, .what small, .what code, .choose 외 5` | PicksView(허가) | dockref.py ↔ -docksheet, 앱 -snapshot(perm) | 옮김 |
| 19 | 스타일 | 결정 요청: 선택지마다 | `.choice, .choice:hover, .choice .knob, .multi .choice .knob 외 6` | PicksView(결정) | dockref.py ↔ -docksheet, 앱 -snapshot(pick) | 옮김 |
| 20 | 스타일 | 일하는 동안 사람이 끼워 넣은 말: 요청과 같은 고리와 말풍선. | `.req.reply, .req.reply::before, .req.reply .ring` | TurnView 사람이 답한 말(2단계) | 2단계 | 옮김 |
| 21 | 스타일 | 꼬리표: 채팅의 도구 기록과 같은 모양 | `.tg, .tg svg, .tg .dir, .tg b 외 3` | - | - | 뺌(시안에서 부르는 곳이 없음: attach 함수가 쓰이지 않음) |
| 22 | 스타일 | 마크는 살아 있는 상대처럼 군다. | `.mark .core, .mark.blink .core, .obj .mark[data-state="idle"] .core,.obj .mark[data-state="listening"] .core,.big .mark .core, @keyframes breath 외 12` | CreatureView(gulp·hop·notice), ZoomModel.railMood·asleep | 앱 | 옮김(느낌은 사용자 확인) |
| 23 | 스타일 | 마크를 누르면: 마크가 제자리에서 커지고, 여섯 면이 역할을 하나씩 맡는다. | `.over, .over.open` | MarkOverlay | -overlay model|effort|cmd | 옮김 |
| 24 | 스타일 | 흐림은 커진 마크와 그 둘레의 글 뒤쪽에만 깔린다. | `.haze, .over.open .haze, .stage, .big 외 7` | MarkOverlay | -overlay model|effort|cmd | 옮김 |
| 25 | 스타일 | 면마다의 역할: 이름과 지금 값. | `.role, .over.open .role, .over.open .stage[data-hot] .role:not(.hot), .role.rt 외 11` | MarkOverlay | -overlay model|effort|cmd | 옮김 |
| 26 | 스타일 | 생각 깊이의 단계 | `.pips, .pips i, .pips i.on, .op svg 외 15` | Pips | -overlay effort | 옮김 |
| 27 | 스타일 | 길어질 수 있는 목록(명령)은 정해진 높이 안에서 스크롤된다 | `.ops.scroll, .role.mid .ops.scroll, .ops.scroll::-webkit-scrollbar, .ops.scroll::-webkit-scrollbar-thumb` | OptionList(scroll) | 앱(화면 밖 찍기에서 스크롤 목록은 안 그려짐) | 옮김 |
| 28 | 스타일 | 생각 깊이: 슬라이더 | `.sl, .sl-top, .sl input, .sl input:focus-visible 외 6` | EffortSlider | -overlay effort | 옮김 |
| 29 | 스타일 | 속도: 토글 | `.tgl, .tgl:focus-visible, .sw, .sw::after 외 20` | SpeedToggle | 앱 | 옮김 |
| 30 | 코드 | 마크. | `RANK` | MarkRenderer(1단계) | 1단계 -marksheet | 옮김(1단계) |
| 31 | 코드 | 면 하나의 묶음. | `faceGroup` | MarkRenderer(1단계) | 1단계 -marksheet | 옮김(1단계) |
| 32 | 코드 | 라이트 테마의 마크: 페일 티타늄. | `lightMark` | MarkRenderer(1단계) | 1단계 -marksheet | 옮김(1단계) |
| 33 | 코드 | 벌어짐(채팅 모션 시안 chat-motion.html의 Mark): 도구를 쓰는 동안 안쪽 여섯 꼭짓점이 저마다 | `unfurler` | CreatureModel.unfurl·furl, MarkRenderer.innerVertices·drawIcon | -marksheet -marktool web, -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 34 | 코드 | 여섯 면의 역할. | `MODELS` | MarkRole.all·models | -overlay | 옮김 |
| 35 | 코드 | 테두리 선: 마크(왼쪽 위 모서리)에서 나와 시계 방향으로 한 바퀴 돌아 마크로 돌아온다. | `trace` | DockLine.outline·halves | -livefilm(재생 중 받침) | 옮김 |
| 36 | 코드 | 답 받기: 받침에 올릴 고를 것. | `picksOf` | PicksView, DockLine(모래색) | dockref.py ↔ -docksheet, 앱 -snapshot(pick·perm) | 옮김 |
| 37 | 코드 | 마크가 묻는다: 영역이 나온다. | `ask` | ZoomModel.dockAsk | -livefilm(재생 중 받침) | 옮김 |
| 38 | 코드 | 전달: 영역이 마크로 돌아간다. | `withdraw` | ZoomModel.withdraw | -livefilm(재생 중 받침) | 옮김 |
| 39 | 코드 | 받침 위에 쌓인 것 하나: 글, 지금 끼워 넣기, 빼기. | `enqueue` | QueueRow, ZoomModel.enqueue | dockref.py ↔ -docksheet, 앱 -snapshot(more) | 옮김 |
| 40 | 코드 | 쌓인 것이 마크에게 간다: 마크 쪽으로 미끄러지며 사라지고, 마크가 삼킨다. | `hand` | ZoomModel.hand | 앱 | 옮김 |
| 41 | 코드 | 지금 끼워 넣기: 하던 턴 안에 사람이 한 말로 들어간다. | `steer` | ZoomModel.steer | 앱 | 옮김 |
| 42 | 코드 | 마크가 일하다 | `asks` | ZoomModel.askFor·nextAsk | 앱(메뉴 예시 물음) | 옮김 |
| 43 | 코드 | 답: 고른 것(과 적은 글)을 받침이 싣고 감긴다. | `answerAsk` | ZoomModel.answerAsk·pick | 앱, -livefilm(재생 중 받침) | 옮김 |
| 44 | 코드 | 멈춤: 하던 일을 그치고 다시 묻는다. | `halt` | ZoomModel.halt | 앱 | 옮김 |
| 45 | 코드 | 큰 마크의 가운데는 줄에 있는 마크의 가운데다. | `place` | MarkOverlay | -overlay model|effort|cmd | 옮김 |
| 46 | 코드 | 줄에 있는 마크의 자리에서 출발하고 그 자리로 돌아간다. | `aim` | MarkOverlay | -overlay model|effort|cmd | 옮김 |
| 47 | 코드 | 면 하나를 고른다: 그 면이 빛나고 가운데 셀이 그쪽으로 다가가며, 고를 것이 면의 바깥쪽으로 펼쳐진다. | `heat` | MarkOverlay | -overlay model|effort|cmd | 옮김 |
| 48 | 코드 | 깨어 있고 한가할 때 스스로 하는 짓: 두리번거리기, 한 곳을 흘끗 보기, 깜빡이기, 갸웃하기. | `fidget` | CreatureModel.fidget(1단계) | 1단계 | 옮김(1단계) |
| 49 | 코드 | 글을 한 자씩 채운다. | `typeIn` | - | - | 뺌(시안 페이지의 장치: 글을 대신 채우는 보기) |
| 50 | 코드 | 처음부터 보기: 빈칸이 나오고, 글이 채워지고, 전달된다. | `demo` | - | - | 뺌(시안 페이지의 장치: 글을 대신 채우는 보기) |
| 51 | 코드 | 일하는 중 보기: 전달한 뒤 마크를 눌러 받침을 다시 꺼내고, 두 가지를 쌓고, 하나를 지금 끼워 넣는다. | `demoWork` | - | - | 뺌(시안 페이지의 장치: 글을 대신 채우는 보기) |
| 52 | 코드 | 허가 보기: 일하다 | `PERM` | ZoomModel.permAsk·pickAsks, 메뉴 「실행 허가 묻기 예시」「결정 묻기 예시」 | 앱 | 옮김 |
| 53 | 코드 | 결정 보기: 두 가지를 차례로 묻는다(하나 고르기, 여러 개 고르기) | `PICKS` | ZoomModel.permAsk·pickAsks, 메뉴 「실행 허가 묻기 예시」「결정 묻기 예시」 | 앱 | 옮김 |

## 대화 줄 공용 부품의 덧붙임 (`src/chat_kit.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 꺾쇠가 요청의 고리와 답의 점에 닿는 자리. | `.ch-turn` | ChatMetrics.ringDrop, answerDotDrop | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 2 | 스타일 | 도구 기록 시안의 토큰 가운데 입력 영역 시안의 토큰에 없는 것: 도구마다의 색, 바뀐 줄과 찾은 곳의 바탕, 칩과 육각형 안의 글자색. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"]` | Tokens.swift | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 3 | 스타일 | 도구 종류 둘: 브라우저(색은 제안), 마크가 캔버스에 남긴 표시(캔버스에서 마크의 손이 쓰는 색) | `.ch-tool[data-kind="web"], .ch-tool[data-kind="canvas"]` | ToolKind.tint(web, canvas) | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 4 | 스타일 | 요청 아래에 함께 전해진 줄이 놓인다 | `.ch-req` | TurnBox.under, CtxRowView | t-none 맨 위 | 옮김 |
| 5 | 스타일 | 과정 중에 사람이 답한 말: 요청과 같은 고리와 말풍선. | `.ch-req.ch-reply, .ch-req.ch-reply::after, .ch-turn .ch-req.ch-reply::before` | TurnView 사람이 답한 말 | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 6 | 스타일 | 캔버스에서 보고 있는 턴: 요청의 고리만 포인트 색이 된다. | `.ch-turn.sel .ch-ring` | ChatColumn.selected, RingNode(edge) | - | 옮김 |
| 7 | 스타일 | 누르면 캔버스의 그것으로 가는 도구 줄 | `.ch-tool.jump .ch-t` | ZoomModel.clicked(표시 도구 줄 → 작업대의 글) | - | 옮김(누르기. 포인터를 올릴 때의 밑줄은 Mac 포인터 모양이 없는 프로토타입이라 뺌) |
| 8 | 스타일 | 이징: 접는 움직임(확대 단계 시안), 멀리서 빠르게 와서 천천히 멎는 이동과 부드러운 멎음(채팅 모션 시안). | `:root` | ChatMotion.glide·soft·growCurve, ChatMetrics.foldCurve | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 9 | 스타일 | 물결과 지나가는 빛의 색. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"]` | MotionTone | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 10 | 스타일 | 요청과 사람이 답한 말: 떠오른다 | `.ch-mv.ch-user,.ch-mv .ch-user, .ch-user.ch-rise` | ChatMotion.rise, TurnView | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 11 | 스타일 | 말: 다 | `.ch-say.ch-mv .ch-dot, .ch-say.ch-wait .ch-dot, .ch-say.ch-mv.ch-land .ch-dot::after` | LandingDot, ChatMotion.landAge·ripple | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 12 | 스타일 | 도구: 왼쪽에서 흐림이 걷히며 들어온다(.row.tool) | `.ch-tool.ch-mv .ch-t, .ch-tool.ch-enter .ch-t` | ToolRun.list(enter) | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 13 | 스타일 | 실행하는 동안: 명령(꼬리표) 위로 빛이 지나가고, 결과는 끝나면 나타난다(.row.tool.run code::after, .row.tool span) | `.ch-tool.ch-run .ch-tc, .ch-tool.ch-run .ch-tc::after, .ch-tool.ch-mv .ch-ts,.ch-tool.ch-mv .ch-tm, .ch-tool.ch-run .ch-ts,.ch-tool.ch-run .ch-tm` | Shimmer, ToolCard(running·shown) | -livefilm ↔ 시안 작업대 #answer1 같은 시각, -chatsheet live | 옮김 |
| 14 | 스타일 | 육각형: 실행하는 동안 선 위에서 벌어져 있고(여섯 꼭짓점이 차례로, 사용자 결정 2026-11-30) 도구 그림이 선으로 그려진다. | `.ch-hex svg` | RailHex, ChatMotion.hexVertices·iconDraw | -livefilm ↔ 시안 작업대 #answer1 같은 시각, -chatsheet live | 옮김 |
| 15 | 스타일 | 마크: 벌어진 동안 가운데에 그려지는 도구 그림의 색, 줄이 놓일 때마다 | `.mark .ch-ico, .cr.settle .mark, .ch-rp, .ch-tool.ch-mv.ch-land .ch-rp` | MarkRenderer.drawIcon, MarkMotion.settle | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 16 | 스타일 | 일하는 동안 선 끝이 은은하게 밝다(.turn.live .trail::after): 그 턴의 선 아래쪽 84px | `.ch-turn.ch-live, .ch-turn.ch-live::after` | TurnView(live 빛) | -livefilm ↔ 시안 작업대 #answer1 같은 시각, -chatsheet live | 옮김 |
| 17 | 스타일 | 빛은 선 위에 있고, 육각형과 점은 그 위에 놓인다 | `.ch-live .ch-hex, @media (prefers-reduced-motion:reduce), .ch-rp,.ch-dot::after,.ch-tc::after` | TurnView(그리는 차례) | -chatsheet live | 옮김 |

## 대화 줄 공용 부품의 조립 (`src/chat_kit.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | 대상: 파일, 검색어, 명령은 도구 기록 시안의 함수가 그린다. | `target` | ToolCard.targetParts·targetGlyph | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 2 | 코드 | 부품의 클래스에 ch-를 붙인다. | `HOSTCLS` | - | - | 뺌(DOM 클래스 접두사, Swift에 해당 없음) |
| 3 | 코드 | 실행 중인 도구를 끝낸다: 결과가 나타나고 육각형이 놓인다. | `settle` | ChatMotion.landed, LiveScript | -livefilm ↔ 시안 작업대 #answer1 같은 시각 | 옮김 |
| 4 | 코드 | 답: 에이전트의 마지막 메시지. | `end` | Turn.done·answer, ChatLayout.make(끝나지 않은 턴은 전부) | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 5 | 코드 | 꺾쇠를 누르는 자리. | `hit` | ChatLayout.target, ZoomModel.clicked | -hover | 옮김 |
| 6 | 코드 | 걸음이 다 | `turnOf` | Turn.done·answer, ChatLayout.make(끝나지 않은 턴은 전부) | chatref ↔ -chatsheet, 줄 위치 ±0.5 | 옮김 |
| 7 | 코드 | 입력 영역: 선 끝의 마크가 묻는 자리. | `dockNode` | DockView, ZoomModel(working·ask·unask·queued), LiveScript.dock | dockref.py ↔ -docksheet, 앱 -snapshot, -livefilm(재생 중 받침) | 옮김 |

## 작업대 캔버스 (`src/canvas.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 사용자의 손: 댓글, 화살표, 글, 도형은 모두 한 가지 펜 색이다. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"], .hint 외 3` | Tok.pen·penSoft·grid·term*·lift | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김(.hint는 시안 페이지 안내 글이라 뺌) |
| 2 | 스타일 | 창: 왼쪽 대화 줄, 오른쪽 작업대 | `.app, .talk, .turn, .turn:hover 외 7` | 창의 대화 칸(Talk, ChatColumn) | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김(작업대 시안 단독 페이지의 틀은 창이 맡음) |
| 3 | 스타일 | 요청에 딸려 간 캔버스의 댓글 | `.att, .att i, .att:focus-visible, .rec 외 9` | 화면 구성 2(PickPane 최근, MiniHex) | - | 옮김(.att는 그리는 곳이 없어 뺌) |
| 4 | 스타일 | 작업대: 끝없이 넓은 바닥. | `.canvas, .canvas.panning, .canvas[data-tool="comment"],.canvas[data-tool="text"],.canvas[data-tool="shape"],.canvas[data-tool="oval"],.canvas[data-tool="link"], .world 외 3` | BenchPane, DotGrid, World | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 5 | 스타일 | 캔버스에 나가는 작은 마크(레일 마크에서 갈라져 나온 것, 사용자 결정 2026-12-01). | `.fly, .fly.out, .fly.glide, .still .glide 외 1` | Flyer | -livefilm 0.2~16초 | 옮김 |
| 6 | 스타일 | 턴의 자리: 캔버스에도 대화 줄과 같은 고리가 요청을 연다 | `.fl, .fl i, .fl.cur, .fl.cur i` | FrameLabel | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 7 | 스타일 | 마크가 올린 것. | `.obj, .tag, .tag > svg, .tag .nm 외 20` | SheetView(이름표, 고정 단추, 내려앉기) | b-work·ask·pin·back-1440 ↔ -bench <장면>·-livefilm 0.2~16초 | 옮김 |
| 8 | 스타일 | 코드: 바뀐 줄이 보이는 종이 | `.sheet.code, .row, .row .ln, .row .sg 외 11` | CodeSheet | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 9 | 스타일 | 터미널: 두 테마 모두 어두운 판 | `.sheet.term, .sheet.term .pr, .sheet.term .ok` | TermSheet | b-back | 옮김 |
| 10 | 스타일 | 웹페이지: 마크가 본 화면 그대로. | `.sheet.web, .web .site, .web .site b, .web .site span:last-child 외 7` | WebSheet | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 11 | 스타일 | 마크가 보고 있는 곳 | `.seen, .seen.good, .row.seen` | SeenRing, CodeSheet·NoteView·ShapeView의 seen | -livefilm 0.2~16초 | 옮김 |
| 12 | 스타일 | 사용자가 더한 것 | `.cm, .cm > i, .cb, .cm.sel .cb 외 15` | CommentView, NoteView, ShapeView, Links, EditField | b-back·-benchcheck | 옮김 |
| 13 | 스타일 | 고정한 것은 캔버스에서 떠올라 화면에 붙는다 | `.tray, .tray > *, .now, .now:hover 외 2` | BenchPane(고정한 것, 지금으로) | b-pin·b-back | 옮김 |
| 14 | 스타일 | 도구 줄. | `.tools, .tools button, .tools button:hover, .tools button:focus-visible 외 11` | ToolBar | b-work·ask·pin·back-1440 ↔ -bench <장면>·-benchcheck | 옮김 |

## 작업대 캔버스: 손과 표시 (`src/canvas_hand.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 마크의 손: 찬 금속 색과 찬 점. | `:root, .page[data-look="light"], @media (prefers-color-scheme:dark), :root[data-theme="dark"], .page[data-look="dark"]` | Tok.hand·handSoft | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 2 | 스타일 | 댓글은 주고받는 말이 한 묶음으로 쌓인다 | `.cs, .cb,.cm.sel .cb, .cm.sel .cs, .re 외 5` | CommentView | b-back·b-pin | 옮김 |
| 3 | 스타일 | 마크의 화살표는 점에서 시작한다 | `.ln2.hand,.ah.hand, .ad, .lt2.hand, .row.pointed.hand 외 1` | Links(손 색, 점에서 시작), CodeSheet(가리킨 줄) | b-back | 옮김 |
| 4 | 스타일 | 마크가 사람의 글에 남긴 표시 | `.tx.chk, .tx.chk::before` | NoteView(chk) | -livefilm 0.2~16초 | 옮김 |
| 5 | 스타일 | 물음: 마크에서 나오는 영역. | `#flyer, .ask, .ask[hidden], .ask.left 외 12` | AskBubble | b-ask·-livefilm 0.2~16초 | 옮김 |
| 6 | 스타일 | 다음 요청에 함께 전해질 것: 기다리는 마크 옆에 줄로 놓인다. | `.home, .ctx, .ctx:empty, .cap 외 19` | CtxRowView(off), PendingNode, benchPendingTap | b-pin·-benchcheck | 옮김 |
| 7 | 스타일 | 예시 화면을 조금 낮춰 한 턴에 세 장이 들어가게 한다 | `.web .pg, .wbox, @media (max-width:520px)` | WebSheet | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |

## 작업대 캔버스: 대화 줄 (`src/canvas_chat.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 대화 줄: 턴은 채팅 공용 부품이 그린다(확대 단계, 도구 카드). | `.app, .talk, .talk .ch-turn, .talk .ch-turn:focus-visible 외 3` | Talk, ChatColumn | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 2 | 스타일 | 선 끝: 전해질 줄, 그 아래에 입력 영역. | `.home, .home::before, .ctx, .ctx::before` | PendingNode | b-pin | 옮김 |
| 3 | 스타일 | 일하는 동안에는 받침이 들어가고 선 위 오른쪽 끝에 멈춤만 선다(입력 영역 시안). | `.home .ch-obj i, .home.away .ch-obj i, @media (max-width:640px)` | - | - | 뺌(마크가 둘로 바뀌어 레일 마크가 늘 받침에 있으므로 빈 자리 고리를 그리지 않음) |

## 작업대 캔버스: 동작 (`src/canvas.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | ---- 작업대: 무한 캔버스 ---- 세계 좌표 위에 마크가 올린 것(코드, 웹페이지, 터미널)과 사람이 더한 것(댓글, 화살표, 글, 도형)이 놓인다. | `byId` | BenchModel, BenchState, Bench | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 2 | 코드 | 입력 영역: 선 끝의 마크가 묻는 자리(채팅 공용 부품, 입력 영역 시안의 것). | `dock` | Talk의 DockView(재생 중 묻기) | b-ask | 옮김 |
| 3 | 코드 | 카메라 | `apply` | Bench.camera, DotGrid | -benchcheck | 옮김 |
| 4 | 코드 | 한 턴의 자리: 그 턴에 놓인 것을 모두 감싸는 네모. | `frameBox` | Bench.frameBox, look, reveal | b-work·ask·pin·back-1440 ↔ -bench <장면>·-livefilm 0.2~16초 | 옮김 |
| 5 | 코드 | 한 자리로 옮겨 간다. | `lookAt` | Bench.frameBox, look, reveal | b-work·ask·pin·back-1440 ↔ -bench <장면>·-livefilm 0.2~16초 | 옮김 |
| 6 | 코드 | 새로 올라온 것이 화면 아래로 벗어나면 그만큼 올려 보인다. | `reveal` | Bench.frameBox, look, reveal | b-work·ask·pin·back-1440 ↔ -bench <장면>·-livefilm 0.2~16초 | 옮김 |
| 7 | 코드 | 캔버스에 놓이는 것 | `place` | BenchState.add, benchRemove, BenchItem.spot·rowRect, Bench.clearSpot, Bench.sheet | b-work·ask·pin·back-1440 ↔ -bench <장면>·-benchcheck | 옮김 |
| 8 | 코드 | 지운 것은 되돌릴 수 있다. | `remove` | BenchState.add, benchRemove, BenchItem.spot·rowRect, Bench.clearSpot, Bench.sheet | b-work·ask·pin·back-1440 ↔ -bench <장면>·-benchcheck | 옮김 |
| 9 | 코드 | 어떤 것 안에서 한 부분이 놓인 자리(세계 좌표의 차이). | `offsetIn` | BenchState.add, benchRemove, BenchItem.spot·rowRect, Bench.clearSpot, Bench.sheet | b-work·ask·pin·back-1440 ↔ -bench <장면>·-benchcheck | 옮김 |
| 10 | 코드 | 놓을 자리가 이미 있는 것과 겹치면 아래로 비킨다. | `clearSpot` | BenchState.add, benchRemove, BenchItem.spot·rowRect, Bench.clearSpot, Bench.sheet | b-work·ask·pin·back-1440 ↔ -bench <장면>·-benchcheck | 옮김 |
| 11 | 코드 | 마크가 올린 것: 그 턴의 자리에 위에서 아래로 쌓인다. | `sheetOf` | BenchState.add, benchRemove, BenchItem.spot·rowRect, Bench.clearSpot, Bench.sheet | b-work·ask·pin·back-1440 ↔ -bench <장면>·-benchcheck | 옮김 |
| 12 | 코드 | 글이 있는 것(댓글, 글, 도형의 이름). | `wordsOf` | EditField, benchDouble, benchCommit, CommentView | -benchcheck | 옮김 |
| 13 | 코드 | 댓글은 주고받는 말이 한 묶음으로 쌓인다. | `comment` | EditField, benchDouble, benchCommit, CommentView | -benchcheck | 옮김 |
| 14 | 코드 | 마크가 사람의 글에 남기는 표시: 끝낸 일에 금속 색 체크가 붙는다. | `check` | BenchRun 끝의 체크, BenchModel.undo(uncheck) | -livefilm 0.2~16초 | 옮김 |
| 15 | 코드 | 연결과 가리키기: 화살표는 것과 것을 잇거나, 코드의 한 줄이나 화면의 한 요소를 가리킨다. | `connect` | Links, benchTogglePin, Bench.addr·pending, CtxRowView | -benchcheck | 옮김 |
| 16 | 코드 | 고정: 캔버스에서 떠올라 화면의 그 자리에 붙는다. | `togglePin` | Links, benchTogglePin, Bench.addr·pending, CtxRowView | -benchcheck | 옮김 |
| 17 | 코드 | 마크가 읽는 구조: 사람이 캔버스에 남긴 표시를 주소와 관계로 푼다. | `addrOf` | Links, benchTogglePin, Bench.addr·pending, CtxRowView | -benchcheck | 옮김 |
| 18 | 코드 | 전해질 줄들. | `ctxNode` | Links, benchTogglePin, Bench.addr·pending, CtxRowView | -benchcheck | 옮김 |
| 19 | 코드 | 대화 줄 턴은 채팅 공용 부품이 그린다(확대 단계, 도구 카드). | `turnNode` | ChatColumn(전해진 줄, 누르면 benchShow) | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 20 | 코드 | 마지막 턴은 과정이 펼쳐져 있고 그 앞의 턴은 접혀 있다(확대 단계 시안의 결정). | `levels` | 마지막 턴 펼침(startLive의 pins), ChatMotion | -livefilm 0.2~16초 | 옮김 |
| 21 | 코드 | 새로 생기는 줄은 높이로 열린다(채팅의 접기와 같은 움직임). | `unfold` | 마지막 턴 펼침(startLive의 pins), ChatMotion | -livefilm 0.2~16초 | 옮김 |
| 22 | 코드 | 턴을 고르면 화면이 그 턴의 자리로 옮겨 간다. | `show` | benchShow, 고른 턴의 고리 | b-back | 옮김 |
| 23 | 코드 | 날아다니는 마크: 캔버스의 어떤 것에 붙어 있으면 캔버스를 움직여도 따라가고, 화면 밖으로 나가면 캔버스 가장자리에 걸린다. | `at` | Flyer.spot·position(fly .72초, 따라가기, 가장자리), 나오고 스며들기(.35초) | -livefilm 0.2~16초 | 옮김 |
| 24 | 코드 | how: "fly"는 날아가고, "glide"는 캔버스와 같은 박자로 따라가고, 그 밖에는 바로 옮긴다. | `go` | Flyer.spot·position(fly .72초, 따라가기, 가장자리), 나오고 스며들기(.35초) | -livefilm 0.2~16초 | 옮김 |
| 25 | 코드 | 갈라져 나오기와 합쳐지기: 작은 마크가 레일 마크 자리에서 커지며 나오고(.35초), 돌아오면 작아지며 스며든다. | `split` | Flyer.spot·position(fly .72초, 따라가기, 가장자리), 나오고 스며들기(.35초) | -livefilm 0.2~16초 | 옮김 |
| 26 | 코드 | 물음: 마크가 묻는 자리에 가서 멈추고, 물음이 마크에서 나온다. | `ask` | AskBubble, answerLive(fromCanvas), 받침의 물음 거두기 | b-ask·-livefilm 0.2~16초 | 옮김 |
| 27 | 코드 | 같은 물음을 선 끝의 받침에서도 묻는다(사용자 결정 2026-11-30: 캔버스에서도, 받침에서도 답한다). | `settle` | AskBubble, answerLive(fromCanvas), 받침의 물음 거두기 | b-ask·-livefilm 0.2~16초 | 옮김 |
| 28 | 코드 | 새 턴: 마크가 함께 전해진 것부터 읽고, 본 것과 고친 것을 캔버스에 올리고, 물을 것은 그 자리에서 묻는다. | `run` | BenchRun.apply, LiveScript | -livefilm 0.2~16초 | 옮김 |
| 29 | 코드 | 걸음 하나를 대화 줄에 더한다. | `put` | BenchRun.apply, LiveScript | -livefilm 0.2~16초 | 옮김 |
| 30 | 코드 | 방금의 턴을 지우고 보내기 전으로 되감는다. | `stop` | startLive(seed부터 다시 밟음) | -livefilm 0.2~16초 | 옮김 |
| 31 | 코드 | 손으로 다루기: 빈 곳을 끌면 캔버스가 움직이고, 것을 끌면 그것이 움직인다. | `TOOLS` | ToolBar, BenchInput(benchDown·Moved·Up, benchKey: 자판 자리와 한글 자모) | -benchcheck | 옮김 |
| 32 | 코드 | 글자가 아니라 자판의 자리로 본다. | `keys` | ToolBar, BenchInput(benchDown·Moved·Up, benchKey: 자판 자리와 한글 자모) | -benchcheck | 옮김 |

## 칸반 (`src/board.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 칸반: 사이드바를 넓힌 판. | `.kb, .kb-top, .kb-top b` | KanbanLayer(본문의 판) | k-1440-light ↔ -zoom 0 | 옮김 |
| 2 | 스타일 | 창 안(사이드바 옆)의 칸반: 제목 줄은 창의 제목 줄과 같은 자리(왼쪽 14) | `.kb-top.kb-in-win, .kb-top.kb-in-win b, .kb-top .kb-sp, .kb-top .where small 외 3` | KanbanTop(사이드바 단추, 모든 티켓, 확대 단추) | k-1440-light ↔ -zoom 0 | 옮김 |
| 3 | 스타일 | 머리 줄: 상태 이름과 개수. | `.kb-colh, .kb-colh i, .kb-colh em` | KanbanLayer, KanbanLayout, KanbanTop, KanbanCard | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 4 | 스타일 | 프로젝트 줄 | `.kb-lane, .kb-lane.kb-seek, .kb-cell, .kb-lane.kb-add 외 2` | KanbanLayer, KanbanLayout, KanbanTop, KanbanCard | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 5 | 스타일 | 카드 | `.kb-card, .kb-card .kb-gut, .kb-card .kb-rg, .kb-card .kb-gut::before 외 5` | KanbanLayer, KanbanLayout, KanbanTop, KanbanCard | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 6 | 스타일 | 끝내기: 결과를 봤거나 쉬는 티켓을 끝남으로 보낸다. | `.kb-fin, .kb-card:hover .kb-fin,.kb-fin:focus-visible, .kb-card:not([data-s="new"]):not([data-s="idle"]) .kb-fin, .kb-fin:hover 외 1` | KanbanCard(끝내기, 새 결과·쉬는 중만) | -boardtest(실제 시간 12장) | 옮김 |
| 7 | 스타일 | 끝남: 접힌 열. | `.kb-dn, .kb-dn span, .kb-dn .sm` | KanbanLayer의 끝남 줄(SmallMark) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 8 | 스타일 | 옮겨 가는 카드: 처음 자리에서 새 자리로 미끄러진다 | `.kb-card.kb-fly, .kb-card.kb-born, @keyframes born` | ZoomModel.boardMove(.5초), KanbanCard(born .42초) | -boardtest(실제 시간 12장) | 옮김 |
| 9 | 스타일 | 받침에서 새 카드로 가는 빛 | `.kb-spark` | Spark(.62초) | -boardtest(실제 시간 12장) | 옮김 |
| 10 | 스타일 | 판 아래: Apis 마크가 받침을 내밀어 묻는다(입력 영역 시안의 것). | `.kb-ask, .kb-ask .ch-dock::before, .kb-ask .ch-obj, .still .kb-card.kb-fly,.still .kb-card.kb-born,.still .kb-spark` | KanbanDock(선 없는 받침, topLine: false) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 11 | 스타일 | 지금 보는 티켓의 카드: 사이드바의 지금 보는 티켓처럼 테두리가 진하다 | `.kb-card.kb-in` | KanbanCard(지금 보는 티켓: 포인트 색 테두리 1.5) | k-1440-light | 옮김 |
| 12 | 스타일 | 어느 카드든(끝남의 줄도) 눌러 그 티켓의 대화로 들어간다 | `.kb-go, .kb-card.kb-go:hover, .kb-dn.kb-go:hover span, .kb-card.kb-in:hover` | KanbanCard·끝남 줄(Button, model.open) | -eventcheck | 옮김 |

## 칸반: 동작 (`src/board.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | opts.enterable(t): 들어갈 수 있는 티켓인가, opts.onEnter(t): 들어가기, opts.onChange(): 티켓이 바뀜(사이드바가 따라 그린다) | `make` | KanbanLayer(model), ZoomModel.ticketRows(사이드바와 같은 목록) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 2 | 코드 | 창은 줄여 보이므로 쓸 때마다 | `zoomOf` | - | - | 뺌(시안 페이지가 창을 줄여 보이는 배율을 재는 장치) |
| 3 | 코드 | 확대 단추: 들어갈 수 있는 티켓이 있을 때만 눌린다(지금 보는 티켓으로 들어간다) | `canEnter` | KanbanTop의 +(지금 보는 티켓으로 들어가기) | -boardtest(실제 시간 12장) | 옮김 |
| 4 | 코드 | 지금 보는 티켓(사이드바에서 고른 것): 판에서 테두리가 진하고, 확대 단추의 +가 그 티켓으로 들어간다 | `isCurrent` | KanbanCard(enterable = 지금 보는 티켓), KanbanTop의 +(model.open) | -eventcheck | 옮김 |
| 5 | 코드 | 카드 하나. | `cardOf` | KanbanCard, 끝남 줄 | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 6 | 코드 | 끝남의 한 줄: 흐린 작은 마크(사이드바의 것)와 이름 | `doneRow` | KanbanCard, 끝남 줄 | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 7 | 코드 | 박자 어긋내기: 마크마다 | `desync` | CreatureView(desync, 티켓마다 seed, 포인터를 올리면 올려다봄) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 8 | 코드 | 저마다의 짓: 깨어 있으면 두리번거리고 깜빡이고 갸웃하며, 일하는 중이면 손보는 곳을 이리저리 본다. | `wander` | CreatureView(desync, 티켓마다 seed, 포인터를 올리면 올려다봄) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 9 | 코드 | 포인터를 올리면 그 마크가 깜빡이고 올려다봤다가 돌아온다 | `notice` | CreatureView(desync, 티켓마다 seed, 포인터를 올리면 올려다봄) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 10 | 코드 | 에이전트가 티켓의 상태를 바꾼다: 카드가 새 열로 미끄러지고, 그 티켓의 마크가 한 번 몸짓한다. | `change` | ZoomModel.boardChange | -boardtest(실제 시간 12장) | 옮김 |
| 11 | 코드 | 판 아래의 마크에게 시킨다: 받침이 선으로 풀려 빛이 마크에게 감기고, 그 빛이 새 카드로 간다. | `titleOf` | ZoomModel.titleOf·projectOf·boardGive·boardSpawn | -boardtest(실제 시간 12장) | 옮김 |
| 12 | 코드 | request는 시킨 말 그대로다. | `t` | boardSpawn(시킨 말이 첫 요청인 티켓) | -boardtest 13장째 | 옮김 |
| 13 | 코드 | 화면에 다시 붙인 뒤: 몸짓이 처음부터 시작하므로 어긋내기를 다시 하고, 판 아래의 마크를 깨우고, 받침의 선을 다시 잰다 | `attach` | - | - | 옮김(SwiftUI가 다시 그려도 마크가 이어서 산다. 받침의 선은 DockView가 잰다) |
| 14 | 코드 | 보기: 두 티켓의 상태가 차례로 바뀌고, 판 아래의 마크에게 새 일을 시킨다. | `demo` | ZoomModel.boardDemo(메뉴 「칸반 보기 예시」) | -boardtest(실제 시간 12장) | 옮김 |
| 15 | 코드 | 창의 폭에 따라 열의 폭을 고른다 | `size` | KanbanLayout(1300 미만 96·150, 1600 초과 120·220) | k-1440-light·k-idle ↔ -zoom 0 | 옮김 |
| 16 | 코드 | 받침이 나오는 움직임. | `drawDock` | boardDock.drawAt | -boardtest(실제 시간 12장) | 옮김 |

## 오른쪽 칸의 탭 (`src/panes.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 마크가 거기 있었다는 작은 표시 | `.pn-hx, .pn-hx polygon, .pn-hx.fill polygon` | HandHex | t-pick·browser·files·changes·term·chat ↔ -right <탭> | 옮김 |
| 2 | 스타일 | 짚음: 사람이 골라 다음 요청에 함께 보내는 것 | `.pn-pick, .pn-pick svg` | PickTag | t-pick·browser·files·changes·term·chat ↔ -right <탭> | 옮김 |
| 3 | 스타일 | 브라우저: 마크가 살핀 요소, 사람이 짚은 요소 | `.pn-seen, .pn-seen > .pn-hx, .pn-picked, .pn-picked > .pn-pick` | WebPage(marks), Seen | t-browser | 옮김 |
| 4 | 스타일 | 파일: 나무의 점(빈 점 읽음, 찬 점 고침), 편집기 여백의 띠(읽은 범위), 고친 줄, 짚은 줄 | `.tr0 .pn-dot, .tr0 .pn-dot.ed, .pn-code, .pn-ln 외 8` | FilesPane | t-files | 옮김 |
| 5 | 스타일 | 변경: 파일 목록의 찬 점(마크가 고친 파일), 고른 파일의 바뀐 덩어리 | `.cf .nm2 .pn-dot, .pn-dv, .pn-hunk, .pn-hunk.pk 외 5` | ChangesPane, DiffBox | t-changes | 옮김 |
| 6 | 스타일 | 터미널: 마크가 실행한 명령, 짚은 출력 줄 | `.term .pn-mc, .term .pn-out, .term .warn, .term .pk 외 2` | TermPane | t-term | 옮김 |
| 7 | 스타일 | 사이드 채팅: 곁의 마크(작은 마크), 짚은 답, 본 작업에 전하기, 곁의 마크가 고친 기록(대화 줄의 수정 도구 줄과 같은 꼴과 색) | `.pn-tool, .pn-tk, .pn-tk svg, .pn-tool code 외 9` | SideChatPane | t-chat | 옮김 |

## 오른쪽 칸의 탭: 그리기 (`src/panes.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | ---- 오른쪽 칸의 탭: 모두 작업대의 다른 창이다 | `PANE_PICKS` | PanePicks.lines → ZoomModel.pendingLines | t-pick·browser·files·changes·term·chat ↔ -right <탭>(대화 줄 끝) | 옮김 |
| 2 | 코드 | 브라우저: 마크가 살핀 요소(제목, 단추)에 마크의 자국, 사람이 짚은 요소(입력 상자)에 펜 표시 | `browserPane` | BrowserPane | t-browser | 옮김 |
| 3 | 코드 | 파일: 나무에서 마크가 읽은 파일(빈 점)과 고친 파일(찬 점). | `filesPane` | FilesPane | t-files | 옮김 |
| 4 | 코드 | 변경: 바뀐 파일의 목록(마크가 고친 파일에는 찬 점)과 고른 파일의 바뀐 줄. | `changesPane` | ChangesPane | t-changes | 옮김 |
| 5 | 코드 | 터미널: 마크가 실행한 명령은 프롬프트 자리에 작은 마크가 붙고, 사람이 실행한 명령은 프롬프트 그대로. | `termPane` | TermPane | t-term | 옮김 |
| 6 | 코드 | 사이드 채팅: 본 작업을 멈추지 않고 곁에서 묻고 시킨다. | `chatPane` | SideChatPane | t-chat | 옮김 |

## 창 틀과 사이드바 (`src/window.css`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 창을 페이지 폭에 맞춰 줄여 보인다 | `.fit, .win, .main` | WindowView, WindowMetrics | t-none·t-state·t-chat·t-1180-chat ↔ -snapshot -right | 옮김(.fit 줄여 보이기는 시안 페이지 장치라 뺌) |
| 2 | 스타일 | 사이드바: 프로젝트별 티켓. | `.side, .side .lights, .sbtn, .sbtn svg 외 28` | Sidebar, SideButton, TicketLine, SmallMark, Wrap | t-none·t-state·t-chat·t-1180-chat ↔ -snapshot -right | 옮김 |
| 3 | 스타일 | 제목 줄: 어느 거리에서 보고 있는지, 어느 티켓인지 | `.top, .lights, .top b, .lights i 외 6` | TitleBar, BarButton, TabItem | t-none·t-state·t-chat·t-1180-chat ↔ -snapshot -right | 옮김 |
| 4 | 스타일 | 제목 줄은 몸통과 같은 칸으로 나뉜다. | `.top, .tl,.tr, .tr, .zoom 외 3` | TitleBar, BarButton, TabItem | t-none·t-state·t-chat·t-1180-chat ↔ -snapshot -right | 옮김 |

## 화면 구성 (`src/build_layout.py`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 스타일 | 몸통: 대화 줄과 작업대 | `.body, .talk, .scroll` | Talk | t-none·t-state·t-chat·t-1180-chat ↔ -snapshot -right | 옮김 |
| 2 | 스타일 | 접힌 대화 줄의 노드(.hexn)와 새 탭 목록의 최근 항목(.prow.rec)이 함께 쓰는 규칙 | `.rec, .rec b, .rec small, .rec code 외 6` | PickPane(최근), MiniHex | t-pick·b-work-mini | 옮김 |
| 3 | 스타일 | 입력 영역의 자리: 대화 줄의 좌우 여백과 같다. | `.askw, .askw .ch-obj i, .ch-obj .slot, .askw.tight .ch-long 외 1` | Talk(받침 자리·레일 마크 칸, tight이면 captionRest 비움) | t-1180-chat ↔ -width 1180 | 옮김(.ch-obj i 빈 자리 고리는 마크가 늘 받침에 있게 바뀌어 그리는 곳이 없어 뺌) |
| 4 | 스타일 | 웹페이지 판: 사용자의 앱 화면(예시) | `.web, .wnav, .wnav b, .wmain 외 4` | WebPage | t-browser | 옮김 |
| 5 | 스타일 | 코드: 줄 번호 두 칸(전, 후), 표시 한 칸, 글. | `.dl, .dl.one, .dl > span, .dl .no 외 12` | DiffBox, FilesPane 줄 | t-changes·t-files | 옮김(.dl.one 한 칸 꼴은 fileNode가 부르는 곳이 없어 뺌) |
| 6 | 스타일 | 오른쪽 칸의 다른 용도들. | `.pane, .pbar, .pb, .pb svg 외 9` | PaneBar, PaneButton, PaneNote, ChipButton, FileTab | t-pick·browser·files·changes·term·chat ↔ -right <탭> | 옮김 |
| 7 | 스타일 | 브라우저: 가리키기로 고른 요소와, 그것을 마크에게 넘기는 꼬리표 | `.bview, .bview .web, .picked, .ptag 외 2` | BrowserPane | t-browser | 옮김(.picked·.ptag는 그리는 곳이 없어 뺌, 지금은 .pn-picked) |
| 8 | 스타일 | 파일: 왼쪽에 나무, 오른쪽에 연 파일 | `.split, .tree, .tr0, .tr0 svg 외 8` | FilesPane | t-files | 옮김 |
| 9 | 스타일 | 변경: 바뀐 파일의 목록, 고른 파일의 바뀐 줄, 아래에 커밋 | `.chg, .clist, .clist h5, .cf 외 14` | ChangesPane | t-changes | 옮김(.dhead는 그리는 곳이 없어 뺌) |
| 10 | 스타일 | 터미널 | `.term, .term div, .term .pr, .term .pr i 외 2` | TermPane | t-term | 옮김 |
| 11 | 스타일 | 사이드 채팅: 본 작업을 멈추지 않고 묻는 곳 | `.sc, .scm, .scm .u, .scm .a 외 3` | SideChatPane | t-chat | 옮김 |
| 12 | 스타일 | 날아간 마크의 자리 | `.flyer, .flyer::after` | Flyer(그림자) | -livefilm 0.2~16초 | 옮김 |
| 13 | 스타일 | 작업대 넓게: 대화 줄이 선과 노드만 남기고 접힌다 | `.mini, .mini .line, .mini .line::before, .mini .nd 외 4` | MiniRail | b-work-mini ↔ -rail mini | 옮김 |
| 14 | 스타일 | 새 탭: 열 수 있는 것의 목록 | `.pickp, .picklist, .pfind, .pfind svg 외 10` | PickPane | t-pick | 옮김 |
| 15 | 스타일 | 작업대: 끝없는 캔버스. | `.cv-canvas` | BenchPane | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 16 | 스타일 | 대화 줄에 놓이는 것: 요청과 함께 전해진 줄, 그리고 기다리는 마크 위의 전해질 줄 | `.scroll .cv-cxs, .scroll .cv-ctx, .scroll .ch-turn, .scroll .cv-ctx::before 외 1` | CtxRowView, PendingNode, TurnBox.under | t-none 맨 위(전해진 줄)·t-chat(전해질 줄) | 옮김 |
| 17 | 스타일 | 칸반을 합친 화면 구성: 전환 중의 판은 본문 자리에서 대화 뒤에 깔린다. | `.kb-morph` | WindowView(판은 본문 뒤에서 물러나며 옅어짐) | -zoom 0.08~0.9 ↔ 시안 currentTime 60~450ms | 옮김 |
| 18 | 스타일 | 커지는 카드(들어가기·나오기의 판): 카드와 같은 판 색과 선, 들어 올린 그림자 | `.kb-ghost, .sbtn.go` | WindowView의 커지는 카드(판 색, 선, lift 그림자) | -zoom 0.08~0.9 ↔ 시안 currentTime 60~450ms | 옮김 |
| 19 | 스타일 | 칸반을 보는 동안 「칸반으로 보기」가 켜져 있다(사이드바 아래의 뷰 하나) | `.sbtn.on, .sbtn.go:hover, .zoom span.go, .zoom span.go:hover 외 2` | SideButton(on) | k-1440-light ↔ -zoom 0 | 옮김 |
| 20 | 스타일 | 답을 기다림 장면의 캔버스 물음: 그림이므로 나타나는 움직임 없이 끝 모습으로 둔다 | `.flyer .cv-ask` | AskBubble | b-ask | 옮김 |
| 21 | 코드 | 코드의 글자에 옅은 색을 입힌다: 예약어, 문자열, 주석. | `paint` | Paint.code, CodeText | t-files·t-changes | 옮김 |
| 22 | 코드 | 바뀐 줄: [표시, 전 줄 번호, 후 줄 번호, 글, 낱말 단위로 바뀐 부분] | `diffNode` | DiffBox | t-changes | 옮김 |
| 23 | 코드 | 오른쪽 칸에 열어 둔 탭: [종류, 이름, 그림, 이름의 모양] | `TABS` | TitleBar.tabs | t-none·t-state·t-chat·t-1180-chat ↔ -snapshot -right | 옮김 |
| 24 | 코드 | 새 탭에서 고를 수 있는 것: [그림, 이름, 설명, 단축키] | `OPEN` | PickPane.open | t-pick | 옮김 |
| 25 | 코드 | 지금 보는 티켓의 상태는 작업대의 장면을 따른다. | `CURRENT_LINE` | Tickets.currentLine, ZoomModel.ticketRows | -livefilm -livetimes 5,13(사이드바 상태·꼬리) | 옮김 |
| 26 | 코드 | 어느 티켓이든 눌러 들어간다(사용자 결정 2026-12-01). | `kanban` | model.open(ticketNamed:) | -eventcheck | 옮김 |
| 27 | 코드 | 작업대 장면은 예시 대화 티켓의 것이다. | `sceneState` | ZoomModel.ticketRows(예시 대화 티켓을 볼 때만 시각표를 따름) | -ticket landing | 옮김 |
| 28 | 코드 | 칸반 단계: 칸반은 사이드바 아래의 뷰 하나다(사용자 결정 2026-12-01). | `drawBoard` | WindowView(사이드바 + 본문의 KanbanLayer) | k-1440-light ↔ -zoom 0 | 옮김 |
| 29 | 코드 | 전환 중이던 것을 끝 모습으로 정리한다(도중에 다른 단추를 눌렀을 때) | `stopMorph` | ZoomModel.chase(전환 중에 다른 단계를 고르면 그쪽으로 이어 감) | - | 옮김 |
| 30 | 코드 | 들어가기와 나오기의 움직임(컨테이너 변형): 카드가 커져 본문이 된다. | `morphAnims` | WindowView(morph, card: 컨테이너 변형. 확대 값이 거꾸로 가면 나오기) | -zoom 0.08~0.9 ↔ 시안 currentTime 60~450ms | 옮김 |
| 31 | 코드 | 들어가기: 사이드바는 그대로 있고, 본문에서 그 카드가 커져 대화가 된다. | `enter` | WindowView(morph, card: 컨테이너 변형. 확대 값이 거꾸로 가면 나오기) | -zoom 0.08~0.9 ↔ 시안 currentTime 60~450ms | 옮김 |
| 32 | 코드 | 나오기: 들어가기를 거꾸로 돈다. | `leave` | WindowView(morph, card: 컨테이너 변형. 확대 값이 거꾸로 가면 나오기) | -zoom 0.08~0.9 ↔ 시안 currentTime 60~450ms | 옮김 |
| 33 | 코드 | 확대 단계를 바꾼다. | `zoomTo` | TitleBar.zoomControl → ZoomModel.step | - | 옮김 |
| 34 | 코드 | 다른 티켓의 작업대: 그 티켓에서 마크가 캔버스에 올린 것은 예시로 만들지 않았다. | `emptyBench` | BenchModel.labels(턴의 자리만 놓인 빈 캔버스) | -ticket landing·pricing·cache | 옮김 |
| 35 | 코드 | 접힌 대화 줄의 노드: 예시 대화에서 센다. | `nodes` | MiniRail.nodes | b-work-mini | 옮김 |
| 36 | 코드 | 오른쪽 칸 | `bar` | PaneBar(탭마다) | t-pick·browser·files·changes·term·chat ↔ -right <탭> | 옮김 |

## 화면 구성: 작업대 칸 (`src/layout_bench.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | 캔버스의 표시가 주소로 풀린 줄들. | `ctxRows` | CtxRowView, PendingNode | b-pin | 옮김 |
| 2 | 코드 | 다음 요청에 함께 전해질 것: 기다리는 마크 바로 위에 줄로 놓인다. | `ctxNode` | CtxRowView, PendingNode | b-pin | 옮김 |
| 3 | 코드 | 오른쪽 칸에 놓을 캔버스. | `benchPane` | BenchPane, Bench.look(.85~1) | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |
| 4 | 코드 | 칸의 크기에 맞춰 보는 턴의 자리로 카메라를 옮긴다. | `benchFit` | BenchPane, Bench.look(.85~1) | b-work·ask·pin·back-1440 ↔ -bench <장면> | 옮김 |

## 예시 대화와 티켓 (`src/scenario.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | 셋째 턴의 물음에 「같이 바꾸기」로 답했을 때 달라지는 걸음(작업대 시안의 장면에서 쓴다) | `SCENARIO_BOTH` | Scenario.both | - | 옮김 |
| 2 | 코드 | 셋째 턴의 물음을 선 끝의 받침에 올릴 때(입력 영역 시안의 결정 요청). | `SCENARIO_ASK_PICK` | Scenario.askPick | - | 옮김(받침은 3단계) |
| 3 | 코드 | ---- 다른 티켓의 예시 대화 ---- 칸반과 사이드바의 어느 티켓이든 눌러 들어갈 수 있다(사용자 결정 2026-12-01). | `TICKET_CHATS` | TicketChats, SampleData.tickets | -ticket landing·pricing·cache ↔ 시안 사이드바 줄 누르기 | 옮김 |

## 예시 티켓 (`src/tickets.js`)

| # | 종류 | 무엇 | 시안의 자리 | Swift | 찍기 | 상태 |
|---|---|---|---|---|---|---|
| 1 | 코드 | 예시 티켓. | `TICKETS` | Tickets.list | t-none·t-state | 옮김 |
| 2 | 코드 | 칸반의 열 순서: 아침에 먼저 볼 것(답을 기다림, 안 본 결과)이 왼쪽에 온다. | `COLUMNS` | Tickets.columns | t-state | 옮김 |

합계 290줄.
