import SwiftUI

/// What the app is, what it promises, and whose work it is built on.
struct AboutView: View {
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Text("About").font(.largeTitle.bold())

                VStack(spacing: 6) {
                    Sticker(.snowMountain, size: 96)
                    Text("Learn Tibetan").font(.title2.bold())
                    Text("Version \(version)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("From the first letter to reading and saying real words. The script comes first, in the order textbooks teach it, then everyday spoken Lhasa Tibetan.")
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity)
                .card(padding: 22)

                TitledSection("What to expect") {
                    RowGroup {
                        row("Works offline", systemImage: "wifi.slash")
                        RowDivider()
                        row("No account to create", systemImage: "person.crop.circle.badge.xmark")
                        RowDivider()
                        row("No ads", systemImage: "hand.raised.fill")
                    }
                }

                TitledSection("Credits") {
                    Text("Noto Serif Tibetan © The Noto Project Authors, used under the SIL Open Font License 1.1. Review scheduling by swift-fsrs (MIT licence).")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .card(padding: 16, radius: Theme.tileRadius + 4)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 32)
        }
        .background(Theme.background)
        .statusBarFade()
    }

    private func row(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 12) {
            RowIcon(systemImage)
            Text(title)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 52)
    }
}
