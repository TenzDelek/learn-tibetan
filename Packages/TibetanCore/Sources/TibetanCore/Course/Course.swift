import Foundation

/// One thing a learner studies: a letter, a syllable, a word or a phrase.
public struct Item: Codable, Identifiable, Hashable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case letter, vowel, syllable, word, phrase
    }

    /// Also the file name of its recordings and stroke data.
    public let id: String
    public let kind: Kind
    public var tibetan: String
    /// How it sounds, written for an English reader.
    public let phonetic: String
    public let wylie: String?
    public let meaning: String?
    public let note: String?

    public init(id: String, kind: Kind, tibetan: String, phonetic: String,
                wylie: String? = nil, meaning: String? = nil, note: String? = nil) {
        self.id = id
        self.kind = kind
        self.tibetan = tibetan
        self.phonetic = phonetic
        self.wylie = wylie
        self.meaning = meaning
        self.note = note
    }

    /// The breakdown of this item, when it is a single regularly spelled syllable.
    public var syllable: Syllable? {
        kind == .phrase ? nil : SyllableParser.parse(tibetan)
    }
}

public struct Lesson: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    /// Short teaching text shown before the lesson starts, one paragraph per entry.
    public let intro: [String]?
    public let items: [String]
}

public struct CourseUnit: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let titleTibetan: String?
    public let summary: String
    /// Marks units a learner who only wants to read may skip.
    public let spoken: Bool?
    public let lessons: [Lesson]
    public var items: [Item]
}

/// The whole course, loaded from the `Content` folder.
public struct Course: Sendable {
    public struct Issue: Hashable, Sendable, CustomStringConvertible {
        public let file: String
        public let message: String
        public var description: String { "\(file): \(message)" }
    }

    public let units: [CourseUnit]
    /// Problems found in the content files. Empty for a healthy course.
    public let issues: [Issue]
    private let itemsByID: [String: Item]
    private let unitIDByItemID: [String: String]

    public init(units: [CourseUnit], issues: [Issue] = []) {
        self.units = units
        self.issues = issues
        var items: [String: Item] = [:]
        var owners: [String: String] = [:]
        for unit in units {
            for item in unit.items where items[item.id] == nil {
                items[item.id] = item
                owners[item.id] = unit.id
            }
        }
        itemsByID = items
        unitIDByItemID = owners
    }

    public var allItems: [Item] { units.flatMap(\.items) }
    public var allLessons: [Lesson] { units.flatMap(\.lessons) }

    public func item(_ id: String) -> Item? { itemsByID[id] }
    public func items(in lesson: Lesson) -> [Item] { lesson.items.compactMap { itemsByID[$0] } }
    public func unit(containing item: Item) -> CourseUnit? {
        unitIDByItemID[item.id].flatMap { id in units.first { $0.id == id } }
    }
    public func unit(containing lesson: Lesson) -> CourseUnit? {
        units.first { $0.lessons.contains { $0.id == lesson.id } }
    }

    /// Reads every `units/*.json` file in the content folder, in file-name order.
    public static func load(from contentDirectory: URL) throws -> Course {
        let unitsDirectory = contentDirectory.appending(path: "units")
        let files = try FileManager.default
            .contentsOfDirectory(at: unitsDirectory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }

        var units: [CourseUnit] = []
        var issues: [Issue] = []
        var seenItems: Set<String> = []
        var seenLessons: Set<String> = []
        let decoder = JSONDecoder()

        for file in files {
            let name = file.lastPathComponent
            var unit = try decoder.decode(CourseUnit.self, from: Data(contentsOf: file))
            for index in unit.items.indices {
                let item = unit.items[index]
                if !seenItems.insert(item.id).inserted {
                    issues.append(Issue(file: name, message: "item id \"\(item.id)\" is used more than once"))
                }
                if item.id.contains(where: { !($0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-")) }) {
                    issues.append(Issue(file: name, message: "item id \"\(item.id)\" should use only a-z, 0-9 and -"))
                }
                let normalized = TibetanScript.normalize(item.tibetan)
                if normalized.unicodeScalars.elementsEqual(item.tibetan.unicodeScalars) == false {
                    issues.append(Issue(file: name, message: "item \"\(item.id)\" has un-normalised Tibetan text"))
                }
                if !TibetanScript.containsTibetan(item.tibetan) {
                    issues.append(Issue(file: name, message: "item \"\(item.id)\" has no Tibetan text"))
                }
                if item.phonetic.isEmpty {
                    issues.append(Issue(file: name, message: "item \"\(item.id)\" has no phonetic spelling"))
                }
                unit.items[index].tibetan = normalized
            }
            for lesson in unit.lessons {
                if !seenLessons.insert(lesson.id).inserted {
                    issues.append(Issue(file: name, message: "lesson id \"\(lesson.id)\" is used more than once"))
                }
                if lesson.items.isEmpty {
                    issues.append(Issue(file: name, message: "lesson \"\(lesson.id)\" has no items"))
                }
            }
            units.append(unit)
        }
        // A lesson may reuse an item taught in another unit, so check references last.
        for (unit, file) in zip(units, files) {
            for lesson in unit.lessons {
                for id in lesson.items where !seenItems.contains(id) {
                    issues.append(Issue(file: file.lastPathComponent,
                                        message: "lesson \"\(lesson.id)\" refers to unknown item \"\(id)\""))
                }
            }
        }
        return Course(units: units, issues: issues)
    }
}

/// Where an item's recordings and stroke data live inside the content folder.
public struct ContentFiles: Sendable {
    public enum Recording: String, CaseIterable, Sendable {
        case normal = ""
        case slow = "-slow"
        /// The traditional spell-aloud reading of a syllable.
        case spelling = "-spell"
    }

    public let directory: URL
    public init(directory: URL) { self.directory = directory }

    public func audioURL(for itemID: String, _ recording: Recording = .normal) -> URL {
        directory.appending(path: "audio/\(itemID)\(recording.rawValue).m4a")
    }

    public func strokesURL(for itemID: String) -> URL {
        directory.appending(path: "strokes/\(itemID).json")
    }

    public func hasAudio(for itemID: String, _ recording: Recording = .normal) -> Bool {
        FileManager.default.fileExists(atPath: audioURL(for: itemID, recording).path)
    }

    public func hasStrokes(for itemID: String) -> Bool {
        FileManager.default.fileExists(atPath: strokesURL(for: itemID).path)
    }
}
