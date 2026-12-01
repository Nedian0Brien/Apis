import Foundation

#if APIS_DEMO

/// 데모 모드의 판: 예시 티켓, 판 아래의 마크에게 시킨 새 카드 흉내, 판 보기 장면.
extension ZoomModel {
    static let boardSample = "검색 결과에 정렬 옵션을 넣어 줘."
    static func projectOf(_ text: String) -> String {
        if text.range(of: "랜딩|화면|페이지|단추|버튼|색상|다크 모드|문구", options: .regularExpression) != nil { return "web" }
        if text.range(of: "배포|deploy|서버 설정|인프라", options: .regularExpression) != nil { return "infra" }
        if text.range(of: "README|문서|안내", options: .regularExpression) != nil { return "docs" }
        return "summary-api"
    }


    func boardSpawn(_ text: String) {
        var name = Self.titleOf(text)
        while boardTickets.contains(where: { $0.name == name }) { name += " " }
        boardRemember()
        boardTickets.insert(TicketRow(name: name, state: .run, project: "", when: "방금", line: "홈 레포의 포인터 확인"), at: 0)
        // 들어가면 시킨 말이 첫 요청인 일하는 중의 대화가 열린다
        let id = "new-\(tickets.count)"
        tickets.append(Ticket(id: id, title: name, repo: "", state: .running, column: BoardColumn.allCases.first!, lastLine: "",
                              turns: [Turn(id: id + "-t1", request: text, time: "", tokens: "", done: false, [])]))
        let b = BenchModel(); b.labels = [text]; benches[id] = b
        // 카드의 자리는 먼저 잡아 두고 비워 둔다. 빛이 거기에 닿으면 카드가 생긴다
        boardSpark = (name, now)
        boardBorn[name] = now + 0.62
        boardBusy(1.2)
        boardLater(2.4) { m in
            guard let i = m.boardTickets.firstIndex(where: { $0.name == name }) else { return }
            m.boardRemember()
            m.boardTickets[i].project = Self.projectOf(text); m.boardTickets[i].line = "워크트리 만들기"
        }
        boardLater(4.2) { m in
            guard let i = m.boardTickets.firstIndex(where: { $0.name == name }) else { return }
            m.boardTickets[i].line = "의도 문서 작성"
        }
    }

    func boardReset() {
        boardRun += 1
        boardTickets = Tickets.list
        tickets = SampleData.tickets
        if !tickets.contains(where: { $0.id == ticketID }) { select(ticket: "summary-api") }
        boardBorn = [:]; boardHops = [:]; boardSpark = nil; boardMoves = [:]
        boardDock = DockState(); boardDock.question = "무엇을 할까요?"; boardDock.drawAt = now
        boardBusy(0.8)
    }
    /// 보기: 두 티켓의 상태가 차례로 바뀌고, 판 아래의 마크에게 새 일을 시킨다.
    func boardDemo() {
        snap(to: 0)
        boardReset()
        boardLater(0.9) { $0.boardChange("배포 스크립트 점검", to: .ask, line: "프로덕션 배포 명령의 실행 허가 대기") }
        boardLater(3.9) { $0.boardChange("가격 페이지 정리", to: .new, line: "가격표 세 칸 구성, 화면 확인 완료") }
        boardLater(6.9) { m in
            let text = Self.boardSample
            for i in 0...text.count {
                m.boardLater(Double(i) * 0.046) { $0.boardDock.text = String(text.prefix(i)) }
            }
            m.boardLater(Double(text.count) * 0.046 + 0.5) { $0.boardGive() }
        }
    }
}

#endif
