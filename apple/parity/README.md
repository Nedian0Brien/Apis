# 시안과 Swift의 대조

디자인 단계에서 합의한 시안(design 레포 `works/2026-11-apis-logo/`)을 Swift 프로토타입으로 옮길 때, 빠진 것이 없는지와 모습이 같은지를 이 폴더의 표와 장치로 확인한다.

## 옮길 목록

- `INVENTORY.md`: 시안 파일에서 기계적으로 뽑은 표. 한 줄이 옮겨야 할 한 가지(설명 주석이 붙은 스타일 묶음이나 함수)다. 옮길 때마다 「Swift」, 「찍기」, 「상태」 칸을 채운다. "다 옮겼다"는 이 표가 다 찼을 때만 쓴다.
- `inventory.py`: 표를 다시 뽑는다. 시안을 고친 뒤에는 다시 뽑고, 채운 칸을 옮겨 적는다.

  ```sh
  python3 apple/parity/inventory.py ~/design/works/2026-11-apis-logo > apple/parity/INVENTORY.md
  ```

기준은 지금의 시안 파일이다. design README는 바뀐 결정이 섞인 이력이라 쓰지 않는다.
시안 페이지에만 있는 장치(상태 고르는 단추, 「보기」, 테마 고르기)는 「뺌(시안 페이지의 장치)」으로 적는다.
시안이 없는 것(찾기, 예약 작업, 설정, 프로젝트 추가, 준비 중 탭)은 새로 짓지 않고 제자리에 비활성으로 둔다.

## 찍는 장치

`capture/`는 시안을 화면 밖 Chrome으로 찍는 도구다. Swift 쪽은 앱의 `-snapshot` 실행 인자로 같은 상태를 찍어 나란히 본다.

- `gen.py`, `shoot.sh`: 화면 구성 시안을 상태별 페이지로 만들어 찍는다. 이름은 `t-browser`, `b-ask-1440-light`, `k-1440-dark`처럼 상태를 뜻한다(가상 시간이라 움직임은 첫 프레임에서 멈춘다).

  ```sh
  cd apple/parity/capture
  ./shoot.sh ~/design/works/2026-11-apis-logo/layout.html out "b-ask-*"
  ```

- `cdp.mjs`, `cdp2.mjs`: 화면 밖 Chrome을 실제 시간으로 돌려 값을 읽고 찍는다(`WS=1440,990`로 창 크기). 움직임의 중간은 이것과 멈춤 장치로 본다.
- `chatref.py`, `chatcmp.py`: 대화 줄 대조. 시안의 채팅 부품(`src/chat_kit`)으로 대화 기둥 하나를 그린 페이지를 만들고, 줄마다 위치를 떠서 Swift의 `-chatdump`와 견준다. 그림은 `-chatsheet`와 나란히 본다.

  ```sh
  python3 chatref.py ~/design/works/2026-11-apis-logo ref.html tools 3 738 light
  node cdp2.mjs file://$PWD/ref.html 700 "$(python3 chatref.py --dump)" ref.png > ref.json
  ApisPrototype -chatdump sw.json -chatsheet sw.png -chatfixture tools -chatlevel 3 -chatwidth 738 -theme light
  python3 chatcmp.py ref.json sw.json 0.5
  ```

- `dead.py`: 모든 상태를 돌려도 닿지 않는 선택자를 찾는다(시안 쪽 정리용, 경로는 예전 것).

포인터를 가져가는 시험(실제 마우스·키보드 조작)은 하지 않는다. 조작의 느낌은 사용자가 확인한다.
