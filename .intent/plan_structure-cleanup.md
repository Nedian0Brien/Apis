---
title: 데모 모드 분리와 프로토콜 요청 타입화
slug: structure-cleanup
stage: plan
---

# plan: structure-cleanup

1. 생성기: `messages.txt`에 스키마 이름을 더하고 `Generated.swift`를 다시 만든다. 패키지 빌드와 `DecodeTests` 확인.
2. `ApisKit`: `AgentStore`, `TerminalHub`의 딕셔너리 요청을 타입으로. 패키지 빌드, `LiveFeatureTests`.
3. 앱: `LivePanes`, `LiveLink`, `PairWindow`, `LiveSideChat`, `ApisPhone`의 요청을 타입으로. 남은 `"type":` 검색이 연결 봉투만 남는지 확인.
4. 이름 바꾸기: 대본 재생의 `live…` → `demo…`(전역 바꾸기 후 빌드).
5. `ApisMac/Demo/`로 옮기기: 대본, 예시 데이터, 데모 갈래 함수. 동작 함수는 맨 앞 한 번 갈라지기.
6. `APIS_DEMO`: `project.yml` Debug 조건, `#if` 감싸기. Release 빌드가 데모 없이 성공할 때까지.
7. 검증: Debug·Release·iPhone 빌드, `-sample -shot` 캡처 비교, `-dogfood`, `LiveFeatureTests`.
8. 커밋(단계마다), 푸시, main 빨리감기, 설치.

## 구현하며 달라진 것

- 데모의 상태 값(`demoStart`, `demoPlaying`, `sent` 등)은 `ZoomModel`에 남겼다. 화면 여러 곳이 읽는 값이라, 값은 두고 그 값을 만드는 데모 함수만 `Demo/`로 옮겼다. 배포 빌드에서는 늘 비어 있다.
- 작업대의 데모 재생 타입 `BenchRun`은 배포 빌드에서 빈 구조체로 둔다(`Bench.state(run:)`이 받는 자리를 그대로 두려고).
- 화면 대조용 실행 인자(`-snapshot`, `-film`, `-marksheet` 등)도 `Demo/DesignChecks.swift`로 옮겼다.
- 검증: 리팩터링 전 커밋(`a4d803dcc`)과 시안 화면 8장을 같은 실행 인자로 찍어 픽셀이 모두 같았다.

## 데모 모드를 지움(2026-12-02, Dennis 결정)

데모 모드는 시안을 보던 용도였고 디자인은 design 레포의 시안 페이지에서 정하므로 앱에서 지웠다. `ApisMac/Demo/`, `APIS_DEMO`, `-sample`과 화면 대조용 실행 인자(`-snapshot`, `-film` 등), `apple/parity/`, 예시 탭 화면(`FilesPane` 등), 데모 상태 값을 걷어냈다. `ZoomModel.live`는 늘 있는 값이 되어 `isLive`·`if let live` 갈래가 없어졌다. 확인: Debug·iPhone 빌드, 실사용 점검(`-dogfood`), `LiveFeatureTests`.
