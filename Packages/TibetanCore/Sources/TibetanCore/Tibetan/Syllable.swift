import Foundation

/// One Tibetan syllable taken apart into the pieces a learner is taught to see.
///
/// Letters are stored in their full (non-stacked) form, so the root of སྒྲུ is "ག", not the
/// subjoined code point. The vowel is stored as the bare sign.
public struct Syllable: Hashable, Sendable {
    public enum Role: String, Sendable, CaseIterable, Codable {
        case prefix, superscript, root, subscripted, vowel, suffix, secondSuffix, particle
    }

    public struct Part: Hashable, Sendable, Identifiable {
        public let index: Int
        public let role: Role
        public let letter: String
        public var id: Int { index }

        /// What to draw for this part on its own.
        public var display: String { TibetanScript.standalone(letter) }
    }

    public let text: String
    public let prefix: String?
    public let superscript: String?
    public let root: String
    public let subscripts: [String]
    public let vowel: String?
    public let suffix: String?
    public let secondSuffix: String?
    /// An attached འི, འོ or འུ.
    public let particle: String?

    /// The pieces in the order they are written and spelled aloud.
    public var parts: [Part] {
        var letters: [(Role, String)] = []
        if let prefix { letters.append((.prefix, prefix)) }
        if let superscript { letters.append((.superscript, superscript)) }
        letters.append((.root, root))
        for sub in subscripts { letters.append((.subscripted, sub)) }
        if let vowel { letters.append((.vowel, vowel)) }
        if let suffix { letters.append((.suffix, suffix)) }
        if let secondSuffix { letters.append((.secondSuffix, secondSuffix)) }
        if let particle { letters.append((.particle, particle)) }
        return letters.enumerated().map { Part(index: $0.offset, role: $0.element.0, letter: $0.element.1) }
    }

    /// The root letter together with everything stacked on it: superscript, subscripts and vowel.
    public var rootStack: String {
        Syllable.compose(prefix: nil, superscript: superscript, root: root, subscripts: subscripts,
                         vowel: vowel, suffix: nil, secondSuffix: nil, particle: nil)
    }

    /// Builds the written syllable from its pieces.
    public static func compose(
        prefix: String?, superscript: String?, root: String, subscripts: [String],
        vowel: String?, suffix: String?, secondSuffix: String?, particle: String?
    ) -> String {
        var scalars = String.UnicodeScalarView()
        func append(_ letter: String?, subjoined: Bool = false) {
            guard let letter else { return }
            for scalar in letter.unicodeScalars {
                if subjoined, (0x0F40...0x0F6C).contains(scalar.value),
                   let joined = Unicode.Scalar(scalar.value + 0x50) {
                    scalars.append(joined)
                } else {
                    scalars.append(scalar)
                }
            }
        }
        append(prefix)
        append(superscript)
        append(root, subjoined: superscript != nil)
        for sub in subscripts { append(sub, subjoined: true) }
        append(vowel)
        append(suffix)
        append(secondSuffix)
        append(particle)
        return String(scalars)
    }
}

public enum SyllableParser {
    /// Takes one syllable apart. Returns `nil` for anything that does not follow native Tibetan
    /// spelling (Sanskrit stacks, mantras, numerals), so callers can simply show no breakdown.
    public static func parse(_ raw: String) -> Syllable? {
        let text = TibetanScript.syllables(in: raw)
        guard text.count == 1, let syllableText = text.first else { return nil }
        guard var units = units(of: syllableText), !units.isEmpty else { return nil }

        // An attached འི / འོ / འུ is not part of the syllable's own spelling.
        var particle: String?
        if units.count >= 2, let last = units.last,
           last.head == "འ", last.subjoined.isEmpty, last.vowels.count == 1,
           ["\u{0F72}", "\u{0F7C}", "\u{0F74}"].contains(last.vowels[0]) {
            particle = "འ" + last.vowels[0]
            units.removeLast()
        }

        guard let rootIndex = rootIndex(in: units) else { return nil }
        let before = units[..<rootIndex]
        let after = Array(units[(rootIndex + 1)...])
        guard before.count <= 1, after.count <= 2 else { return nil }
        guard after.allSatisfy(\.isBare) else { return nil }

        let prefix = before.first?.head
        if let prefix, !TibetanScript.prefixes.contains(prefix) { return nil }

        let suffix = after.first?.head
        if let suffix, !TibetanScript.suffixes.contains(suffix) { return nil }

        let secondSuffix = after.count == 2 ? after[1].head : nil
        if let secondSuffix, let suffix, !isSecondSuffix(secondSuffix, after: suffix) { return nil }

        // Take the root stack apart.
        let stack = units[rootIndex]
        guard stack.vowels.count <= 1 else { return nil }
        var superscript: String?
        var root = stack.head
        var subscripts = stack.subjoined
        if let first = stack.subjoined.first,
           TibetanScript.superscripts.contains(stack.head),
           !TibetanScript.subscripts.contains(first) {
            superscript = stack.head
            root = first
            subscripts = Array(stack.subjoined.dropFirst())
        }
        guard subscripts.allSatisfy(TibetanScript.subscripts.contains) else { return nil }

        return Syllable(
            text: syllableText, prefix: prefix, superscript: superscript, root: root,
            subscripts: subscripts, vowel: stack.vowels.first, suffix: suffix,
            secondSuffix: secondSuffix, particle: particle
        )
    }

    // MARK: - Internals

    /// One written column: a letter with whatever is stacked under it and any vowel sign.
    private struct Unit {
        var head: String
        var subjoined: [String] = []
        var vowels: [String] = []
        var isBare: Bool { subjoined.isEmpty && vowels.isEmpty }
    }

    private static func units(of text: String) -> [Unit]? {
        var units: [Unit] = []
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x0F40...0x0F6C:
                units.append(Unit(head: String(scalar)))
            case 0x0F90...0x0FBC:
                guard !units.isEmpty, let base = baseLetter(forSubjoined: scalar) else { return nil }
                units[units.count - 1].subjoined.append(base)
            case 0x0F72, 0x0F74, 0x0F7A, 0x0F7C:
                guard !units.isEmpty else { return nil }
                units[units.count - 1].vowels.append(String(scalar))
            default:
                return nil
            }
        }
        return units
    }

    private static func baseLetter(forSubjoined scalar: Unicode.Scalar) -> String? {
        let value: UInt32 = switch scalar.value {
        case 0x0FBA: 0x0F5D  // fixed-form wa
        case 0x0FBB: 0x0F61  // fixed-form ya
        case 0x0FBC: 0x0F62  // fixed-form ra
        default: scalar.value - 0x50
        }
        return Unicode.Scalar(value).map { String($0) }
    }

    private static func isSecondSuffix(_ letter: String, after suffix: String) -> Bool {
        switch letter {
        case "ས": ["ག", "ང", "བ", "མ"].contains(suffix)
        case "ད": ["ན", "ར", "ལ"].contains(suffix)  // the old "da-drag"
        default: false
        }
    }

    private static func rootIndex(in units: [Unit]) -> Int? {
        // A stack or a vowel sign can only ever sit on the root letter.
        let marked = units.indices.filter { !units[$0].isBare }
        if marked.count > 1 { return nil }
        if let index = marked.first { return index <= 1 ? index : nil }

        // Bare letters only: the position has to be worked out from the spelling rules.
        let letters = units.map(\.head)
        switch letters.count {
        case 1, 2:
            return 0
        case 3:
            let asPrefix = TibetanScript.prefixAllows[letters[0]]?.contains(letters[1]) == true
                && TibetanScript.suffixes.contains(letters[2])
            let asSecondSuffix = TibetanScript.suffixes.contains(letters[1])
                && isSecondSuffix(letters[2], after: letters[1])
            switch (asPrefix, asSecondSuffix) {
            case (true, true): return TibetanScript.ambiguousRootIndex[letters.joined()] ?? 1
            case (true, false): return 1
            case (false, true): return 0
            case (false, false): return nil
            }
        case 4:
            return 1
        default:
            return nil
        }
    }
}
