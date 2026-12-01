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
