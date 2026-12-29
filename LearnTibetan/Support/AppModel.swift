import TibetanCore
import Foundation
import Observation
import SwiftUI

/// Who the learner said they are on first launch. It only changes defaults.
enum LearnerProfile: String, CaseIterable, Identifiable {
    case heritage, beginner, reader
    var id: String { rawValue }

    var title: String {
        switch self {
        case .heritage: "I grew up hearing Tibetan"
        case .beginner: "I’m starting from zero"
        case .reader: "I want to read prayers and texts"
        }
    }

    var detail: String {
        switch self {
        case .heritage: "You know how it sounds. We’ll connect the sounds to the script."
        case .beginner: "We’ll show how each letter and word is pronounced as you go."
        case .reader: "We’ll focus on reading. The conversation unit is optional."
        }
    }

    var showsPhoneticByDefault: Bool { self != .heritage }
}

enum SettingsKey {
    static let profile = "profile"
    static let showPhonetic = "showPhonetic"
    static let showWylie = "showWylie"
    static let tibetanFont = "tibetanFont"
    static let reminderEnabled = "reminderEnabled"
    static let reminderMinutes = "reminderMinutes"
    static let streak = "streak"
}

/// The shared state of the app: the course, its recordings and stroke data, and the streak.
@Observable
final class AppModel {
    let course: Course
    let files: ContentFiles
    let audio: AudioPlayer
    let scheduler = ReviewScheduler()
    let strokes: StrokeLibrary
    private(set) var streak: Streak
    /// Set when the bundled content could not be read at all.
    let loadError: String?

    /// How many items a single review session asks about at most.
    static let reviewSessionSize = 20

    init() {
        let directory = (Bundle.main.resourceURL ?? Bundle.main.bundleURL).appending(path: "Content")
        let files = ContentFiles(directory: directory)
        self.files = files
        audio = AudioPlayer(files: files)
        strokes = StrokeLibrary(files: files)
        do {
            course = try Course.load(from: directory)
            loadError = nil
        } catch {
            course = Course(units: [])
            loadError = error.localizedDescription
        }
        if let data = UserDefaults.standard.data(forKey: SettingsKey.streak),
           let saved = try? JSONDecoder().decode(Streak.self, from: data) {
            streak = saved
        } else {
            streak = Streak()
        }
    }

    /// The current time. Debug builds can move it forward with `-debugDaysAhead 3`, to see
    /// what the review queue and the streak look like a few days later.
    var now: Date { Date.now.addingTimeInterval(clockOffset) }
    var today: Day { Day(now) }

    var clockOffset: TimeInterval {
        #if DEBUG
        Double(UserDefaults.standard.integer(forKey: "debugDaysAhead")) * 86_400
        #else
        0
        #endif
    }

    func makeGenerator() -> ExerciseGenerator {
        let withAudio = Set(course.allItems.map(\.id).filter { files.hasAudio(for: $0) })
        return ExerciseGenerator(course: course, itemsWithAudio: withAudio)
    }

    // MARK: - Streak

    func appBecameActive() {
        updateStreak { $0.coverMissedDays(today: today) }
    }

    func recordStudySession() {
        updateStreak { $0.recordActivity(today: today) }
    }

    func repairStreak() {
        updateStreak { $0.repair(today: today) }
    }

    private func updateStreak(_ change: (inout Streak) -> Void) {
        var updated = streak
        change(&updated)
        guard updated != streak else { return }
        streak = updated
        if let data = try? JSONEncoder().encode(updated) {
            UserDefaults.standard.set(data, forKey: SettingsKey.streak)
        }
    }

    func resetStreak() {
        streak = Streak()
        UserDefaults.standard.removeObject(forKey: SettingsKey.streak)
    }
}

/// Stroke-order data for letters. Files drawn on this device (in the authoring screen) take
/// precedence over the ones shipped in the app, so new drawings can be tried out at once.
@Observable
final class StrokeLibrary {
    private let files: ContentFiles
    private var cache: [String: StrokeGlyph?] = [:]

    init(files: ContentFiles) {
        self.files = files
    }

    static var authoredDirectory: URL {
        URL.documentsDirectory.appending(path: "strokes")
    }

    func glyph(for itemID: String) -> StrokeGlyph? {
        if let cached = cache[itemID] { return cached }
        let candidates = [Self.authoredDirectory.appending(path: "\(itemID).json"), files.strokesURL(for: itemID)]
        let glyph = candidates.lazy.compactMap { url -> StrokeGlyph? in
            guard let data = try? Data(contentsOf: url) else { return nil }
            return try? JSONDecoder().decode(StrokeGlyph.self, from: data)
        }.first
        cache[itemID] = .some(glyph)
        return glyph
    }

    /// Saves a drawing made in the authoring screen and returns where it was written.
    @discardableResult
    func save(_ glyph: StrokeGlyph) throws -> URL {
        try FileManager.default.createDirectory(at: Self.authoredDirectory, withIntermediateDirectories: true)
        let url = Self.authoredDirectory.appending(path: "\(glyph.id).json")
        try JSONEncoder().encode(glyph).write(to: url, options: .atomic)
        cache[glyph.id] = .some(glyph)
        return url
    }

    func authoredFiles() -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: Self.authoredDirectory, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
    }
}
