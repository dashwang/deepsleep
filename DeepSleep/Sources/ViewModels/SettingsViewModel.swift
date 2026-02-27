import Foundation

@Observable
@MainActor
final class SettingsViewModel {
    let settingsStore: SettingsStore
    let notificationService: NotificationService
    let healthKitService: HealthKitService
    let screenTimeService: ScreenTimeService
    
    var showHealthKitAlert = false
    var showScreenTimeAlert = false
    var showNotificationAlert = false
    
    init(
        settingsStore: SettingsStore = SettingsStore(),
        notificationService: NotificationService = NotificationService(),
        healthKitService: HealthKitService = HealthKitService(),
        screenTimeService: ScreenTimeService = ScreenTimeService()
    ) {
        self.settingsStore = settingsStore
        self.notificationService = notificationService
        self.healthKitService = healthKitService
        self.screenTimeService = screenTimeService
    }
    
    var settings: UserSettings {
        settingsStore.settings
    }
    
    func updateBedtime(_ date: Date) {
        settingsStore.settings.targetBedtime = date
        Task { await scheduleReminder() }
    }
    
    func updateWakeTime(_ date: Date) {
        settingsStore.settings.targetWakeTime = date
    }
    
    func updateNotificationsEnabled(_ enabled: Bool) {
        settingsStore.settings.notificationsEnabled = enabled
        Task { await scheduleReminder() }
    }
    
    func updateReminderMinutes(_ minutes: Int) {
        settingsStore.settings.reminderMinutesBefore = minutes
        Task { await scheduleReminder() }
    }
    
    func requestHealthKitAuthorization() async {
        do {
            try await healthKitService.requestAuthorization()
        } catch {
            showHealthKitAlert = true
        }
    }
    
    func requestScreenTimeAuthorization() async {
        do {
            try await screenTimeService.requestAuthorization()
        } catch {
            showScreenTimeAlert = true
        }
    }
    
    func requestNotificationAuthorization() async {
        do {
            try await notificationService.requestAuthorization()
        } catch {
            showNotificationAlert = true
        }
    }
    
    private func scheduleReminder() async {
        guard settings.notificationsEnabled else {
            await notificationService.cancelAllNotifications()
            return
        }
        
        do {
            await notificationService.scheduleDailyReminder(
                hour: settings.targetBedtimeHour,
                minute: settings.targetBedtimeMinute,
                minutesBefore: settings.reminderMinutesBefore,
                enabled: settings.notificationsEnabled
            )
        } catch {
            print("Failed to schedule reminder: \(error)")
        }
    }
    
    func checkAllPermissions() async {
        await notificationService.checkAuthorizationStatus()
        healthKitService.checkAuthorizationStatus()
        screenTimeService.checkAuthorizationStatus()
    }
}
