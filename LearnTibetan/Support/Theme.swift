import TibetanCore
import SwiftUI

enum Theme {
    // MARK: Brand

    /// The darkest brand blue: the start of the gradient.
    static let deep = Color(red: 0.09, green: 0.22, blue: 0.62)
    /// The brand blue, for tinted text, icons and outlines. Lighter in dark mode so it stays
    /// readable on black.
    static let accent = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.42, green: 0.66, blue: 1, alpha: 1)
            : UIColor(red: 0.15, green: 0.39, blue: 0.95, alpha: 1)
    })
    /// The middle of the gradient. Unlike `accent` it does not change with the colour scheme.
    static let blue = Color(red: 0.18, green: 0.42, blue: 1)
    /// The lightest brand blue: the end of the gradient.
    static let sky = Color(red: 0.55, green: 0.8, blue: 1)

    /// Dark to light, top-left to bottom-right. White text is readable over the first two
    /// thirds; keep it away from the light corner.
    static let gradient = LinearGradient(colors: [deep, blue, sky],
                                         startPoint: .topLeading, endPoint: .bottomTrailing)
    /// A shorter run of the same gradient that stays dark enough for white text edge to edge.
    static let buttonGradient = LinearGradient(colors: [deep, blue, Color(red: 0.3, green: 0.56, blue: 1)],
                                               startPoint: .leading, endPoint: .trailing)

    // MARK: Surfaces

    static let background = Color(.systemBackground)
    /// The soft grey that cards, tiles and trays sit on.
    static let card = Color(.secondarySystemBackground)
    /// A fill for controls that sit on a card.
    static let raised = Color(.tertiarySystemBackground)
    static let softAccent = accent.opacity(0.12)

    /// Right and "not quite". Deeper than the system green and orange in light mode, so they
    /// can be used for text as well as fills.
    static let correct = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.25, green: 0.82, blue: 0.48, alpha: 1)
            : UIColor(red: 0.09, green: 0.6, blue: 0.33, alpha: 1)
    })
    static let wrong = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1, green: 0.62, blue: 0.04, alpha: 1)
            : UIColor(red: 0.85, green: 0.44, blue: 0.02, alpha: 1)
    })

    // MARK: Shape

    static let cornerRadius: CGFloat = 28
    static let tileRadius: CGFloat = 20

    // MARK: Type

    static let tibetanFont = "NotoSerifTibetan-Regular"
    /// Line height as a multiple of the font size. The font's own value (2.8) leaves room for
    /// the tallest Sanskrit stacks; native Tibetan syllables fit comfortably in less.
    static let tibetanLineHeight: CGFloat = 1.75
}

/// The app's few springs. Everything that moves uses one of these, so the app has one feel.
enum Motion {
    /// A finger going down on a button: fast, no overshoot.
    static let pressDown = Animation.easeOut(duration: 0.12)
    /// The button coming back up: a small bounce.
    static let pressUp = Animation.spring(duration: 0.4, bounce: 0.35)
    /// Something changing size or place on screen.
    static let move = Animation.spring(duration: 0.45, bounce: 0.14)
    /// A quick state change: a selection, a tile moving into a row.
    static let quick = Animation.spring(duration: 0.3, bounce: 0.18)
    /// A step sliding in.
    static let step = Animation.spring(duration: 0.5, bounce: 0.1)
    /// Reserved for rare moments: a finished lesson, a first launch.
    static let pop = Animation.spring(duration: 0.6, bounce: 0.45)
}

extension Syllable.Role {
    var color: Color {
        switch self {
        case .prefix: .purple
        case .superscript: .orange
        case .root: Theme.accent
        case .subscripted: .teal
        case .vowel: .pink
        case .suffix: .green
        case .secondSuffix: .brown
        case .particle: .gray
        }
    }

    var name: String {
        switch self {
        case .prefix: "Prefix"
        case .superscript: "Letter on top"
        case .root: "Root letter"
        case .subscripted: "Letter underneath"
        case .vowel: "Vowel"
        case .suffix: "Suffix"
        case .secondSuffix: "Second suffix"
        case .particle: "Attached particle"
        }
    }

    var tibetanName: String {
        switch self {
        case .prefix: "སྔོན་འཇུག"
        case .superscript: "མགོ་ཅན"
        case .root: "མིང་གཞི"
        case .subscripted: "འདོགས་ཅན"
        case .vowel: "དབྱངས"
        case .suffix: "རྗེས་འཇུག"
        case .secondSuffix: "ཡང་འཇུག"
        case .particle: "ཕྲད"
        }
    }
}
