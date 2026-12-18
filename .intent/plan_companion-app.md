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
- [ ] 4 디자인 랩 ~ 7
