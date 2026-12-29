import SwiftUI

/// A single burst of paper falling from the top of the screen. It plays once and then stops
/// drawing. Kept for the rare moment worth marking, a finished lesson, and never shown with
/// Reduce Motion on.
struct ConfettiView: View {
    private struct Piece {
        let x: Double
        let delay: Double
        let speed: Double
        let sway: Double
        let phase: Double
        let spin: Double
        let flip: Double
        let size: Double
        let color: Color

        static func burst(_ count: Int) -> [Piece] {
            let colors: [Color] = [Theme.blue, Theme.sky, Theme.deep, .yellow, .pink, .green, .orange]
            return (0..<count).map { index in
                Piece(x: .random(in: 0...1), delay: .random(in: 0...0.5), speed: .random(in: 120...320),
                      sway: .random(in: 1.5...3.5), phase: .random(in: 0...6), spin: .random(in: -5...5),
                      flip: .random(in: 3...8), size: .random(in: 7...12), color: colors[index % colors.count])
            }
        }
    }

    private static let duration = 3.2

    @State private var pieces = Piece.burst(80)
    @State private var start = Date.now
    @State private var finished = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation(paused: finished)) { timeline in
                Canvas { context, size in
                    let elapsed = timeline.date.timeIntervalSince(start)
                    guard elapsed < Self.duration else { return }
                    for piece in pieces {
                        let time = elapsed - piece.delay
                        guard time > 0 else { continue }
                        let x = piece.x * size.width + sin(time * piece.sway + piece.phase) * 26
                        let y = -24 + piece.speed * time + 160 * time * time
                        guard y < size.height + 24 else { continue }
                        var layer = context
                        layer.opacity = min(1, (Self.duration - elapsed) / 0.7)
                        layer.translateBy(x: x, y: y)
                        layer.rotate(by: .radians(time * piece.spin))
                        // Squashing one axis back and forth reads as the paper tumbling.
                        layer.scaleBy(x: 1, y: cos(time * piece.flip))
                        let rect = CGRect(x: -piece.size / 2, y: -piece.size * 0.3,
                                          width: piece.size, height: piece.size * 0.6)
                        layer.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(piece.color))
                    }
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task {
                try? await Task.sleep(for: .seconds(Self.duration))
                finished = true
            }
        }
    }
}
