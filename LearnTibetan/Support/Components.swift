import SwiftUI

// MARK: - Buttons

/// Shrinks a control slightly while a finger is on it and springs it back on release. Every
/// tappable card and tile uses this, so the whole app answers a touch the same way.
struct PressableStyle: ButtonStyle {
    var scale: CGFloat = 0.96

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .animation(configuration.isPressed ? Motion.pressDown : Motion.pressUp, value: configuration.isPressed)
    }
}

/// The large gradient button at the bottom of a screen or tray.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(isEnabled ? Color.white : Color(.tertiaryLabel))
            .background {
                Capsule().fill(Color(.systemFill))
                Capsule().fill(Theme.buttonGradient).opacity(isEnabled ? 1 : 0)
            }
            .contentShape(.capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(configuration.isPressed ? Motion.pressDown : Motion.pressUp, value: configuration.isPressed)
            .animation(Motion.quick, value: isEnabled)
    }
}

/// A quieter button in a tinted fill: the second choice in a tray, or a small action.
struct SoftButtonStyle: ButtonStyle {
    var tint: Color = Theme.accent
    /// `true` fills the width like the primary button; `false` hugs its label.
    var wide = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(wide ? .headline : .subheadline.weight(.semibold))
            .frame(maxWidth: wide ? .infinity : nil, minHeight: wide ? 56 : 44)
            .padding(.horizontal, wide ? 0 : 16)
            .foregroundStyle(tint)
            .background(tint.opacity(0.12), in: .capsule)
            .contentShape(.capsule)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(configuration.isPressed ? Motion.pressDown : Motion.pressUp, value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SoftButtonStyle {
    static var soft: SoftButtonStyle { SoftButtonStyle() }
    /// A small tinted capsule that hugs its label.
    static var pill: SoftButtonStyle { SoftButtonStyle(wide: false) }
    static func soft(tint: Color) -> SoftButtonStyle { SoftButtonStyle(tint: tint) }
}

extension ButtonStyle where Self == PressableStyle {
    static var pressable: PressableStyle { PressableStyle() }
}

/// Button text that rolls from one wording to the next instead of cutting, so "Check" turning
/// into "Continue" reads as one button changing its mind.
struct MorphingLabel: View {
    let title: String
    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .contentTransition(.numericText())
            .animation(Motion.quick, value: title)
    }
}

/// The small round grey button in the corner of a tray or a session: close, or go back.
struct CircleIconButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.secondary)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 36, height: 36)
                .background(Color(.tertiarySystemFill), in: .circle)
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .buttonStyle(PressableStyle(scale: 0.88))
        .accessibilityLabel(label)
    }
}

// MARK: - Stickers

/// One of the hand-drawn illustrations. The artwork and the specs it is built from live in
/// `design/stickers`.
struct Sticker: View {
    enum Kind: String {
        case flame, yak, flashcards, star, sprout, heart
        case snowMountain = "snow-mountain"
        case openBook = "open-book"
        case prayerFlags = "prayer-flags"
    }

    let kind: Kind
    var size: CGFloat

    init(_ kind: Kind, size: CGFloat) {
        self.kind = kind
        self.size = size
    }

    var body: some View {
        Image("sticker-\(kind.rawValue)")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

// MARK: - Surfaces

extension View {
    /// The soft grey rounded surface most content sits on.
    func card(padding: CGFloat = 18, radius: CGFloat = Theme.cornerRadius) -> some View {
        self.padding(padding)
            .background(Theme.card, in: .rect(cornerRadius: radius))
    }

    /// Brand tint and rounded type. Applied at the root, and again inside sheets, which do not
    /// always inherit them.
    func brandStyle() -> some View {
        tint(Theme.accent).fontDesign(.rounded)
    }
}

extension View {
    /// For a scrolling screen with no navigation bar: keeps scrolled content from running
    /// under the clock.
    func statusBarFade() -> some View {
        overlay(alignment: .top) {
            LinearGradient(
                stops: [.init(color: Theme.background, location: 0.85), .init(color: Theme.background.opacity(0), location: 1)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
            .frame(height: 8)
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Grouped rows

/// A headed block on a screen made of sections, such as Settings, with an optional note under it.
struct TitledSection<Content: View>: View {
    private let title: String
    private let footer: String?
    private let content: Content

    init(_ title: String, footer: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.footer = footer
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).padding(.leading, 4)
            content
            if let footer {
                Text(footer).font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 4)
            }
        }
    }
}

/// Rows that belong together, on one card. Put a `RowDivider` between them.
struct RowGroup<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .background(Theme.card, in: .rect(cornerRadius: Theme.tileRadius + 4))
    }
}

/// A hairline between two rows of a `RowGroup`, starting where the row's text starts.
struct RowDivider: View {
    var body: some View {
        Divider().padding(.leading, 44)
    }
}

/// The small tinted circle at the start of a row.
struct RowIcon: View {
    let systemImage: String
    init(_ systemImage: String) { self.systemImage = systemImage }

    var body: some View {
        Image(systemName: systemImage)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: 32, height: 32)
            .background(Theme.softAccent, in: .circle)
    }
}

/// A capsule that fills with the brand gradient.
struct ProgressTrack: View {
    /// 0 to 1.
    let value: Double
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color(.systemFill))
                Capsule().fill(Theme.buttonGradient)
                    .frame(width: value <= 0 ? 0 : max(height, proxy.size.width * min(value, 1)))
            }
        }
        .frame(height: height)
        .animation(Motion.move, value: value)
        .accessibilityElement()
        .accessibilityLabel("Progress")
        .accessibilityValue(value.formatted(.percent.precision(.fractionLength(0))))
    }
}

// MARK: - Motion

private struct SlideFade: ViewModifier {
    let x: CGFloat
    let visible: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .offset(x: reduceMotion ? 0 : x)
            .blur(radius: visible || reduceMotion ? 0 : 6)
            .opacity(visible ? 1 : 0)
    }
}

extension AnyTransition {
    /// Moving forward through a flow: the new step arrives from the right as the old one leaves
    /// to the left. With Reduce Motion on, the two simply cross-fade.
    static var stepForward: AnyTransition {
        .asymmetric(
            insertion: .modifier(active: SlideFade(x: 56, visible: false), identity: SlideFade(x: 0, visible: true)),
            removal: .modifier(active: SlideFade(x: -56, visible: false), identity: SlideFade(x: 0, visible: true)))
    }

    /// Something appearing in place: it grows a little out of a blur.
    static var bloom: AnyTransition {
        .scale(scale: 0.94).combined(with: .opacity)
    }
}

private struct Entrance: ViewModifier {
    let index: Int
    let shown: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 14)
            .blur(radius: shown || reduceMotion ? 0 : 4)
            .animation(Motion.step.delay(Double(index) * 0.05), value: shown)
    }
}

extension View {
    /// Brings a view in when `shown` turns true, a moment after the views with a lower index,
    /// so a screen assembles itself from the top down.
    func entrance(_ index: Int, shown: Bool) -> some View {
        modifier(Entrance(index: index, shown: shown))
    }

    /// A short side-to-side shake, played each time `trigger` changes. Says "no" without a word.
    func shake<Trigger: Equatable & Sendable>(trigger: Trigger) -> some View {
        modifier(Shake(trigger: trigger))
    }

    /// A single swell and settle, played each time `trigger` changes.
    func pulse<Trigger: Equatable & Sendable>(trigger: Trigger, to scale: CGFloat = 1.06) -> some View {
        modifier(Pulse(trigger: trigger, scale: scale))
    }
}

private struct Shake<Trigger: Equatable & Sendable>: ViewModifier {
    let trigger: Trigger

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: CGFloat.zero, trigger: trigger) { view, x in
            view.offset(x: x)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(9, duration: 0.07)
                CubicKeyframe(-8, duration: 0.08)
                CubicKeyframe(6, duration: 0.08)
                CubicKeyframe(-3, duration: 0.08)
                CubicKeyframe(0, duration: 0.08)
            }
        }
    }
}

private struct Pulse<Trigger: Equatable & Sendable>: ViewModifier {
    let trigger: Trigger
    let scale: CGFloat

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: CGFloat(1), trigger: trigger) { view, value in
            view.scaleEffect(value)
        } keyframes: { _ in
            KeyframeTrack {
                CubicKeyframe(scale, duration: 0.12)
                SpringKeyframe(1, duration: 0.4, spring: .bouncy)
            }
        }
    }
}

/// Bobs a view gently up and down for as long as it is on screen. For hero artwork only.
struct Floating: ViewModifier {
    var distance: CGFloat = 5
    var duration: Double = 2.6
    @State private var up = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .offset(y: up ? -distance : distance)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) { up = true }
            }
    }
}

// MARK: - Trays

/// A sheet that is exactly as tall as what it holds, and changes height as its content does.
///
/// A tray holds one thing: a short explanation, or one decision. Start it with a `TrayHeader`.
/// When a tray has steps, give each step a different height so the change is plain to see.
struct Tray<Content: View>: View {
    @ViewBuilder var content: Content
    @State private var height: CGFloat = 0

    var body: some View {
        ScrollView {
            content
                .padding(.horizontal, 24)
                .padding(.top, 22)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents(height > 0 ? [.height(height)] : [.medium])
        .presentationDragIndicator(.hidden)
        // Opaque, so nothing behind the tray competes with the one thing it is showing.
        .presentationBackground(Theme.background)
        .brandStyle()
    }
}

/// The top of every tray: what it is, and one round button. On the first step the button
/// closes the tray; on later steps it goes back.
struct TrayHeader: View {
    let title: String
    var canGoBack = false
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.title3.bold())
                .contentTransition(.numericText())
                .frame(maxWidth: .infinity, alignment: .leading)
            CircleIconButton(systemImage: canGoBack ? "chevron.left" : "xmark",
                             label: canGoBack ? "Back" : "Close", action: action)
        }
        .padding(.trailing, -4)
        .animation(Motion.quick, value: title)
    }
}
