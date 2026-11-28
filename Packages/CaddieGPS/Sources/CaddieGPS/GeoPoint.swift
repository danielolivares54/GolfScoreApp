import Foundation

/// Coordenada simple (grados). No depende de CoreLocation para poder probarse en cualquier plataforma.
public struct GeoPoint: Codable, Equatable, Sendable {
    public var lat: Double
    public var lon: Double

    public init(lat: Double, lon: Double) {
        self.lat = lat
        self.lon = lon
    }

    static let metersPerYard = 0.9144
    static let earthRadiusMeters = 6_371_000.0

    /// Distancia en yardas (haversine).
    public func yards(to other: GeoPoint) -> Double {
        let dLat = (other.lat - lat).radians
        let dLon = (other.lon - lon).radians
        let a = sin(dLat / 2) * sin(dLat / 2)
            + cos(lat.radians) * cos(other.lat.radians) * sin(dLon / 2) * sin(dLon / 2)
        let meters = 2 * Self.earthRadiusMeters * asin(min(1, sqrt(a)))
        return meters / Self.metersPerYard
    }

    /// Posición en metros (este, norte) respecto a `origin`; válida para distancias de un campo de golf.
    func local(from origin: GeoPoint) -> (x: Double, y: Double) {
        let x = (lon - origin.lon).radians * cos(origin.lat.radians) * Self.earthRadiusMeters
        let y = (lat - origin.lat).radians * Self.earthRadiusMeters
        return (x, y)
    }
}

private extension Double {
    var radians: Double { self * .pi / 180 }
}
