import Foundation

@Observable
@MainActor
final class InsightsViewModel {
    let healthKitService: HealthKitService
    let screenTimeService: ScreenTimeService
    let settingsStore: SettingsStore
    
    var todayReport: AIRecord = .placeholder
    var isLoading = false
    var hasGeneratedReport = false
    
    init(
        healthKitService: HealthKitService = HealthKitService(),
        screenTimeService: ScreenTimeService = ScreenTimeService(),
        settingsStore: SettingsStore = SettingsStore()
    ) {
        self.healthKitService = healthKitService
        self.screenTimeService = screenTimeService
        self.settingsStore = settingsStore
    }
    
    func generateReport() async {
        guard !hasGeneratedReport else { return }
        
        isLoading = true
        
        var sleepDuration = "未知"
        var sleepScore = 0
        var screenTime = "未知"
        
        do {
            let sleepData = try await healthKitService.fetchLastNightSleep()
            sleepDuration = sleepData.durationDisplay
            sleepScore = sleepData.sleepScore
        } catch {
            sleepDuration = "无法获取"
        }
        
        do {
            let screenTimeData = try await screenTimeService.fetchTodayScreenTime()
            screenTime = screenTimeData.durationDisplay
        } catch {
            screenTime = "无法获取"
        }
        
        let report = generateAIRepport(
            sleepDuration: sleepDuration,
            sleepScore: sleepScore,
            screenTime: screenTime
        )
        
        todayReport = report
        hasGeneratedReport = true
        isLoading = false
    }
    
    private func generateAIRepport(
        sleepDuration: String,
        sleepScore: Int,
        screenTime: String
    ) -> AIRecord {
        var summary: String
        var suggestions: [String]
        var precautions: String
        
        if sleepScore >= 80 {
            summary = "昨晚睡眠质量很棒！继续保持～"
            suggestions = ["保持规律的作息时间", "睡前避免使用电子设备"]
        } else if sleepScore >= 60 {
            summary = "昨晚睡眠还可以，但有提升空间"
            suggestions = ["尝试提前30分钟上床", "睡前可以做些放松活动"]
        } else {
            summary = "昨晚睡眠质量较差，建议关注一下"
            suggestions = ["尽量在23点前入睡", "睡前避免咖啡因和酒精", "保持卧室凉爽黑暗"]
        }
        
        precautions = "睡前1小时远离手机和平板"
        
        return AIRecord(
            date: Date(),
            summary: summary,
            suggestions: suggestions,
            precautions: precautions
        )
    }
    
    func refreshReport() async {
        hasGeneratedReport = false
        await generateReport()
    }
}
