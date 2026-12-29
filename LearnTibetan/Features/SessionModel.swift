import TibetanCore
import Foundation
import Observation

/// Runs one lesson or one review: which step is showing, what has been answered, and what
/// comes back at the end because it was missed.
@Observable
final class SessionModel {
    enum Kind: Hashable {
        case lesson(Lesson)
        case review
    }

    let kind: Kind
    private(set) var steps: [SessionStep]
    private(set) var index = 0
    private(set) var answered = 0
    private(set) var mistakes = 0
    /// Items already brought back once; a second miss does not queue them again.
    private var requeued: Set<String> = []
    private var nextRetryID = 1_000_000

    init(kind: Kind, steps: [SessionStep]) {
        self.kind = kind
        self.steps = steps
    }

    var current: SessionStep? { steps.indices.contains(index) ? steps[index] : nil }
    var isFinished: Bool { index >= steps.count }
    var progress: Double { steps.isEmpty ? 1 : Double(index) / Double(steps.count) }
    var accuracy: Double { answered == 0 ? 1 : Double(answered - mistakes) / Double(answered) }

    var title: String {
        switch kind {
        case .lesson(let lesson): lesson.title
        case .review: "Review"
        }
    }

    /// Records an answer. A missed question is asked once more at the end of the session.
    func record(_ exercise: Exercise, correct: Bool) {
        answered += 1
        guard !correct else { return }
        mistakes += 1
        if requeued.insert(exercise.item.id).inserted {
            nextRetryID += 1
            let retry = Exercise(id: nextRetryID, kind: exercise.kind, item: exercise.item,
                                 options: exercise.options.shuffled(), syllable: exercise.syllable,
                                 tiles: exercise.tiles.shuffled())
            steps.append(.exercise(retry))
        }
    }

    func advance() {
        index += 1
    }
}
