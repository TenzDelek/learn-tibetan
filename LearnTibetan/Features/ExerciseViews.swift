import TibetanCore
import SwiftUI

/// The bottom of a question. Before an answer it is a "Check" button, or nothing at all when
/// tapping an option is the answer. Once answered it grows into a panel that says whether the
/// answer was right, with a button to move on.
struct AnswerFooter<Detail: View>: View {
    /// `nil` until the learner has answered.
    let result: Bool?
    /// The button shown before an answer, for questions that are checked by hand.
    var checkTitle: String?
    var canCheck = false
    var onCheck: () -> Void = {}
    let onContinue: () -> Void
    @ViewBuilder var detail: Detail

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let result {
                HStack(spacing: 10) {
                    Image(systemName: result ? "checkmark.circle.fill" : "arrow.uturn.backward.circle.fill")
                        .font(.title2)
                    Text(result ? "Correct" : "Not quite").font(.title3.bold())
                    Spacer()
                }
                .foregroundStyle(result ? Theme.correct : Theme.wrong)
                .transition(.opacity.combined(with: .offset(y: 12)))
                detail
                    .transition(.opacity)
            }
            if result != nil || checkTitle != nil {
                Button {
                    if result == nil { onCheck() } else { onContinue() }
                } label: {
                    MorphingLabel(result == nil ? (checkTitle ?? "") : "Continue")
                }
                .buttonStyle(.primary)
                .disabled(result == nil && !canCheck)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, result == nil ? 12 : 22)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
        .background {
            if let result {
                UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                    .fill((result ? Theme.correct : Theme.wrong).opacity(0.13))
                    .background(Theme.background, in: UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
                    .ignoresSafeArea(edges: .bottom)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Motion.move, value: result)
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
    @State private var plays = 0

    var body: some View {
        Button {
            plays += 1
            model.audio.play(itemID, speed: speed)
        } label: {
            Image(systemName: speed == .slow ? "tortoise.fill" : "speaker.wave.2.fill")
                .font(.system(size: size * 0.38, weight: .semibold))
                .symbolEffect(.bounce, value: plays)
                .frame(width: size, height: size)
                .foregroundStyle(speed == .slow ? Theme.accent : .white)
                .background {
                    if speed == .slow {
                        Circle().fill(Theme.softAccent)
                    } else {
                        Circle().fill(Theme.gradient)
                    }
                }
        }
        .buttonStyle(PressableStyle(scale: 0.9))
        .accessibilityLabel(speed == .slow ? "Play slowly" : "Play")
    }
}

/// The question at the top of an exercise.
private struct PromptTitle: View {
    let title: String
    var detail: String?

    var body: some View {
        VStack(spacing: 6) {
            Text(title).font(.title2.bold())
            if let detail {
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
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
                    Button("See how it is built", systemImage: "square.stack.3d.up.fill") { showBreakdown = true }
                        .font(.subheadline.weight(.semibold))
                }
            }
        }
        .sheet(isPresented: $showBreakdown) { BreakdownView(item: item, text: item.tibetan) }
        .task {
            if exercise.kind == .listenPick { model.audio.play(item.id) }
        }
        #if DEBUG
        // `-debugAnswer right` or `wrong` answers the question on arrival, to look at the result.
        .onAppear {
            guard let answer = UserDefaults.standard.string(forKey: "debugAnswer") else { return }
            let option = exercise.options.first { ($0.id == item.id) == (answer == "right") }
            withAnimation(Motion.quick) { chosen = option }
        }
        #endif
    }

    @ViewBuilder private var prompt: some View {
        VStack(spacing: 18) {
            switch exercise.kind {
            case .listenPick:
                PromptTitle(title: "What do you hear?")
                HStack(spacing: 20) {
                    SpeakerButton(itemID: item.id, size: 96)
                    SpeakerButton(itemID: item.id, size: 56, speed: .slow)
                }
            case .readPick:
                PromptTitle(title: "How is this read?")
                stage { TibetanText(item.tibetan, size: promptSize) }
            case .recallScript:
                PromptTitle(title: "Which one is this?")
                stage { Text(item.phonetic).font(.system(size: 44, weight: .bold, design: .rounded)) }
            case .meaningPick:
                PromptTitle(title: "What does this mean?")
                stage {
                    VStack(spacing: 12) {
                        TibetanText(item.tibetan, size: promptSize).multilineTextAlignment(.center)
                        if hasAudio { SpeakerButton(itemID: item.id, size: 48) }
                    }
                }
            case .recallFromMeaning:
                PromptTitle(title: "How do you say this?")
                stage { Text(item.meaning ?? "").font(.title.bold()).multilineTextAlignment(.center) }
            case .build, .tapRoot, .trace:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    /// The soft panel the thing being asked about sits on.
    private func stage(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .padding(.horizontal, 16)
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity, minHeight: 150)
            .background(Theme.card, in: .rect(cornerRadius: 36))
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
        let highlight: Color? = if answered && isCorrect { Theme.correct }
            else if isChosen { Theme.wrong }
            else { nil }
        let shape = RoundedRectangle(cornerRadius: Theme.tileRadius + 4)

        return Button {
            guard chosen == nil else { return }
            withAnimation(Motion.quick) { chosen = option }
            onAnswer(isCorrect)
            if hasAudio, exercise.kind != .listenPick { model.audio.play(item.id) }
        } label: {
            Group {
                if answersInTibetan {
                    TibetanText(option.tibetan, size: usesGrid ? 40 : 26)
                } else {
                    Text(label(for: option)).font(usesGrid ? .title2.weight(.semibold) : .body.weight(.medium))
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: usesGrid ? 88 : 56)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .foregroundStyle(.primary)
            .background {
                shape.fill(Theme.card)
                if let highlight { shape.fill(highlight.opacity(0.14)) }
            }
            .overlay {
                if let highlight { shape.strokeBorder(highlight, lineWidth: 2.5) }
            }
            .overlay(alignment: .topTrailing) {
                if answered && isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.correct)
                        .padding(10)
                        .transition(.bloom)
                }
            }
            .opacity(answered && !isCorrect && !isChosen ? 0.45 : 1)
        }
        .buttonStyle(.pressable)
        .allowsHitTesting(!answered)
        .shake(trigger: isChosen && !isCorrect)
        .pulse(trigger: answered && isCorrect)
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
    /// Lets a tile travel between the bank and the answer row instead of vanishing from one and
    /// appearing in the other.
    @Namespace private var tiles

    private var item: Item { exercise.item }
    private var hasAudio: Bool { model.audio.hasAudio(for: item.id) }
    private var expected: [String] { exercise.syllable?.parts.map(\.letter) ?? [] }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 14) {
                    PromptTitle(title: "Build the syllable", detail: "Tap the letters in the order they are written.")
                    HStack(spacing: 14) {
                        if hasAudio { SpeakerButton(itemID: item.id, size: 56) }
                        VStack(alignment: hasAudio ? .leading : .center, spacing: 2) {
                            if showPhonetic || !hasAudio {
                                Text(item.phonetic).font(.system(size: 32, weight: .bold, design: .rounded))
                            }
                            if let meaning = item.meaning { Text(meaning).foregroundStyle(.secondary) }
                        }
                    }
                }

                answerRow

                if result == nil {
                    tileBank
                        .transition(.opacity)
                } else if let syllable = exercise.syllable {
                    VStack(spacing: 12) {
                        TibetanText(item.tibetan, size: 64)
                        SyllableDiagram(syllable: syllable, letterSize: 26)
                    }
                    .transition(.bloom)
                }
            }
            .padding(20)
            .multilineTextAlignment(.center)
        }
        .safeAreaInset(edge: .bottom) {
            AnswerFooter(result: result, checkTitle: "Check", canCheck: !picked.isEmpty, onCheck: check,
                         onContinue: onContinue) { EmptyView() }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: picked)
        .task { if hasAudio { model.audio.play(item.id) } }
        #if DEBUG
        // `-debugAnswer pick` taps two tiles; `right` and `wrong` also check the answer.
        .onAppear {
            guard let answer = UserDefaults.standard.string(forKey: "debugAnswer") else { return }
            if answer == "right" {
                var free = Array(exercise.tiles.indices)
                picked = expected.compactMap { letter in
                    free.firstIndex { exercise.tiles[$0] == letter }.map { free.remove(at: $0) }
                }
            } else {
                picked = Array(exercise.tiles.indices.suffix(2))
            }
            if answer != "pick" { result = answer == "right" }
        }
        #endif
    }

    private func check() {
        let correct = picked.map { exercise.tiles[$0] } == expected
        withAnimation(Motion.move) { result = correct }
        onAnswer(correct)
        if hasAudio { model.audio.play(item.id) }
    }

    private var answerRow: some View {
        let tint: Color? = result.map { $0 ? Theme.correct : Theme.wrong }
        return HStack(spacing: 8) {
            if picked.isEmpty {
                Text("Your answer").foregroundStyle(.tertiary)
                    .transition(.opacity)
            }
            ForEach(picked, id: \.self) { index in
                Button {
                    guard result == nil else { return }
                    withAnimation(Motion.quick) { picked.removeAll { $0 == index } }
                } label: {
                    tile(exercise.tiles[index], fill: Theme.raised)
                }
                .buttonStyle(.pressable)
                .matchedGeometryEffect(id: index, in: tiles)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 84)
        .padding(.horizontal, 8)
        .background {
            RoundedRectangle(cornerRadius: Theme.cornerRadius).fill(Theme.card)
            if let tint {
                RoundedRectangle(cornerRadius: Theme.cornerRadius).fill(tint.opacity(0.14))
                RoundedRectangle(cornerRadius: Theme.cornerRadius).strokeBorder(tint, lineWidth: 2.5)
            }
        }
        .shake(trigger: result == false)
        .pulse(trigger: result == true, to: 1.04)
    }

    private var tileBank: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 60), spacing: 10)], spacing: 10) {
            ForEach(exercise.tiles.indices, id: \.self) { index in
                ZStack {
                    // The hollow a tile leaves behind, so the bank does not reshuffle.
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(.separator), style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
                        .frame(width: 58, height: 58)
                    if !picked.contains(index) {
                        Button {
                            withAnimation(Motion.quick) { picked.append(index) }
                        } label: {
                            tile(exercise.tiles[index], fill: Theme.card)
                        }
                        .buttonStyle(.pressable)
                        .matchedGeometryEffect(id: index, in: tiles)
                    }
                }
            }
        }
    }

    private func tile(_ letter: String, fill: Color) -> some View {
        TibetanText(TibetanScript.standalone(letter), size: 30)
            .frame(width: 58, height: 58)
            .background(fill, in: .rect(cornerRadius: 16))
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
            VStack(spacing: 24) {
                PromptTitle(title: "Tap the root letter", detail: "The root is the letter the syllable is built around.")
                TibetanText(exercise.item.tibetan, size: 96)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Theme.card, in: .rect(cornerRadius: 36))

                if tapped == nil {
                    HStack(spacing: 12) {
                        ForEach(candidates) { part in
                            Button {
                                withAnimation(Motion.move) { tapped = part }
                                onAnswer(part.role == .root)
                            } label: {
                                TibetanText(part.letter, size: 38)
                                    .frame(width: 72, height: 72)
                                    .background(Theme.card, in: .rect(cornerRadius: Theme.tileRadius))
                            }
                            .buttonStyle(.pressable)
                        }
                    }
                    .transition(.opacity)
                } else if let syllable = exercise.syllable {
                    SyllableDiagram(syllable: syllable)
                        .transition(.bloom)
                }
            }
            .padding(20)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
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
        #if DEBUG
        .onAppear {
            guard let answer = UserDefaults.standard.string(forKey: "debugAnswer") else { return }
            tapped = candidates.first { ($0.role == .root) == (answer == "right") }
        }
        #endif
    }
}
