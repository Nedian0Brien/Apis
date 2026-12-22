# Apis

티켓 하나가 최상위 에이전트 하나다. Mac 클라이언트는 `apple/`, Paseo 기반 데몬은 `packages/server`, 메시지는 `packages/protocol`에 있다. 진행 기록은 `docs/app-progress.md`다.

- 사용자 데몬 6767을 건드리지 않는다. 개발은 6768, 설치본은 6780이다. 타임아웃만으로 재시작하지 않는다. `PASEO_HOME`의 daemon-keypair.json, config.json, local-credential은 열지 않는다. 푸시는 origin에만 한다.
- Swift·빌드·데몬 검증 전에 [Mac 절차](MAC.md)를 읽는다. 디자인 시안과 실제 데몬 연결을 확인한다. ApisKit은 `cd apple/Packages/ApisKit && swift test`로 검사한다. `APIS_FLOW=1`은 실제 모델을 호출한다.
- 프로토콜은 양방향 호환성을 지킨다. 생성 타입은 `apple/Tools/protocol-gen/messages.txt`와 generate.sh로 바꾼다.
- TS·RPC·Expo·릴리스 작업 전에 [Paseo 규칙](PASEO.md)을 읽는다. 데몬은 [서버 지침](packages/server/AGENTS.md)도 따른다. 전체 테스트는 로컬에서 돌리지 않고 관련 파일만 검사한다. 기능 작업은 [문서 색인](DOCS.md)에서 관련 행만 검색한다. 문서를 수정할 때는 같은 파일의 Writing docs와 Doc voice를 따른다.
