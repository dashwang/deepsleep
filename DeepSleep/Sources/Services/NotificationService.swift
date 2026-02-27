import Foundation
import UserNotifications

@MainActor
final class NotificationService: ObservableObject {
    private let notificationCenter = UNUserNotificationCenter.current()
    
    @Published var isAuthorized = false
    @Published var authorizationStatus: UNAuthorizationStatus = .notDetermined
    
    func requestAuthorization() async throws {
        let granted = try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
        
        let settings = await notificationCenter.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        isAuthorized = granted
        
        if !granted {
            throw NotificationError.notAuthorized
        }
    }
    
    func checkAuthorizationStatus() async {
        let settings = await notificationCenter.notificationSettings()
        authorizationStatus = settings.authorizationStatus
        isAuthorized = settings.authorizationStatus == .authorized
    }
    
    func scheduleBedtimeReminder(
        at bedtime: Date,
        minutesBefore: Int,
        screenTimeWarning: Bool = false
    ) async throws {
        try await notificationCenter.removePendingNotificationRequests(withIdentifiers: ["bedtime-reminder"])
        
        let reminderTime = bedtime.addingTimeInterval(-Double(minutesBefore * 60))
        
        guard reminderTime > Date() else {
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = "该睡觉啦"
        
        if screenTimeWarning {
            content.body = "今天屏幕使用时间较长，建议早点休息哦～"
        } else {
            content.body = "距离你的目标睡觉时间还有 \(minutesBefore) 分钟"
        }
        
        content.sound = .default
        
        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: reminderTime
        )
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "bedtime-reminder",
            content: content,
            trigger: trigger
        )
        
        try await notificationCenter.add(request)
    }
    
    func scheduleDailyReminder(
        hour: Int,
        minute: Int,
        minutesBefore: Int,
        enabled: Bool
    ) async throws {
        try await notificationCenter.removePendingNotificationRequests(withIdentifiers: ["bedtime-reminder"])
        
        guard enabled else { return }
        
        let reminderTime = Calendar.current.date(
            bySettingHour: hour,
            minute: minute - minutesBefore,
            second: 0,
            of: Date()
        ) ?? Date()
        
        let content = UNMutableNotificationContent()
        content.title = "该睡觉啦"
        content.body = "距离你的目标睡觉时间还有 \(minutesBefore) 分钟"
        content.sound = .default
        
        let components = Calendar.current.dateComponents(
            [.hour, .minute],
            from: reminderTime
        )
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "bedtime-reminder",
            content: content,
            trigger: trigger
        )
        
        try await notificationCenter.add(request)
    }
    
    func cancelAllNotifications() async {
        notificationCenter.removeAllPendingNotificationRequests()
    }
}

enum NotificationError: LocalizedError {
    case notAuthorized
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Notification authorization was denied"
        }
    }
}
