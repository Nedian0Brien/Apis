# 1단계 계획: 토대와 마크

1. `Theme.swift`: `chat-input.html`·`canvas_hand.css`의 토큰을 두 테마로 옮김.
2. `SVGPath.swift`: 경로 파서. `-svgtest`로 시안 경로 몇 개를 읽어 경계 출력.
3. `Keyframes.swift`: cubic-bezier 풀이, 구간 이징, `steps` 없음. `Motion.swift`: mark-alive의 keyframes(breath, doze, dream, muse, ponder, swell, swellglow, bob, rise, corepulse, breathe, hey, hop, glint, wince, say, snore, wonder, hear, tick, gulp).
4. `ApisMark.swift` 갈아 끼우기: 상태(6)와 색, dark/light 렌더러(빛·번짐·dull), 육각 바탕.
5. `Creature.swift`: 몸짓 9가지, 눈의 자리·깜빡임·두리번거림(씨앗 고정 난수), 글자(zzz, ?, !, 점 셋), 모자(시안 경로), 떠오르는 z, 박자 어긋내기.
6. 기존 호출(칸반 카드, 채팅 끝 마크)을 새 상태로 옮김. 빌드.
7. `-marksheet`: 몸짓 9 × 테마 2를 정한 시각에. 시안도 같은 시각에 찍어 나란히. 다른 곳을 고침.
8. `INVENTORY.md` 「마크」 묶음 채우기. 커밋·푸시.

검증: `xcodebuild` 빌드, 대조 그림을 직접 보고 다른 곳을 적음. 실제 속도의 움직임은 사용자 확인으로 넘김.
