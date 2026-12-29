import Foundation

/// A calendar day, counted in whole days so that streak arithmetic is plain integer maths.
public struct Day: Hashable, Comparable, Codable, Sendable {
    public let ordinal: Int

    public init(ordinal: Int) { self.ordinal = ordinal }

    public init(_ date: Date, calendar: Calendar = .current) {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let midnight = utc.date(from: components) ?? date
        ordinal = Int((midnight.timeIntervalSince1970 / 86_400).rounded(.down))
    }

    public static func < (lhs: Day, rhs: Day) -> Bool { lhs.ordinal < rhs.ordinal }
    public func adding(_ days: Int) -> Day { Day(ordinal: ordinal + days) }
}

/// The learner's daily streak.
///
/// The streak is meant to encourage, not punish: a missed day is covered automatically by a
/// freeze when one is held, and a single missed day can be repaired once in a while.
public struct Streak: Codable, Equatable, Sendable {
    public static let maximumFreezes = 2
    /// A freeze is earned every time the streak grows by this many days.
    public static let daysPerFreeze = 7
    /// Days that must pass before another repair is offered.
    public static let repairCooldown = 30

    /// Days on which the learner studied.
    public private(set) var activeDays: Set<Day> = []
    /// Missed days that were covered by a freeze or a repair.
    public private(set) var coveredDays: Set<Day> = []
    public private(set) var freezes = 0
    public private(set) var longest = 0
    public private(set) var lastRepair: Day?

    public init() {}

    public func isActive(on day: Day) -> Bool { activeDays.contains(day) }

    /// The number of studied days in the unbroken run that reaches today or yesterday.
    public func current(today: Day) -> Int {
        length(endingAt: isActive(on: today) ? today : today.adding(-1))
    }

    /// The missed day that could be repaired, if a repair is on offer.
    public func repairableDay(today: Day) -> Day? {
        let missed = today.adding(-1)
        guard !activeDays.contains(missed), !coveredDays.contains(missed) else { return nil }
        guard length(endingAt: missed.adding(-1)) >= 2 else { return nil }
        if let lastRepair, today.ordinal - lastRepair.ordinal < Self.repairCooldown { return nil }
        return missed
    }

    /// Call when the app opens: spends freezes on any days missed since the last session.
    public mutating func coverMissedDays(today: Day) {
        guard let last = activeDays.union(coveredDays).filter({ $0 < today }).max() else { return }
        let missed = (last.ordinal + 1)..<today.ordinal
        guard !missed.isEmpty, missed.count <= freezes, length(endingAt: last) > 0 else { return }
        for ordinal in missed { coveredDays.insert(Day(ordinal: ordinal)) }
        freezes -= missed.count
    }

    /// Call when the learner finishes a lesson or a review.
    public mutating func recordActivity(today: Day) {
        coverMissedDays(today: today)
        guard activeDays.insert(today).inserted else { return }
        let run = current(today: today)
        longest = max(longest, run)
        if run % Self.daysPerFreeze == 0 { freezes = min(Self.maximumFreezes, freezes + 1) }
    }

    /// Restores a streak broken by one missed day.
    public mutating func repair(today: Day) {
        guard let missed = repairableDay(today: today) else { return }
        coveredDays.insert(missed)
        lastRepair = today
        longest = max(longest, current(today: today))
    }

    private func length(endingAt end: Day) -> Int {
        var count = 0
        var day = end
        while true {
            if activeDays.contains(day) {
                count += 1
            } else if !coveredDays.contains(day) {
                break
            }
            day = day.adding(-1)
        }
        return count
    }
}
