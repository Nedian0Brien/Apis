---
slug: companion-app
stage: plan
---

# plan: companion-app

## 단계

1. 공유 빌드: Mac 부품을 `ApisPhone` sources에 더하고 iOS판 shim(`ApisPhone/Shared/`). Mac·iOS 둘 다 빌드.
2. 확인 통로: `-daemon ws://…`로 직접 연결, 확인용 데몬(6790)과 예시 티켓(Haiku), 시뮬레이터 `Apis Dev iPhone`·`Apis Dev iPad`(simslim auto).
3. 대화 화면: `PhoneChat` = `ChatLayout.make(width:)` + `ChatColumn` + 핀치 확대(1~3) + 받침(허가·결정·쌓기·멈춤).
4. 디자인 랩: 티켓 목록·칸반(폰), iPad 배치 후보를 DEBUG 화면에 실제 부품으로 → 캡처 → Dennis 선택.
5. 고른 배치 구현, 연결 상태, 새 티켓.
6. 아티팩트 열람, 알림(로컬 → APNs).
7. 독립 UI 검수, sitrep, 커밋·푸시.

## 바뀌는 파일

- `apple/project.yml`(ApisPhone sources), `apple/ApisMac/{ChatMarkdown,CodeColors,ChatLayout,ChatMotion,Creature,PaneViews,Theme,WindowView}.swift`(`#if`와 토큰 이동만)
- `apple/ApisPhone/Shared/*`(iOS판 shim), `apple/ApisPhone/*`(화면)

## 진행 상태

- [x] 1 공유 빌드(2026-12-19, Mac·iOS 빌드 통과)
- [x] 2 확인 통로(`-daemon`, `-open`, `-allow`, `-say`, 확인용 데몬 6790)
- [x] 3 대화 화면(Mac 대화 칸 + 받침, 핀치 확대 단계, 허가·결정 요청 답하기) — 핀치·탭 접기는 실기 조작 미확인
  - iOS 줄 수 재기를 `Text`와 같은 줄나눔(TextKit, `lineBreakStrategy.standard`)으로 맞춤. `-measurecheck` 640문단 어긋남 59→0
  - 도구 카드 꼬리표가 카드 밖으로 넘치던 것을 줄임표로
  - 남음: 답 속 코드 블록은 폰 폭에서 토큰 중간에서 꺾인다. `feat/paseo-parity`의 `b220ec682`(코드 상자, 옆으로 밀기)를 main으로 받으면 해결되므로 여기서 다시 만들지 않는다
- [ ] 4 디자인 랩 — 폰 판 후보(`-lab board`) 만들고 캡처, Dennis에게 판 형태를 묻는 중. 다음 축: iPad 배치(지금은 판이 좁은 사이드바에 갇혀 받침이 무너진다)
- [ ] 5 ~ 7
- 메모: Mac 동작도 조금 바뀌었다(티켓 한 줄 문구, 도구 카드 줄임표). main 병합과 설치본 교체는 실행 중 에이전트를 끊으므로 작업 끝에 한 번에 한다
