//
//  UnidadesEditV2Tests.swift
//  Caddy_ScoreTests
//
//  Corregir unidades y puestos de Oyes desde "Ver unidades": lo que hace la hoja debe dejar el mismo estado
//  y el mismo dinero que hacerlo desde la Tarjeta (mismas funciones de MatchManager, sin reglas nuevas).
//

import Foundation
import Testing
@testable import Caddy_Score

@MainActor
struct UnidadesEditV2Tests {

    private func firstPar3(_ m: MatchManager) throws -> Int {
        try #require(m.playOrder().first { m.getHole($0)?.par == 3 })
    }

    @Test func tappingARankSetsItAndTappingItAgainClearsIt() throws {
        let m = DemoFixture.make()
        let hole = try firstPar3(m)
        let alias = try #require(m.players.last?.alias)
        let before = m.oyesRanksByHole[hole]?[alias]
        // Un puesto distinto al que ya tenga.
        let rank = before == 2 ? 3 : 2
        m.toggleOyesRankV2(hole: hole, alias: alias, rank: rank)
        #expect(m.oyesRanksByHole[hole]?[alias] == rank)
        m.toggleOyesRankV2(hole: hole, alias: alias, rank: rank)
        #expect(m.oyesRanksByHole[hole]?[alias] == nil)
    }

    @Test func rankFromTheSheetGivesTheSameMoneyAsTheCardWay() throws {
        let a = DemoFixture.make()
        let b = DemoFixture.make()
        let hole = try firstPar3(a)
        let alias = try #require(a.players.last?.alias)
        let rank = a.oyesRanksByHole[hole]?[alias] == 2 ? 3 : 2

        a.toggleOyesRankV2(hole: hole, alias: alias, rank: rank)          // la hoja

        var ranks = b.oyesRanksByHole[hole] ?? [:]                          // la Tarjeta
        ranks[alias] = rank
        b.setOyesRanks(hole: hole, ranksByAlias: ranks)

        #expect(a.oyesRanksByHole[hole] == b.oyesRanksByHole[hole])
        #expect(a.resultadoRowsV2().map(\.money) == b.resultadoRowsV2().map(\.money))
    }

    @Test func movingAUnitChangesWhoDidItAndKeepsItsValue() throws {
        let m = DemoFixture.make()
        let code = "SANDY"
        let from = try #require(m.players.first?.alias)
        let to = try #require(m.players.dropFirst().first?.alias)
        let hole = try #require(m.playOrder().first)
        m.removeUnitEvent(hole: hole, alias: from, code: code)
        m.removeUnitEvent(hole: hole, alias: to, code: code)
        m.upsertUnitEvent(hole: hole, alias: from, code: code, units: 2)
        let event = try #require(m.unitEventsByHole[hole]?.first { $0.alias == from && $0.code == code })

        m.moveUnitEventV2(event, to: to)

        let events = m.unitEventsByHole[hole] ?? []
        #expect(!events.contains { $0.alias == from && $0.code == code })
        let moved = try #require(events.first { $0.alias == to && $0.code == code })
        #expect(moved.units == 2)
    }

    @Test func movingToAnUnknownPlayerChangesNothing() throws {
        let m = DemoFixture.make()
        let code = "SANDY"
        let from = try #require(m.players.first?.alias)
        let hole = try #require(m.playOrder().first)
        m.upsertUnitEvent(hole: hole, alias: from, code: code, units: 1)
        let event = try #require(m.unitEventsByHole[hole]?.first { $0.alias == from && $0.code == code })
        m.moveUnitEventV2(event, to: "ZZZ")
        #expect(m.unitEventsByHole[hole]?.contains { $0.alias == from && $0.code == code } == true)
    }
}
