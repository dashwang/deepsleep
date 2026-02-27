import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("首页", systemImage: "bed.double.fill")
                }
                .tag(0)
            
            InsightsView()
                .tabItem {
                    Label("报告", systemImage: "brain.head.profile")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .tint(Theme.Colors.accent)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
