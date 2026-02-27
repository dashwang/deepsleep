import SwiftUI

struct AIReportCard: View {
    let report: AIRecord
    let isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.itemSpacing) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(Theme.Colors.accent)
                Text("今日睡眠分析")
                    .font(Theme.Font.heading)
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
                
                if isLoading {
                    ProgressView()
                        .tint(Theme.Colors.accent)
                }
            }
            
            Text(report.summary)
                .font(Theme.Font.body)
                .foregroundColor(Theme.Colors.textPrimary)
                .padding(.vertical, 4)
            
            Divider()
                .background(Theme.Colors.textSecondary.opacity(0.3))
            
            VStack(alignment: .leading, spacing: 8) {
                Text("建议")
                    .font(Theme.Font.heading)
                    .foregroundColor(Theme.Colors.success)
                
                ForEach(report.suggestions, id: \.self) { suggestion in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Theme.Colors.success)
                            .font(.system(size: 14))
                        Text(suggestion)
                            .font(Theme.Font.body)
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
            }
            
            Divider()
                .background(Theme.Colors.textSecondary.opacity(0.3))
            
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(Theme.Colors.warning)
                    .font(.system(size: 14))
                Text(report.precautions)
                    .font(Theme.Font.body)
                    .foregroundColor(Theme.Colors.warning)
            }
            
            Text("数据更新于 \(report.date.timeString)")
                .font(Theme.Font.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .padding(.top, 4)
        }
        .padding(Theme.Spacing.cardPadding)
        .background(Theme.Colors.secondary)
        .cornerRadius(Theme.Spacing.cardCornerRadius)
    }
}

#Preview {
    VStack(spacing: 20) {
        AIReportCard(report: .placeholder, isLoading: true)
        AIReportCard(report: AIRecord(
            date: Date(),
            summary: "昨晚睡眠质量很棒！继续保持～",
            suggestions: ["保持规律的作息时间", "睡前避免使用电子设备"],
            precautions: "睡前1小时远离手机和平板"
        ), isLoading: false)
    }
    .padding()
    .background(Theme.Colors.primary)
}
