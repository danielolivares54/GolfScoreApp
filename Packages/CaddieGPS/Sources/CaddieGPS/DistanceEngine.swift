import Foundation

public struct GreenDistances: Equatable, Sendable {
    public var front: Int
    public var center: Int
    public var back: Int
}

public struct HazardDistance: Equatable, Sendable {
    public var hazard: Hazard
    /// Yardas hasta el borde más cercano.
    public var toFront: Int
    /// Yardas para rebasarlo (borde más lejano).
    public var toCarry: Int
    /// Lado respecto a la línea de juego (jugador → centro del green).
    public var side: Side
}

/// Cálculos puros de distancia: reciben una posición y devuelven yardas enteras.
public enum DistanceEngine {
    public static func green(from player: GeoPoint, hole: Hole) -> GreenDistances {
        GreenDistances(
            front: Int(player.yards(to: hole.greenFront).rounded()),
            center: Int(player.yards(to: hole.greenCenter).rounded()),
            back: Int(player.yards(to: hole.greenBack).rounded())
        )
    }

    public static func hazard(_ hazard: Hazard, from player: GeoPoint, hole: Hole) -> HazardDistance? {
        let distances = hazard.outline.map { player.yards(to: $0) }
        guard let near = distances.min(), let far = distances.max() else { return nil }
        return HazardDistance(
            hazard: hazard,
            toFront: Int(near.rounded()),
            toCarry: Int(far.rounded()),
            side: side(of: hazard, from: player, toward: hole.greenCenter)
        )
    }

    /// Hazards del hoyo ordenados del más cercano al más lejano, opcionalmente filtrados por tipo y lado.
    public static func hazards(from player: GeoPoint, hole: Hole,
                               kind: HazardKind? = nil, side: Side? = nil) -> [HazardDistance] {
        hole.hazards
            .filter { kind == nil || $0.kind == kind }
            .compactMap { hazard($0, from: player, hole: hole) }
            .filter { side == nil || $0.side == side }
            .sorted { $0.toFront < $1.toFront }
    }

    /// Izquierda o derecha del hazard respecto a la línea jugador → green (producto cruz).
    static func side(of hazard: Hazard, from player: GeoPoint, toward target: GeoPoint) -> Side {
        let t = target.local(from: player)
        let c = centroid(of: hazard.outline).local(from: player)
        let cross = t.x * c.y - t.y * c.x
        return cross < 0 ? .right : .left
    }

    private static func centroid(of points: [GeoPoint]) -> GeoPoint {
        let n = Double(points.count)
        return GeoPoint(lat: points.map(\.lat).reduce(0, +) / n,
                        lon: points.map(\.lon).reduce(0, +) / n)
    }
}
