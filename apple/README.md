# Apis 프로토타입 (Mac)

구현에 들어가기 전에 화면과 전환을 확인하는 SwiftUI 프로토타입이다. 예시 데이터만 쓰고 데몬과 이어져 있지 않다.

design 레포 `works/2026-11-apis-logo`의 시안을 빠짐없이 옮긴다. 시안의 모든 스타일·코드 묶음과 Swift의 자리, 대조 방법은 [parity/INVENTORY.md](parity/INVENTORY.md)에 한 줄씩 있다(288줄: 옮김 272, 뺌 16). 뺀 줄에는 이유가 있다.

## 만들고 실행하기

```sh
cd apple
xcodegen generate
xcodebuild -project ApisPrototype.xcodeproj -scheme ApisPrototype -destination 'platform=macOS' -derivedDataPath build build
open build/Build/Products/Debug/ApisPrototype.app
```

## 화면

확대 값 하나(0 칸반, 1 대화, 2 사이에 한 말, 3 과정 전부)가 화면 전체를 정한다.

- 칸반(`KanbanLayer`, `KanbanModel`): 사이드바 아래의 뷰 하나로, 사이드바 옆 본문에 판이 놓인다. 열은 상태, 줄은 프로젝트, 카드는 대화 줄의 끝을 멀리서 본 모습이다. 판 아래의 마크에게 시키면 새 티켓이 생기고, 「레포 찾는 중」을 거쳐 프로젝트 줄로 옮겨 간다. 어느 카드든(끝남의 줄도) 눌러 그 티켓의 대화로 들어가고, 사이드바의 티켓 줄을 눌러도 그 티켓으로 간다. 「요약 API의 500 오류」는 예시 대화와 작업대 장면을, 나머지 티켓은 짧은 예시 대화(`TicketChats`)와 턴의 자리만 놓인 빈 작업대를 갖는다.
- 들어가기·나오기: 사이드바는 그대로 있고, 본문에서 대화가 그 카드의 자리로부터 잘라 보이기로 넓어지며 판은 뒤에서 옅어진다.
- 창(`WindowView`): 사이드바(프로젝트별·상태별), 제목 줄(티켓, 브랜치, 확대 단추, 오른쪽 칸의 탭), 대화 칸, 오른쪽 칸.
- 대화 줄(`ChatColumn`, `ChatLayout`): 요청, 작업 줄, 과정(말과 도구 카드), 답. 요청과 함께 전해진 줄이 말풍선 아래에, 다음 요청에 함께 전해질 줄이 받침 위에 놓인다.
- 받침(`DockView`, `DockController`): 선 끝의 마크가 빛의 선으로 그려 내는 입력 영역. 덧붙이기·지금 끼워 넣기·멈춤, 실행 허가와 결정 요청. 마크를 누르면 커진 마크(모델, 생각 깊이, 속도, 권한, 명령)가 열린다.
- 오른쪽 칸(`PaneViews`): 새 탭, 작업대, 브라우저, 파일, 변경, 터미널, 사이드 채팅. 탭에서 짚은 것이 대화 줄 끝에 올라간다.
- 작업대(`Bench`, `BenchView`, `BenchInput`): 끝없는 캔버스. 마크가 올린 종이(코드, 터미널, 웹 화면)와 사람이 더한 댓글·글·네모·원·화살표, 고정, 되돌리기. 새 턴을 재생하면 레일 마크에서 작은 마크가 갈라져 나와 캔버스를 살피고, 단추 옆에서 묻고, 돌아와 합쳐진다.
- 대화 줄 접기(⌘\\): 대화 줄이 선과 노드만 남은 레일이 되고 작업대가 넓어진다.

## 조작

- 핀치, ⌘ + 휠: 확대 단계. 작업대 위에서는 캔버스를 키운다. 휠만 굴리면 대화 줄을 올리고 내리고, 작업대 위에서는 캔버스를 민다.
- 메뉴 「확대 단계」: ⌘= ⌘- ⌘0~⌘3, 대화 줄 접기(⌘\\), 칸반 보기 예시, 새 턴 다시 보기(⌘R), 실행 허가 묻기 예시, 결정 묻기 예시.
- 대화 줄: 작업 줄을 누르면 그 턴의 과정이 펼쳐지거나 접힌다. 턴을 누르면 작업대가 그 턴의 자리로 간다.
- 작업대 단축키: V 선택, C 댓글, L 화살표, T 글, R 네모, O 원, Esc, Delete, ⌘Z. 한글 입력 상태에서도 같은 자리의 키가 듣는다.

## 실행 인자

| 인자 | 뜻 |
|---|---|
| `-zoom 1.5` | 확대 값을 고정한다 |
| `-ticket <id>` | 처음 열 티켓(`summary-api`, `cache`, `landing`, `pricing`, `dark`, `deploy`, `readme`) |
| `-theme light` | 테마를 고정한다(`light`, `dark`) |
| `-right <탭>` | 오른쪽 칸의 탭(`pick`, `bench`, `browser`, `files`, `changes`, `term`, `chat`, `none`) |
| `-group state`, `-sidebar off`, `-rail mini` | 사이드바 상태별 묶음, 사이드바 닫기, 대화 줄 접기 |
| `-bench work\|ask\|pin\|back` | 작업대를 화면 구성 시안의 장면으로 연다 |
| `-snapshot <파일> -width 1440 -height 900` | 창을 띄우지 않고 그 상태를 PNG로 쓰고 끝낸다 |
| `-livefilm <폴더> -livetimes 0.5,8.4` | 새 턴 재생을 그 시각들에 멈춰 찍는다 |
| `-docksheet`, `-docktest <폴더>` | 받침 상태 견본, 받침 흐름을 실제 시간으로 찍기 |
| `-boardtest <폴더>` | 칸반 보기 예시와 들어가기·나오기를 실제 시간으로 찍기 |
| `-eventcheck <파일>` | 실제 창에 합성 마우스 이벤트(포인터는 움직이지 않음)를 넣어 단추·탭·사이드바·칸반 카드가 눌리는지 적는다. `-ApplePersistenceIgnoreState YES`와 함께 `open -g`로 띄운다 |
| `-benchcheck 1` | 작업대 손 다루기 함수를 차례로 밟고 놓인 것과 전해질 줄을 찍는다 |
| `-chatsheet`, `-chatdump`, `-chatcheck` | 대화 줄 부품 대조(`parity/capture/chatref.py`, `chatcmp.py`) |
| `-marksheet <파일> -marktime 1.0` | 마크의 몸짓 아홉 가지를 두 테마로 |

## 대조

시안 페이지를 같은 상태로 찍는 도구가 `parity/capture/`에 있다. `shoot.sh <layout.html> out '<이름>'`이 화면 구성 시안의 상태별 페이지(`t-*`, `b-*`, `k-*`)를 찍고, Swift 쪽은 같은 상태의 실행 인자로 찍어 나란히 견준다.

## 가정한 것

- 실행 시간과 토큰 수치. 데몬이 턴별로 주는지 확인하지 않았다.
- 「요약 API의 500 오류」 말고는 작업대에 마크가 올린 것과 새 턴 재생(⌘R)이 없다.
