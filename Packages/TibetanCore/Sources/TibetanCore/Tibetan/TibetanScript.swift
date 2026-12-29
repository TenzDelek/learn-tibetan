import Foundation

/// Facts about the Tibetan script that the rest of the app relies on.
public enum TibetanScript {
    /// The 30 consonants in traditional order.
    public static let consonants: [String] = "ཀཁགངཅཆཇཉཏཐདནཔཕབམཙཚཛཝཞཟའཡརལཤསཧཨ".map(String.init)

    /// The five letters that can be written before a root letter.
    public static let prefixes: Set<String> = ["ག", "ད", "བ", "མ", "འ"]
    /// The three letters that can be stacked on top of a root letter.
    public static let superscripts: Set<String> = ["ར", "ལ", "ས"]
    /// The four letters that can hang below a root letter (ya-ta, ra-ta, la-ta, wa-zur).
    public static let subscripts: Set<String> = ["ཡ", "ར", "ལ", "ཝ"]
    /// The ten letters that can follow a root letter.
    public static let suffixes: Set<String> = ["ག", "ང", "ད", "ན", "བ", "མ", "འ", "ར", "ལ", "ས"]

    /// The four written vowel signs: gigu, zhabkyu, drengbu, naro.
    public static let vowelSigns: [String] = ["\u{0F72}", "\u{0F74}", "\u{0F7A}", "\u{0F7C}"]

    public static let tsheg = "\u{0F0B}"
    public static let shad = "\u{0F0D}"

    /// Which root letters each prefix may stand before, for syllables with no vowel sign or stack.
    static let prefixAllows: [String: Set<String>] = [
        "ག": ["ཅ", "ཉ", "ཏ", "ད", "ན", "ཙ", "ཞ", "ཟ", "ཡ", "ཤ", "ས"],
        "ད": ["ཀ", "ག", "ང", "པ", "བ", "མ"],
        "བ": ["ཀ", "ག", "ཅ", "ཏ", "ད", "ཙ", "ཞ", "ཟ", "ཤ", "ས"],
        "མ": ["ཁ", "ག", "ང", "ཆ", "ཇ", "ཉ", "ཐ", "ད", "ན", "ཚ", "ཛ"],
        "འ": ["ཁ", "ག", "ཆ", "ཇ", "ཐ", "ད", "ཕ", "བ", "ཚ", "ཛ"],
    ]

    /// Three bare letters ending in ས can be read two ways (prefix + root + suffix, or
    /// root + suffix + second suffix). These follow the EWTS convention; the value is the
    /// position of the root letter. Anything not listed is read as prefix + root + suffix.
    static let ambiguousRootIndex: [String: Int] = [
        "དགས": 1, "དམས": 1, "འགས": 1, "དབས": 1,
        "མངས": 0, "བགས": 0, "དངས": 0,
    ]

    /// Canonical form used everywhere in the app. Content is normalised once when it is loaded,
    /// so two spellings that look identical always compare equal, including as dictionary keys.
    public static func normalize(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines).precomposedStringWithCanonicalMapping
    }

    /// What to draw for one letter on its own. A bare vowel sign has nothing to sit on, so it
    /// is shown on a dotted circle, the usual placeholder for a missing base letter.
    public static func standalone(_ letter: String) -> String {
        vowelSigns.contains(letter) ? "\u{25CC}" + letter : letter
    }

    /// Splits running text into syllables at the tsheg, shad and spaces.
    public static func syllables(in text: String) -> [String] {
        let separators: Set<Unicode.Scalar> = [
            "\u{0F0B}", "\u{0F0C}", "\u{0F0D}", "\u{0F0E}", "\u{0F14}", " ", "\u{00A0}", "\n",
        ]
        var result: [String] = []
        var current = String.UnicodeScalarView()
        for scalar in normalize(text).unicodeScalars {
            if separators.contains(scalar) {
                if !current.isEmpty { result.append(String(current)) }
                current = String.UnicodeScalarView()
            } else {
                current.append(scalar)
            }
        }
        if !current.isEmpty { result.append(String(current)) }
        return result
    }

    /// True when the string contains at least one Tibetan letter.
    public static func containsTibetan(_ text: String) -> Bool {
        text.unicodeScalars.contains { (0x0F40...0x0FBC).contains($0.value) }
    }
}
