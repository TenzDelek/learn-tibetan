import TibetanCore
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @AppStorage(SettingsKey.profile) private var profile = ""
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @AppStorage(SettingsKey.showWylie) private var showWylie = false
    @AppStorage(SettingsKey.tibetanFont) private var typeface = TibetanTypeface.standard
    @AppStorage(SettingsKey.reminderEnabled) private var reminderEnabled = false
    @AppStorage(SettingsKey.reminderMinutes) private var reminderMinutes = 19 * 60
    @State private var reminderDenied = false
    @State private var confirmReset = false
    @State private var showProfile = false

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
                    Text("Settings").font(.largeTitle.bold())

                    TitledSection("Reading help", footer: "Pronunciation is always shown for items that have no recording yet.") {
                        RowGroup {
                            toggleRow("Show pronunciation", systemImage: "character.bubble.fill", isOn: $showPhonetic)
                            RowDivider()
                            toggleRow("Show Wylie spelling", systemImage: "textformat.abc", isOn: $showWylie)
                        }
                    }

                    TitledSection("Appearance") {
                        RowGroup {
                            NavigationLink { TibetanFontView() } label: {
                                linkRow("Tibetan font", systemImage: "textformat", value: typeface.title)
                            }
                        }
                    }

                    TitledSection("About you") {
                        RowGroup {
                            Button { showProfile = true } label: { profileRow }
                                .accessibilityHint("Opens the choices")
                        }
                    }

                    TitledSection("Reminder", footer: reminderDenied
                            ? "Notifications are turned off for this app. You can allow them in the Settings app." : nil) {
                        RowGroup {
                            toggleRow("Daily reminder", systemImage: "bell.fill", isOn: $reminderEnabled.animation(Motion.move))
                            if reminderEnabled {
                                RowDivider()
                                DatePicker("Time", selection: reminderTime, displayedComponents: .hourAndMinute)
                                    .padding(.leading, 44)
                                    .frame(minHeight: 52)
                                    .transition(.opacity)
                            }
                        }
                    }

                    #if DEBUG
                    TitledSection("Content tools") {
                        RowGroup {
                            NavigationLink { StrokeAuthoringView() } label: { linkRow("Draw stroke order", systemImage: "pencil.tip") }
                            RowDivider()
                            NavigationLink { ContentReportView() } label: { linkRow("Content report", systemImage: "list.bullet.clipboard.fill") }
                        }
                    }
                    #endif

                    Button("Reset all progress") { confirmReset = true }
                        .buttonStyle(.soft(tint: .red))
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
            .background(Theme.background)
            .statusBarFade()
            .toolbar(.hidden, for: .navigationBar)
            .sensoryFeedback(.selection, trigger: profile)
            .onChange(of: reminderEnabled) { _, _ in updateReminder() }
            .onChange(of: reminderMinutes) { _, _ in updateReminder() }
            .sheet(isPresented: $showProfile) { ProfileTray() }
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
    }

    // MARK: Building blocks

    private func toggleRow(_ title: String, systemImage: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            HStack(spacing: 12) {
                RowIcon(systemImage)
                Text(title)
            }
        }
        .frame(minHeight: 52)
    }

    private func linkRow(_ title: String, systemImage: String, value: String? = nil) -> some View {
        HStack(spacing: 12) {
            RowIcon(systemImage)
            Text(title).foregroundStyle(Color.primary).fixedSize()
            Spacer(minLength: 0)
            // A long value shrinks to stay on the title's line.
            if let value { Text(value).foregroundStyle(Color(.secondaryLabel)).lineLimit(1).minimumScaleFactor(0.7) }
            Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(.tertiary)
        }
        .frame(minHeight: 52)
        .contentShape(.rect)
    }

    /// The learner's answer from first launch. Tapping it opens the choices in a tray.
    private var profileRow: some View {
        let chosen = LearnerProfile(rawValue: profile)
        return HStack(spacing: 12) {
            Sticker(chosen?.sticker ?? .sprout, size: 32)
            Text(chosen?.title ?? "Tell us about you")
                .foregroundStyle(Color.primary)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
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

/// The tray for changing the answer given on first launch. Choosing one closes it.
struct ProfileTray: View {
    @AppStorage(SettingsKey.profile) private var profile = ""
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Tray {
            VStack(alignment: .leading, spacing: 18) {
                TrayHeader(title: "About you") { dismiss() }
                VStack(spacing: 8) {
                    ForEach(LearnerProfile.allCases) { option in
                        ProfileOptionRow(option: option, isSelected: profile == option.rawValue) {
                            withAnimation(Motion.quick) { profile = option.rawValue }
                            Task {
                                // Long enough to see the checkmark land before the tray leaves.
                                try? await Task.sleep(for: .milliseconds(280))
                                dismiss()
                            }
                        }
                    }
                }
            }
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
