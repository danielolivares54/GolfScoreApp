//
//  CorridasPuttsTests.swift
//  Caddy_ScoreTests
//
//  Dictado seguido de varios hoyos ("del 12 al 15 Roberto tiró 4 5 3 6, putts 2 1 2 3"): golpes y putts distintos por hoyo,
//  también para corregir. Y la regla de fondo: si cambia UN número (hoyo X, jugador Y) se recalculan los matches de ese jugador;
//  nada se guarda calculado, todo se deriva de los golpes.
//

import Foundation
import Testing
@testable import Caddy_Score

@MainActor
struct CorridasPuttsTests {
    private func slang() -> VoiceSlangStore { VoiceSlangStore(defaults: UserDefaults(suiteName: "corridas-\(UUID().uuidString)")!) }
    private func run(_ m: MatchManager, _ text: String, _ e: VoiceHoleExtraction) async throws -> VoiceHoleDraft {
        try await VoiceHolePipeline.propose(transcript: text, match: m, draft: VoiceHoleDraft(), defaultHole: 6, slang: slang(), extractor: { _, _ in e })
    }
    private func gross(_ n: Int) -> VoiceHoleExtraction.Run.Result { .init(gross: n) }
    private func byHole(_ d: VoiceHoleDraft, _ alias: String, _ value: (VoiceHoleDraft.Edit) -> Int?) -> [Int: Int?] {
        Dictionary(uniqueKeysWithValues: d.edits.filter { $0.alias == alias && !$0.pickup }.map { ($0.hole, value($0)) })
    }

    // MARK: Putts por hoyo

    @Test func eachHoleGetsItsOwnScoreAndItsOwnPutts() async throws {
        let m = DemoFixture.make()
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 5, hasta: 8,
            resultados: [gross(4), gross(5), gross(3), gross(6)], puttsPorHoyo: [2, 1, 2, 3])])
        let d = try await run(m, "del 5 al 8 Roberto 4 5 3 6, putts 2 1 2 3", e)
        #expect(byHole(d, "ROB") { $0.gross } == [5: 4, 6: 5, 7: 3, 8: 6])
        #expect(byHole(d, "ROB") { $0.putts } == [5: 2, 6: 1, 7: 2, 8: 3])
        #expect(d.doubts.isEmpty && VoiceHolePipeline.canApply(d, match: m))
    }

    @Test func aPuttsListWithTheWrongCountAsksInsteadOfGuessing() async throws {
        let m = DemoFixture.make()
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 5, hasta: 8,
            resultados: [gross(4), gross(5), gross(3), gross(6)], puttsPorHoyo: [2, 1, 2])])
        let d = try await run(m, "x", e)
        #expect(d.edits.isEmpty)
        #expect(d.doubts.values.contains { $0.contains("3 putts para 4 hoyos") })
        #expect(!VoiceHolePipeline.canApply(d, match: m))
    }

    @Test func aSinglePuttsNumberInTheListAppliesToEveryHole() async throws {
        let m = DemoFixture.make()
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 5, hasta: 8,
            resultados: [gross(4), gross(5), gross(4), gross(6)], puttsPorHoyo: [2])])
        let d = try await run(m, "x", e)
        #expect(byHole(d, "ROB") { $0.putts } == [5: 2, 6: 2, 7: 2, 8: 2])
    }

    @Test func puttsOnlyKeepTheScoresAlreadyThereAndWriteEachHolesPutts() async throws {
        let m = DemoFixture.make()
        let before = (5...8).map { m.getScore(hole: $0, player: "ROB") }
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 5, hasta: 8, puttsPorHoyo: [2, 1, 2, 3])])
        let d = try await run(m, "del 5 al 8 Roberto putts 2 1 2 3", e)
        #expect(d.edits.count == 4 && d.edits.allSatisfy { $0.gross == nil })
        _ = VoiceHolePipeline.apply(d, match: m)
        #expect((5...8).map { m.getScore(hole: $0, player: "ROB") } == before)
        #expect((5...8).map { m.getPutts(hole: $0, player: "ROB") } == [2, 1, 2, 3])
    }

    @Test func moreSpokenPuttsThanStrokesIsAskedNotWritten() async throws {
        let m = DemoFixture.make()
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 5, hasta: 6,
            resultados: [gross(3), gross(5)], puttsPorHoyo: [4, 2])])
        let d = try await run(m, "x", e)
        #expect(d.doubts.values.contains { $0.contains("4 putts son más que 3 golpes") })
        #expect(!VoiceHolePipeline.canApply(d, match: m))
    }

    // MARK: Cambiar un número recalcula los matches

    private func summary(_ m: MatchManager) -> [String: [Int]] {
        Dictionary(uniqueKeysWithValues: m.resultadoRowsV2().map {
            ("\($0.title)|\($0.rivalsText ?? "")", [$0.money, $0.f9Net, $0.b9Net, $0.unitsNet])
        })
    }

    @Test func aCorrectionByRunGivesTheSameMatchesAsWritingTheScoreDirectly() async throws {
        let viaRun = DemoFixture.make()
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 6, hasta: 6, resultados: [gross(9)], puttsPorHoyo: [3])])
        let d = try await run(viaRun, "x", e)
        _ = VoiceHolePipeline.apply(d, match: viaRun)

        let direct = DemoFixture.make()
        direct.applyHoleEntry(HoleEntryData(hole_number: 6, player_alias: "ROB", strokes: 9, putts: 3, units: nil, tags: nil))

        #expect(summary(viaRun) == summary(direct))
    }

    @Test func changingOneNumberOnlyMovesTheMatchesOfThatPlayer() async throws {
        func rows(_ strokes: Int) async throws -> [String: [Int]] {
            let m = DemoFixture.make()
            m.applyHoleEntry(HoleEntryData(hole_number: 6, player_alias: "ROB", strokes: strokes, putts: 2, units: nil, tags: nil))
            return summary(m)
        }
        let low = try await rows(1), high = try await rows(15)
        // El match de ROB (individual y las parejas donde juega) cambia…
        #expect(low["ROB|"] != high["ROB|"])
        // El neto es desde el lado de DAN: con 15 golpes de ROB en el hoyo 6, DAN gana ese hoyo y su F9 sube; con 1 baja.
        #expect(high["ROB|"]?[1] ?? 0 > low["ROB|"]?[1] ?? 0)
        // …y los matches individuales de los demás contra DAN no se enteran.
        for other in ["FER", "RIC", "ANS"] { #expect(low["\(other)|"] == high["\(other)|"], "\(other)") }
    }

    @Test func changingTheStrokesOfARivalRecalculatesHisMatchesAndOnlyHis() async throws {
        let m = DemoFixture.make()
        let before = summary(m)
        #expect(m.players.first { $0.alias == "ROB" }?.strokesVsBase == -8)   // DAN recibe 8 de ROB

        m.setStrokesVsBase(alias: "ROB", value: 0)                            // ya no recibe nada
        let after = summary(m)
        #expect(after["ROB|"] != before["ROB|"])                              // su match individual cambió
        for other in ["FER", "RIC", "ANS"] { #expect(after["\(other)|"] == before["\(other)|"], "\(other)") }

        m.setStrokesVsBase(alias: "ROB", value: -8)                           // se regresa: todo vuelve
        #expect(summary(m) == before)
    }

    @Test func undoingARunRestoresTheMatchesToo() async throws {
        let m = DemoFixture.make()
        let before = summary(m)
        let e = VoiceHoleExtraction(corridas: [.init(jugador: "ROB", desde: 5, hasta: 8,
            resultados: [gross(9), gross(9), gross(9), gross(9)], puttsPorHoyo: [3, 3, 3, 3])])
        let token = try #require(VoiceHolePipeline.apply(try await run(m, "x", e), match: m))
        #expect(summary(m) != before)
        VoiceHolePipeline.undo(token, match: m)
        #expect(summary(m) == before)
    }
}
