import TibetanCore
import SwiftData
import SwiftUI

/// Full-screen runner for a lesson or a review.
struct SessionView: View {
    @State var session: SessionModel
    /// Jumps straight to a step; used only to open a particular screen while developing.
    var startAt = 0

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var showIntro = true
    @State private var confirmClose = false
    @State private var didFinish = false

    private var store: ProgressStore { ProgressStore(context: context, scheduler: model.scheduler) }

    private var intro: [String]? {
        if case .lesson(let lesson) = session.kind, let intro = lesson.intro, !intro.isEmpty { return intro }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Group {
                if let intro, showIntro, session.index == 0 {
                    LessonIntroView(title: session.title, paragraphs: intro) {
                        withAnimation(.snappy(duration: 0.25)) { showIntro = false }
                    }
                } else if let step = session.current {
                    stepView(step)
                        .id(step.id)
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                                removal: .opacity))
                } else {
                    SessionCompleteView(session: session) { dismiss() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .onChange(of: session.isFinished, initial: true) { _, finished in
            if finished { finish() }
        }
        .onAppear {
            for _ in 0..<min(startAt, session.steps.count) { session.advance() }
            if startAt > 0 { showIntro = false }
        }
        .confirmationDialog("Leave this session?", isPresented: $confirmClose, titleVisibility: .visible) {
            Button("Leave", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text("Answers you have given so far are saved.")
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                if session.isFinished || session.index == 0 { dismiss() } else { confirmClose = true }
            } label: {
                Image(systemName: "xmark").font(.body.weight(.semibold)).foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Close")
            ProgressView(value: session.progress)
                .tint(Theme.accent)
                .animation(.snappy(duration: 0.3), value: session.progress)
        }
        .padding(.leading, 6)
        .padding(.trailing, 20)
    }

    @ViewBuilder
    private func stepView(_ step: SessionStep) -> some View {
        switch step {
        case .learn(let item):
            LearnCardView(item: item, onContinue: next)
        case .exercise(let exercise):
            switch exercise.kind {
            case .trace:
                TracingView(item: exercise.item, onDone: next)
            case .build:
                BuildExerciseView(exercise: exercise, onAnswer: { answer(exercise, $0) }, onContinue: next)
            case .tapRoot:
                TapRootExerciseView(exercise: exercise, onAnswer: { answer(exercise, $0) }, onContinue: next)
            case .listenPick, .readPick, .recallScript, .meaningPick, .recallFromMeaning:
                PickExerciseView(exercise: exercise, onAnswer: { answer(exercise, $0) }, onContinue: next)
            }
        }
    }

    private func next() {
        model.audio.stop()
        withAnimation(.snappy(duration: 0.28)) { session.advance() }
    }

    private func answer(_ exercise: Exercise, _ correct: Bool) {
        session.record(exercise, correct: correct)
        store.recordAnswer(itemID: exercise.item.id, correct: correct, now: model.now)
    }

    private func finish() {
        guard !didFinish else { return }
        didFinish = true
        if case .lesson(let lesson) = session.kind { store.completeLesson(lesson.id, now: model.now) }
        model.recordStudySession()
    }
}

/// The short explanation shown before a lesson's first step.
struct LessonIntroView: View {
    let title: String
    let paragraphs: [String]
    let onStart: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                MixedText(title).font(.largeTitle.bold())
                ForEach(paragraphs, id: \.self) { paragraph in
                    MixedText(paragraph).font(.title3).lineSpacing(4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Start", action: onStart)
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
    }
}

/// Introduces one item: what it looks like, how it sounds, what it means.
struct LearnCardView: View {
    let item: Item
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @AppStorage(SettingsKey.showWylie) private var showWylie = false
    @State private var showBreakdown = false

    private var hasAudio: Bool { model.audio.hasAudio(for: item.id) }

    private var heading: String {
        switch item.kind {
        case .letter: "New letter"
        case .vowel: "New vowel"
        case .syllable: "New syllable"
        case .word: "New word"
        case .phrase: "New phrase"
        }
    }

    private var size: CGFloat {
        switch item.tibetan.count {
        case ...2: 120
        case ...5: 84
        case ...10: 56
        default: 38
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text(heading.uppercased())
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .kerning(0.8)

                TibetanText(item.tibetan, size: size)
                    .multilineTextAlignment(.center)

                if hasAudio {
                    HStack(spacing: 20) {
                        SpeakerButton(itemID: item.id, size: 64)
                        SpeakerButton(itemID: item.id, size: 48, speed: .slow)
                    }
                }

                VStack(spacing: 6) {
                    // Without a recording the phonetic spelling is the only guide to the sound.
                    if showPhonetic || !hasAudio {
                        Text(item.phonetic).font(.system(.title, design: .rounded, weight: .semibold))
                    }
                    if showWylie, let wylie = item.wylie {
                        Text(wylie).font(.callout.monospaced()).foregroundStyle(.secondary)
                    }
                    if let meaning = item.meaning {
                        Text(meaning).font(.title3).multilineTextAlignment(.center)
                    }
                }

                if let note = item.note {
                    MixedText(note)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }

                if let syllable = item.syllable, syllable.parts.count >= 2, item.kind != .vowel {
                    Button { showBreakdown = true } label: {
                        VStack(spacing: 10) {
                            SyllableDiagram(syllable: syllable, letterSize: 24)
                            Label("How it is built", systemImage: "square.stack.3d.up").font(.subheadline)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Theme.cornerRadius))
                    }
                    .buttonStyle(.plain)
                } else if item.kind == .word || item.kind == .phrase {
                    Button("See how it is built", systemImage: "square.stack.3d.up") { showBreakdown = true }
                        .buttonStyle(.bordered)
                        .tint(Theme.accent)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
        }
        .safeAreaInset(edge: .bottom) {
            Button("Continue", action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
        .sheet(isPresented: $showBreakdown) { BreakdownView(item: item, text: item.tibetan) }
        .task { if hasAudio { model.audio.play(item.id) } }
    }
}

struct SessionCompleteView: View {
    let session: SessionModel
    let onDone: () -> Void
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 72))
                .foregroundStyle(Theme.accent)
                .symbolEffect(.bounce, value: session.isFinished)
            Text(session.kind == .review ? "Review done" : "Lesson complete")
                .font(.largeTitle.bold())
            if session.answered > 0 {
                Text("\(session.answered - session.mistakes) of \(session.answered) right first time")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            let streak = model.streak.current(today: model.today)
            if streak > 0 {
                Label("\(streak)-day streak", systemImage: "flame.fill")
                    .font(.headline)
                    .foregroundStyle(.orange)
                    .padding(.top, 4)
            }
            Spacer()
            Button("Done", action: onDone)
                .buttonStyle(.primary)
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity)
    }
}
