---
title: 데모 모드 분리와 프로토콜 요청 타입화
slug: structure-cleanup
stage: spec
---

# spec: structure-cleanup

## 프로토콜

- `apple/Tools/protocol-gen/messages.txt`에 요청·응답 스키마를 더한다: 터미널(목록·만들기·구독·끊기·입력·찍기·끝내기), 파일 탐색, checkout(diff·commit·push·PR), workspace.create, update_agent, refresh_agent, import_agent, delete_agent, clear_agent_attention, set_agent_feature, list_commands, get_providers_snapshot, fetch_recent_provider_sessions, agent.fork_context, daemon.get_pairing_offer.
- `generate.sh`로 `Generated.swift`를 다시 만든다(`PROTOCOL_DIST`는 주 체크아웃의 `packages/protocol/dist`).
- `AgentStore`, `TerminalHub`, `LivePanes`, `LiveLink`, `PairWindow`, `ApisPhone`의 딕셔너리 요청을 생성된 구조체로 바꾸고, 응답은 생성된 응답 타입으로 디코드한다.
- 남기는 딕셔너리: 연결 봉투(`DaemonConnection`의 hello·ping·session), 터미널 이진 프레임.
- 생성기가 표현하지 못하는 필드(유니온 등)는 `JSONValue`로 남는다. 그 필드만 딕셔너리로 채운다.

## 데모

- 이름: `liveScript`→`demoScript`, `livePlaying`→`demoPlaying`, `liveStart`→`demoStart`, `liveTicket`→`demoTicket`, `startLive()`→`startDemo()`, `LiveRun.swift`의 대본 타입 `LiveScript`→`DemoScript`.
- `ApisMac/Demo/`: `DemoScript.swift`(옛 LiveRun), `ZoomModel+Demo.swift`(대본 재생, 보낸 말 흉내, 예시 묻기, 판의 새 카드 흉내), `DockController+Demo`(받침 동작의 데모 갈래), 예시 데이터(`TicketChats`, `SampleData`, `PanePicks`).
- 동작 함수(`start`, `give`, `steer`, `halt`, `answerAsk`, `choose`, `boardGive`, `finish`)는 맨 앞에서 `if let live { … return }`로 실제 갈래를 처리하고, 그 밖은 데모 함수 하나를 부른다.
- `project.yml`: Debug 설정에 `SWIFT_ACTIVE_COMPILATION_CONDITIONS: APIS_DEMO`. 데모 파일과 데모를 부르는 자리는 `#if APIS_DEMO`로 감싼다. Release에서 `-sample`은 무시한다.
- 데모와 실제가 함께 쓰는 화면 상태(턴 목록, 접기, 받침 상태)는 그대로 `ZoomModel`에 둔다.

## 검증

- `xcodebuild` Debug·Release, ApisPhone 시뮬레이터 빌드.
- `-sample -shot`으로 시안 화면 캡처를 전과 비교.
- `-dogfood`, `APIS_FEATURES=1 swift test --filter LiveFeatureTests`.
