import SwiftUI

struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @State private var isRefreshing = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.itemSpacing) {
                    SleepScoreRing(score: viewModel.sleepData.sleepScore)
                        .padding(.vertical, Theme.Spacing.itemSpacing)
                    
                    SleepDataCard(sleepData: viewModel.sleepData)
                    
                    ScreenTimeCard(screenTimeData: viewModel.screenTimeData)
                    
                    BedtimeCard(recommendation: viewModel.bedtimeRecommendation)
                }
                .padding(.horizontal, Theme.Spacing.screenPadding)
            }
            .background(Theme.Colors.primary)
            .navigationTitle("DeepSleep")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Theme.Colors.primary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .refreshable {
                await viewModel.loadData()
            }
            .task {
                await viewModel.loadData()
            }
        }
    }
}

#Preview {
    HomeView()
        .preferredColorScheme(.dark)
}
