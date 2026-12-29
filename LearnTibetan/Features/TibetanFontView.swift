import SwiftUI

/// The list of Tibetan fonts, opened from Settings. Each is shown by a sample set in it.
struct TibetanFontView: View {
    @AppStorage(SettingsKey.tibetanFont) private var typeface = TibetanTypeface.standard

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                TitledSection("Handwritten", footer: "The lessons teach the printed letters. Handwriting is easier to read once you know them.") {
                    rows(TibetanTypeface.handwritten)
                }
                TitledSection("Printed") { rows(TibetanTypeface.printed) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(Theme.background)
        .navigationTitle("Tibetan font")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: typeface)
    }

    private func rows(_ options: [TibetanTypeface]) -> some View {
        RowGroup {
            ForEach(options) { option in
                if option != options.first { Divider() }
                TypefaceRow(option: option, isSelected: typeface == option) {
                    withAnimation(Motion.quick) { typeface = option }
                }
            }
        }
    }
}

/// One font in the list: a sample set in that font, and its name.
private struct TypefaceRow: View {
    let option: TibetanTypeface
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    TibetanText("བཀྲ་ཤིས་བདེ་ལེགས།", size: 24, typeface: option)
                        .foregroundStyle(Color.primary)
                        .accessibilityHidden(true)
                    Text("\(option.title) · \(option.detail)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? Theme.accent : Color(.tertiaryLabel))
                    .contentTransition(.symbolEffect(.replace))
            }
            .padding(.vertical, 10)
            .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .accessibilityLabel("\(option.title), \(option.detail)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
