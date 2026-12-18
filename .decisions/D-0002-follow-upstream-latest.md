---
id: D-0002
title: "Paseo 원본 최신 기능까지 옮길 대상에 넣게 한다"
source: dennis
status: active
restricts: false
quote: "원본 최신 기능까지 포함해서 진행해"
session: bf37b163-205d-4173-af99-ea8a3b52f8d5
said_at: "2026-12-18T14:29"
at: 2026-12-18
verified: "2026-12-18 claude"
---

기획서는 Paseo 원본을 e994be295(2026-11-28)에 고정하고 따라가지 않기로 했었다. 고정 뒤 원본에 938커밋이 쌓여 있었고, Dennis가 그 최신 기능까지 이식 대상에 넣기로 했다. 그래서 upstream/main을 병합해 데몬·프로토콜을 최신으로 올리고, 대조표의 기준을 원본 최신 클라이언트로 삼는다.
