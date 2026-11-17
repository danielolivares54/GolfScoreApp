//
//  HoleWhyTests.swift
//  Caddy_ScoreTests
//
//  El porqué de cada hoyo en el zoom hoyo por hoyo (`holeWhyV2`) contra la ronda demo, DAN vs ROB (DAN recibe 8,
//  sale en el 1). Valores que debe decir: F9 +2; el 10 se gana por el stroke; el 12 es empate; el 13 se gana 6 a 7.
//

import Testing
@testable import Caddy_Score

@MainActor
struct HoleWhyTests {
    @Test func theDemoVsRobSaysWhyEachHole() {
        let m = DemoFixture.make()
        let why = m.holeWhyV2(opponentAlias: "ROB", segment: "B9")
        #expect(m.individualF9Vuelta(opponentAlias: "ROB") == 2)
        #expect(why[10] == "Ganas por tu stroke")
        #expect(why[12]?.hasPrefix("Empate") == true)
        #expect(why[13] == "Ganas 6 a 7")
    }

    @Test func everyPlayedHoleHasAWhy() {
        let m = DemoFixture.make()
        for segment in ["F9", "B9"] {
            let rows = m.individualZoomRows(opponentAlias: "ROB", segmentOverride: segment)
            let why = m.holeWhyV2(opponentAlias: "ROB", segment: segment)
            #expect(why.count == rows.count)
        }
    }
}
