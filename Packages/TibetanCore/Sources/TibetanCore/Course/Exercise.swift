import Foundation

/// One question put to the learner.
public struct Exercise: Identifiable, Hashable, Sendable {
    public enum Kind: String, Sendable, CaseIterable {
        /// Hear the recording, pick the Tibetan.
        case listenPick
        /// See the Tibetan, pick how it sounds.
        case readPick
        /// See how it sounds, pick the Tibetan.
        case recallScript
        /// See the Tibetan, pick the meaning.
        case meaningPick
        /// See the meaning, pick the Tibetan.
        case recallFromMeaning
        /// Put the syllable together from its letters.
        case build
        /// Tap the root letter of the syllable.
        case tapRoot
        /// Trace the letter.
        case trace
    }

    public let id: Int
    public let kind: Kind
    public let item: Item
    /// Choices for the pick kinds, the right one included.
    public let options: [Item]
    /// The breakdown, for `build` and `tapRoot`.
    public let syllable: Syllable?
    /// Letters offered for `build`, shuffled, with a couple that do not belong.
    public let tiles: [String]

    public init(id: Int, kind: Kind, item: Item, options: [Item], syllable: Syllable?, tiles: [String]) {
        self.id = id
        self.kind = kind
        self.item = item
        self.options = options
        self.syllable = syllable
        self.tiles = tiles
    }
}

public enum SessionStep: Identifiable, Hashable, Sendable {
    /// Introduces an item before it is asked about.
    case learn(Item)
    case exercise(Exercise)

    public var id: String {
        switch self {
        case .learn(let item): "learn-\(item.id)"
        case .exercise(let exercise): "exercise-\(exercise.id)"
        }
    }

    public var item: Item {
        switch self {
        case .learn(let item): item
        case .exercise(let exercise): exercise.item
        }
    }
}

/// Turns course items into questions. Nothing here is authored by hand: the same content
/// produces lessons and reviews.
public struct ExerciseGenerator: Sendable {
    public let course: Course
    /// Items that have a recording. Listening questions are only asked for these.
    public let itemsWithAudio: Set<String>
    private var nextID = 0

    public init(course: Course, itemsWithAudio: Set<String>) {
        self.course = course
        self.itemsWithAudio = itemsWithAudio
    }

    /// A lesson: each item is introduced, practised straight away, then asked again in a
    /// different way at the end.
    public mutating func lessonSession(
        for lesson: Lesson, using rng: inout some RandomNumberGenerator
    ) -> [SessionStep] {
        let items = course.items(in: lesson)
        var steps: [SessionStep] = []
        var firstKinds: [String: Exercise.Kind] = [:]

        var start = 0
        while start < items.count {
            let chunk = items[start..<min(start + 2, items.count)]
            for item in chunk {
                steps.append(.learn(item))
                if item.kind == .letter, let trace = exercise(.trace, for: item, pool: items, using: &rng) {
                    steps.append(.exercise(trace))
                }
            }
            for item in chunk {
                if let first = exercise(for: item, pool: items, avoiding: [.trace], using: &rng) {
                    firstKinds[item.id] = first.kind
                    steps.append(.exercise(first))
                }
            }
            start += 2
        }

        var finalRound: [SessionStep] = []
        for item in items {
            let avoid: Set<Exercise.Kind> = [.trace, firstKinds[item.id]].reduce(into: []) { set, kind in
                if let kind { set.insert(kind) }
            }
            if let second = exercise(for: item, pool: items, avoiding: avoid, using: &rng)
                ?? exercise(for: item, pool: items, avoiding: [.trace], using: &rng) {
                finalRound.append(.exercise(second))
            }
        }
        finalRound.shuffle(using: &rng)
        return steps + finalRound
    }

    /// One question for a review, of a randomly chosen kind that suits the item.
    public mutating func reviewExercise(
        for item: Item, using rng: inout some RandomNumberGenerator
    ) -> Exercise? {
        let pool = course.unit(containing: item)?.items ?? []
        return exercise(for: item, pool: pool, avoiding: [.trace], using: &rng)
    }

    // MARK: - Building questions

    /// The kinds of question that make sense for an item, given what content exists for it.
    public func kinds(for item: Item) -> [Exercise.Kind] {
        var kinds: [Exercise.Kind] = []
        let hasAudio = itemsWithAudio.contains(item.id)
        if hasAudio { kinds.append(.listenPick) }
        switch item.kind {
        case .letter, .vowel:
            kinds += [.readPick, .recallScript]
            if item.kind == .letter { kinds.append(.trace) }
        case .syllable, .word:
            if item.meaning != nil { kinds += [.meaningPick, .recallFromMeaning] }
            kinds += [.readPick]
            if let syllable = item.syllable, syllable.parts.count >= 2 {
                kinds.append(.build)
                if syllable.parts.filter({ $0.role != .vowel && $0.role != .particle }).count >= 2 {
                    kinds.append(.tapRoot)
                }
            }
        case .phrase:
            kinds += [.meaningPick, .recallFromMeaning]
        }
        return kinds
    }

    private mutating func exercise(
        for item: Item, pool: [Item], avoiding: Set<Exercise.Kind>,
        using rng: inout some RandomNumberGenerator
    ) -> Exercise? {
        for kind in kinds(for: item).filter({ !avoiding.contains($0) }).shuffled(using: &rng) {
            if let exercise = exercise(kind, for: item, pool: pool, using: &rng) { return exercise }
        }
        return nil
    }

    private mutating func exercise(
        _ kind: Exercise.Kind, for item: Item, pool: [Item],
        using rng: inout some RandomNumberGenerator
    ) -> Exercise? {
        var options: [Item] = []
        var syllable: Syllable?
        var tiles: [String] = []

        switch kind {
        case .listenPick, .recallScript:
            // Letters that sound alike must not sit side by side as choices.
            options = choices(for: item, pool: pool, using: &rng,
                              prompt: { $0.phonetic.lowercased() }, answer: { $0.tibetan })
        case .recallFromMeaning:
            options = choices(for: item, pool: pool, using: &rng,
                              prompt: { $0.meaning?.lowercased() }, answer: { $0.tibetan })
        case .readPick:
            options = choices(for: item, pool: pool, using: &rng,
                              prompt: { $0.tibetan }, answer: { $0.phonetic.lowercased() })
        case .meaningPick:
            options = choices(for: item, pool: pool, using: &rng,
                              prompt: { $0.tibetan }, answer: { $0.meaning?.lowercased() })
        case .build:
            guard let parsed = item.syllable else { return nil }
            syllable = parsed
            let letters = parsed.parts.map(\.letter)
            let extras = TibetanScript.consonants.filter { !letters.contains($0) }.shuffled(using: &rng).prefix(2)
            tiles = (letters + extras).shuffled(using: &rng)
        case .tapRoot:
            guard let parsed = item.syllable else { return nil }
            syllable = parsed
        case .trace:
            break
        }

        let needsOptions: Set<Exercise.Kind> = [.listenPick, .readPick, .recallScript, .meaningPick, .recallFromMeaning]
        if needsOptions.contains(kind), options.count < 2 { return nil }

        nextID += 1
        return Exercise(id: nextID, kind: kind, item: item, options: options, syllable: syllable, tiles: tiles)
    }

    /// Up to four choices, drawn first from the lesson or unit the item belongs to, then from
    /// the rest of the course. No two choices show the same answer, and no wrong choice would
    /// also fit the prompt, so there is always exactly one right answer.
    private func choices(
        for item: Item, pool: [Item], using rng: inout some RandomNumberGenerator,
        prompt: (Item) -> String?, answer: (Item) -> String?
    ) -> [Item] {
        guard let correct = answer(item), let question = prompt(item) else { return [] }
        let group = Self.group(of: item)
        var seen: Set<String> = [correct]
        var picked: [Item] = []

        func take(from candidates: [Item]) {
            for candidate in candidates where picked.count < 3 {
                guard candidate.id != item.id, Self.group(of: candidate) == group,
                      let text = answer(candidate), !seen.contains(text),
                      prompt(candidate) != question else { continue }
                seen.insert(text)
                picked.append(candidate)
            }
        }
        take(from: pool.shuffled(using: &rng))
        if picked.count < 3 { take(from: (course.unit(containing: item)?.items ?? []).shuffled(using: &rng)) }
        if picked.count < 3 { take(from: course.allItems.shuffled(using: &rng)) }
        return (picked + [item]).shuffled(using: &rng)
    }

    /// Items are only offered as wrong answers alongside items of a similar size.
    private static func group(of item: Item) -> Int {
        switch item.kind {
        case .letter: 0
        case .vowel: 1
        case .syllable, .word: 2
        case .phrase: 3
        }
    }
}
