# 2단계 계획: 대화 줄

1. `capture/chatref.py`: chat_kit의 스타일(`css(False)`)과 코드, `scenario.js`로 대화 기둥 하나를 그리는 페이지(예시, 단계, 너비, 테마). 줄마다 `{cls, top, height}`를 내는 식을 함께 둔다.
2. `ChatData.swift`: 모델과 예시 둘. `SampleData`를 새 모델로.
3. `ChatIcons.swift`: 경로 문자열, 육각형. `ToolIcon.swift`의 손 그림 걷어 내기.
4. `ChatLayout.swift`: 줄 종류(요청, 작업, 말, 답한 말, 묶음, 카드, 답)와 치수. 카드 높이 재기. 펼친 카드.
5. `ChatColumn.swift`: 줄 그리기, 꺾쇠와 누르는 자리, 포인터 상태, 고른 턴.
6. `ZoomModel`: 포인터 자리(작업 줄, 꺾쇠), 꺾쇠 누르기, 「더 보기」 누르기, 끝나지 않은 턴. `ChatLayer`는 `ChatColumn`을 품는다.
7. `-chatsheet`, `-chatdump`. 두 예시 × 세 단계 × 두 테마 × 너비 둘(738, 560)을 시안과 숫자·그림으로 견주고 다른 곳을 고친다.
8. `INVENTORY.md` 대화 줄 묶음 채우기. 커밋·푸시.

검증: `xcodebuild` 빌드, 줄 위치 차 ±1pt, 그림 나란히 보기. 포인터를 올린 모습은 `-hover`류 인자로 찍는다. 실제 조작의 느낌은 사용자 확인.
