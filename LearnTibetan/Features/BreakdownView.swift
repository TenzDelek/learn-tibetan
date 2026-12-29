import TibetanCore
import SwiftUI

/// Lays a syllable out the way it is written: prefix, then the root with whatever is stacked
/// above and below it, then the suffixes. Each part has its own colour and a text label, so
/// colour is never the only cue.
struct SyllableDiagram: View {
    let syllable: Syllable
    var letterSize: CGFloat = 34

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            if let prefix = syllable.prefix { cell(prefix, .prefix) }
            VStack(spacing: 6) {
                if let vowel = syllable.vowel, vowel != "\u{0F74}" { cell(TibetanScript.standalone(vowel), .vowel) }
                if let superscript = syllable.superscript { cell(superscript, .superscript) }
                cell(syllable.root, .root)
                ForEach(Array(syllable.subscripts.enumerated()), id: \.offset) { cell($0.element, .subscripted) }
                if let vowel = syllable.vowel, vowel == "\u{0F74}" { cell(TibetanScript.standalone(vowel), .vowel) }
            }
            if let suffix = syllable.suffix { cell(suffix, .suffix) }
            if let secondSuffix = syllable.secondSuffix { cell(secondSuffix, .secondSuffix) }
            if let particle = syllable.particle { cell(particle, .particle) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(syllable.parts.map { "\($0.role.name): \($0.letter)" }.joined(separator: ", "))
    }

    private func cell(_ letter: String, _ role: Syllable.Role) -> some View {
        TibetanText(letter, size: letterSize)
            .foregroundStyle(role.color)
            .frame(minWidth: letterSize * 1.5, minHeight: letterSize * 1.5)
            .background(role.color.opacity(0.13), in: .rect(cornerRadius: 14))
            .overlay {
                if role == .root {
                    RoundedRectangle(cornerRadius: 14).strokeBorder(role.color, lineWidth: 2)
                }
            }
    }
}

/// The parts of a syllable as a list: letter, what it is called, and its Tibetan name.
struct SyllablePartsList: View {
    let syllable: Syllable

    var body: some View {
        VStack(spacing: 0) {
            ForEach(syllable.parts) { part in
                HStack(spacing: 14) {
                    TibetanText(part.display, size: 24)
                        .foregroundStyle(part.role.color)
                        .frame(width: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(part.role.name).font(.body.weight(part.role == .root ? .semibold : .regular))
                        TibetanText(part.role.tibetanName, size: 14).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 6)
                if part.id != syllable.parts.last?.id { Divider() }
            }
        }
    }
}

/// A tray that takes a word apart, one syllable at a time. Choosing another syllable changes
/// what is listed, and the tray changes height to fit.
struct BreakdownView: View {
    /// The item being looked at, when the text is a whole item (gives sound and meaning).
    let item: Item?
    let text: String

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @State private var selected = 0
    @Namespace private var picker

    private var syllables: [String] { TibetanScript.syllables(in: text) }

    var body: some View {
        Tray {
            VStack(spacing: 20) {
                TrayHeader(title: "How it is built") { dismiss() }
                header
                if syllables.count > 1 { syllablePicker }
                if syllables.indices.contains(selected) {
                    if let syllable = SyllableParser.parse(syllables[selected]) {
                        VStack(spacing: 20) {
                            SyllableDiagram(syllable: syllable)
                            SyllablePartsList(syllable: syllable)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(Theme.card, in: .rect(cornerRadius: Theme.cornerRadius))
                        }
                        .id(selected)
                        .transition(.bloom)
                    } else {
                        Text("This syllable does not follow the usual spelling pattern, so it has no breakdown.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.vertical, 12)
                            .id(selected)
                            .transition(.opacity)
                    }
                }
            }
            .padding(.bottom, 8)
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            TibetanText(text, size: 44)
                .multilineTextAlignment(.center)
            if let item {
                if showPhonetic { Text(item.phonetic).font(.title3.weight(.semibold)).foregroundStyle(.secondary) }
                if let meaning = item.meaning { Text(meaning).font(.body) }
                HStack(spacing: 8) {
                    if model.audio.hasAudio(for: item.id) {
                        Button("Listen", systemImage: "speaker.wave.2.fill") { model.audio.play(item.id) }
                        Button("Slowly", systemImage: "tortoise.fill") { model.audio.play(item.id, speed: .slow) }
                    }
                    if model.audio.hasSpelling(for: item.id) {
                        Button("Spell aloud", systemImage: "text.word.spacing") { model.audio.playSpelling(item.id) }
                    }
                }
                .buttonStyle(.pill)
            }
        }
    }

    private var syllablePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(syllables.enumerated()), id: \.offset) { index, syllable in
                    Button {
                        withAnimation(Motion.move) { selected = index }
                    } label: {
                        TibetanText(syllable, size: 24)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 2)
                            .foregroundStyle(index == selected ? .white : .primary)
                            .background {
                                Capsule().fill(Theme.card)
                                // One highlight that slides to whichever syllable is chosen.
                                if index == selected {
                                    Capsule().fill(Theme.buttonGradient)
                                        .matchedGeometryEffect(id: "selection", in: picker)
                                }
                            }
                    }
                    .buttonStyle(.pressable)
                    .accessibilityAddTraits(index == selected ? .isSelected : [])
                }
            }
        }
        .scrollClipDisabled()
    }
}
