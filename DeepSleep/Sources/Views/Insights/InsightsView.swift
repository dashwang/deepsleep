import SwiftUI

struct InsightsView: View {
    @State private var viewModel = InsightsViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.itemSpacing) {
                    AIReportCard(report: viewModel.todayReport, isLoading: viewModel.isLoading)
                }
                .padding(.horizontal, Theme.Spacing.screenPadding)
            }
            .background(Theme.Colors.primary)
            .navigationTitle("AI 报告")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Theme.Colors.primary, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                await viewModel.generateReport()
            }
            .refreshable {
                await viewModel.refreshReport()
            }
        }
    }
}

#Preview {
    InsightsView()
        .preferredColorScheme(.dark)
}
