import SwiftUI

enum AppTab: Hashable {
    case home, draw, about, settings
}

/// The app's four screens behind the floating tab bar. Home, Draw and About share the bar;
/// Settings sits apart from them as the round button at its trailing end.
struct MainTabs: View {
    @State var tab: AppTab = .home

    var body: some View {
        TabView(selection: $tab) {
            Tab("Home", systemImage: "house.fill", value: .home) { HomeView() }
            Tab("Draw", systemImage: "pencil.and.scribble", value: .draw) { DrawView() }
            Tab("About", systemImage: "info.circle.fill", value: .about) { AboutView() }
            // The search role is what makes the system draw a tab on its own, away from the
            // others. Nothing here is searchable, so it behaves as an ordinary tab.
            Tab("Settings", systemImage: "gearshape.fill", value: .settings, role: .search) { SettingsView() }
        }
    }
}
