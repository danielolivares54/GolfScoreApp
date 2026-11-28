import Foundation

public enum Side: String, Codable, Sendable {
    case left, right
}

public enum HazardKind: String, Codable, Sendable {
    case bunker, water, trees, other
}

/// Obstáculo descrito por su contorno; de ahí salen la distancia al frente y la distancia para rebasarlo.
public struct Hazard: Codable, Equatable, Sendable {
    public var kind: HazardKind
    public var name: String?
    public var outline: [GeoPoint]

    public init(kind: HazardKind, name: String? = nil, outline: [GeoPoint]) {
        self.kind = kind
        self.name = name
        self.outline = outline
    }
}

public struct Hole: Codable, Equatable, Sendable {
    public var number: Int
    public var par: Int
    public var tee: GeoPoint
    public var greenFront: GeoPoint
    public var greenCenter: GeoPoint
    public var greenBack: GeoPoint
    public var hazards: [Hazard]

    public init(number: Int, par: Int, tee: GeoPoint, greenFront: GeoPoint,
                greenCenter: GeoPoint, greenBack: GeoPoint, hazards: [Hazard]) {
        self.number = number
        self.par = par
        self.tee = tee
        self.greenFront = greenFront
        self.greenCenter = greenCenter
        self.greenBack = greenBack
        self.hazards = hazards
    }
}

public struct Course: Codable, Equatable, Sendable {
    public var name: String
    public var holes: [Hole]

    public init(name: String, holes: [Hole]) {
        self.name = name
        self.holes = holes
    }

    public func hole(_ number: Int) -> Hole? {
        holes.first { $0.number == number }
    }
}
