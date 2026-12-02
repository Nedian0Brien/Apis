---
title: 코딩 도구로서의 공백 메우기 — 설계
slug: coding-tool-parity
stage: spec
status: accepted
author: Dennis
date: 2026-12-03
---

# 설계

## 요구사항

1. 데몬·에이전트·SSH 실패가 이유와 할 일(다시 시도, 재시작, 설치 안내)과 함께 화면에 남는다. 6초 뒤 사라지는 `liveError` 한 줄로 끝내지 않는다.
2. Codex·OpenCode 티켓 생성과 진행 중 변경이 Claude와 같은 길(model, modeId, thinkingOptionId)로 데몬에 간다.
3. 대화는 데몬의 스트림 이벤트를 받아 그 자리에서 고친다. 다시 받기(re-fetch)는 연결이 돌아올 때와 빠진 구간을 메울 때만 한다.
4. 새 데몬 요청은 모두 생성된 타입(`ApisProtocol/Generated.swift`)으로 보낸다. 손으로 짠 JSON을 늘리지 않는다.
5. 단계마다 기존 흐름(온보딩, 실사용 점검)이 그대로 통과한다.

## 구조

### 프로토콜

- `apple/Tools/protocol-gen/messages.txt`에 다음 묶음을 더한다: rewind, timeline.search, checkout_pull·checkout_switch_branch, list_provider_models·modes, schedule(create·list·update·delete·run), file upload·fs.file, agent.delete, usage·context window 필드.
- `npm run build --workspace=@getpaseo/protocol` 뒤 `apple/Tools/protocol-gen/generate.sh`로 다시 만든다. 생성 결과는 손대지 않는다.

### 오류

- `DaemonHost.State.failed(String)`과 `AgentStore.lastError`를 `ZoomModel`의 오류 상태 하나(`ProblemState`: 종류, 문구, 할 일)로 모은다. 사이드바 「이 Mac」 줄과 받침 위 띠가 이를 그린다.
- 인증 만료는 데몬이 보내는 provider 오류 코드로 가른다. 에이전트 CLI 없음은 `-onboarding`의 찾기 결과를 다시 쓴다.
- 데몬 재시작은 `DaemonHost.restart()`를 앱 메뉴와 오류 띠의 단추에 잇는다(`DaemonHost.swift:117` 주석이 말하는 메뉴를 실제로 만든다).
- `AppTools.swift:45`가 버리는 SSH 오류를 같은 `ProblemState`로 올린다.

### 프로바이더

- `LiveLink.swift:514-516`의 Claude 전용 분기를 없애고 provider와 상관없이 model·mode·thinking을 넣는다.
- 모델·모드 목록은 `store.models[provider]`처럼 데몬 목록에서 받는다. `MarkOverlay.swift:28`의 고정 「기본 모델」과 `MarkRole.models`는 데몬이 답하지 않을 때만 쓴다.
- 커진 마크의 면은 `settings`가 아니라 지금 티켓의 `AgentSnapshot`(model, modeId, thinking)을 보이고, 바꾸면 그 티켓에 set 요청을 보낸다. 새 티켓의 기본값만 `settings`에 남는다.

### 대화

- 스트리밍: `AgentStore.scheduleRefetch`(0.12–0.5초 디바운스) 대신 `agent_stream` 이벤트를 `TimelineMapper`에 바로 넣어 마지막 줄을 늘린다. 순서 번호가 비면 그 구간만 다시 받는다.
- 컴팩션: `TimelineMapper`의 `default: break`에서 버리는 compaction 항목을 `Step.mark`로 대화에 남긴다.
- 컨텍스트: `contextWindowUsedTokens / contextWindowMaxTokens`를 받침 꼬리표 옆 막대로 그린다.
- `@파일`: 입력칸에서 `@`를 치면 fs 목록 요청으로 레포 파일을 고르는 작은 목록을 띄우고, 고른 경로를 본문에 넣는다.
- 첨부: 이미지 외 파일은 file upload 요청으로 올리고 받침 위에 칩으로 보인다.
- 코드 강조·표: `ChatMarkdown.swift`에 코드 블록 토큰 색(Swift, TS, Python, shell, JSON 정도)과 GFM 표 렌더를 더한다.
- 되감기: 요청 줄의 메뉴에서 `agent.rewind`를 보내고, 그 뒤 줄들을 걷어 낸다. 포크는 같은 메뉴에서 기존 ForkContext로 새 티켓을 만든다.
- 쌓은 말: `dock.queue`를 티켓 id별로 `UserDefaults`(또는 앱 지원 폴더 JSON)에 저장한다. ⌘.은 지금 티켓의 cancel을 보낸다.

### git·티켓

- 변경 탭 머리에 브랜치 고르기(바꾸기, 새로 만들기)와 pull 단추를 둔다. 파일 줄마다 체크를 두고 고른 경로만 커밋 요청에 넣는다.
- 티켓 삭제는 칸반 카드·사이드바 메뉴에서 `agent.delete`를 보낸다(되돌릴 수 없음 확인).
- 찾기 창(`TicketFinder.swift:17`)이 제목·폴더 다음으로 `agent.timeline.search` 결과를 아래 칸에 보인다.
- 「다른 도구에서 하던 세션」 0개: 실사용 점검으로 원인을 찾고 고친다. 합친 뒤에는 워크트리 브랜치를 지운다.

### 비어 있던 화면

- 예약 작업: 사이드바 단추가 오른쪽 칸에 예약 목록·만들기를 연다. 데몬 schedule 서비스(`packages/server/src/server/schedule/`)를 쓴다.
- 받아쓰기: `SFSpeechRecognizer` 기기 안 인식으로 입력칸에 글을 채운다. 마이크·음성 인식 권한 설명을 Info.plist에 넣는다.
- 「+」 탭: 오른쪽 칸의 "pick" 탭에 열 수 있는 것(변경, 파일, 터미널, 예약)의 목록을 그린다.

### 배포

- `Tools/make-app.sh`에 `--notarize`(notarytool, 키체인 프로필 이름은 Dennis가 정함)를 더하고 DMG를 만든다.
- 자동 업데이트는 Sparkle을 SwiftPM으로 넣고, appcast를 배포 주소에 둔다.

## 바뀌는 곳

`ApisKit`(ApisProtocol 생성물, AgentStore, TimelineMapper, DaemonHost), `ApisMac`(LiveLink, ZoomModel·+Live, MarkOverlay, DockView, ChatMarkdown, TicketFinder, WindowView, PaneViews, SettingsView, AppTools, 새 파일: ProblemBanner, ScheduleView, MentionPicker, Dictation), `Tools/make-app.sh`, Info.plist.
