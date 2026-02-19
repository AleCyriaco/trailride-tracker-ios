import SwiftUI

struct ContentView: View {
    @Environment(AppDependencies.self) private var deps
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            LiveRideView()
                .tabItem {
                    Label("Ride", systemImage: "bicycle")
                }
                .tag(0)

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
                .tag(1)

            CompareView()
                .tabItem {
                    Label("Compare", systemImage: "chart.bar.xaxis")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(3)
        }
        .tint(AppTheme.primaryGreen)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithDefaultBackground()
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
