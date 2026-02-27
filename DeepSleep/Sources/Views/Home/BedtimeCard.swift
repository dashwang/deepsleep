import SwiftUI

struct BedtimeCard: View {
    let recommendation: BedtimeRecommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.itemSpacing) {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundColor(Theme.Colors.accent)
                Text("推荐 bedtime")
                    .font(Theme.Font.heading)
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("目标睡觉时间")
                        .font(Theme.Font.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text(recommendation.bedtimeDisplay)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.Colors.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("起床时间")
                        .font(Theme.Font.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    Text(recommendation.wakeTimeDisplay)
                        .font(Theme.Font.heading)
                        .foregroundColor(Theme.Colors.textPrimary)
                }
            }
            
            Divider()
                .background(Theme.Colors.textSecondary.opacity(0.3))
            
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Theme.Colors.success)
                Text("建议睡足 7-9 小时以获得最佳休息")
                    .font(Theme.Font.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.cardPadding)
        .background(Theme.Colors.secondary)
        .cornerRadius(Theme.Spacing.cardCornerRadius)
    }
}

#Preview {
    BedtimeCard(recommendation: .default)
        .padding()
        .background(Theme.Colors.primary)
}
