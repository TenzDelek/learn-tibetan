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
            Form {
                Section {
                    Toggle("Show pronunciation", isOn: $showPhonetic)
                    Toggle("Show Wylie spelling", isOn: $showWylie)
                } header: {
                    Text("Reading help")
                } footer: {
                    Text("Pronunciation is always shown for items that have no recording yet.")
                }

                Section("About you") {
                    Picker("I am here because", selection: $profile) {
                        ForEach(LearnerProfile.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section {
                    Toggle("Daily reminder", isOn: $reminderEnabled)
                    if reminderEnabled {
                        DatePicker("Time", selection: reminderTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    if reminderDenied {
                        Text("Notifications are turned off for this app. You can allow them in the Settings app.")
                    }
                }

                #if DEBUG
                Section("Content tools") {
                    NavigationLink("Draw stroke order") { StrokeAuthoringView() }
                    NavigationLink("Content report") { ContentReportView() }
                }
                #endif

                Section {
                    Button("Reset all progress", role: .destructive) { confirmReset = true }
                }

                Section("Credits") {
                    LabeledContent("Tibetan font", value: "Noto Serif Tibetan")
                    Text("Noto Serif Tibetan © The Noto Project Authors, used under the SIL Open Font License 1.1. Review scheduling by swift-fsrs (MIT licence).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
            .onChange(of: reminderEnabled) { _, _ in updateReminder() }
            .onChange(of: reminderMinutes) { _, _ in updateReminder() }
            .confirmationDialog("Reset all progress?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive) {
                    ProgressStore(context: context, scheduler: model.scheduler).reset()
                    model.resetStreak()
                }
            } message: {
                Text("Completed lessons, review history and your streak will be erased. This cannot be undone.")
            }
        }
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
