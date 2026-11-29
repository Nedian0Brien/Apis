# 1단계: 토대와 마크

기준 시안: design `works/2026-11-apis-logo/mark-alive.html`(마크의 원본), `chat-input.html`(색 토큰과 마크 그림 코드). 목록: `apple/parity/INVENTORY.md`의 「마크」 묶음.

## 요구사항

- 색 토큰: `chat-input.html`의 `:root`(라이트)와 다크 값을 `Theme`에 그대로 옮긴다. 출처를 주석에 적는다. 캔버스 토큰(`--hand`, `--pen`, `--sand`, `--k-*`)도 함께.
- SVG 경로: 시안의 아이콘과 모자 경로 문자열을 그대로 읽는 `SVGPath`(M L H V C S Q A Z, 상대 명령, 붙여 쓴 호 플래그). 시험으로 시안의 경로를 몇 개 읽어 점의 수와 경계를 확인한다.
- CSS 움직임: `@keyframes`와 `cubic-bezier`를 그대로 옮기는 `Keyframes`(구간마다 이징을 거는 CSS 규칙과 같게). 모든 움직임은 시각의 함수다.
- 마크 그림: `darkMark`(면, 색 있는 빛과 번짐 `--tint`·`--tint2`·`--halo`), `lightMark`(페일 티타늄, 그림자, 깎인 모서리, 가라앉은 빛깔, 빛과 번짐), 가운데 셀. 상태는 시안의 `data-state` 여섯 가지(idle, listening, running, needs_input, done, failed)와 그 색.
- 몸짓(`.cr[data-mood]`): 자는 중(모자, 숨, 떠오르는 z, 눈 자리 zzz), 깨어 있음(두리번거림·깜빡임·갸웃), 듣는 중, 생각하는 중(위를 보며 눈을 굴림, 흔들림, 솟는 면 물결), 일하는 중(까딱임, 차오르는 빛), 말하는 중(점 세 개, 솟는 면 물결), 물어볼 것이 있음(? , 폴짝·흔들기), 마침(폴짝, 훑는 빛), 실패(!, 움찔 뒤 떨굼). 눈의 자리와 깜빡임.
- 눈 자리 글자는 둥근 글꼴(SF Pro Rounded, 시안 결정).
- 여럿일 때 저마다의 박자: 마크마다 씨앗으로 정한 시작점과 빠르기(0.86~1.14배).
- 불투명: 마크 뒤에 육각형 바탕을 깐다(작업대 위에서 비치지 않게).

## 설계

- `Theme.swift`: 토큰을 시안 이름대로(주석에 CSS 변수 이름).
- `SVGPath.swift`, `Keyframes.swift`(이징 포함), `Motion.swift`(시안의 각 `@keyframes`를 함수로).
- `ApisMark.swift`를 갈아 끼운다: `MarkLook`(상태별 색), `MarkRenderer.dark/light`(Canvas), `Creature` 뷰(몸짓: 몸의 자리·기울기·크기, 눈의 자리, 깜빡임, 글자, 모자, z). `MarkState`는 시안 이름으로 바꾸고, 기존 칸반·채팅의 호출은 대응 상태로 옮긴다.
- 대조: `-marksheet`를 넓혀 아홉 몸짓 × 두 테마를 정한 시각에 찍는다(`-marktime`). 시안은 `cdp.mjs`로 같은 몸짓을 같은 시각에 멈춰 찍는다.

## Open questions

- 없음.
