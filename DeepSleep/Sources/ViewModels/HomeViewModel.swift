import Foundation

@Observable
@MainActor
final class HomeViewModel {
    let healthKitService: HealthKitService
    let screenTimeService: ScreenTimeService
    let notificationService: NotificationService
    let settingsStore: SettingsStore
    
    var sleepData: SleepData = .empty
    var screenTimeData: ScreenTimeData = .empty
    var bedtimeRecommendation: BedtimeRecommendation = .default
    
    var isLoading = false
    var errorMessage: String?
    
    init(
        healthKitService: HealthKitService = HealthKitService(),
        screenTimeService: ScreenTimeService = ScreenTimeService(),
        notificationService: NotificationService = NotificationService(),
        settingsStore: SettingsStore = SettingsStore()
    ) {
        self.healthKitService = healthKitService
        self.screenTimeService = screenTimeService
        self.notificationService = notificationService
        self.settingsStore = settingsStore
    }
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.fetchSleepData() }
            group.addTask { await self.fetchScreenTime() }
        }
        
        updateBedtimeRecommendation()
        
        isLoading = false
    }
    
    private func fetchSleepData() async {
        do {
            if !healthKitService.isAuthorized {
                try await healthKitService.requestAuthorization()
            }
            sleepData = try await healthKitService.fetchLastNightSleep()
        } catch {
            errorMessage = "无法获取睡眠数据"
        }
    }
    
    private func fetchScreenTime() async {
        do {
            if !screenTimeService.isAuthorized {
                try await screenTimeService.requestAuthorization()
            }
            screenTimeData = try await screenTimeService.fetchTodayScreenTime()
        } catch {
            screenTimeData = .empty
        }
    }
    
    private func updateBedtimeRecommendation() {
        let settings = settingsStore.settings
        bedtimeRecommendation = BedtimeRecommendation(
            targetBedtime: settings.targetBedtime,
            targetWakeTime: settings.targetWakeTime,
            recommendedBedtime: settings.targetBedtime
        )
    }
    
    func scheduleReminder() async {
        guard settingsStore.settings.notificationsEnabled else { return }
        
        do {
            if !notificationService.isAuthorized {
                try await notificationService.requestAuthorization()
            }
            
            let settings = settingsStore.settings
            await notificationService.scheduleDailyReminder(
                hour: settings.targetBedtimeHour,
                minute: settings.targetBedtimeMinute,
                minutesBefore: settings.reminderMinutesBefore,
                enabled: settings.notificationsEnabled
            )
        } catch {
            errorMessage = "无法设置提醒"
        }
    }
}
