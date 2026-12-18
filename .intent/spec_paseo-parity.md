---
title: Paseo의 모든 기능을 Apis로 옮기기 — 설계
slug: paseo-parity
stage: spec
status: accepted
author: Dennis
date: 2026-12-18
---

# 설계

## 요구사항

1. 대조표(`docs/paseo-parity/`)의 모든 줄이 「있음」이거나 이유가 적힌 「해당없음」이 된다. 기준은 Paseo 원본 최신(upstream/main)의 클라이언트다.
2. 데몬 요청은 모두 생성된 타입(`ApisProtocol/Generated.swift`)으로 보낸다. 손으로 짠 JSON을 늘리지 않는다.
3. 새 화면은 Apis의 화면 문법(받침, 칩, 오른쪽 칸 탭, 마크, 칸반)에 맞추고, Paseo가 보이는 정보와 할 수 있는 동작을 빠뜨리지 않는다.
4. 단계마다 기존 흐름(실사용 점검, ApisKit 실데몬 테스트)이 그대로 통과한다.

## 구조

### 대조표

- `docs/paseo-parity/README.md`: 상태별 줄 수, 확인 방법, 갱신 규칙.
- `docs/paseo-parity/chat.md`, `workspace.md`, `system.md`: 줄마다 기능 · Paseo 위치 · Apis 상태 · Apis 위치 · 빠진 점. 기능을 옮기면 같은 커밋에서 그 줄을 「있음」으로 바꾸고 확인 방법을 적는다.
- 원본을 다시 병합하면 `git log <이전 병합>..upstream/main -- packages/app packages/desktop`으로 새 기능을 찾아 줄을 더한다.

### 프로토콜

- `apple/Tools/protocol-gen/messages.txt`에 Paseo가 내보내는 스키마 전부를 둔다(기존 108개를 앞에, 나머지 629개를 뒤에). `export.mjs`는 `schedule/`·`speech/` RPC 스키마도 읽는다.
- `AgentStore`(ApisSync)는 서버가 밀어 주는 메시지(워크스페이스·프로젝트·체크아웃·파일·터미널·스크립트·플러그인 갱신)를 받아 상태로 들고, 화면 모델(`ZoomModel`)은 `LiveLink`를 거쳐 그 상태를 읽는다.

### 데몬 설정

- Paseo의 설정 화면 대부분은 `GetDaemonConfig`·`SetDaemonConfig` 두 요청으로 오간다. `ApisSync`에 `DaemonConfigStore`를 두고 설정 화면 전체가 이것을 읽고 쓴다.

### 화면

- 대화(chat.md): `ChatLayout`·`ToolCard`·`DockView`·`MarkOverlay`를 넓힌다. 도구 종류별 카드, 계획 승인, 질문 답, 하위 에이전트, 사용량, 음성.
- 워크스페이스(workspace.md): 오른쪽 칸 탭을 종류별 하나에서 여러 개(닫기·이름·끌기·분할)로 바꾸고, 파일 편집·미리보기, diff 보기 방식·리뷰 댓글, PR 상태·병합, 스크립트·서비스, 라벨·고정, 커맨드 센터, 단축키 표.
- 앱·시스템(system.md): 설정 창을 Paseo 설정 섹션 전부로, 여러 호스트, 프로바이더 관리, 플러그인(목록·설치·설정·기여 화면), 알림 이벤트별 설정, 진단, 딥 링크.
- 컴패니언: `ApisPhone`이 같은 `ApisKit` 상태로 Mac 앱의 대화·패널·설정을 iPhone·iPad 관례로 보인다.

## 확인

- ApisKit: 새 메시지마다 실데몬 테스트(`APIS_DAEMON_URL`, `APIS_FEATURES=1`)에 왕복을 더한다.
- 화면: 작업 계정(`agentworkspace`)에서 개발 데몬(6768)에 붙인 앱을 `-shot`·실사용 점검으로 찍는다.
- 단계를 마칠 때 대조표의 상태 집계를 README에 갱신한다.
