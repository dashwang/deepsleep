import SwiftUI

struct SleepDataCard: View {
    let sleepData: SleepData
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.itemSpacing) {
            HStack {
                Image(systemName: "moon.fill")
                    .foregroundColor(Theme.Colors.accent)
                Text("昨晚睡眠")
                    .font(Theme.Font.heading)
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
            }
            
            if sleepData.hasData {
                HStack(spacing: Theme.Spacing.screenPadding) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("睡眠时长")
                            .font(Theme.Font.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(sleepData.durationDisplay)
                            .font(Theme.Font.heading)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("入睡时间")
                            .font(Theme.Font.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(sleepData.asleepStart?.timeString ?? "--:--")
                            .font(Theme.Font.heading)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("起床时间")
                            .font(Theme.Font.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text(sleepData.asleepEnd?.timeString ?? "--:--")
                            .font(Theme.Font.heading)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
            } else {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "moon.zzz")
                            .font(.system(size: 32))
                            .foregroundColor(Theme.Colors.textSecondary)
                        Text("暂无睡眠数据")
                            .font(Theme.Font.body)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Spacer()
                }
                .padding(.vertical, Theme.Spacing.cardPadding)
            }
        }
        .padding(Theme.Spacing.cardPadding)
        .background(Theme.Colors.secondary)
        .cornerRadius(Theme.Spacing.cardCornerRadius)
    }
}

#Preview {
    VStack(spacing: 20) {
        SleepDataCard(sleepData: SleepData(
            date: Date(),
            inBedStart: Date(),
            inBedEnd: Date(),
            asleepStart: Date(),
            asleepEnd: Date(),
            duration: 25200,
            sleepScore: 85
        ))
        
        SleepDataCard(sleepData: .empty)
    }
    .padding()
    .background(Theme.Colors.primary)
}
