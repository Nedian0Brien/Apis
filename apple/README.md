# Apis 프로토타입 (Mac)

구현에 들어가기 전에 화면과 전환을 확인하는 SwiftUI 프로토타입이다. 예시 데이터만 쓰고 데몬과 이어져 있지 않다. 이 코드가 실제 앱으로 이어질지는 정하지 않았다.

지금 들어 있는 것은 확대·축소 전환이다. 확대 값 하나(0 칸반, 1 요약본, 2 상세 메시지, 3 도구 사용 기록)가 화면 전체를 정한다.

## 만들고 실행하기

```sh
cd apple
xcodegen generate
xcodebuild -project ApisPrototype.xcodeproj -scheme ApisPrototype -destination 'platform=macOS' -derivedDataPath build build
open build/Build/Products/Debug/ApisPrototype.app
```

## 조작

- 트랙패드 핀치: 확대와 축소. 손을 떼면 가장 가까운 단계로 붙는다.
- 메뉴 "확대 단계": ⌘= 확대, ⌘- 축소, ⌘0~⌘3 단계로 바로 가기.
- 아래쪽 단계 표시를 눌러도 간다.
- 칸반에서 티켓을 누르면 그 티켓이 채팅으로 커진다. 채팅에서 턴을 누르면 그 턴이 확대하는 동안 같은 높이에 머문다.

## 실행 인자

| 인자 | 뜻 |
|---|---|
| `-zoom 1.5` | 확대 값을 고정한다. 핀치를 놓아도 단계로 붙지 않는다 |
| `-ticket summary-api` | 처음 고를 티켓 |
| `-turn t1` | 처음 고를 턴 |
| `-snapshot /경로/파일.png` | 창을 띄우지 않고 그 상태의 화면을 PNG로 쓰고 끝낸다. `-width`, `-height`로 크기를 준다 |

## 가정한 것

- 칸반의 열(답을 기다림, 일하는 중, 끝남 아직 안 봄, 확인함)과 티켓에 담는 내용.
- 앱의 검은 바탕.
- 채팅 스크롤은 없고, 입력창은 자리만 있다.
