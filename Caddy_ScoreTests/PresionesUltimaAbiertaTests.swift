//
//  PresionesUltimaAbiertaTests.swift
//  Caddy_ScoreTests
//
//  Regla de Daniel (6-dic-2026): una presión nueva solo se abre cuando la ÚLTIMA presión abierta llega al
//  umbral (2 en individual, 3 en parejas), y se pinta el cero de una presión que ya jugó. W = gana el hoyo,
//  L = lo pierde, T = empata (desde el lado de quien va ganando la vuelta).
//

import Foundation
import Testing
@testable import Caddy_Score

@MainActor
struct PresionesUltimaAbiertaTests {
    private let W = 1, L = -1
    private let m = MatchManager()

    private func last(_ values: [Int], _ threshold: Int) -> [Int] {
        m.pressureStates(values: values, threshold: threshold).last ?? []
    }

    @Test func aStreakOfWinsOpensOneNewPressureEachTimeTheLastOneReachesTwo() {
        #expect(last([W, W, W, W, W], 2) == [3, 1])
        #expect(last([W, W, W, W, W, W], 2) == [4, 2, 0])
        #expect(last([W, W, W, W, W, W, W], 2) == [5, 3, 1])
    }

    @Test func aPressureThatDropsBelowTwoAndComesBackDoesNotOpenAnotherOne() {
        // Antes: 3 · 1 · 1 (el "+5 +3 +1 +1" de la foto IMG_8996). Ahora: 3 · 1.
        #expect(last([W, W, W, W, L, W, W], 2) == [3, 1])
    }

    @Test func danielsExampleStepByStep() {
        let holes = [W, W, L, L, L, W, W, W, W]
        let expected: [[Int]] = [
            [-2, 0],       // hoyo 4: vuelta 0
            [-3, -1],      // hoyo 5: vuelta −1
            [-2, 0],       // hoyo 6: vuelta 0
            [-1, 1],       // hoyo 7: vuelta 1
            [0, 2, 0],     // hoyo 8: vuelta 2 (la última llegó a 2 y abrió otra)
            [1, 3, 1]      // hoyo 9: vuelta 3
        ]
        for (i, want) in expected.enumerated() {
            #expect(last(Array(holes.prefix(4 + i)), 2) == want, "hoyo \(4 + i)")
        }
    }

    @Test func theDisplayShowsAPressureBackAtZeroButNotTheOneJustOpened() {
        let holes = [W, W, L, L, L, W, W, W, W]
        func shown(_ n: Int) -> [Int] { m.pressureValues(values: Array(holes.prefix(n)).map { Optional($0) }, threshold: 2) }
        #expect(shown(4) == [-2])          // la segunda se acaba de abrir: no se pinta
        #expect(shown(6) == [-2, 0])       // ya jugó y volvió a 0: se pinta
        #expect(shown(8) == [0, 2])        // "2 · 0 2": el 0 de la primera se pinta, la nueva no
        #expect(shown(9) == [1, 3, 1])
    }

    @Test func theHoleByHoleAndCarryLinesUseTheSameVisibleRule() {
        // Es la misma regla que usa el acumulado del Carry hoyo por hoyo (carryAccumByHole).
        let states = m.pressureStates(values: [W, W, L, L, L, W, W, W, W], threshold: 2)
        #expect(m.visiblePressures(states, at: 3) == [-2])        // hoyo 4: la segunda recién abierta no se pinta
        #expect(m.visiblePressures(states, at: 5) == [-2, 0])     // hoyo 6: ya jugó y volvió a 0
        #expect(m.visiblePressures(states, at: 7) == [0, 2])      // hoyo 8: "2 · 0 2"
        #expect(m.visiblePressures(states, at: 8) == [1, 3, 1])   // hoyo 9
        #expect(m.visiblePressures(states, at: 99).isEmpty)
    }

    @Test func inPairsTheThresholdIsThreeAndTheSameRuleApplies() {
        #expect(last([W, W, W, W, W, W, W], 3) == [4, 1])
        // Sube a 3, baja a 2 y vuelve a 3: antes abría una más.
        #expect(last([W, W, W, W, W, W, L, W], 3) == [3, 0])
    }

    @Test func whenNothingBouncesTheResultIsTheSameAsBefore() {
        // Sin una presión que baje y vuelva a subir, la regla nueva da lo mismo que la anterior.
        #expect(last([W, W, W, L, L, L, L], 2) == [-3, -1])
        #expect(last([W, W, L, L], 2) == [-2, 0])
        #expect(last([], 2).isEmpty)
    }
}
