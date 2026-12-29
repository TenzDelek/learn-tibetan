import TibetanCore
import SwiftUI

enum Theme {
    /// Deep red, used sparingly: the root letter, primary buttons, progress.
    static let accent = Color(red: 0.62, green: 0.13, blue: 0.18)
    static let correct = Color.green
    static let wrong = Color.orange

    static let tibetanFont = "NotoSerifTibetan-Regular"
    /// Line height as a multiple of the font size. The font's own value (2.8) leaves room for
    /// the tallest Sanskrit stacks; native Tibetan syllables fit comfortably in less.
    static let tibetanLineHeight: CGFloat = 1.75

    static let cornerRadius: CGFloat = 16
}

extension Syllable.Role {
    var color: Color {
        switch self {
        case .prefix: .purple
        case .superscript: .orange
        case .root: Theme.accent
        case .subscripted: .teal
        case .vowel: .blue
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

/// The large filled button at the bottom of lesson screens.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(.white)
            .background(isEnabled ? Theme.accent : Color.gray.opacity(0.4),
                        in: .rect(cornerRadius: Theme.cornerRadius))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}
