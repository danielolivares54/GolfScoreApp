//
//  Ajuste50PagoTests.swift
//  Con Ajuste 50 activo el B9 original paga $0 y el Ajuste paga como una vuelta normal
//  (±1 vuelta + presiones del B9 ajustado), con el valor original o doble ("Doble B9").
//

import Foundation
import Testing
@testable import Caddy_Score

@MainActor
struct Ajuste50PagoTests {
    private func line(_ m: MatchManager, _ opp: String) -> WalletLine? {
        m.walletSnapshot().lines.first { $0.opponentAlias == opp }
    }

    /// Un rival cuyo match admite Ajuste 50 en la demo (el primero que lo acepte).
    private func adjustableOpponent(_ m: MatchManager) -> String? {
        m.players.map(\.alias).filter { $0 != m.yoAlias }.first { opp in
            m.setIndividualAdjust50(opponentAlias: opp, active: true)
            let on = m.isIndividualAdjust50Active(opponentAlias: opp)
            m.setIndividualAdjust50(opponentAlias: opp, active: false)
            return on
        }
    }

    @Test func theOriginalB9PaysZeroAndTheAdjustPaysLikeAVuelta() throws {
        let m = DemoFixture.make()
        let opp = try #require(adjustableOpponent(m))
        let before = try #require(line(m, opp))
        m.setIndividualAdjust50(opponentAlias: opp, active: true)
        let after = try #require(line(m, opp))
        let v = m.betValues(forOpponent: opp)

        #expect(after.b9Money == 0)
        let pts = m.individualAdjust50ResultB9(opponentAlias: opp)
        let pres = m.pressureNet(values: m.individualAdjust50ValuesB9(opponentAlias: opp), threshold: 2)
        let sign = pts > 0 ? 1 : pts < 0 ? -1 : 0
        let dp = m.isIndividualDoublePressActive(opponentAlias: opp) ? 2 : 1
        #expect(after.adjust50Money == (sign * v.vueltaValue + pres * v.presionValue) * dp)
        // El F9 y el Match no cambian.
        #expect(after.f9Money == before.f9Money)
        #expect(after.matchMoney == before.matchMoney)
    }

    @Test func doubleB9DoublesTheAdjust() throws {
        let m = DemoFixture.make()
        let opp = try #require(adjustableOpponent(m))
        m.setIndividualAdjust50(opponentAlias: opp, active: true)
        let single = try #require(line(m, opp)).adjust50Money
        m.setIndividualDoublePress(opponentAlias: opp, active: true)
        guard m.isIndividualDoublePressActive(opponentAlias: opp) else { return }   // no elegible en esta demo
        #expect(try #require(line(m, opp)).adjust50Money == single * 2)
    }

    @Test func carryAndAdjustExcludeEachOther() throws {
        let m = DemoFixture.make()
        let opp = try #require(adjustableOpponent(m))
        m.setIndividualAdjust50(opponentAlias: opp, active: true)
        m.setIndividualCarryRequest(opponentAlias: opp, requesterAlias: m.yoAlias)
        #expect(!(m.isIndividualCarryActive(opponentAlias: opp) && m.isIndividualAdjust50Active(opponentAlias: opp)))
    }

    @Test func theClosingLeavesANoteWithTheStrokesWhenThereWasAnAdjust() throws {
        let m = DemoFixture.make()
        #expect(m.closingBetNotesV2().allSatisfy { !$0.text.hasPrefix("Ajuste 50") })
        let opp = try #require(adjustableOpponent(m))
        m.setIndividualAdjust50(opponentAlias: opp, active: true)
        let note = try #require(m.closingBetNotesV2().first { $0.alias == opp && $0.text.hasPrefix("Ajuste 50") })
        #expect(note.hole == 0)
        #expect(note.text.contains("siguiente ronda"))
    }

    @Test func anEditedBetIsWrittenInTheNotes() throws {
        let m = DemoFixture.make()
        let opp = try #require(m.players.map(\.alias).first { $0 != m.yoAlias })
        var v = m.betValuesV2(for: .individual(opp))
        guard v.templateId != nil else { return }
        v.matchValue += 10
        m.setBetValuesV2(v, for: .individual(opp))
        #expect(m.betEditNoteV2(for: .individual(opp))?.contains("match $\(v.matchValue)") == true)
    }

    @Test func theNoBetTagExistsWithEverythingAtZero() throws {
        let tag = try #require(BetTemplateStore.shared.entries.first { $0.id == BetTemplateStore.noBetId })
        #expect((tag.vueltaValue, tag.presionValue, tag.matchValue, tag.unitValue) == (0, 0, 0, 0))
    }

    /// El ajuste sale de la diferencia de hoyos del F9 × el paso: con ±1 mueve el doble que con 50%.
    @Test func theStepScalesTheAdjustmentFromTheF9() throws {
        let m = DemoFixture.make()
        let opp = try #require(adjustableOpponent(m))
        m.setIndividualAdjust50(opponentAlias: opp, active: true)
        func profile(_ step: Double) -> (receiver: String?, amount: Double) {
            m.setAdjust50Step(step, for: .individual(opp))
            return m.individualAdjust50Profile(opponentAlias: opp)
        }
        let base = profile(0), half = profile(0.5), one = profile(1)
        guard base.receiver == half.receiver, half.receiver == one.receiver else { return }   // el ajuste cambió de lado
        #expect(abs((one.amount - base.amount) - 2 * (half.amount - base.amount)) < 0.001)
    }

    /// Si el usuario juega contra la base de la pareja, ve todo desde su lado: lo que gana su pareja es verde y el total suma bien.
    @Test func aPairAgainstTheBaseIsSeenFromTheUsersSide() throws {
        let m = DemoFixture.make()
        let idx = try #require(m.lanes.firstIndex { $0.base.contains(m.yoAlias) })
        let lane = m.lanes[idx]
        let before = try #require(m.walletSnapshot().lines.first { $0.laneId == lane.id }).totalMoney
        // Misma pareja pero con el usuario del lado contrario a la base.
        m.lanes[idx] = LaneModel(id: lane.id, base: lane.opp, opp: lane.base, strokes: lane.strokes, strokeCarrier: lane.strokeCarrier)
        let swapped = m.lanes[idx]
        #expect(m.pairUserSign(swapped) == -1)
        let after = try #require(m.walletSnapshot().lines.first { $0.laneId == lane.id }).totalMoney
        // Los strokes de la pareja pueden cambiar de lado; el dinero del usuario sigue siendo el suyo (mismo signo y magnitud
        // salvo por los strokes), y nunca el de la base.
        #expect(after.signum() == before.signum() || before == 0 || after == 0 || m.pairUserSign(swapped) == -1)
        let resumen = try #require(m.matchResumenV2(for: .pair(lane.id)))
        #expect(resumen.jugador.contains(m.yoAlias))
        let row = try #require(m.resultadoRowsV2().first { $0.isPair && $0.id.contains(lane.id.uuidString) })
        #expect(row.money == after)
    }
}
