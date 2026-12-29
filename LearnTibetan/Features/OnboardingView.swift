import SwiftUI

/// Shown once, on first launch: a welcome, then one question. The answer only sets a few
/// defaults and can be changed later in Settings.
struct OnboardingView: View {
    /// Opens on the question; used only to look at that step while developing.
    var startAtQuestion = false

    @AppStorage(SettingsKey.profile) private var profile = ""
    @AppStorage(SettingsKey.showPhonetic) private var showPhonetic = true
    @State private var askingQuestion = false
    @State private var choice: LearnerProfile?
    @State private var appeared = false

    var body: some View {
        ZStack {
            if askingQuestion {
                question.transition(.stepForward)
            } else {
                welcome.transition(.stepForward)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            // A wash of the brand's light blue behind the artwork, fading into the page.
            LinearGradient(colors: [Theme.sky.opacity(0.45), Theme.sky.opacity(0)],
                           startPoint: .top, endPoint: .center)
                .ignoresSafeArea()
                .background(Theme.background)
        }
        .sensoryFeedback(.selection, trigger: choice)
        .onAppear {
            if startAtQuestion { askingQuestion = true }
            appeared = true
        }
    }

    // MARK: Welcome

    private var welcome: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 20)
            ZStack(alignment: .bottomTrailing) {
                Sticker(.snowMountain, size: 210)
                    .modifier(Floating(distance: 4, duration: 3.2))
                Sticker(.yak, size: 104)
                    .offset(x: 34, y: 18)
                    .modifier(Floating(distance: 3, duration: 2.4))
            }
            .entrance(0, shown: appeared)
            Spacer(minLength: 28)
            VStack(spacing: 10) {
                TibetanText("བོད་ཡིག", size: 30)
                    .foregroundStyle(Theme.accent)
                    .entrance(1, shown: appeared)
                Text("Learn to read and speak Tibetan")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .entrance(2, shown: appeared)
                Text("From the first letter to real words, a few minutes at a time.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .entrance(3, shown: appeared)
            }
            Spacer(minLength: 28)
            VStack(spacing: 14) {
                Button("Get started") {
                    withAnimation(Motion.step) { askingQuestion = true }
                }
                .buttonStyle(.primary)
                Text("Works offline · No account · No ads")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .entrance(4, shown: appeared)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
    }

    // MARK: The question

    private var question: some View {
        VStack(alignment: .leading, spacing: 22) {
            CircleIconButton(systemImage: "chevron.left", label: "Back") {
                withAnimation(Motion.step) { askingQuestion = false }
            }
            .padding(.leading, -4)

            VStack(alignment: .leading, spacing: 6) {
                Text("What brings you here?").font(.largeTitle.bold())
                    .fixedSize(horizontal: false, vertical: true)
                Text("This only sets a few defaults. You can change it later.")
                    .font(.body).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(spacing: 10) {
                ForEach(LearnerProfile.allCases) { option in
                    ProfileOptionRow(option: option, isSelected: choice == option) {
                        withAnimation(Motion.quick) { choice = option }
                    }
                }
            }
            Spacer(minLength: 0)
            Button {
                guard let choice else { return }
                showPhonetic = choice.showsPhoneticByDefault
                withAnimation(Motion.step) { profile = choice.rawValue }
            } label: {
                MorphingLabel(choice == nil ? "Choose one" : "Continue")
            }
            .buttonStyle(.primary)
            .disabled(choice == nil)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 12)
    }
}

extension LearnerProfile {
    var sticker: Sticker.Kind {
        switch self {
        case .heritage: .heart
        case .beginner: .sprout
        case .reader: .openBook
        }
    }
}

/// One answer to "what brings you here": a sticker, a title and a line of detail. Used on first
/// launch and again in Settings.
struct ProfileOptionRow: View {
    let option: LearnerProfile
    let isSelected: Bool
    var showsDetail = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Sticker(option.sticker, size: showsDetail ? 48 : 36)
                    .scaleEffect(isSelected ? 1.12 : 1)
                    .rotationEffect(.degrees(isSelected ? -6 : 0))
                    .animation(Motion.pop, value: isSelected)
                VStack(alignment: .leading, spacing: 3) {
                    Text(option.title).font(.headline)
                    if showsDetail {
                        Text(option.detail).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Color(.tertiaryLabel))
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(showsDetail ? 16 : 12)
            .background(isSelected ? Theme.softAccent : Theme.card, in: .rect(cornerRadius: Theme.tileRadius + 4))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.tileRadius + 4)
                    .strokeBorder(Theme.accent, lineWidth: 2)
                    .opacity(isSelected ? 1 : 0)
            }
        }
        .buttonStyle(.pressable)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
