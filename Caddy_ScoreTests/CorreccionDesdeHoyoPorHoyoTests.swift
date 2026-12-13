//
//  CorreccionDesdeHoyoPorHoyoTests.swift
//  Caddy_ScoreTests
//
//  Tocar un golpe en el hoyo por hoyo abre la corrección de ese jugador en ese hoyo (la misma hoja de la Tarjeta),
//  y las celdas a las que les falta algo llevan un punto naranja.
//

import Testing
@testable import Caddy_Score

@MainActor
struct CorreccionDesdeHoyoPorHoyoTests {
    @Test func theTargetTakesWhatIsWrittenInThatHole() {
        let m = DemoFixture.make()
        let t = m.correctionTargetV2(hole: 5, alias: "DAN")
        #expect(t?.hole == 5)
        #expect(t?.par == 3)
        #expect(t?.alias == "DAN")
        #expect(t?.playerName == "Daniel")
        #expect(t?.score == m.getScore(hole: 5, player: "DAN"))
        #expect(t?.putts == 2)   // sin putts anotados abre en 2, como la Tarjeta
    }

    @Test func aMissingScoreOpensAtPar() {
        let m = DemoFixture.make()
        for i in m.players.indices where m.players[i].alias == "ROB" { m.players[i].scores[5] = nil }
        #expect(m.correctionTargetV2(hole: 5, alias: "ROB")?.score == 3)
    }

    @Test func anUnknownPlayerHasNoTarget() {
        let m = DemoFixture.make()
        #expect(m.correctionTargetV2(hole: 5, alias: "XXX") == nil)
    }

    @Test func theCellsThatMissSomethingAreMarked() {
        let m = DemoFixture.make()
        // Sin apuesta de putts no se avisan los putts faltantes (punto/semáforo).
        m.puttsBetUnits = 0
        #expect(m.incompleteCellsV2()[1]?.contains("DAN") != true)
        // Con la apuesta de putts, a DAN (quien los lleva) le faltan los putts: lo avisa el semáforo del Hoyo ("Putts DAN").
        m.puttsBetUnits = 1
        #expect(m.incompleteCellsV2()[1]?.contains("DAN") == true)
        // Un score que falta también se marca.
        for i in m.players.indices where m.players[i].alias == "ROB" { m.players[i].scores[5] = nil }
        #expect(m.incompleteCellsV2()[5]?.contains("ROB") == true)
    }
}
