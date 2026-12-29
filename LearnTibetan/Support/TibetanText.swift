import SwiftUI

/// The one place Tibetan script is drawn, so font, line height and typesetting language are
/// always set together and tall stacks are never clipped.
struct TibetanText: View {
    private let text: String
    private let size: CGFloat
    private let scalesWithDynamicType: Bool
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    /// - Parameters:
    ///   - size: the font size at the default text size setting.
    ///   - fixed: pass `true` where the text must not grow with the system text size, such as
    ///     inside the tracing canvas, where strokes are positioned against the glyph.
    init(_ text: String, size: CGFloat = 28, fixed: Bool = false) {
        self.text = text
        self.size = size
        self.scalesWithDynamicType = !fixed
    }

    var body: some View {
        // Large display sizes grow more gently than body text, or they overflow the screen.
        let growth = size > 40 ? 1 + (scale - 1) * 0.4 : scale
        let points = scalesWithDynamicType ? size * growth : size
        Text(text)
            .font(.custom(Theme.tibetanFont, fixedSize: points))
            .lineHeight(.exact(points: points * Theme.tibetanLineHeight))
            .typesettingLanguage(.init(languageCode: .tibetan))
            .accessibilityLabel(text)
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
