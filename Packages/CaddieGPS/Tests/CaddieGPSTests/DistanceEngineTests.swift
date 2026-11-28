import Testing
@testable import CaddieGPS

/// Hoyo sintético que corre hacia el norte: 1° de latitud ≈ 111,195 m, así que 0.001° ≈ 121.6 yd.
struct DistanceEngineTests {
    static let yardsPerMilliDegree = 111_194.9 / 1000 / 0.9144

    static func point(north: Double, east: Double = 0) -> GeoPoint {
        GeoPoint(lat: 20.0 + north / 1000, lon: -100.0 + east / 1000)
    }

    static let hole = Hole(
        number: 11, par: 4,
        tee: point(north: 0),
        greenFront: point(north: 2.8),
        greenCenter: point(north: 3.0),
        greenBack: point(north: 3.2),
        hazards: [
            Hazard(kind: .bunker, name: "Derecho", outline: [
                point(north: 1.5, east: 0.1), point(north: 1.8, east: 0.1),
                point(north: 1.8, east: 0.2), point(north: 1.5, east: 0.2)
            ]),
            Hazard(kind: .bunker, name: "Izquierdo", outline: [
                point(north: 2.0, east: -0.2), point(north: 2.3, east: -0.2),
                point(north: 2.3, east: -0.1), point(north: 2.0, east: -0.1)
            ])
        ]
    )

    @Test func greenDistancesFromTee() {
        let d = DistanceEngine.green(from: Self.point(north: 0), hole: Self.hole)
        let yd = Self.yardsPerMilliDegree
        #expect(abs(d.center - Int((3.0 * yd).rounded())) <= 1)
        #expect(d.front < d.center && d.center < d.back)
    }

    @Test func hazardSideAndCarry() {
        let player = Self.point(north: 0)
        let all = DistanceEngine.hazards(from: player, hole: Self.hole, kind: .bunker)
        #expect(all.count == 2)
        #expect(all[0].hazard.name == "Derecho")
        #expect(all[0].side == .right)
        #expect(all[1].side == .left)
        #expect(all[0].toCarry > all[0].toFront)
        let yd = Self.yardsPerMilliDegree
        #expect(abs(all[0].toFront - Int((1.5 * yd).rounded())) <= 2)
    }

    @Test func sideFilter() {
        let right = DistanceEngine.hazards(from: Self.point(north: 0), hole: Self.hole, side: .right)
        #expect(right.count == 1)
        #expect(right[0].hazard.name == "Derecho")
    }
}
