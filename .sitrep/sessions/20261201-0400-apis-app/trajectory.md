# 경과

## 2026-12-01

### 04:00 · 이어받음 · 20261128-1356-apis-visualization

프로토타입(proto/zoom)과 구현 계획을 바탕으로 worktree/app(app/m0)에서 시작함

### 04:10 · T1 완료 · 프로토콜 생성기와 연결

- zod toJSONSchema → gen.py → Generated.swift(메시지 26종), 실제 데몬 기록 디코드 테스트 통과
- DaemonConnection(hello, RPC, ping), AgentStore(에이전트·타임라인·허가), 커밋 64af876bb, 8fac88729

### 04:30 · T2 완료 · 화면을 데몬 데이터에 붙임

- apple/Prototype → apple/ApisMac, LiveLink, DaemonHost, 커밋 33767f314
- 대화 줄 대조 45/45 그대로 맞음

### 04:35 · T1 발견 · Node 번들

- Homebrew node는 libnode 동적 링크라 옮길 수 없음 → 이 Mac의 공식 빌드 Node 24 사본 사용, node-pty는 N-API 프리빌드라 그대로 동작
- 데몬 번들 739MB → 217MB(Claude SDK 플랫폼 바이너리·음성 런타임 제외, 데몬은 설치된 claude를 씀)

### 04:45 · T8 · Developer ID 서명과 설치

- make-app.sh로 Release 빌드·싣기·서명·~/Applications 설치, 배포본이 6780에 자기 데몬을 띄움

### 05:00 · T3 발견 · 허가 답

- 받침에 적은 글이 「늘 허락」으로 가던 결함을 고침(적은 글은 거절 이유). 늘 허락은 suggestions → updatedPermissions
- 데몬 모델 목록에 Fable 5.2가 없어 실제 모드의 모델 고르기를 데몬 목록으로 바꿈

### 05:10 · T3 완료 · 실제 흐름 확인(-livecheck)

- 새 티켓, 허락, 거절, 쌓기, 끼워 넣기, 멈춤, 쌓인 말의 다음 턴 모두 통과(개발 데몬, Haiku)
- 번들 데몬에서 LiveFlowTests 통과, 기본값(Opus 5.5·acceptEdits·medium) 생성 확인

### 05:20 · 보고 · 상태 구현 중 55%

- M0~M2와 M3 일부(변경·파일), M7 일부(서명·NOTICE) 완료. M3 터미널, M4, M5, M6, 공증 남음
- 결정 요청: D1 SwiftTerm 승인, D2 공증 프로필, D3 릴레이 서버 접근

### 12:30 · D1 결정 · SwiftTerm 승인(사용자)

- 터미널 탭: 이진 프레임 수신, TerminalHub, SwiftTerm 1.99.4(빌드 플러그인은 빌드 정보만 생성함을 확인), 실제 셸 출력·색 확인

### 12:40 · T5 완료 · 작업대

- 데몬 수정 없이 mcpServers로 작업대 도구(apis-bench) 연결, -livebench 통과(에이전트가 bench_check로 체크)
- 발견: 도구 기록을 사람 편집보다 먼저 얹어 체크가 안 보이던 순서를 고침

### 12:45 · T4 완료 · 사이드 채팅

- agent.fork_context 첨부로 배경 에이전트를 만들고 -sidecheck 통과

### 12:50 · T6·T8 · CLI·SSH·데몬 이름

- apis CLI 설치·동작 확인, SSH 원격은 시험할 호스트 없음, 데몬 프로세스 이름 Apis Daemon(서버 typecheck·lint 통과)

### 13:00 · D3 결정 · 오라클 릴레이 승인(사용자)

- 서버: Ubuntu 22.04 arm64, Node 24, nginx. 외부는 80·443만 열림, DNS는 hosting.co.kr(서브도메인마다 A 레코드)
- relay/apis-relay.mjs를 systemd apis-relay(127.0.0.1:7781)로 배포, SSH 터널로 protected 연결 확인

### 13:10 · T7 완료 · iPhone·iPad

- Swift Noise NK·레코드(CryptoKit), AgentStore(offer:), ApisPhone 앱, Mac 페어링 QR
- 시뮬레이터 iPhone·iPad에서 오라클 릴레이를 거쳐 티켓 보기와 보내기 확인
- 막힘: 공개 주소용 DNS A 레코드(D4)

### 13:25 · 이어받음(같은 세션) · DNS는 나중, 남은 일 계속

- 탭에서 짚기(변경·파일·터미널·브라우저·사이드 채팅)를 요청에 붙임, 브라우저 탭(WKWebView)
- 홈 레포 포인터 흐름: -seekcheck로 「레포 찾는 중」 → Apis 줄 확인
- 커진 마크의 빠른 모드·명령 목록(238개) 연결
- iPhone에서 허가 허락 확인(데몬 기록의 agent_permission_response, 파일 생성)

## 2026-12-02

### 03:10 · D4 결정 · DNS 레코드 추가(사용자)

- setup-https.sh로 nginx 사이트·Let's Encrypt 인증서(만료 2027-03-01, certbot 타이머) 적용
- 발견: 서버에서 자기 공인 주소로의 curl이 돌아오지 않아(헤어핀) 스크립트가 멈춤 → 확인을 --resolve 127.0.0.1로 바꿈
- 공개 wss로 Swift 클라이언트·iPhone 시뮬레이터 연결과 대화 확인

## 2026-12-03

### 06:00 · 완료 · 코딩 도구 공백 메우기 0–5단계(intent coding-tool-parity)

- 오류 띠·데몬 재시작, Codex·OpenCode 값 전달, 스트리밍·대화 줄임·컨텍스트 막대, @파일·첨부, 쌓은 말 보존·⌘., 되감기·이어받기, 브랜치·pull·고른 파일 커밋, 티켓 지우기, 코드 강조·표, 예약 작업, 받아쓰기, 새 탭
- 확인: 작업 계정 `-parity`(라이트·다크), `onboard.sh` 라이트·다크, `-dogfood` 모두 통과
- 6단계: `make-app.sh --dmg` 추가. 공증 프로필(D2)과 업데이트 배포 주소는 Dennis의 답을 기다림
