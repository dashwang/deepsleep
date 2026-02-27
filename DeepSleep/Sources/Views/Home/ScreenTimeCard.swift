import SwiftUI

struct ScreenTimeCard: View {
    let screenTimeData: ScreenTimeData
    
    private var statusColor: Color {
        screenTimeData.isOverLimit ? Theme.Colors.warning : Theme.Colors.success
    }
    
    private var statusText: String {
        screenTimeData.isOverLimit ? "使用时间过长" : "使用正常"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.itemSpacing) {
            HStack {
                Image(systemName: "iphone.gen3")
                    .foregroundColor(Theme.Colors.accent)
                Text("今日屏幕时间")
                    .font(Theme.Font.heading)
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
            }
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(screenTimeData.durationDisplay)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(statusColor)
                    
                    Text(statusText)
                        .font(Theme.Font.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                if screenTimeData.isOverLimit {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.Colors.warning)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Theme.Colors.success)
                }
            }
            
            if screenTimeData.isOverLimit {
                Text("建议适当休息，让眼睛和身体放松")
                    .font(Theme.Font.caption)
                    .foregroundColor(Theme.Colors.warning)
                    .padding(.top, 4)
            }
        }
        .padding(Theme.Spacing.cardPadding)
        .background(Theme.Colors.secondary)
        .cornerRadius(Theme.Spacing.cardCornerRadius)
    }
}

#Preview {
    VStack(spacing: 20) {
        ScreenTimeCard(screenTimeData: ScreenTimeData(
            date: Date(),
            totalDuration: 7200,
            isOverLimit: true
        ))
        
        ScreenTimeCard(screenTimeData: ScreenTimeData(
            date: Date(),
            totalDuration: 3600,
            isOverLimit: false
        ))
        
        ScreenTimeCard(screenTimeData: .empty)
    }
    .padding()
    .background(Theme.Colors.primary)
}
