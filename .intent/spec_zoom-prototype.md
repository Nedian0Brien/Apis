---
title: 확대·축소 전환 프로토타입 (Mac)
slug: zoom-prototype
stage: spec
status: accepted
intent: .intent/intent_zoom-prototype.md
date: 2026-11-28
---

# 확대·축소 전환 프로토타입 (Mac) — 명세

## 요구사항

- [ ] 확대 값 `zoom`(0~3) 하나가 화면 전체를 결정한다. 핀치, 단축키, 단계 표시, 실행 인자가 모두 이 값을 바꾼다.
- [ ] 0~1: 고른 티켓의 틀이 칸반 안의 자리에서 창 전체로 이어서 커지고, 칸반은 물러나며 흐려진다.
- [ ] 1~2: 턴마다 요약 글이 상세 글로 바뀌고, 행 높이가 두 높이 사이를 이어서 움직인다.
- [ ] 2~3: 턴 안에서 도구 기록 행이 높이 0에서 열린다.
- [ ] 고른 턴의 위쪽 끝이 1~3 구간에서 같은 화면 높이에 머문다.
- [ ] 핀치를 놓으면 가장 가까운 정수 단계로 스프링으로 붙는다. `-zoom 1.5`로 실행하면 붙지 않고 그 값에 머문다.
- [ ] 마크는 `design/works/2026-11-apis-logo/apis_parts.py`의 치수(RO 178, RI 104, CORE 40, 빛 방향 -105도)와 `status-motion.html`의 색과 움직임 식을 쓴다.
- [ ] 창에 "예시 데이터"와 가정한 열 구성을 표시한다. 동작하지 않는 조작부는 제자리에 비활성으로 둔다.

## 설계

새로 만드는 것뿐이다. 레포에 Swift 앱 코드가 없다.

- `apple/project.yml`: xcodegen 프로젝트. macOS 앱 타깃 `ApisPrototype` 하나. 소스는 폴더 동기화.
- `ZoomModel`(`@Observable`, 메인 액터): `zoom`, 고른 티켓과 턴, 핀치 중의 기준값, 정수 단계로 붙이기.
- `ZoomScreen`: `MagnifyGesture`와 단축키를 받아 `ZoomModel`을 바꾸고, 칸반 층과 채팅 층을 겹쳐 그린다.
- `KanbanLayer`: 열과 티켓. 고른 티켓의 틀 위치를 좌표 공간에서 읽어 올린다.
- `ChatLayer`: 틀을 티켓 자리와 창 전체 사이에서 보간한다. 안쪽은 턴 목록이고, 턴마다 요약, 상세, 도구 기록의 높이를 재어 `zoom`으로 보간한다. 고른 턴이 머물도록 목록 전체의 세로 위치를 계산한다.
- `ApisMark`: `TimelineView`와 `Canvas`로 여섯 면과 가운데 셀을 그린다. 상태와 움직임 종류를 받는다.
- `SampleData`: 티켓과 턴의 예시.

## 버린 대안

- 단계마다 화면을 따로 두고 전환 애니메이션으로 잇기: 핀치 도중의 중간 상태를 손으로 붙잡고 볼 수 없다.
- `ScrollView`와 스크롤 위치 고정: 행 높이가 움직이는 동안 고른 줄이 튀는지 직접 제어할 수 없다. 이번에는 스크롤을 빼고 위치를 직접 계산한다.
- 디자인 레포의 프로토타입 플레이그라운드: 타깃이 iPhone과 Vision Pro뿐이고 프로젝트를 손으로 고칠 수 없다.

## 함정

- SDK 27에서 `@State`는 매크로다. 초깃값을 선언과 `init` 양쪽에서 주지 않는다.
- Swift 6 엄격한 동시성: 모델은 `@MainActor`, 그리기 함수는 값만 받는다.
- 글 높이는 창 너비에 따라 달라진다. 너비가 바뀌면 다시 잰다.

## 완료 기준

`xcodebuild -project apple/ApisPrototype.xcodeproj -scheme ApisPrototype -destination 'platform=macOS' build`가 성공하고, `-zoom` 값을 0, 0.5, 1, 1.5, 2, 2.5, 3으로 준 창을 찍은 화면에 겹침과 잘림이 없다.
