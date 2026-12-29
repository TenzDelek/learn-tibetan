import TibetanCore
import SwiftData
import SwiftUI

extension SessionModel: Identifiable {}

/// The course map: streak, the next lesson, today's review, and every unit and lesson.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var lessonRecords: [LessonRecord]
    @Query private var itemProgress: [ItemProgress]
    @AppStorage(SettingsKey.profile) private var profile = ""
    @State private var session: SessionModel?
    @State private var showSettings = false
    @State private var showStreak = false
    /// Units whose lessons are showing. The unit the learner is working through starts open.
    @State private var expanded: Set<String> = []
    @State private var appeared = false
    #if DEBUG
    /// Lets a screenshot run open the screen already scrolled (`-debugScroll 300`).
    @State private var debugScroll = ScrollPosition()
    #endif

    private var completed: Set<String> { Set(lessonRecords.map(\.lessonID)) }
    private var nextLesson: Lesson? { model.course.allLessons.first { !completed.contains($0.id) } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header.entrance(0, shown: appeared)
                hero.entrance(1, shown: appeared)
                TimelineView(.everyMinute) { timeline in
                    reviewCard(due: itemProgress.filter { $0.due <= timeline.date.addingTimeInterval(model.clockOffset) }.count)
                }
                .entrance(2, shown: appeared)

                Text("Your path")
                    .font(.title2.bold())
                    .padding(.top, 14)
                    .padding(.leading, 4)
                    .entrance(3, shown: appeared)
                ForEach(Array(model.course.units.enumerated()), id: \.element.id) { index, unit in
                    unitCard(unit, number: index + 1)
                }
                .entrance(4, shown: appeared)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        #if DEBUG
        .scrollPosition($debugScroll)
        #endif
        .background(Theme.background)
        // There is no navigation bar, so this keeps scrolled cards from running under the clock.
        .overlay(alignment: .top) {
            LinearGradient(
                stops: [.init(color: Theme.background, location: 0.85), .init(color: Theme.background.opacity(0), location: 1)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
            .frame(height: 8)
            .allowsHitTesting(false)
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showStreak) { StreakTray() }
        .fullScreenCover(item: $session) { SessionView(session: $0) }
        .onAppear {
            if !appeared, let unit = unit(containing: nextLesson) { expanded = [unit.id] }
            appeared = true
            #if DEBUG
            if UserDefaults.standard.string(forKey: "debugTray") == "streak" { showStreak = true }
            let offset = UserDefaults.standard.double(forKey: "debugScroll")
            if offset > 0 {
                Task {
                    try? await Task.sleep(for: .milliseconds(600))
                    debugScroll.scrollTo(y: offset)
                }
            }
            #endif
        }
    }

    private func unit(containing lesson: Lesson?) -> CourseUnit? {
        guard let lesson else { return nil }
        return model.course.units.first { $0.lessons.contains { $0.id == lesson.id } }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                TibetanText("བཀྲ་ཤིས་བདེ་ལེགས།", size: 19)
                    .foregroundStyle(Theme.accent)
                    .accessibilityLabel("Tashi delek")
                Spacer()
                streakPill
                CircleIconButton(systemImage: "gearshape.fill", label: "Settings") { showSettings = true }
            }
            Text("Learn Tibetan").font(.largeTitle.bold())
        }
        .padding(.top, 4)
        .padding(.leading, 4)
    }

    private var streakPill: some View {
        let today = model.today
        let count = model.streak.current(today: today)
        let active = model.streak.isActive(on: today)
        return Button {
            showStreak = true
        } label: {
            HStack(spacing: 3) {
                Sticker(.flame, size: 24)
                    .saturation(active ? 1 : 0)
                    .opacity(active ? 1 : 0.55)
                Text("\(count)")
                    .font(.headline)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(count)))
            }
            .padding(.leading, 8)
            .padding(.trailing, 13)
            .frame(height: 36)
            .background(Theme.card, in: .capsule)
            .frame(minHeight: 44)
            .contentShape(.capsule)
            .animation(Motion.quick, value: count)
        }
        .buttonStyle(PressableStyle(scale: 0.92))
        .accessibilityLabel(count == 1 ? "1-day streak" : "\(count)-day streak")
        .accessibilityHint(active ? "You have studied today." : "Study today to keep it going.")
    }

    // MARK: Next lesson

    @ViewBuilder private var hero: some View {
        if let lesson = nextLesson, let unit = unit(containing: lesson) {
            let position = (unit.lessons.firstIndex { $0.id == lesson.id } ?? 0) + 1
            Button {
                start(lesson)
            } label: {
                VStack(alignment: .leading, spacing: 20) {
                    Text(completed.isEmpty ? "Start here" : "Up next")
                        .font(.footnote.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.white.opacity(0.2), in: .capsule)
                    VStack(alignment: .leading, spacing: 6) {
                        LessonTitle(title: lesson.title, tibetanSize: 40)
                            .font(.system(size: 32, weight: .bold))
                            .minimumScaleFactor(0.7)
                            .lineLimit(2)
                        Text("\(unit.title) · Lesson \(position) of \(unit.lessons.count)")
                            .font(.subheadline.weight(.medium))
                            .opacity(0.85)
                    }
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill").font(.footnote)
                        Text(completed.contains(lesson.id) ? "Practise again" : "Start lesson")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundStyle(Theme.deep)
                    .padding(.horizontal, 16)
                    .frame(height: 40)
                    .background(.white, in: .capsule)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(22)
                .background {
                    Theme.gradient
                    // The lesson's first letter, large and faint, as the card's only ornament.
                    TibetanText(ornament(for: lesson), size: 150, fixed: true)
                        .foregroundStyle(.white.opacity(0.16))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                        .padding(.trailing, 10)
                        .offset(y: 14)
                        .accessibilityHidden(true)
                }
                .clipShape(.rect(cornerRadius: 32))
            }
            .buttonStyle(.pressable)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
        } else if !model.course.units.isEmpty {
            HStack(spacing: 14) {
                Sticker(.star, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Every lesson done").font(.headline)
                    Text("Reviews will keep it all fresh. You can also open any lesson again.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        }
    }

    private func ornament(for lesson: Lesson) -> String {
        let first = lesson.items.lazy.compactMap(model.course.item).first { $0.kind == .letter }
        return first?.tibetan ?? "ཀ"
    }

    // MARK: Review

    private func reviewCard(due: Int) -> some View {
        Button {
            startReview()
        } label: {
            HStack(spacing: 14) {
                Sticker(.flashcards, size: 46)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Review").font(.headline)
                    Text(reviewSubtitle(due: due))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                if due > 0 {
                    Text("\(due)")
                        .font(.headline)
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(due)))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .frame(minWidth: 40, minHeight: 32)
                        .background(Theme.buttonGradient, in: .capsule)
                        .transition(.bloom)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
            .animation(Motion.quick, value: due)
        }
        .buttonStyle(.pressable)
        .disabled(due == 0)
    }

    private func reviewSubtitle(due: Int) -> String {
        if itemProgress.isEmpty { return "What you learn comes back here just before you would forget it." }
        if due == 0 { return "Nothing to review right now." }
        return due == 1 ? "1 item is ready" : "\(due) items are ready"
    }

    // MARK: Units

    private func unitCard(_ unit: CourseUnit, number: Int) -> some View {
        let done = unit.lessons.filter { completed.contains($0.id) }.count
        let isOpen = expanded.contains(unit.id)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(Motion.move) {
                    if isOpen { expanded.remove(unit.id) } else { expanded.insert(unit.id) }
                }
            } label: {
                HStack(spacing: 14) {
                    UnitRing(number: number, done: done, total: unit.lessons.count)
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 8) {
                            Text(unit.title).font(.headline)
                            if unit.spoken == true, profile == LearnerProfile.reader.rawValue {
                                Text("Optional").font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 7).padding(.vertical, 3)
                                    .background(Color(.systemFill), in: .capsule)
                            }
                        }
                        if let tibetan = unit.titleTibetan {
                            TibetanText(tibetan, size: 15).foregroundStyle(.secondary)
                        }
                    }
                    Spacer(minLength: 4)
                    Text("\(done)/\(unit.lessons.count)")
                        .font(.subheadline.weight(.medium))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .padding(18)
                .contentShape(.rect)
            }
            .buttonStyle(PressableStyle(scale: 0.98))
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")

            if isOpen {
                VStack(alignment: .leading, spacing: 4) {
                    Text(unit.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 6)
                    ForEach(Array(unit.lessons.enumerated()), id: \.element.id) { index, lesson in
                        lessonRow(lesson, number: index + 1)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 12)
                .transition(.opacity.combined(with: .offset(y: -8)))
            }
        }
        .background(Theme.card)
        .clipShape(.rect(cornerRadius: Theme.cornerRadius))
    }

    private func lessonRow(_ lesson: Lesson, number: Int) -> some View {
        let isDone = completed.contains(lesson.id)
        let isNext = lesson.id == nextLesson?.id
        return Button {
            start(lesson)
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    if isDone {
                        Circle().fill(Theme.buttonGradient)
                        Image(systemName: "checkmark").font(.footnote.bold()).foregroundStyle(.white)
                    } else if isNext {
                        Circle().fill(Theme.softAccent)
                        Circle().strokeBorder(Theme.accent, lineWidth: 2)
                        Text("\(number)").font(.footnote.bold()).foregroundStyle(Theme.accent)
                    } else {
                        Circle().fill(Color(.systemFill))
                        Text("\(number)").font(.footnote.weight(.semibold)).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 32, height: 32)
                LessonTitle(title: lesson.title)
                    .font(.body.weight(isNext ? .semibold : .regular))
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if isNext {
                    Text("Next")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Theme.softAccent, in: .capsule)
                }
            }
            .frame(minHeight: 48)
            .contentShape(.rect)
        }
        .buttonStyle(PressableStyle(scale: 0.97))
        .accessibilityValue(isDone ? "Completed" : "")
    }

    // MARK: Starting a session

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

/// A unit's number inside a ring that fills as its lessons are finished.
private struct UnitRing: View {
    let number: Int
    let done: Int
    let total: Int

    private var fraction: Double { total == 0 ? 0 : Double(done) / Double(total) }

    var body: some View {
        ZStack {
            Circle().stroke(Color(.systemFill), lineWidth: 4)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Theme.buttonGradient, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            if done == total, total > 0 {
                Image(systemName: "checkmark").font(.subheadline.bold()).foregroundStyle(Theme.accent)
            } else {
                Text("\(number)").font(.subheadline.bold()).foregroundStyle(.secondary)
            }
        }
        .frame(width: 40, height: 40)
        .animation(Motion.move, value: fraction)
        .accessibilityHidden(true)
    }
}

/// Everything about the streak, shown when the flame is tapped: the count, the last week, and,
/// when a day was missed, a second step that offers to repair it.
struct StreakTray: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showRepair = false

    var body: some View {
        let today = model.today
        let streak = model.streak
        let count = streak.current(today: today)
        Tray {
            VStack(spacing: 20) {
                TrayHeader(title: showRepair ? "Repair your streak" : "Your streak", canGoBack: showRepair) {
                    if showRepair { withAnimation(Motion.move) { showRepair = false } } else { dismiss() }
                }
                if showRepair {
                    repairStep.transition(.stepForward)
                } else {
                    overview(streak: streak, count: count, today: today)
                        .transition(.opacity)
                }
            }
            .sensoryFeedback(.success, trigger: streak.coveredDays)
        }
    }

    private func overview(streak: Streak, count: Int, today: Day) -> some View {
        let active = streak.isActive(on: today)
        return VStack(spacing: 20) {
            VStack(spacing: 4) {
                Sticker(.flame, size: 92)
                    .saturation(active || count > 0 ? 1 : 0)
                    .opacity(active || count > 0 ? 1 : 0.5)
                Text(count == 1 ? "1 day" : "\(count) days")
                    .font(.system(size: 40, weight: .bold))
                    .contentTransition(.numericText(value: Double(count)))
                Text(subtitle(count: count, studiedToday: active))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 0) {
                ForEach(-6...0, id: \.self) { offset in
                    dayDot(today.adding(offset), isToday: offset == 0, streak: streak)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 14)
            .background(Theme.card, in: .rect(cornerRadius: Theme.tileRadius))

            HStack(spacing: 10) {
                stat("\(max(streak.longest, count))", "Longest streak", systemImage: "trophy.fill", tint: .orange)
                stat("\(streak.freezes)", streak.freezes == 1 ? "Freeze saved" : "Freezes saved",
                     systemImage: "snowflake", tint: Theme.accent)
            }

            if streak.repairableDay(today: today) != nil {
                Button("You missed yesterday. Repair it") {
                    withAnimation(Motion.move) { showRepair = true }
                }
                .buttonStyle(.soft)
            } else {
                Text("Every \(Streak.daysPerFreeze) days in a row earns a freeze. A freeze covers a day you miss.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 8)
            }
        }
    }

    private var repairStep: some View {
        VStack(spacing: 16) {
            Text("A repair fills in yesterday, so your streak carries on as if you had studied. You can do this once every \(Streak.repairCooldown) days.")
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Repair streak") {
                model.repairStreak()
                withAnimation(Motion.move) { showRepair = false }
            }
            .buttonStyle(.primary)
        }
    }

    private func dayDot(_ day: Day, isToday: Bool, streak: Streak) -> some View {
        let studied = streak.activeDays.contains(day)
        let covered = streak.coveredDays.contains(day)
        return VStack(spacing: 6) {
            Text(weekdayInitial(day))
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isToday ? Theme.accent : Color.secondary)
            ZStack {
                if studied {
                    Circle().fill(Theme.buttonGradient)
                    Image(systemName: "checkmark").font(.caption2.bold()).foregroundStyle(.white)
                } else if covered {
                    Circle().fill(Theme.softAccent)
                    Image(systemName: "snowflake").font(.caption2.bold()).foregroundStyle(Theme.accent)
                } else {
                    Circle().fill(Color(.systemFill))
                    if isToday { Circle().strokeBorder(Theme.accent, lineWidth: 2) }
                }
            }
            .frame(width: 28, height: 28)
        }
        .accessibilityElement()
        .accessibilityLabel(weekdayName(day))
        .accessibilityValue(studied ? "Studied" : covered ? "Covered" : isToday ? "Not yet" : "Missed")
    }

    private func stat(_ value: String, _ label: String, systemImage: String, tint: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.14), in: .circle)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(.headline).monospacedDigit()
                Text(label).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Theme.card, in: .rect(cornerRadius: Theme.tileRadius))
    }

    private func subtitle(count: Int, studiedToday: Bool) -> String {
        if studiedToday { return "You have studied today." }
        if count == 0 { return "Finish a lesson to start a streak." }
        return "Study today to keep your streak."
    }

    /// `Day` counts whole days from 1970 in UTC, so its weekday has to be read in UTC too.
    private func date(_ day: Day) -> Date { Date(timeIntervalSince1970: Double(day.ordinal) * 86_400) }

    private func weekdayInitial(_ day: Day) -> String {
        date(day).formatted(Date.FormatStyle(timeZone: .gmt).weekday(.narrow))
    }

    private func weekdayName(_ day: Day) -> String {
        date(day).formatted(Date.FormatStyle(timeZone: .gmt).weekday(.wide))
    }
}
