import TibetanCore
import SwiftData
import SwiftUI

@main
struct LearnTibetanApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .brandStyle()
        }
        .modelContainer(for: [ItemProgress.self, LessonRecord.self])
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(SettingsKey.profile) private var profile = ""

    var body: some View {
        Group {
            if let error = model.loadError {
                ContentUnavailableView("The lessons could not be loaded", systemImage: "exclamationmark.triangle",
                                       description: Text(error))
            } else if let screen = DebugScreen.requested {
                screen.view(model: model)
            } else if profile.isEmpty {
                OnboardingView()
                    .transition(.opacity.combined(with: .scale(scale: 1.04)))
            } else {
                MainTabs()
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
            }
        }
        // Answering the first-launch question lands on the course map without a hard cut.
        .animation(Motion.step, value: profile.isEmpty)
        .onChange(of: scenePhase, initial: true) { _, phase in
            if phase == .active { model.appBecameActive() }
        }
    }
}

/// Opens one screen directly, for looking at it while developing. Chosen with a launch
/// argument, for example `-debugScreen lesson:consonants-1 -debugStep 2`. Never set in a
/// release build.
enum DebugScreen {
    case lesson(String, step: Int)
    case breakdown(String)
    case trace(String)
    case authoring
    case fonts
    case profile
    case tab(AppTab)
    case onboarding(question: Bool)
    case complete
    case leave(String)

    static var requested: DebugScreen? {
        #if DEBUG
        guard let value = UserDefaults.standard.string(forKey: "debugScreen") else { return nil }
        let parts = value.split(separator: ":", maxSplits: 1).map(String.init)
        let argument = parts.count > 1 ? parts[1] : ""
        switch parts.first {
        case "lesson": return .lesson(argument, step: UserDefaults.standard.integer(forKey: "debugStep"))
        case "breakdown": return .breakdown(argument)
        case "trace": return .trace(argument)
        case "authoring": return .authoring
        case "fonts": return .fonts
        case "profile": return .profile
        case "draw": return .tab(.draw)
        case "about": return .tab(.about)
        case "settings": return .tab(.settings)
        case "onboarding": return .onboarding(question: argument == "question")
        case "complete": return .complete
        case "leave": return .leave(argument)
        default: return nil
        }
        #else
        return nil
        #endif
    }

    @ViewBuilder
    func view(model: AppModel) -> some View {
        #if DEBUG
        switch self {
        case .lesson(let id, let step):
            if let lesson = model.course.allLessons.first(where: { $0.id == id }) {
                DebugLesson(lesson: lesson, step: step)
            }
        case .breakdown(let text):
            let item = model.course.allItems.first { $0.tibetan == TibetanScript.normalize(text) }
            Color.clear.sheet(isPresented: .constant(true)) { BreakdownView(item: item, text: text) }
        case .trace(let id):
            if let item = model.course.item(id) { TracingView(item: item, onDone: {}) }
        case .authoring:
            NavigationStack { StrokeAuthoringView() }
        case .fonts:
            NavigationStack { TibetanFontView() }
        case .profile:
            Color.clear.sheet(isPresented: .constant(true)) { ProfileTray() }
        case .tab(let tab):
            MainTabs(tab: tab)
        case .onboarding(let question):
            OnboardingView(startAtQuestion: question)
        case .complete:
            SessionCompleteView(session: .finishedSample(course: model.course), onDone: {})
        case .leave(let id):
            if let lesson = model.course.allLessons.first(where: { $0.id == id }) {
                DebugLesson(lesson: lesson, step: 2, confirmClose: true)
            }
        }
        #else
        EmptyView()
        #endif
    }
}

#if DEBUG
private struct DebugLesson: View {
    let lesson: Lesson
    let step: Int
    var confirmClose = false
    @Environment(AppModel.self) private var model
    @State private var isOpen = true

    var body: some View {
        // The lesson sits over the course map, as it does in the app, so leaving or
        // finishing it has somewhere to go back to.
        MainTabs().fullScreenCover(isPresented: $isOpen) {
            // A fixed seed keeps the same questions on every launch, so screens can be compared.
            var generator = model.makeGenerator()
            var rng = SeededGenerator(seed: 7)
            let steps = generator.lessonSession(for: lesson, using: &rng)
            SessionView(session: SessionModel(kind: .lesson(lesson), steps: steps), startAt: step,
                        confirmClose: confirmClose)
        }
    }
}

private extension SessionModel {
    /// A finished session with a couple of answers in it, for looking at the last screen.
    static func finishedSample(course: Course) -> SessionModel {
        let items = Array(course.allItems.prefix(5))
        let exercises = items.enumerated().map { Exercise(id: $0.offset, kind: .readPick, item: $0.element,
                                                         options: items, syllable: nil, tiles: []) }
        let session = SessionModel(kind: .review, steps: exercises.map(SessionStep.exercise))
        for (index, exercise) in exercises.enumerated() {
            session.record(exercise, correct: index != 1)
            session.advance()
        }
        // One miss comes back at the end; step past it as well.
        while !session.isFinished { session.advance() }
        return session
    }
}

private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
#endif
