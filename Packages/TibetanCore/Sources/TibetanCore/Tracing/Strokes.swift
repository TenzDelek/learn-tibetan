import Foundation

/// A point in a letter's drawing box, where (0, 0) is the top-left corner and (1, 1) the
/// bottom-right. Stored in JSON as `[x, y]`.
public struct StrokePoint: Hashable, Sendable, Codable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        x = try container.decode(Double.self)
        y = try container.decode(Double.self)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode((x * 1000).rounded() / 1000)
        try container.encode((y * 1000).rounded() / 1000)
    }

    func distance(to other: StrokePoint) -> Double {
        ((x - other.x) * (x - other.x) + (y - other.y) * (y - other.y)).squareRoot()
    }
}

/// How to write one letter: its strokes in order, each drawn from first point to last.
public struct StrokeGlyph: Codable, Hashable, Sendable {
    public let id: String
    public let tibetan: String
    public var strokes: [[StrokePoint]]

    public init(id: String, tibetan: String, strokes: [[StrokePoint]]) {
        self.id = id
        self.tibetan = tibetan
        self.strokes = strokes
    }
}

public enum StrokeMatcher {
    public enum Result: Sendable, Equatable {
        case match
        /// The right shape, drawn from the wrong end.
        case wrongDirection
        case miss
    }

    /// Compares what the learner drew with the reference stroke.
    ///
    /// - Parameter tolerance: the average distance allowed between the two, as a share of the
    ///   drawing box. Finger tracing is imprecise, so this is deliberately forgiving.
    public static func compare(
        drawn: [StrokePoint], reference: [StrokePoint], tolerance: Double = 0.14
    ) -> Result {
        guard drawn.count >= 2, reference.count >= 2 else { return .miss }
        let referenceLength = length(of: reference)
        // A tap or a tiny scribble near the stroke is not an attempt at it.
        guard length(of: drawn) >= referenceLength * 0.5 else { return .miss }

        let a = resample(drawn, count: 24)
        let b = resample(reference, count: 24)
        if averageDistance(a, b) <= tolerance { return .match }
        if averageDistance(a, b.reversed()) <= tolerance { return .wrongDirection }
        return .miss
    }

    public static func length(of points: [StrokePoint]) -> Double {
        zip(points, points.dropFirst()).reduce(0) { $0 + $1.0.distance(to: $1.1) }
    }

    /// Evenly spaced points along the stroke, so two strokes drawn at different speeds can be
    /// compared point by point.
    public static func resample(_ points: [StrokePoint], count: Int) -> [StrokePoint] {
        guard let first = points.first, count >= 2 else { return points }
        let total = length(of: points)
        guard total > 0 else { return Array(repeating: first, count: count) }

        let step = total / Double(count - 1)
        var result = [first]
        var travelled = 0.0
        var previous = first
        var index = 1
        while index < points.count, result.count < count {
            let next = points[index]
            let segment = previous.distance(to: next)
            if segment > 0, travelled + segment >= step {
                let t = (step - travelled) / segment
                let point = StrokePoint(x: previous.x + t * (next.x - previous.x),
                                        y: previous.y + t * (next.y - previous.y))
                result.append(point)
                previous = point
                travelled = 0
            } else {
                travelled += segment
                previous = next
                index += 1
            }
        }
        while result.count < count, let last = points.last { result.append(last) }
        return result
    }

    private static func averageDistance(_ a: [StrokePoint], _ b: [StrokePoint]) -> Double {
        guard !a.isEmpty, a.count == b.count else { return .infinity }
        return zip(a, b).reduce(0) { $0 + $1.0.distance(to: $1.1) } / Double(a.count)
    }
}
