import TibetanCore
import SwiftUI

/// The bar at the bottom of a question: a button to check or continue, and, once answered,
/// whether the answer was right.
struct AnswerFooter<Detail: View>: View {
    /// `nil` until the learner has answered.
    let result: Bool?
    var continueTitle = "Continue"
    let onContinue: () -> Void
    @ViewBuilder var detail: Detail

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let result {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Image(systemName: result ? "checkmark.circle.fill" : "arrow.uturn.backward.circle.fill")
                    Text(result ? "Correct" : "Not quite")
                    Spacer()
                }
                .font(.headline)
                .foregroundStyle(result ? Theme.correct : Theme.wrong)
                detail
            }
            Button(continueTitle, action: onContinue)
                .buttonStyle(.primary)
                .disabled(result == nil)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 8)
        .background(.bar)
        .sensoryFeedback(trigger: result) { _, new in
            switch new {
            case true?: .success
            case false?: .error
            case nil: nil
            }
        }
    }
}

/// A round button that plays an item's recording.
struct SpeakerButton: View {
    let itemID: String
    var size: CGFloat = 64
    var speed: AudioPlayer.Speed = .normal
    @Environment(AppModel.self) private var model

    var body: some View {
        Button {
            model.audio.play(itemID, speed: speed)
        } label: {
            Image(systemName: speed == .slow ? "tortoise.fill" : "speaker.wave.2.fill")
                .font(.system(size: size * 0.38, weight: .semibold))
                .frame(width: size, height: size)
                .foregroundStyle(speed == .slow ? Theme.accent : .white)
                .background(speed == .slow ? Theme.accent.opacity(0.12) : Theme.accent, in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(speed == .slow ? "Play slowly" : "Play")
    }
}

// MARK: - Pick one of several

struct PickExerciseView: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @State private var chosen: Item?
    @State private var showBreakdown = false

    private var item: Item { exercise.item }
    private var hasAudio: Bool { model.audio.hasAudio(for: item.id) }

    private var answersInTibetan: Bool {
        [.listenPick, .recallScript, .recallFromMeaning].contains(exercise.kind)
    }

    /// Short answers sit in a two-column grid; long ones get a row each.
    private var usesGrid: Bool {
        exercise.options.allSatisfy { label(for: $0).count <= (answersInTibetan ? 6 : 9) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                prompt
                let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: usesGrid ? 2 : 1)
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(exercise.options) { option in
                        optionButton(option)
                    }
                }
            }
            .padding(20)
            .multilineTextAlignment(.center)
        }
        .safeAreaInset(edge: .bottom) {
            AnswerFooter(result: chosen.map { $0.id == item.id }, onContinue: onContinue) {
                if TibetanScript.syllables(in: item.tibetan).contains(where: { SyllableParser.parse($0) != nil }),
                   item.kind != .letter {
                    Button("See how it is built", systemImage: "square.stack.3d.up") { showBreakdown = true }
                        .font(.subheadline)
                }
            }
        }
        .sheet(isPresented: $showBreakdown) { BreakdownView(item: item, text: item.tibetan) }
        .task {
            if exercise.kind == .listenPick { model.audio.play(item.id) }
        }
    }

    @ViewBuilder private var prompt: some View {
        VStack(spacing: 16) {
            switch exercise.kind {
            case .listenPick:
                Text("What do you hear?").font(.title3.weight(.semibold))
                HStack(spacing: 20) {
                    SpeakerButton(itemID: item.id, size: 96)
                    SpeakerButton(itemID: item.id, size: 56, speed: .slow)
                }
            case .readPick:
                Text("How is this read?").font(.title3.weight(.semibold))
                TibetanText(item.tibetan, size: promptSize)
            case .recallScript:
                Text("Which one is this?").font(.title3.weight(.semibold))
                Text(item.phonetic).font(.system(size: 44, weight: .semibold, design: .rounded))
            case .meaningPick:
                Text("What does this mean?").font(.title3.weight(.semibold))
                TibetanText(item.tibetan, size: promptSize).multilineTextAlignment(.center)
                if hasAudio { SpeakerButton(itemID: item.id, size: 48) }
            case .recallFromMeaning:
                Text("How do you say this?").font(.title3.weight(.semibold))
                Text(item.meaning ?? "").font(.title.weight(.semibold)).multilineTextAlignment(.center)
            case .build, .tapRoot, .trace:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var promptSize: CGFloat {
        switch item.tibetan.count {
        case ...2: 88
        case ...5: 64
        case ...10: 44
        default: 32
        }
    }

    private func label(for option: Item) -> String {
        switch exercise.kind {
        case .readPick: option.phonetic
        case .meaningPick: option.meaning ?? ""
        default: option.tibetan
        }
    }

    private func optionButton(_ option: Item) -> some View {
        let isCorrect = option.id == item.id
        let isChosen = chosen?.id == option.id
        let answered = chosen != nil
        let border: Color = if answered && isCorrect { Theme.correct }
            else if isChosen { Theme.wrong }
            else { Color(.separator) }

        return Button {
            guard chosen == nil else { return }
            chosen = option
            onAnswer(isCorrect)
            if hasAudio, exercise.kind != .listenPick { model.audio.play(item.id) }
        } label: {
            Group {
                if answersInTibetan {
                    TibetanText(option.tibetan, size: usesGrid ? 40 : 26)
                } else {
                    Text(label(for: option)).font(usesGrid ? .title2.weight(.medium) : .body)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: usesGrid ? 84 : 56)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(.primary)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Theme.cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.cornerRadius)
                    .strokeBorder(border, lineWidth: answered && (isCorrect || isChosen) ? 3 : 1)
            }
            .overlay(alignment: .topTrailing) {
                if answered && isCorrect {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.correct).padding(8)
                }
            }
            .opacity(answered && !isCorrect && !isChosen ? 0.5 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label(for: option))
    }
}

// MARK: - Build the syllable

struct BuildExerciseView: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    /// Positions in `exercise.tiles`, in the order they were tapped.
    @State private var picked: [Int] = []
    @State private var result: Bool?

    private var item: Item { exercise.item }
    private var hasAudio: Bool { model.audio.hasAudio(for: item.id) }
    private var expected: [String] { exercise.syllable?.parts.map(\.letter) ?? [] }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 10) {
                    Text("Build the syllable").font(.title3.weight(.semibold))
                    Text("Tap the letters in the order they are written.")
                        .font(.subheadline).foregroundStyle(.secondary)
                    HStack(spacing: 14) {
                        if hasAudio { SpeakerButton(itemID: item.id, size: 56) }
                        VStack(alignment: hasAudio ? .leading : .center, spacing: 2) {
                            if showPhonetic || !hasAudio {
                                Text(item.phonetic).font(.system(.title, design: .rounded, weight: .semibold))
                            }
                            if let meaning = item.meaning { Text(meaning).foregroundStyle(.secondary) }
                        }
                    }
                    .padding(.top, 6)
                }

                answerRow

                if result == nil {
                    tileBank
                } else if let syllable = exercise.syllable {
                    VStack(spacing: 12) {
                        TibetanText(item.tibetan, size: 64)
                        SyllableDiagram(syllable: syllable, letterSize: 26)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .padding(20)
            .multilineTextAlignment(.center)
            .animation(.snappy(duration: 0.2), value: picked)
            .animation(.snappy(duration: 0.25), value: result)
        }
        .safeAreaInset(edge: .bottom) {
            if result == nil {
                Button("Check") {
                    let correct = picked.map { exercise.tiles[$0] } == expected
                    result = correct
                    onAnswer(correct)
                    if hasAudio { model.audio.play(item.id) }
                }
                .buttonStyle(.primary)
                .disabled(picked.isEmpty)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(.bar)
            } else {
                AnswerFooter(result: result, onContinue: onContinue) { EmptyView() }
            }
        }
        .task { if hasAudio { model.audio.play(item.id) } }
    }

    private var answerRow: some View {
        HStack(spacing: 8) {
            if picked.isEmpty {
                Text("Your answer").foregroundStyle(.tertiary)
            }
            ForEach(picked, id: \.self) { index in
                Button {
                    guard result == nil else { return }
                    picked.removeAll { $0 == index }
                } label: {
                    tile(exercise.tiles[index])
                }
                .buttonStyle(.plain)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, minHeight: 72)
        .padding(.horizontal, 8)
        .background {
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .strokeBorder(Color(.separator), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))
        }
    }

    private var tileBank: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 60), spacing: 10)], spacing: 10) {
            ForEach(exercise.tiles.indices, id: \.self) { index in
                Button {
                    picked.append(index)
                } label: {
                    tile(exercise.tiles[index])
                }
                .buttonStyle(.plain)
                .opacity(picked.contains(index) ? 0.25 : 1)
                .disabled(picked.contains(index))
            }
        }
    }

    private func tile(_ letter: String) -> some View {
        TibetanText(TibetanScript.standalone(letter), size: 30)
            .frame(width: 58, height: 58)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 12))
            .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(Color(.separator)) }
            .accessibilityLabel(letter)
    }
}

// MARK: - Tap the root letter

struct TapRootExerciseView: View {
    let exercise: Exercise
    let onAnswer: (Bool) -> Void
    let onContinue: () -> Void

    @State private var tapped: Syllable.Part?

    private var candidates: [Syllable.Part] {
        exercise.syllable?.parts.filter { $0.role != .vowel && $0.role != .particle } ?? []
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text("Tap the root letter").font(.title3.weight(.semibold))
                    Text("The root is the letter the syllable is built around.")
                        .font(.subheadline).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                TibetanText(exercise.item.tibetan, size: 96)

                if tapped == nil {
                    HStack(spacing: 12) {
                        ForEach(candidates) { part in
                            Button {
                                tapped = part
                                onAnswer(part.role == .root)
                            } label: {
                                TibetanText(part.letter, size: 34)
                                    .frame(width: 64, height: 64)
                                    .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 14))
                                    .overlay { RoundedRectangle(cornerRadius: 14).strokeBorder(Color(.separator)) }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else if let syllable = exercise.syllable {
                    SyllableDiagram(syllable: syllable)
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                }
            }
            .padding(20)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .animation(.snappy(duration: 0.25), value: tapped)
        }
        .safeAreaInset(edge: .bottom) {
            AnswerFooter(result: tapped.map { $0.role == .root }, onContinue: onContinue) {
                if let tapped, tapped.role != .root {
                    Text("\(tapped.letter) is the \(tapped.role.name.lowercased()) here.")
                        .font(.subheadline)
                        .typesettingLanguage(.init(languageCode: .tibetan))
                }
            }
        }
    }
}
