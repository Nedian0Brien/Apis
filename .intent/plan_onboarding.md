# 첫 실행 안내 — 작업 상태 메모

- 구현: `apple/ApisMac/Onboarding.swift`(Guide, GuideLayer, GuideTalk), 마크 면 켜기(`MarkFrame.fill`, `CreatureView.lit/coreLit`), 숨김 영역(`guideRegion`), 자리 기록(`guideSpot`), 사이드바·칸반의 고른 프로젝트 줄(`ZoomModel.savedProjects`).
- 시작 조건: `Guide.shouldStart()` — 원격 아님, `onboarded` 없음, `projects`·`homeRepo` 없음. `-onboarding YES`로 강제, `-onboardingAuto YES`로 저절로 진행.
- 확인: 작업 계정에서 `work/onboard.sh`로 라이트·다크 전 장면(인사→에이전트→폴더→사이드바 선→프로젝트→판 선→상태 열→권한→받침 선→휴대폰 물음→설정→마침)을 찍음. 저장값 `onboarded`·`projects`·`ticketDefaults.provider/perm` 확인. 에이전트 없음 화면 확인.
- 남은 것: 「QR 보기」 갈래(연결 창 열기)는 저절로 진행이 「나중에」를 골라 화면 미확인.
