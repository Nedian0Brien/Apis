# Apis 브랜드 파일

마크는 여섯 면을 깎은 육각 링과 가운데 셀이다. 빛은 왼쪽 위에서 온다. 바탕은 검은색, 마크는 메탈릭이고 포인트 색은 웜 플래티넘(따뜻한 회색)이다.

워드마크는 Marcellus 글자의 윤곽선이다. A에만 웜 플래티넘을 쓰고 p, i, s는 한 덩어리로 은색에 둔다. "APIs"가 아니라 "A, pis"(에이피스)로 읽히게 하려는 것이다. 마크의 가운데 셀과 A가 같은 색이다.

| 파일                                                      | 쓰는 곳                                                             |
| --------------------------------------------------------- | ------------------------------------------------------------------- |
| `apis-mark.svg`                                           | 메탈릭 마크. 검은 배경                                              |
| `apis-mark-mono.svg`                                      | 한 색 마크. `currentColor`를 따른다. 18px 아래에서는 이 마크만 쓴다 |
| `apis-wordmark.svg`                                       | 메탈릭 워드마크                                                     |
| `apis-lockup.svg`                                         | 메탈릭 마크와 워드마크 조합. 큰 크기와 검은 배경                    |
| `apis-lockup-flat-dark.svg`, `apis-lockup-flat-light.svg` | 그라디언트 없는 조합. 작은 크기에서 어두운 배경과 밝은 배경에 쓴다  |
| `apis-lockup-mono.svg`, `apis-wordmark-mono.svg`          | 한 색 조합과 워드마크. `currentColor`를 따른다                      |
| `apis-app-icon.svg`, `apis-app-icon.png`                  | 앱 아이콘. 1024px 캔버스에 824px 타일                               |

## 규칙

- 워드마크는 18px 이상에서 쓴다. 그보다 작은 자리에는 마크만 쓴다.
- 글로 이름을 적을 때는 `Apis`로 쓰고, 처음 나오는 곳에 발음 "에이피스(AY-pis)"를 함께 적는다.
- 앱 안에서는 가운데 셀과 둘레 여섯 면이 에이전트 상태를 나타낸다. `docs/product-plan.md`의 결정 사항을 본다.

## 서체

Marcellus는 Astigmatic(Brian J. Bonislawsky)의 서체이고 SIL Open Font License 1.1로 배포된다. SVG에는 네 글자의 윤곽선이 들어 있다. 서체 파일은 design 레포 `works/2026-11-apis-logo/originals/marcellus/`에 둔다.

## 원본

시안과 생성 스크립트는 design 레포 `works/2026-11-apis-logo/`에 있다. 파일을 고칠 때는 그 폴더의 `make-final.py`를 고쳐 다시 만든다.

맥 앱의 아이콘(`apple/ApisMac/Assets.xcassets/AppIcon.appiconset`)은 `apis-app-icon.png`를 크기별로 줄여 만든다. 아이콘을 바꾸면 그 폴더의 PNG를 다시 만든다(`sips -z`). 웹사이트에는 아직 Paseo 아이콘이 들어 있다.
