# plan: panes-drag

## 바뀌는 파일
- `apple/Tools/make-app.sh`: 설치 뒤 LaunchServices 정리
- `apple/ApisMac/PaneLayout.swift`: `splitting(... before:)`, `insertTab`, `dropPane(kind, on: PaneDrop)`, `PaneDrop`
- `apple/ApisMac/RightPanes.swift`: 탭 pill, 탭 DragGesture, 칸·머리줄 자리 기록, 놓일 자리 표시, 끄는 탭 그림
- `apple/ApisMac/ZoomModel.swift`: `paneDrag`, `paneRects`, `tabRects` 상태, `-shotdrag` 확인 인자
- `apple/ApisMac/DockView.swift`: 아래 줄의 `picker` 자리
- `apple/ApisMac/ModelPicker.swift`(새): 모델·생각 깊이 칩과 풍선
- 컴포저 호출부(WindowView, KanbanLayer, NewTicketLayer)

## 진행 상태
- [x] Dock 아이콘(등록 정리 + 스크립트)
- [ ] pill
- [ ] 끌기(모델 연산 → 시험 → 화면)
- [ ] 모델 칩
- [ ] 캡처·검수·설치

## 검증
- 칸 나무 연산 swiftc 시험(옮기기·넣기·가장자리 나누기·자기 칸·정리)
- `-shotdrag kind:zone` 인자로 끄는 중 장면을 찍는다. `-shotmodel YES`로 풍선을 열어 찍는다
