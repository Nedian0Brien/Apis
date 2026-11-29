---
title: 확대·축소 전환 프로토타입 (Mac)
slug: zoom-prototype
stage: plan
status: accepted
intent: .intent/intent_zoom-prototype.md
spec: .intent/spec_zoom-prototype.md
date: 2026-11-28
---

# 확대·축소 전환 프로토타입 (Mac) — 구현 계획

## 바뀌는 파일

| 파일 | 무엇을 |
|---|---|
| `apple/project.yml` | xcodegen 프로젝트 정의 |
| `apple/.gitignore` | 생성된 프로젝트와 빌드 폴더 제외 |
| `apple/README.md` | 만드는 법과 실행 인자 |
| `apple/Prototype/ApisPrototypeApp.swift` | 앱 진입점, 창, 메뉴, 창 없이 화면을 PNG로 쓰는 `-snapshot` |
| `apple/Prototype/ZoomModel.swift` | 확대 값과 선택 상태 |
| `apple/Prototype/WheelInput.swift` | ⌘ + 휠을 확대 값으로 바꾸기 |
| `apple/Prototype/SampleData.swift` | 예시 티켓과 턴 |
| `apple/Prototype/ZoomScreen.swift` | 조작과 층 겹치기, 단계 표시 |
| `apple/Prototype/KanbanLayer.swift` | 칸반과 티켓 카드 |
| `apple/Prototype/ChatLayout.swift` | 채팅의 치수와 자리 계산 |
| `apple/Prototype/ChatLayer.swift` | 채팅 틀과 턴 그리기 |
| `apple/Prototype/ToolIcon.swift` | 도구 아이콘, 육각형과 원 흔적 |
| `apple/Prototype/ApisMark.swift` | 로고 마크 그리기와 움직임 |
| `apple/Prototype/Theme.swift` | 색과 보간 함수 |

## 작업 순서

1. 프로젝트 뼈대와 `ApisMark`를 만들고 빌드한다. 마크만 띄워 모양을 확인한다.
2. `SampleData`, `ZoomModel`, `KanbanLayer`를 만든다. 칸반이 보인다.
3. `ChatLayer`의 틀 보간(0~1)을 만든다.
4. 턴 목록의 높이 보간과 고른 턴 고정(1~3)을 만든다.
5. 핀치, 단축키, 단계 표시, 실행 인자를 잇는다.
6. 확대 값 일곱 개에서 창을 찍어 겹침과 잘림을 고친다.

## 가장 위험한 단계

4단계. 요약, 상세, 도구 기록의 높이를 재는 것과 그리는 것이 서로를 다시 부르면 화면이 떨리거나 멈춘다. 높이는 숨긴 사본에서 한 번 재어 모델에 넣고, 그리는 쪽은 그 값만 읽는다. 풀리지 않으면 높이를 글자 수로 어림한 고정값으로 물러난다.

구현하며 바뀐 점: 높이는 숨긴 사본 대신 `NSString.boundingRect`로 그리기 전에 잰다. 확대 값의 스프링은 SwiftUI 애니메이션 대신 모델이 직접 계산해, 중간 값에서도 같은 식으로 그려지게 했다. 요약과 상세는 같은 줄에서 겹쳐 보이지 않도록 요약이 먼저 사라지고 상세가 위에서부터 펼쳐진다.

마우스 조작을 더했다(2026-11-28). ⌘ + 휠과 턴 더블클릭이다. 포인터 아래의 티켓과 턴은 화면에서 재지 않고 `KanbanMetrics`와 `TurnLayout`의 식으로 찾는다. 고른 턴이 바뀔 때 목록이 튀지 않도록 직전 턴과 새 턴의 자리 사이를 0.32초 동안 잇는다. 확대 값의 스프링은 목표가 바뀌어도 속도를 이어받는다. 클릭은 줄마다 받지 않고 창 전체에서 누른 자리로 받는다. 첫 클릭으로 목록이 움직여도 두 번째 클릭이 처음 누른 턴으로 들어가게 하려는 것이다.

채팅을 다시 짰다(2026-11-28). 턴을 요청, 걸음(메시지와 도구), 요약, 통계로 바꾸고, 자리 계산을 `ChatLayout` 하나로 모았다. 고른 턴을 붙드는 계산과 턴 더블클릭은 없앴고, 턴 클릭은 접기와 펼치기가 되었다. 누른 턴이나 포인터 아래의 턴을 화면의 같은 높이에 붙들어 두는 값 하나로 스크롤을 정한다. 치수는 `chat-motion.html`을 화면 밖에서 렌더링해 `getBoundingClientRect`로 잰 값이다.

접고 펼치는 움직임을 다시 짰다(2026-11-28). 깊이 하나를 두 구간으로 나눠 각각 감속시킨 탓에 클릭으로 접고 펼 때 가운데에서 한 번 멈췄다. 메시지와 도구의 열린 정도를 따로 두고 함께 움직이게 했고, 글은 줄 사이가 벌어진 뒤에 나타나게 했다. 움직임은 `-film`으로 1/30초 간격의 화면을 찍어 확인한다.

턴 접기를 합의한 시안대로 다시 만들었다(2026-11-29). 기준은 design 레포 `works/2026-11-apis-logo/chat-fold.html`이고 치수는 그 페이지를 화면 밖에서 렌더링해 잰 값이다. 턴에서 요약을 빼고 과정과 답으로 나눴다. `ChatLayout`은 세 모습을 잇던 계산을 버리고 과정의 줄을 한 번만 놓는다. 접고 펼치는 스프링과 붙들어 둔 높이를 옮기던 계산을 없애고, 0.18초 곡선을 시간의 함수로 계산해 `TimelineView`로 그린다. 클릭과 호버는 작업 줄에서만 받는다. `-film`은 1/120초 간격으로 찍는다.

확대 단계를 넷으로 확정하고 밝은 테마를 넣었다(2026-11-29). 기준은 design 레포의 `chat-levels.html`, `chat-light.html`, `mark-light.html`이다. 턴의 상태를 값 하나에서 둘(`Fold.open`, `Fold.spread`)로 늘려 "사이에 한 말" 단계를 넣었고, 이어서 쓴 도구는 한 묶음으로 자리를 잡는다. 점선을 없애고 꺾쇠(`FoldBracket`)를 넣었다. 색은 `ThemeColor`(두 테마의 값을 가진 `ShapeStyle`)로 바꿨고, `Canvas`에 그리는 마크는 테마를 받아 밝은 쪽을 따로 그린다. `Canvas`의 필터 길이는 화면의 pt라서 마크의 좌표 단위에 배율을 곱한다(54, 100, 216pt로 그려 확인). 흐림의 반지름은 시안의 표준 편차의 두 배로 주어야 같은 너비로 퍼진다. `-marksheet`와 `-marktime`으로 멈춘 마크를 찍어 시안과 견준다.

## 검증

```
cd apple && xcodegen generate
xcodebuild -project ApisPrototype.xcodeproj -scheme ApisPrototype -destination 'platform=macOS' -derivedDataPath build build
build/Build/Products/Debug/ApisPrototype.app/Contents/MacOS/ApisPrototype -zoom 1.5 -snapshot /tmp/z1.5.png
```

확인할 화면: 확대 값 0, 0.5, 1, 1.5, 2, 3. `-depth 0`과 `-depth 1`을 시안의 모두 접힌 모습, 모두 펼친 모습과 나란히 놓고 본다. `-film`의 프레임에서 과정 안의 줄 간격이 그대로인지 본다. 조작 경로: 칸반에서 티켓 고르기 → 핀치로 끝까지 확대 → 끝까지 축소.
