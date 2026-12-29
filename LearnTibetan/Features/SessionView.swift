import TibetanCore
import SwiftData
import SwiftUI

/// Full-screen runner for a lesson or a review.
struct SessionView: View {
    @State var session: SessionModel
    /// Jumps straight to a step; used only to open a particular screen while developing.
    var startAt = 0
    /// Opens with the "leave?" tray showing; used only while developing.
    var confirmClose = false

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var showIntro = true
    @State private var showLeave = false
    @State private var didFinish = false

    private var store: ProgressStore { ProgressStore(context: context, scheduler: model.scheduler) }

    private var intro: [String]? {
        if case .lesson(let lesson) = session.kind, let intro = lesson.intro, !intro.isEmpty { return intro }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                if let intro, showIntro, session.index == 0 {
                    LessonIntroView(title: session.title, paragraphs: intro) {
                        withAnimation(Motion.step) { showIntro = false }
                    }
                    .transition(.stepForward)
                } else if let step = session.current {
                    stepView(step)
                        .id(step.id)
                        .transition(.stepForward)
                } else {
                    SessionCompleteView(session: session) { dismiss() }
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Theme.background)
        .onChange(of: session.isFinished, initial: true) { _, finished in
            if finished { finish() }
        }
        .onAppear {
            for _ in 0..<min(startAt, session.steps.count) { session.advance() }
            if startAt > 0 { showIntro = false }
            if confirmClose { showLeave = true }
        }
        .sheet(isPresented: $showLeave) {
            LeaveTray(keepGoing: { showLeave = false }, leave: leave)
        }
    }

    private func leave() {
        showLeave = false
        dismiss()
    }

    private var header: some View {
        HStack(spacing: 10) {
            CircleIconButton(systemImage: "xmark", label: "Close") {
                if session.isFinished || session.index == 0 { dismiss() } else { showLeave = true }
            }
            ProgressTrack(value: session.progress)
                // The bar has done its job once the last screen is showing.
                .opacity(session.isFinished ? 0 : 1)
                .animation(Motion.quick, value: session.isFinished)
        }
        .padding(.leading, 12)
        .padding(.trailing, 20)
        .padding(.top, 4)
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
        withAnimation(Motion.step) { session.advance() }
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

/// Asks before a half-finished session is closed.
private struct LeaveTray: View {
    let keepGoing: () -> Void
    let leave: () -> Void

    var body: some View {
        Tray {
            VStack(spacing: 18) {
                TrayHeader(title: "Leave this session?", action: keepGoing)
                HStack(alignment: .center, spacing: 14) {
                    Sticker(.yak, size: 84)
                    Text("Your answers so far are saved. The questions you have not reached will be here next time.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(spacing: 10) {
                    Button("Keep going", action: keepGoing).buttonStyle(.primary)
                    Button("Leave", action: leave).buttonStyle(.soft(tint: .red))
                }
            }
        }
    }
}

/// The short explanation shown before a lesson's first step.
struct LessonIntroView: View {
    let title: String
    let paragraphs: [String]
    let onStart: () -> Void
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("LESSON")
                    .font(.caption.weight(.bold))
                    .kerning(1)
                    .foregroundStyle(Theme.accent)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Theme.softAccent, in: .capsule)
                    .entrance(0, shown: appeared)
                LessonTitle(title: title, tibetanSize: 44).font(.largeTitle.bold())
                    .entrance(1, shown: appeared)
                ForEach(Array(paragraphs.enumerated()), id: \.offset) { index, paragraph in
                    MixedText(paragraph).font(.title3).lineSpacing(4)
                        .foregroundStyle(index == 0 ? .primary : .secondary)
                        .entrance(index + 2, shown: appeared)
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
        .onAppear { appeared = true }
    }
}

/// Introduces one item: what it looks like, how it sounds, what it means.
struct LearnCardView: View {
    let item: Item
    let onContinue: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @AppStorage(SettingsKey.showWylie) private var showWylie = false
    @State private var showBreakdown = false
    @State private var appeared = false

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
                VStack(spacing: 14) {
                    Text(heading.uppercased())
                        .font(.caption.weight(.bold))
                        .kerning(1)
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Theme.softAccent, in: .capsule)

                    TibetanText(item.tibetan, size: size)
                        .multilineTextAlignment(.center)
                        // The new thing arrives with a little weight: this is the moment of the lesson.
                        .scaleEffect(appeared || reduceMotion ? 1 : 0.8)
                        .blur(radius: appeared || reduceMotion ? 0 : 8)
                        .opacity(appeared ? 1 : 0)
                        .animation(Motion.pop, value: appeared)

                    if hasAudio {
                        HStack(spacing: 16) {
                            SpeakerButton(itemID: item.id, size: 60)
                            SpeakerButton(itemID: item.id, size: 48, speed: .slow)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 18)
                // Tibetan lines carry their own room underneath, enough when nothing follows.
                .padding(.bottom, hasAudio ? 24 : 4)
                .frame(maxWidth: .infinity)
                .background(Theme.card, in: .rect(cornerRadius: 36))

                VStack(spacing: 6) {
                    // Without a recording the phonetic spelling is the only guide to the sound.
                    if showPhonetic || !hasAudio {
                        Text(item.phonetic).font(.system(size: 34, weight: .bold, design: .rounded))
                    }
                    if showWylie, let wylie = item.wylie {
                        Text(wylie).font(.callout.monospaced()).foregroundStyle(.secondary)
                    }
                    if let meaning = item.meaning {
                        Text(meaning).font(.title3).multilineTextAlignment(.center)
                    }
                }
                .entrance(2, shown: appeared)

                if let note = item.note {
                    MixedText(note)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .entrance(3, shown: appeared)
                }

                Group {
                    if let syllable = item.syllable, syllable.parts.count >= 2, item.kind != .vowel {
                        Button { showBreakdown = true } label: {
                            VStack(spacing: 12) {
                                SyllableDiagram(syllable: syllable, letterSize: 24)
                                HStack(spacing: 6) {
                                    Text("How it is built")
                                    Image(systemName: "chevron.right").font(.caption.weight(.bold))
                                }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Theme.accent)
                            }
                            .frame(maxWidth: .infinity)
                            .card()
                        }
                        .buttonStyle(.pressable)
                    } else if item.kind == .word || item.kind == .phrase {
                        Button("See how it is built", systemImage: "square.stack.3d.up.fill") { showBreakdown = true }
                            .buttonStyle(.pill)
                    }
                }
                .entrance(4, shown: appeared)
            }
            .padding(.horizontal, 20)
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
        .onAppear { appeared = true }
        .task { if hasAudio { model.audio.play(item.id) } }
    }
}

/// The last screen of a session. A finished lesson is celebrated; a review, which happens
/// every day, gets the same summary without the confetti.
struct SessionCompleteView: View {
    let session: SessionModel
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private var isLesson: Bool { session.kind != .review }

    var body: some View {
        let streak = model.streak.current(today: model.today)
        VStack(spacing: 0) {
            // The flags fill only a band across the middle of their square canvas, so the image
            // is drawn at full width and cropped to that band.
            Image("sticker-prayer-flags")
                .resizable()
                .scaledToFill()
                .frame(width: 330, height: 128)
                .clipped()
                .offset(y: appeared || reduceMotion ? 0 : -60)
                .opacity(appeared ? 1 : 0)
                .animation(Motion.step, value: appeared)
                .accessibilityHidden(true)
            Spacer(minLength: 12)
            Sticker(.star, size: 150)
                .scaleEffect(appeared || reduceMotion ? 1 : 0.5)
                .rotationEffect(.degrees(appeared || reduceMotion ? 0 : -25))
                .opacity(appeared ? 1 : 0)
                .animation(Motion.pop.delay(0.1), value: appeared)
            VStack(spacing: 6) {
                Text(isLesson ? "Lesson complete" : "Review done")
                    .font(.largeTitle.bold())
                Text(praise)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 8)
            .entrance(3, shown: appeared)

            HStack(spacing: 10) {
                if session.answered > 0 {
                    tile(value: "\(appeared ? session.answered - session.mistakes : 0)/\(session.answered)",
                         label: "Right first time") {
                        Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Theme.correct)
                    }
                }
                if streak > 0 {
                    tile(value: "\(appeared ? streak : 0)", label: streak == 1 ? "Day streak" : "Days streak") {
                        Sticker(.flame, size: 30)
                    }
                }
            }
            .padding(.top, 24)
            .entrance(5, shown: appeared)

            Spacer(minLength: 12)
            Button("Done", action: onDone)
                .buttonStyle(.primary)
                .padding(.bottom, 12)
                .entrance(7, shown: appeared)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .overlay { if isLesson { ConfettiView() } }
        .sensoryFeedback(.success, trigger: appeared)
        .onAppear { appeared = true }
    }

    private var praise: String {
        guard session.answered > 0 else { return "Nicely done." }
        if session.mistakes == 0 { return "Not a single slip." }
        if session.accuracy >= 0.8 { return "Strong work. The ones you missed will come back in review." }
        return "The ones you missed will come back in review."
    }

    private func tile(value: String, label: String, @ViewBuilder icon: () -> some View) -> some View {
        VStack(spacing: 6) {
            icon().frame(height: 30)
            Text(value)
                .font(.title2.bold())
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(Motion.move.delay(0.45), value: value)
            Text(label).font(.footnote).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Theme.card, in: .rect(cornerRadius: Theme.cornerRadius))
        .accessibilityElement(children: .combine)
    }
}
