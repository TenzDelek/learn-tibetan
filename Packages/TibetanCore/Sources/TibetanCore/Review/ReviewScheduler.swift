import Foundation
import FSRS

/// The memory state of one item, as tracked by the FSRS algorithm.
public typealias ReviewCard = Card

/// Decides when each item should come back for review.
///
/// A right answer pushes the item further into the future; a wrong one brings it back soon.
public struct ReviewScheduler: Sendable {
    private let fsrs: FSRS

    /// - Parameter desiredRetention: the share of reviews the learner should get right. Higher
    ///   means more frequent reviews.
    public init(desiredRetention: Double = 0.9) {
        var parameters = FSRSParameters(w: FSRSDefaults.defaultWv6)
        parameters.requestRetention = desiredRetention
        // Fuzz adds randomness to intervals; leaving it off keeps scheduling predictable.
        parameters.enableFuzz = false
        fsrs = FSRS(parameters: parameters)
    }

    public func newCard(now: Date) -> ReviewCard {
        FSRSDefaults().createEmptyCard(now: now)
    }

    public func answer(_ card: ReviewCard, correct: Bool, now: Date) -> ReviewCard {
        do {
            return try fsrs.next(card: card, now: now, grade: correct ? .good : .again).card
        } catch {
            // The only failure FSRS reports is an invalid grade, which cannot happen here.
            return card
        }
    }

    public func isDue(_ card: ReviewCard, now: Date) -> Bool {
        card.due <= now
    }
}
