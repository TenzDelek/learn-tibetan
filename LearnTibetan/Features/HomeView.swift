import TibetanCore
import SwiftData
import SwiftUI

extension SessionModel: Identifiable {}

/// The course map: streak, today's review, and every unit and lesson.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var lessonRecords: [LessonRecord]
    @Query private var itemProgress: [ItemProgress]
    @AppStorage(SettingsKey.profile) private var profile = ""
    @State private var session: SessionModel?
    @State private var showSettings = false

    private var completed: Set<String> { Set(lessonRecords.map(\.lessonID)) }
    private var nextLesson: Lesson? { model.course.allLessons.first { !completed.contains($0.id) } }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                StreakCard()
                TimelineView(.everyMinute) { timeline in
                    reviewCard(due: itemProgress.filter { $0.due <= timeline.date.addingTimeInterval(model.clockOffset) }.count)
                }
                if let nextLesson {
                    Button {
                        start(nextLesson)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(completed.isEmpty ? "Start here" : "Next lesson")
                                    .font(.subheadline.weight(.semibold)).opacity(0.85)
                                MixedText(nextLesson.title).font(.title2.bold())
                            }
                            Spacer()
                            Image(systemName: "play.fill").font(.title2)
                        }
                        .padding(18)
                        .foregroundStyle(.white)
                        .background(Theme.accent, in: .rect(cornerRadius: Theme.cornerRadius))
                    }
                    .buttonStyle(.plain)
                }
                ForEach(model.course.units) { unit in
                    unitSection(unit)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Learn Tibetan")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Settings", systemImage: "gearshape") { showSettings = true }
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .fullScreenCover(item: $session) { SessionView(session: $0) }
    }

    private func reviewCard(due: Int) -> some View {
        Button {
            startReview()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.title2)
                    .foregroundStyle(due > 0 ? Theme.accent : .secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Review").font(.headline)
                    Text(reviewSubtitle(due: due))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if due > 0 { Image(systemName: "chevron.right").foregroundStyle(.tertiary) }
            }
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Theme.cornerRadius))
        }
        .buttonStyle(.plain)
        .disabled(due == 0)
    }

    private func reviewSubtitle(due: Int) -> String {
        if itemProgress.isEmpty { return "Things you learn come back here just before you would forget them." }
        if due == 0 { return "Nothing to review right now." }
        return due == 1 ? "1 item is ready" : "\(due) items are ready"
    }

    private func unitSection(_ unit: CourseUnit) -> some View {
        let done = unit.lessons.filter { completed.contains($0.id) }.count
        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline) {
                    Text(unit.title).font(.title3.bold())
                    if unit.spoken == true, profile == LearnerProfile.reader.rawValue {
                        Text("Optional").font(.caption.weight(.semibold))
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color(.tertiarySystemFill), in: .capsule)
                    }
                    Spacer()
                    Text("\(done)/\(unit.lessons.count)").font(.subheadline).foregroundStyle(.secondary)
                }
                if let tibetan = unit.titleTibetan {
                    TibetanText(tibetan, size: 17).foregroundStyle(.secondary)
                }
                Text(unit.summary).font(.subheadline).foregroundStyle(.secondary)
            }
            VStack(spacing: 0) {
                ForEach(Array(unit.lessons.enumerated()), id: \.element.id) { index, lesson in
                    Button {
                        start(lesson)
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(completed.contains(lesson.id) ? Theme.accent : Color(.tertiarySystemFill))
                                    .frame(width: 32, height: 32)
                                if completed.contains(lesson.id) {
                                    Image(systemName: "checkmark").font(.footnote.bold()).foregroundStyle(.white)
                                } else {
                                    Text("\(index + 1)").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                                }
                            }
                            MixedText(lesson.title).font(.body)
                            Spacer()
                            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: 56)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    if index < unit.lessons.count - 1 { Divider().padding(.leading, 60) }
                }
            }
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Theme.cornerRadius))
        }
        .padding(.top, 8)
    }

    private func start(_ lesson: Lesson) {
        var generator = model.makeGenerator()
        var rng = SystemRandomNumberGenerator()
        session = SessionModel(kind: .lesson(lesson), steps: generator.lessonSession(for: lesson, using: &rng))
    }

    private func startReview() {
        let store = ProgressStore(context: context, scheduler: model.scheduler)
        var generator = model.makeGenerator()
        var rng = SystemRandomNumberGenerator()
        let steps = store.dueItemIDs(now: model.now, limit: AppModel.reviewSessionSize)
            .compactMap(model.course.item)
            .compactMap { generator.reviewExercise(for: $0, using: &rng) }
            .map(SessionStep.exercise)
        guard !steps.isEmpty else { return }
        session = SessionModel(kind: .review, steps: steps)
    }
}

/// Shows the streak and, when one day was missed, offers to repair it.
struct StreakCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let today = model.today
        let streak = model.streak
        let count = streak.current(today: today)
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                Image(systemName: "flame.fill")
                    .font(.title)
                    .foregroundStyle(streak.isActive(on: today) ? .orange : Color(.systemGray3))
                VStack(alignment: .leading, spacing: 2) {
                    Text(count == 1 ? "1 day" : "\(count) days").font(.headline)
                    Text(subtitle(count: count, studiedToday: streak.isActive(on: today)))
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                if streak.freezes > 0 {
                    Label("\(streak.freezes)", systemImage: "snowflake")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.blue)
                        .accessibilityLabel("\(streak.freezes) streak freezes saved")
                }
            }
            if streak.repairableDay(today: today) != nil {
                Button("You missed yesterday. Repair your streak") { model.repairStreak() }
                    .font(.subheadline.weight(.semibold))
                    .tint(Theme.accent)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Theme.cornerRadius))
    }

    private func subtitle(count: Int, studiedToday: Bool) -> String {
        if studiedToday { return "You have studied today." }
        if count == 0 { return "Finish a lesson to start a streak." }
        return "Study today to keep your streak."
    }
}
