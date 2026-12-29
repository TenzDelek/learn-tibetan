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
                .tint(Theme.accent)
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
            } else {
                NavigationStack { HomeView() }
            }
        }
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
    case settings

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
        case "settings": return .settings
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
        case .settings:
            SettingsView()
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
    @Environment(AppModel.self) private var model

    var body: some View {
        // A fixed seed keeps the same questions on every launch, so screens can be compared.
        var generator = model.makeGenerator()
        var rng = SeededGenerator(seed: 7)
        let steps = generator.lessonSession(for: lesson, using: &rng)
        return SessionView(session: SessionModel(kind: .lesson(lesson), steps: steps), startAt: step)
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
