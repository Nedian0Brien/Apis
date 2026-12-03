---
title: 코딩 도구로서의 공백 메우기 — 계획
slug: coding-tool-parity
stage: plan
status: accepted
author: Dennis
date: 2026-12-03
---

# 계획

브랜치 `app/m0`, 워크트리 `worktree/app`. 단계마다 커밋하고 `main`에 넣어 푸시한다. 「시안」 표시가 있는 단계는 HTML 시안 아티팩트로 먼저 합의한 뒤 Swift로 옮긴다.

## 단계

| 단계 | 내용                                                                             | 시안                    | 기대는 것                        |
| ---- | -------------------------------------------------------------------------------- | ----------------------- | -------------------------------- |
| 0    | 프로토콜 생성 목록 늘리기, 점검 결함 둘(다른 도구 세션 0개, 합친 뒤 브랜치 남음) | 없음                    | 없음                             |
| 1    | 오류 띠·사이드바 상태, 데몬 재시작 메뉴, 인증 만료·CLI 없음·SSH 오류             | 오류 띠                 | 0                                |
| 2    | Codex·OpenCode model·mode·thinking 전달, 데몬 모델 목록, 티켓 실제 값 표시       | 없음                    | 0                                |
| 3a   | 글자 단위 스트리밍, 컴팩션 표시, 코드 강조·표                                    | 없음                    | 0                                |
| 3b   | 컨텍스트 막대, `@파일`, 파일 첨부, 쌓은 말 보존, ⌘.                              | 컨텍스트 막대, `@` 목록 | 0, 3a                            |
| 3c   | 되감기·포크 메뉴                                                                 | 되감기                  | 0, 3a                            |
| 4    | 브랜치 바꾸기·만들기, pull, 고른 파일 커밋, 티켓 삭제, 대화 찾기                 | 브랜치 고르기           | 0                                |
| 5    | 예약 작업, 받아쓰기, 「+」 탭                                                    | 예약, 받아쓰기, 새 탭   | 0                                |
| 6    | 공증 DMG, Sparkle 자동 업데이트                                                  | 없음                    | Dennis의 키체인 프로필·배포 주소 |

0을 마친 뒤 2, 3a, 4, 5는 서로 다른 파일을 주로 건드려 나란히 진행할 수 있다. 3b·3c는 3a의 스트리밍 구조 위에 얹는다.

## 바뀌는 파일

- 0: `apple/Tools/protocol-gen/messages.txt`, `ApisProtocol/Generated.swift`(생성), `TicketFinder.swift`, `LiveLink.swift`(merge 뒤 브랜치 삭제)
- 1: `DaemonHost.swift`, `AgentStore.swift`, `ZoomModel.swift`, `ZoomModel+Live.swift`, `WindowView.swift`, `AppTools.swift`, 새 `ProblemBanner.swift`, `ApisMacApp.swift`(메뉴)
- 2: `LiveLink.swift`, `MarkOverlay.swift`, `ZoomModel+Live.swift`(`modelChoices`), `SettingsView.swift`
- 3a: `AgentStore.swift`, `TimelineMapper.swift`, `ChatMarkdown.swift`
- 3b: `DockView.swift`, 새 `MentionPicker.swift`, `ZoomModel+Live.swift`(queue 저장), `LiveLink.swift`(upload)
- 3c: `PaneViews.swift`(요청 줄 메뉴), `LiveLink.swift`
- 4: `PaneViews.swift`(변경 탭), `LiveLink.swift`, `TicketFinder.swift`, `KanbanLayer.swift`(카드 메뉴)
- 5: `WindowView.swift`, 새 `ScheduleView.swift`, 새 `Dictation.swift`, `PaneViews.swift`, Info.plist
- 6: `Tools/make-app.sh`, `Package.swift`·프로젝트(Sparkle), 새 `Updater.swift`

## 검증

단계마다 아래를 모두 통과해야 `main`에 넣는다.

1. Release 빌드: `apple/`에서 `xcodebuild -project Apis.xcodeproj -scheme Apis -destination 'platform=macOS' -configuration Release -derivedDataPath build/rel -skipPackagePluginValidation CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=NO build`
2. 기존 흐름: 작업 계정에서 `aw run /Users/Shared/AgentWorkspace/work/onboard.sh`(라이트·다크), `aw run /Users/Shared/AgentWorkspace/work/dogfood.sh --timeout 1500`
3. 새 흐름: 단계의 기능을 `-dogfood` 시나리오에 단계로 더하고 같은 점검에서 통과시킨다. 1단계는 데몬 주소를 `ws://127.0.0.1:9/ws`로 주고 PATH에서 `claude` 스텁을 뺀 채 캡처한다.
4. 화면: 바뀐 화면의 전·중·후 캡처를 직접 보고 보고에 붙인다. 못 본 화면은 「화면 미확인」으로 적는다.
5. 0단계 뒤: `git diff --stat ApisProtocol/Generated.swift`로 기존 타입이 지워지지 않았는지 본다.

## 가장 위험한 곳

- 3a 스트리밍: `AgentStore`가 지금은 다시 받기로 정합을 맞춘다. 이벤트를 바로 적용하면 순서가 꼬이거나 줄이 겹칠 수 있다. 순서 번호 확인과 빈 구간 다시 받기를 같이 넣고, 실사용 점검에서 긴 답(코드 블록 포함) 하나를 끝까지 비교한다.
- 0 프로토콜 다시 만들기: 생성기가 기존 타입 이름을 바꾸면 앱 전체가 깨진다. 다시 만든 뒤 바로 빌드하고, 바뀐 이름은 같은 커밋에서 고친다.
- 6 배포: 자격 증명과 배포 주소가 없으면 진행할 수 없다. 이 단계 앞에서 멈추고 Dennis에게 한 번에 받는다.

## 진행 상태

- 2026-12-03: intent·spec·plan 작성.
- 2026-12-03: 0–5단계 구현·확인, `main`에 넣음(e9593f3aa … e3a775b7f). 시안 단계는 Dennis의 「끝까지 진행」 지시로 건너뜀.
- 2026-12-03: 6단계 `make-app.sh --dmg` 추가. 공증(키체인 프로필)은 Dennis를 기다림.
- 2026-12-03: 자동 업데이트를 공개 GitHub Releases로 정함(Dennis). `Updater.swift`, `make-app.sh --feed/--release`, 빌드 번호를 Info.plist에. 작업 계정에서 900 → 901 업데이트 확인(`upd-start.sh`, `upd-after.sh`, `upd-clean.sh`). Apis 레포를 공개로 돌리고(Dennis) 첫 릴리스 `v0.1.0-7121`을 올림, GitHub에서 받는 업데이트를 작업 계정에서 확인(`upd-gh.sh`, `upd-gh-after.sh`). 공증만 남음.
- 확인 단계: `apple/ApisMac/ParityMore.swift`(stream, compact, mention, attach, rewind, git, schedule, launcher, delete). 작업 계정에서 `parity-only.txt`에 단계를 적고 `parity-prep.sh` → `aw run parity.sh`.
