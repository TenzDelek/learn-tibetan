import SwiftUI

/// Asked once, on first launch. The answer only sets a few defaults and can be changed later.
struct OnboardingView: View {
    @AppStorage(SettingsKey.profile) private var profile = ""
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @State private var choice: LearnerProfile?

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                TibetanText("བོད་ཡིག", size: 44).foregroundStyle(Theme.accent)
                Text("Learn to read and speak Tibetan").font(.largeTitle.bold())
                    .fixedSize(horizontal: false, vertical: true)
                Text("What brings you here?").font(.title3).foregroundStyle(.secondary)
            }
            .padding(.top, 24)

            VStack(spacing: 12) {
                ForEach(LearnerProfile.allCases) { option in
                    Button {
                        choice = option
                    } label: {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: choice == option ? "largecircle.fill.circle" : "circle")
                                .font(.title3)
                                .foregroundStyle(choice == option ? Theme.accent : .secondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(option.title).font(.headline)
                                Text(option.detail).font(.subheadline).foregroundStyle(.secondary)
                            }
                            .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                        .multilineTextAlignment(.leading)
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: Theme.cornerRadius))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                                .strokeBorder(choice == option ? Theme.accent : .clear, lineWidth: 2)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            Spacer()
            Button("Continue") {
                guard let choice else { return }
                showPhonetic = choice.showsPhoneticByDefault
                profile = choice.rawValue
            }
            .buttonStyle(.primary)
            .disabled(choice == nil)
        }
        .padding(20)
        .background(Color(.systemGroupedBackground))
        .sensoryFeedback(.selection, trigger: choice)
    }
}
