//
//  SegundaVueltaTests.swift
//  Caddy_ScoreTests
//
//  Segunda vuelta de la simplificación (17-nov): el encabezado de Resultado con la ronda terminada,
//  y cómo se leen las unidades (quién la hizo y los Oyes) en el log de unidades y en el detalle del match.
//

import Testing
@testable import Caddy_Score

@MainActor
struct SegundaVueltaTests {
    // MARK: Encabezado de Resultado

    @Test func theHeaderSaysTheRoundIsCompleteWhenNoHoleIsLeft() {
        let m = DemoFixture.make()
        #expect(m.isRoundComplete())
        #expect(m.resultadoProgressTitleV2() == "Ronda completa · 18 hoyos")
    }

    @Test func theHeaderKeepsSayingWhatIsInPlayWhileThereAreHolesLeft() {
        let m = DemoFixture.make()
        // Sin el 18, el último hoyo anotado es el 17 y el segundo nueve sigue en juego.
        for i in m.players.indices { m.players[i].scores[18] = nil }
        #expect(!m.isRoundComplete())
        #expect(m.resultadoProgressTitleV2() == "Al hoyo 17 · B9 en juego")
    }

    // MARK: Oyes en el log de unidades

    @Test func anOyesLineSaysWhoWasFirstAndWhereYouWere() {
        // Contra FER: tú 3º, él 1º. El 3 es tuyo, no de FER.
        let lost = UnitLogEntry(hole: 14, player: "DAN", type: "OYES_RANK", scope: .individual, vs: "FER", units: -1, detail: "rank 3 vs 1")
        #expect(lost.lineV2 == "H14 · Oyes: FER 1º, tú 3º → pierdes 1")
        #expect(lost.partsV2?.lead == "Oyes:")
        let won = UnitLogEntry(hole: 16, player: "DAN", type: "OYES_RANK", scope: .individual, vs: "ROB", units: 1, detail: "rank 1 vs 2")
        #expect(won.lineV2 == "H16 · Oyes: ROB 2º, tú 1º → ganas 1")
    }

    @Test func aPairOyesLineNamesBothSides() {
        let e = UnitLogEntry(hole: 5, player: "DAN+FER", type: "OYESP_RANK", scope: .parejas, vs: "RIC+ANS", units: 1, detail: "best 1 vs 2")
        #expect(e.lineV2 == "H5 · Oyes: RIC+ANS 2º, DAN+FER 1º → DAN+FER gana 1")
    }

    // MARK: Quién hizo la unidad (log y desplegable del detalle)

    @Test func aFieldUnitSaysWhoDidIt() {
        let theirs = UnitLogEntry(hole: 14, player: "DAN", type: "BIRD", scope: .individual, vs: "FER", units: -1, detail: "Birdie")
        #expect(theirs.lineV2 == "H14 · FER birdie → pierdes 1")
        let mine = UnitLogEntry(hole: 5, player: "DAN", type: "BIRD", scope: .individual, vs: "FER", units: 1, detail: "Birdie")
        #expect(mine.lineV2 == "H5 · DAN birdie → ganas 1")
    }

    @Test func aUnitWithoutValueKeepsTheOldLine() {
        let e = UnitLogEntry(hole: 3, player: "DAN", type: "3P", scope: .individual, vs: nil, units: 0, detail: nil)
        #expect(e.partsV2 == nil)
        #expect(e.lineV2 == "H3 · DAN · 3P (0)")
    }

    @Test func theMatchDetailDropdownUsesTheSameText() {
        let m = DemoFixture.make()
        let lines = m.matchResumenV2(for: .individual("FER"))?.unidades.detalle ?? []
        #expect(lines.contains("H14 · FER birdie → pierdes 1"))
        #expect(!lines.contains { $0.contains("· DAN · Birdie") })
    }
}
