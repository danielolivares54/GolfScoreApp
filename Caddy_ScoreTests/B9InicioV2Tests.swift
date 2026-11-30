//
//  B9InicioV2Tests.swift
//  Caddy_ScoreTests
//
//  Hoja "Empieza el B9": lista solo los matches con F9 no empatado y "Doble B9 a todos" prende lo
//  que falta sin apagar nada. Los botones de la hoja son los mismos del Detalle (toggle…V2).
//

import Foundation
import Testing
@testable import Caddy_Score

@MainActor
struct B9InicioV2Tests {

    @Test func listsOnlyMatchesWhoseF9WasNotTied() {
        let m = DemoFixture.make()
        let listed = Set(m.b9InicioRowsV2().map(\.id))
        for row in m.resultadoRowsV2() {
            let expected = m.refreshOptionsV2(for: row.target).any && !m.refreshStateV2(for: row.target).f9Tied
            #expect(listed.contains(row.id) == expected, "\(row.title) \(row.rivalsText ?? "")")
        }
    }

    @Test func doublePressToAllTurnsOnWhatIsMissingAndNeverTurnsOffAnything() {
        let m = DemoFixture.make()
        let before = Dictionary(uniqueKeysWithValues: m.resultadoRowsV2().map { ($0.id, m.refreshStateV2(for: $0.target)) })
        m.turnOnDoublePressForAllV2()
        for row in m.resultadoRowsV2() {
            let state = m.refreshStateV2(for: row.target)
            let was = before[row.id]!
            if was.f9Tied && !was.carryActive && !was.adjust50Active {
                #expect(state.doublePressActive == was.doublePressActive, "un empate no cambia")
            } else {
                #expect(state.doublePressActive, "\(row.title) \(row.rivalsText ?? "")")
            }
            // Carry y Ajuste 50 no se tocan.
            #expect(state.carryActive == was.carryActive && state.adjust50Active == was.adjust50Active)
        }
        // Una segunda vez no apaga lo que ya estaba prendido.
        m.turnOnDoublePressForAllV2()
        for row in m.resultadoRowsV2() where before[row.id]?.f9Tied == false {
            #expect(m.refreshStateV2(for: row.target).doublePressActive)
        }
    }

    @Test func theSheetButtonsLeaveTheSameStateAsTheDetail() throws {
        // La hoja usa toggleDoublePressV2 igual que el Detalle: activar y desactivar vuelve al estado inicial.
        let m = DemoFixture.make()
        let row = try #require(m.resultadoRowsV2().first { $0.title == "ROB" })
        let initial = m.refreshStateV2(for: row.target).doublePressActive
        m.toggleDoublePressV2(for: row.target)
        #expect(m.refreshStateV2(for: row.target).doublePressActive == !initial)
        m.toggleDoublePressV2(for: row.target)
        #expect(m.refreshStateV2(for: row.target).doublePressActive == initial)
    }
}
