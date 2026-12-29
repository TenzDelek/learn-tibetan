import TibetanCore
import SwiftUI

/// A practice pad: pick any letter and write it as often as you like. Nothing here is scored
/// or added to the review queue.
struct DrawView: View {
    @Environment(AppModel.self) private var model
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @State private var selectedID: String?

    var body: some View {
        let letters = model.course.allItems.filter { $0.kind == .letter }
        let selected = letters.first { $0.id == selectedID } ?? letters.first
        VStack(spacing: 0) {
            HStack {
                Text("Draw").font(.largeTitle.bold())
                Spacer()
                // Without a recording the phonetic spelling is the only guide to the sound.
                if let selected, showPhonetic || !model.audio.hasAudio(for: selected.id) {
                    Text(selected.phonetic)
                        .font(.headline)
                        .contentTransition(.numericText())
                        .padding(.horizontal, 14)
                        .frame(height: 36)
                        .background(Theme.card, in: .capsule)
                        .accessibilityLabel("Sounds like \(selected.phonetic)")
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            if let selected {
                // A new identity for each letter, so the last letter's strokes do not carry over.
                TracingPad(item: selected, isDone: .constant(false))
                    .id(selected.id)
                Spacer(minLength: 12)
                picker(letters, selected: selected)
            } else {
                ContentUnavailableView("No letters to draw yet", systemImage: "pencil.and.scribble")
            }
        }
        .padding(.bottom, 12)
        .background(Theme.background)
        .animation(Motion.quick, value: selected?.id)
        .sensoryFeedback(.selection, trigger: selected?.id)
    }

    private func picker(_ letters: [Item], selected: Item) -> some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 8) {
                ForEach(letters) { letter in
                    let isSelected = letter.id == selected.id
                    Button {
                        selectedID = letter.id
                    } label: {
                        TibetanText(letter.tibetan, size: 24)
                            .foregroundStyle(isSelected ? Theme.accent : Color.primary)
                            .frame(width: 54, height: 54)
                            .background(isSelected ? Theme.softAccent : Theme.card, in: .rect(cornerRadius: 16))
                            .overlay {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 16).strokeBorder(Theme.accent, lineWidth: 2)
                                }
                            }
                    }
                    .buttonStyle(PressableStyle(scale: 0.92))
                    .accessibilityLabel("\(letter.tibetan), \(letter.phonetic)")
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
        .frame(height: 54)
    }
}
