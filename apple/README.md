# Apis (Mac)

코딩 에이전트에게 일을 시키고 결과를 받는 Mac 앱이다. 앱이 Paseo 데몬(`packages/server`)을 싣고 띄워 거기에 붙는다. 화면은 design 레포 `works/2026-11-apis-logo`의 시안을 옮긴 것이다.

## 구성

- `ApisMac/` — 앱. 화면 코드(칸반, 대화 줄, 받침, 오른쪽 칸, 작업대)와 데몬에 붙는 다리.
  - `DaemonHost` — 번들의 Node와 데몬을 띄우고 감시한다(포트 6780, `~/Library/Application Support/Apis/daemon`, 로그 `~/Library/Logs/Apis/daemon.log`). 이미 떠 있으면 붙기만 한다.
  - `LiveLink` — 데몬의 에이전트·타임라인·허가 요청을 화면의 티켓·턴·도구 카드·받침으로 옮긴다. 받침의 전달·덧붙이기·끼워 넣기·멈춤·답, 새 티켓, 모델 고르기를 데몬 요청으로 바꾼다.
  - `LivePanes` — 오른쪽 칸의 변경(diff, 커밋, 푸시, PR)과 파일(읽기 전용).
  - `LiveTerminal` — 오른쪽 칸의 터미널. 데몬 터미널의 이진 출력 프레임을 SwiftTerm(1.99.4)에 넣고, 입력과 크기를 `terminal_input`으로 보낸다. SwiftTerm의 빌드 플러그인(빌드 정보 생성) 때문에 `-skipPackagePluginValidation`으로 빌드한다.
  - `LiveBench` · `bench-mcp.mjs` — 작업대: 도구 기록에서 만든 종이, 티켓마다 저장하는 사람의 표시, 앱에 실은 작업대 도구(MCP).
  - `LiveSideChat` — 사이드 채팅: 본 대화를 넘겨받은 배경 에이전트.
  - `AppTools` — 명령줄 도구 설치(`~/.local/bin/apis`), 원격 데몬(SSH 터널).
- `ApisPhone/` — iPhone·iPad 앱. 릴레이(Apis 릴레이, `relay/`)를 거쳐 Mac의 데몬에 붙는다. 타임라인 변환(`TimelineMapper`)과 대화 데이터(`ChatData`)는 Mac과 함께 쓴다.
- `Packages/ApisKit/` — `ApisProtocol`(생성한 메시지 타입), `ApisConnection`, `ApisSync`(`AgentStore`). 데몬에 보내는 요청은 모두 생성한 타입으로 짠다. 새 요청을 쓰려면 `Tools/protocol-gen/messages.txt`에 스키마 이름을 더하고 `Tools/protocol-gen/generate.sh`로 다시 만든다.
- `Tools/` — 프로토콜 생성기, 데몬 꾸리기, 배포 스크립트.

## 만들고 실행하기

```sh
cd apple
xcodegen generate
xcodebuild -project Apis.xcodeproj -scheme Apis -destination 'platform=macOS' -derivedDataPath build -skipPackagePluginValidation build
open build/Build/Products/Debug/Apis.app --args -daemon ws://127.0.0.1:6768/ws
```

개발 빌드에는 Node와 데몬이 실려 있지 않다. `-daemon`으로 따로 띄운 개발 데몬에 붙거나, `APIS_DAEMON_DIR=<레포 루트>`를 주어 레포의 빌드된 데몬을 띄운다.

배포용 앱은 `Tools/make-app.sh --install`로 만든다. Release로 빌드하고, Node(시스템 라이브러리에만 기대는 공식 빌드)와 데몬(필요한 패키지만, 217MB)을 싣고, 안쪽부터 Developer ID로 서명해 `~/Applications/Apis.app`에 넣는다. 공증은 `--notarize <keychain-profile>`.

## 실행 인자

| 인자                                                                                | 뜻                                                                                                                                                                               |
| ----------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `-daemon ws://…/ws`                                                                 | 그 데몬에 붙는다(앱이 데몬을 띄우지 않는다)                                                                                                                                      |
| `-daemonPort 6790`                                                                  | 앱이 띄울 데몬의 포트                                                                                                                                                            |
| `-right <탭>`                                                                       | 오른쪽 칸의 탭(`bench`, `files`, `changes`, `none` …)                                                                                                                            |
| `-shot <png> -shotafter <초> -shotticket <제목 일부> -shotzoom <0~3> -shotexit YES` | 실제 창을 그림으로 쓴다(화면 녹화 권한, 포인터 없이)                                                                                                                             |
| `-ssh <호스트[:포트]>`                                                              | SSH 터널로 원격 데몬(기본 6767)에 붙는다                                                                                                                                         |
| `-installcli YES`                                                                   | 명령줄 도구를 설치하고 끝낸다                                                                                                                                                    |
| `-livebench <폴더>`, `-sidecheck <폴더>`                                            | 실제 데몬에서 작업대·사이드 채팅 흐름을 돌리고 찍는다(Haiku·Sonnet을 부른다)                                                                                                     |
| `-dogfood <폴더> -livecwd <git 폴더>`                                               | 실사용 점검: 기능·테스트·커밋, 변경 탭 커밋, 같은 레포의 동시 티켓(워크트리), 그림 붙이기, 찾기 창을 차례로 돌리고 찍는다(Sonnet을 부른다)                                       |
| `-perfcheck <폴더> -livecwd <git 폴더> -forceActive YES`                            | 성능 측정: 실제 티켓 하나를 일하게 하며 5초마다 CPU·프레임·동기화·타임라인 받기를 `perf.txt`에 쓴다(배포 빌드로 잰다)                                                            |
| `-perfreplay <폴더> -forceActive YES -daemon ws://127.0.0.1:9/ws`                   | 대화 칸 측정(데몬 없이): 긴 티켓(턴 26개)에 2.6초마다 새 말과 도구를 놓으며 CPU·실행한 명령 수·프레임·조각별 몸통 계산 횟수를 `perf.txt`에 쓴다(`-replayRounds`, `-replayTurns`) |
| `-livecheck <폴더> -livecwd <git 폴더>`                                             | 실제 데몬에서 새 티켓, 허락·거절, 덧붙이기, 끼워 넣기, 멈춤, 쌓인 말의 전달을 차례로 돌리고 단계마다 찍는다(Haiku를 부른다)                                                      |

## 조작

- 핀치, ⌘ + 휠: 확대 단계(0 칸반, 1 대화, 2 사이에 한 말, 3 과정 전부). 작업대 위에서는 캔버스를 키운다.
- ⌘N 새 티켓(칸반 아래의 받침), ⌘O 프로젝트 추가(새 티켓이 일할 폴더), ⌘0~⌘3 단계, ⌘\\ 대화 줄 접기.
- 받침: 일하는 중에 전달한 말은 받침 위에 쌓였다가 턴이 끝나면 다음 턴이 된다. 쌓인 말의 「지금」으로 하던 턴에 끼워 넣고, 「멈춤」으로 그친다. 실행 허가는 허락·늘 허락·거절로 답하고, 적은 글은 거절 이유가 된다.
- 판 아래 받침에서 `@폴더이름 할 일`로 다른 프로젝트에 티켓을 만든다.
