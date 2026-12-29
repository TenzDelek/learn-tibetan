import SwiftUI

/// The Tibetan fonts the learner can choose between in Settings.
enum TibetanTypeface: String, CaseIterable, Identifiable {
    // Uchen, the printed script the course teaches.
    case jomolhari, monlam, monlamTB, monlamSans, ddcUchen, tcrcYoutso, qomolangma, qomolangmaWoodblock,
         gangjie, thonmi, amdoClassic, tibetanUchen
    // Ume, the handwritten scripts.
    case qomolangmaBetsu, qomolangmaDrutsa, qomolangmaTsumachu

    static let standard = TibetanTypeface.jomolhari
    static let printed = allCases.filter { !$0.isHandwriting }
    static let handwritten = allCases.filter(\.isHandwriting)

    var id: String { rawValue }
    var title: String { spec.title }
    var detail: String { spec.detail }
    /// The font's PostScript name.
    var fontName: String { spec.fontName }
    /// Fonts draw letters at different sizes for the same point size. This evens them out, so
    /// a screen laid out around one font fits the others.
    var scale: CGFloat { spec.scale }
    /// Fonts also hang their letters at different heights. This is how far to raise the text,
    /// as a multiple of its size, so that a letter such as ཀ sits in the middle of its line.
    var lift: CGFloat { spec.lift }

    var isHandwriting: Bool {
        switch self {
        case .qomolangmaBetsu, .qomolangmaDrutsa, .qomolangmaTsumachu: true
        default: false
        }
    }

    private struct Spec {
        let title: String, detail: String, fontName: String, scale: CGFloat, lift: CGFloat

        init(_ title: String, _ detail: String, font: String, scale: CGFloat, lift: CGFloat) {
            self.title = title
            self.detail = detail
            self.fontName = font
            self.scale = scale
            self.lift = lift
        }
    }

    private var spec: Spec {
        switch self {
        case .jomolhari:
            Spec("Jomolhari", "Classic book print", font: "Jomolhari", scale: 1.2, lift: -0.03)
        case .monlam:
            Spec("Monlam", "Common in Tibetan books", font: "MonlamUniOuChan2", scale: 1.12, lift: 0.25)
        case .monlamTB:
            Spec("Monlam TB", "Light and even", font: "MonlamTB2022-Regular", scale: 0.87, lift: -0.13)
        case .monlamSans:
            Spec("Monlam Sans", "Plain strokes of one weight", font: "MonlamUniSansSerif", scale: 1, lift: 0.15)
        case .ddcUchen:
            Spec("DDC Uchen", "Wide and open", font: "DDC_Uchen", scale: 1, lift: -0.06)
        case .tcrcYoutso:
            Spec("TCRC Youtso", "Small letters, well spaced", font: "TCRCYoutsoUnicode", scale: 1.25, lift: -0.01)
        case .qomolangma:
            Spec("Qomolangma Sarchen", "Bold, with thick strokes", font: "Qomolangma-Uchen-Sarchen", scale: 1.05, lift: 0.03)
        case .qomolangmaWoodblock:
            Spec("Qomolangma Woodblock", "Carved-block print", font: "Qomolangma-Woodblock", scale: 0.98, lift: 0.1)
        case .gangjie:
            Spec("GangJie", "Round and even", font: "GangJie-Uchen", scale: 0.92, lift: 0.04)
        case .thonmi:
            Spec("Thönmi", "Written with a pen", font: "TnonMiviPhyagRgyunSnyeBrisDbuCan", scale: 0.97, lift: 0.07)
        case .amdoClassic:
            Spec("Amdo Classic", "Clean and upright", font: "AmdoClassic1", scale: 0.93, lift: 0.03)
        case .tibetanUchen:
            Spec("Tibetan Uchen", "Light and modern", font: "TibetanUchen-Regular", scale: 0.92, lift: -0.05)
        case .qomolangmaBetsu:
            Spec("Qomolangma Betsu", "Rounded book hand", font: "Qomolangma-Betsu", scale: 0.95, lift: -0.16)
        case .qomolangmaDrutsa:
            Spec("Qomolangma Drutsa", "Long sweeping tails", font: "Qomolangma-Drutsa", scale: 0.82, lift: -0.02)
        case .qomolangmaTsumachu:
            Spec("Qomolangma Tsumachu", "Quick everyday writing", font: "Qomolangma-Tsumachu", scale: 0.95, lift: -0.23)
        }
    }
}

/// The one place Tibetan script is drawn, so font, line height and typesetting language are
/// always set together and tall stacks are never clipped.
struct TibetanText: View {
    private let text: String
    private let size: CGFloat
    private let scalesWithDynamicType: Bool
    private let fixedTypeface: TibetanTypeface?
    @AppStorage(SettingsKey.tibetanFont) private var chosenTypeface = TibetanTypeface.standard
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    /// - Parameters:
    ///   - size: the font size at the default text size setting.
    ///   - fixed: pass `true` where the text must not grow with the system text size, such as
    ///     inside the tracing canvas, where strokes are positioned against the glyph.
    ///   - typeface: a font to use whatever the learner chose, for showing a sample of it.
    init(_ text: String, size: CGFloat = 28, fixed: Bool = false, typeface: TibetanTypeface? = nil) {
        self.text = text
        self.size = size
        self.scalesWithDynamicType = !fixed
        self.fixedTypeface = typeface
    }

    var body: some View {
        let typeface = fixedTypeface ?? chosenTypeface
        // Large display sizes grow more gently than body text, or they overflow the screen.
        let growth = size > 40 ? 1 + (scale - 1) * 0.4 : scale
        let points = scalesWithDynamicType ? size * growth : size
        let usesSystemFace = Self.hasSignWithoutLetter(text)
        Text(text)
            .font(usesSystemFace ? .system(size: points) : .custom(typeface.fontName, fixedSize: points * typeface.scale))
            // The app's rounded design, set at the root, would otherwise replace the custom font
            // with the system's Tibetan face.
            .fontDesign(nil)
            .lineHeight(.exact(points: points * Theme.tibetanLineHeight))
            .typesettingLanguage(.init(languageCode: .tibetan))
            .accessibilityLabel(text)
            .offset(y: usesSystemFace ? 0 : -points * typeface.lift)
    }

    /// Whether the text shows a vowel sign or a subjoined letter by itself, with no letter to
    /// sit on. Each font draws the dotted circle that stands in for the missing letter its own
    /// way, and some badly, so such text is left to the system's Tibetan face.
    private static func hasSignWithoutLetter(_ text: String) -> Bool {
        var previous: Unicode.Scalar?
        for scalar in text.unicodeScalars {
            let isSign = (0x0F71...0x0F84).contains(scalar.value) || (0x0F8D...0x0FBC).contains(scalar.value)
            if isSign, previous.map({ $0 == "\u{25CC}" || $0.properties.isWhitespace }) ?? true { return true }
            previous = scalar
        }
        return false
    }
}

/// English text that may contain Tibetan words. The system font falls back to its own Tibetan
/// face; setting the typesetting language gives those words the vertical room they need.
struct MixedText: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).typesettingLanguage(.init(languageCode: .tibetan))
    }
}

/// A lesson's title. Titles written wholly in Tibetan, such as a row of letters, are set in the
/// lesson typeface; titles with English in them use the system font.
struct LessonTitle: View {
    let title: String
    /// The Tibetan font size at the default text size setting.
    var tibetanSize: CGFloat = 22

    private var isAllTibetan: Bool {
        title.unicodeScalars.allSatisfy { (0x0F00...0x0FFF).contains($0.value) || $0.properties.isWhitespace }
    }

    var body: some View {
        if isAllTibetan {
            TibetanText(title, size: tibetanSize)
        } else {
            MixedText(title)
        }
    }
}
