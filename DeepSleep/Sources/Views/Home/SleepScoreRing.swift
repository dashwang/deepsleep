import SwiftUI

struct SleepScoreRing: View {
    let score: Int
    
    private var color: Color {
        if score >= 80 {
            return Theme.Colors.success
        } else if score >= 60 {
            return Theme.Colors.accent
        } else {
            return Theme.Colors.warning
        }
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.Colors.secondary, lineWidth: 20)
            
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: 20, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1), value: score)
            
            VStack(spacing: 4) {
                Text("\(score)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(Theme.Colors.textPrimary)
                
                Text("睡眠分数")
                    .font(Theme.Font.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .frame(width: 200, height: 200)
    }
}

#Preview {
    VStack(spacing: 40) {
        SleepScoreRing(score: 85)
        SleepScoreRing(score: 65)
        SleepScoreRing(score: 45)
    }
    .padding()
    .background(Theme.Colors.primary)
}
