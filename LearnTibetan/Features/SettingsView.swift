import TibetanCore
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage(SettingsKey.profile) private var profile = ""
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @AppStorage(SettingsKey.showWylie) private var showWylie = false
    @AppStorage(SettingsKey.reminderEnabled) private var reminderEnabled = false
    @AppStorage(SettingsKey.reminderMinutes) private var reminderMinutes = 19 * 60
    @State private var reminderDenied = false
    @State private var confirmReset = false

    private var reminderTime: Binding<Date> {
        Binding {
            Calendar.current.date(bySettingHour: reminderMinutes / 60, minute: reminderMinutes % 60, second: 0, of: .now) ?? .now
        } set: { date in
            let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
            reminderMinutes = (parts.hour ?? 19) * 60 + (parts.minute ?? 0)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    HStack {
                        Text("Settings").font(.largeTitle.bold())
                        Spacer()
                        CircleIconButton(systemImage: "xmark", label: "Close") { dismiss() }
                    }
                    .padding(.trailing, -4)

                    section("Reading help", footer: "Pronunciation is always shown for items that have no recording yet.") {
                        group {
                            toggleRow("Show pronunciation", systemImage: "character.bubble.fill", isOn: $showPhonetic)
                            rowDivider
                            toggleRow("Show Wylie spelling", systemImage: "textformat.abc", isOn: $showWylie)
                        }
                    }

                    section("About you") {
                        VStack(spacing: 8) {
                            ForEach(LearnerProfile.allCases) { option in
                                ProfileOptionRow(option: option, isSelected: profile == option.rawValue, showsDetail: false) {
                                    withAnimation(Motion.quick) { profile = option.rawValue }
                                }
                            }
                        }
                    }

                    section("Reminder", footer: reminderDenied
                            ? "Notifications are turned off for this app. You can allow them in the Settings app." : nil) {
                        group {
                            toggleRow("Daily reminder", systemImage: "bell.fill", isOn: $reminderEnabled.animation(Motion.move))
                            if reminderEnabled {
                                rowDivider
                                DatePicker("Time", selection: reminderTime, displayedComponents: .hourAndMinute)
                                    .padding(.leading, 44)
                                    .frame(minHeight: 52)
                                    .transition(.opacity)
                            }
                        }
                    }

                    #if DEBUG
                    section("Content tools") {
                        group {
                            NavigationLink { StrokeAuthoringView() } label: { linkRow("Draw stroke order", systemImage: "pencil.tip") }
                            rowDivider
                            NavigationLink { ContentReportView() } label: { linkRow("Content report", systemImage: "list.bullet.clipboard.fill") }
                        }
                    }
                    #endif

                    section("Credits") {
                        Text("Noto Serif Tibetan © The Noto Project Authors, used under the SIL Open Font License 1.1. Review scheduling by swift-fsrs (MIT licence).")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .card(padding: 16, radius: Theme.tileRadius + 4)
                    }

                    Button("Reset all progress") { confirmReset = true }
                        .buttonStyle(.soft(tint: .red))
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
            .background(Theme.background)
            .toolbar(.hidden, for: .navigationBar)
            .sensoryFeedback(.selection, trigger: profile)
            .onChange(of: reminderEnabled) { _, _ in updateReminder() }
            .onChange(of: reminderMinutes) { _, _ in updateReminder() }
            .sheet(isPresented: $confirmReset) {
                Tray {
                    VStack(alignment: .leading, spacing: 18) {
                        TrayHeader(title: "Reset all progress?") { confirmReset = false }
                        Text("Completed lessons, review history and your streak will be erased. This cannot be undone.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        VStack(spacing: 10) {
                            Button("Keep my progress") { confirmReset = false }.buttonStyle(.primary)
                            Button("Erase everything") {
                                ProgressStore(context: context, scheduler: model.scheduler).reset()
                                model.resetStreak()
                                confirmReset = false
                            }
                            .buttonStyle(.soft(tint: .red))
                        }
                    }
                }
            }
        }
        .brandStyle()
    }

    // MARK: Building blocks

    private func section(_ title: String, footer: String? = nil, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).padding(.leading, 4)
            content()
            if let footer {
                Text(footer).font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 4)
            }
        }
    }

    /// Rows that belong together, on one card.
    private func group(@ViewBuilder content: () -> some View) -> some View {
        VStack(spacing: 0) { content() }
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .background(Theme.card, in: .rect(cornerRadius: Theme.tileRadius + 4))
    }

    private var rowDivider: some View {
        Divider().padding(.leading, 44)
    }

    private func rowIcon(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: 32, height: 32)
            .background(Theme.softAccent, in: .circle)
    }

    private func toggleRow(_ title: String, systemImage: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 12) {
                rowIcon(systemImage)
                Text(title)
            }
        }
        .frame(minHeight: 52)
    }

    private func linkRow(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            rowIcon(systemImage)
            Text(title).foregroundStyle(Color.primary)
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.tertiary)
        }
        .frame(minHeight: 52)
        .contentShape(.rect)
    }

    private func updateReminder() {
        guard reminderEnabled else {
            Reminder.disable()
            reminderDenied = false
            return
        }
        Task {
            let allowed = await Reminder.enable(minutesAfterMidnight: reminderMinutes)
            reminderDenied = !allowed
            if !allowed { reminderEnabled = false }
        }
    }
}

#if DEBUG
/// Debug-only list of what still has to be recorded and drawn, and any content problems.
struct ContentReportView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let items = model.course.allItems
        let noAudio = items.filter { !model.files.hasAudio(for: $0.id) }
        let noSlow = items.filter { !model.files.hasAudio(for: $0.id, .slow) }
        let letters = items.filter { $0.kind == .letter }
        let noStrokes = letters.filter { model.strokes.glyph(for: $0.id) == nil }
        List {
            Section("Summary") {
                LabeledContent("Items", value: "\(items.count)")
                LabeledContent("Missing recording", value: "\(noAudio.count)")
                LabeledContent("Missing slow recording", value: "\(noSlow.count)")
                LabeledContent("Letters without stroke order", value: "\(noStrokes.count) of \(letters.count)")
            }
            if !model.course.issues.isEmpty {
                Section("Problems") {
                    ForEach(model.course.issues, id: \.self) { Text($0.description).font(.footnote) }
                }
            }
            Section("Recordings to make") {
                ForEach(noAudio) { item in
                    HStack {
                        TibetanText(item.tibetan, size: 18)
                        Spacer()
                        Text("\(item.id).m4a").font(.caption.monospaced()).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Content report")
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
