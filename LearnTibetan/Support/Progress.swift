import TibetanCore
import Foundation
import SwiftData

/// What the app remembers about one item the learner has been asked about.
@Model
final class ItemProgress {
    @Attribute(.unique) var itemID: String
    /// When the item should next be reviewed. Kept as its own column so it can be queried.
    var due: Date
    /// The FSRS memory state, stored as JSON.
    var cardData: Data
    var correctCount: Int
    var wrongCount: Int

    init(itemID: String, card: ReviewCard) {
        self.itemID = itemID
        self.due = card.due
        self.cardData = (try? JSONEncoder().encode(card)) ?? Data()
        self.correctCount = 0
        self.wrongCount = 0
    }

    var card: ReviewCard? {
        get { try? JSONDecoder().decode(ReviewCard.self, from: cardData) }
        set {
            guard let newValue, let data = try? JSONEncoder().encode(newValue) else { return }
            cardData = data
            due = newValue.due
        }
    }
}

@Model
final class LessonRecord {
    @Attribute(.unique) var lessonID: String
    var completedAt: Date
    var timesCompleted: Int

    init(lessonID: String, completedAt: Date) {
        self.lessonID = lessonID
        self.completedAt = completedAt
        self.timesCompleted = 1
    }
}

/// Reads and writes learning progress. Everything stays on the device.
struct ProgressStore {
    let context: ModelContext
    let scheduler: ReviewScheduler

    func recordAnswer(itemID: String, correct: Bool, now: Date = .now) {
        let existing = try? context.fetch(
            FetchDescriptor<ItemProgress>(predicate: #Predicate { $0.itemID == itemID })
        ).first
        let progress: ItemProgress
        if let existing {
            progress = existing
        } else {
            progress = ItemProgress(itemID: itemID, card: scheduler.newCard(now: now))
            context.insert(progress)
        }
        let card = progress.card ?? scheduler.newCard(now: now)
        progress.card = scheduler.answer(card, correct: correct, now: now)
        if correct { progress.correctCount += 1 } else { progress.wrongCount += 1 }
    }

    func completeLesson(_ lessonID: String, now: Date = .now) {
        let existing = try? context.fetch(
            FetchDescriptor<LessonRecord>(predicate: #Predicate { $0.lessonID == lessonID })
        ).first
        if let existing {
            existing.completedAt = now
            existing.timesCompleted += 1
        } else {
            context.insert(LessonRecord(lessonID: lessonID, completedAt: now))
        }
    }

    /// Items whose review time has come, the most overdue first.
    func dueItemIDs(now: Date = .now, limit: Int) -> [String] {
        var descriptor = FetchDescriptor<ItemProgress>(
            predicate: #Predicate { $0.due <= now },
            sortBy: [SortDescriptor(\.due)]
        )
        descriptor.fetchLimit = limit
        return ((try? context.fetch(descriptor)) ?? []).map(\.itemID)
    }

    func reset() {
        try? context.delete(model: ItemProgress.self)
        try? context.delete(model: LessonRecord.self)
    }
}
