import SwiftUI
import Inject

/// Bottom tab: Home (focus), Sessions (focus history), Settings.
struct MainTabView: View {
    @ObserveInjection var inject
    @ObservedObject var focusSessionStore: FocusSessionStore
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeContainerView(focusSessionStore: focusSessionStore)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            SessionHistoryView(focusSessionStore: focusSessionStore)
                .tabItem {
                    Label("Sessions", systemImage: "list.bullet.clipboard.fill")
                }
                .tag(1)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(FockyTheme.accent)
        .enableInjection()
    }
}

#Preview {
    MainTabView(focusSessionStore: FocusSessionStore())
}
