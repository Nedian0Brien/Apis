# Apis Mac 개발과 검증

Apis는 코딩 에이전트에게 일을 시키고 결과를 받는 Mac 앱이다. 티켓 하나가 최상위 에이전트 하나이고, 칸반·대화 줄·받침·작업대로 일을 본다. 이 레포는 Paseo(getpaseo/paseo, Apache-2.0)의 포크이며, 데몬(`packages/server`)과 프로토콜(`packages/protocol`)은 Paseo의 것을 그대로 쓰고 화면은 `apple/`의 SwiftUI 앱이 새로 맡는다.

## 레포 지도

- `apple/ApisMac` — Mac 앱(SwiftUI). 화면 코드는 design 레포 `works/2026-11-apis-logo` 시안을 옮긴 것이다. `LiveLink`가 데몬의 상태를 화면 모델(`ZoomModel`)로 옮기고, `DaemonHost`가 번들의 Node와 데몬을 띄운다.
- `apple/Packages/ApisKit` — `ApisProtocol`(Zod에서 생성한 메시지 타입), `ApisConnection`(WebSocket·hello·RPC), `ApisSync`(`AgentStore`: 에이전트·타임라인·허가 요청).
- `apple/Tools` — `protocol-gen/generate.sh`(Zod → JSON Schema → Swift), `bundle-daemon.mjs`(데몬과 필요한 패키지만 복사), `make-app.sh`(Release 빌드·싣기·서명·설치).
- `docs/implementation-plan.md` — 구현 단계(M0~M7)와 정한 것. `docs/app-progress.md` — 지금까지 한 것과 남은 것.

## 만들고 실행하기

```sh
cd apple && xcodegen generate
xcodebuild -project Apis.xcodeproj -scheme Apis -destination 'platform=macOS' -derivedDataPath build -skipPackagePluginValidation build
open build/Build/Products/Debug/Apis.app --args -daemon ws://127.0.0.1:6768/ws   # 개발 데몬에 붙기
cd ..
```

설치할 때만 레포 루트에서 실행한다.

```sh
apple/Tools/make-app.sh --install  # 배포용 빌드를 ~/Applications에 설치
```

- 개발 데몬: `PASEO_HOME=/tmp/apis-dev-home PASEO_LISTEN=127.0.0.1:6768 PASEO_DICTATION_ENABLED=false node packages/server/dist/scripts/supervisor-entrypoint.js`
- 배포본은 자기 데몬을 `127.0.0.1:6780`, `~/Library/Application Support/Apis/daemon`에서 띄우고 로그를 `~/Library/Logs/Apis/daemon.log`에 쓴다.
- ApisKit 테스트: `cd apple/Packages/ApisKit && swift test`. 데몬에 붙는 테스트는 `APIS_DAEMON_URL`(읽기), `APIS_FLOW=1`(실제 모델을 부른다)일 때만 돈다.
- 화면 확인: `-shot <png> -shotafter <초> -shotticket <제목 일부> -shotzoom <0~3> -right <탭> -shotexit YES`로 실제 창을 그림으로 쓴다. 포인터와 키보드는 쓰지 않는다. 손으로 하는 확인은 사람이 한다.

## Apis 규칙

- 포트 6767의 데몬(사용자가 쓰는 Paseo)은 건드리지 않는다. 개발은 6768, 배포본은 6780이다.
- 데몬의 `PASEO_HOME`에 있는 `daemon-keypair.json`, `config.json`, `local-credential`은 열지 않는다.
- 프로토콜 타입은 손으로 고치지 않는다. `apple/Tools/protocol-gen/messages.txt`에 메시지를 더하고 `generate.sh`를 돌린다.
- 화면의 모양은 design 레포의 시안 페이지에서 먼저 정하고 앱에 옮긴다. 확인은 실제 데몬에 붙인 창을 `-shot`이나 실사용 점검(`-dogfood`)으로 찍어서 한다.
- 데몬에 아직 붙지 않은 화면은 제자리에 비활성으로 둔다.
- Swift만 바꾼 커밋은 TS 타입 검사 훅을 건너뛴다(`LEFTHOOK_EXCLUDE=typecheck git commit …`). TS를 바꿨으면 [Paseo 규칙](PASEO.md)대로 typecheck·lint·format을 돌린다.
- `upstream`(getpaseo/paseo)에는 푸시하지 않는다. `origin`은 Nedian0Brien/Apis다.
