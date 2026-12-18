# plan: right-panes

## 바뀌는 파일
- `apple/ApisMac/PaneLayout.swift`(새): `PaneNode`(칸 나무), `PaneGroup`, 열기·닫기·옮기기·나누기·크기, 저장(JSON `rightLayout`).
- `ZoomModel.swift`: `panes`, `focusedGroup`, `rightTab` 호환(get: 고른 칸의 탭, set: `showPane`), `benchFrame`, 저장값 이전.
- `PaneViews.swift` `RightPane`: 나무를 그린다(`PaneNodeView`, `PaneGroupView`, 머리줄, 분할선). 칸마다 폭으로 narrow.
- `SessionInfoPane.swift`(새): 세션 정보.
- `PaneLauncher.swift`: + 목록(popover)과 빈 칸 목록으로.
- `WindowView.swift`: 제목 줄의 오른쪽 탭 줄을 걷고, 오른쪽 칸이 창 위부터 그린다.
- `BenchView.swift`: `benchRect` = 작업대 칸의 실제 자리.
- `LivePanes.swift`: 좁은 변경 칸 세로 배치.
- `WindowShot.swift`: `-shotlayout` 인자(확인용 배치).
- `LiveCheck`/`ParityMore`/`Perf`: `rightTab` 호환으로 그대로.

## 순서
1. 모델·저장 → 2. 그리기(머리줄, 분할) → 3. 세션 정보 → 4. + 목록 → 5. bench 자리 → 6. 확인 인자, 캡처 → 7. 검수.

## 진행 상태
- [x] diff 카드 (main `9849bd7b8`)
- [x] 1~7 (검수 통과)

## 검증
- 작업 계정 캡처: 기본(정보만), 탭 여럿, 좌우 분할, 상하 분할, 좁은 창, 빈 칸, 다크·라이트.
- 화면 미확인 예상: + popover 펼친 모습, 분할선 끌기(마우스 조작) → Dennis 확인.
