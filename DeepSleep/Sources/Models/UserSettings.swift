import Foundation

struct UserSettings: Codable, Equatable {
    var targetBedtimeHour: Int
    var targetBedtimeMinute: Int
    var targetWakeTimeHour: Int
    var targetWakeTimeMinute: Int
    var notificationsEnabled: Bool
    var reminderMinutesBefore: Int
    var hasCompletedOnboarding: Bool
    
    static let `default` = UserSettings(
        targetBedtimeHour: 22,
        targetBedtimeMinute: 0,
        targetWakeTimeHour: 7,
        targetWakeTimeMinute: 0,
        notificationsEnabled: true,
        reminderMinutesBefore: 30,
        hasCompletedOnboarding: false
    )
    
    var targetBedtime: Date {
        get {
            Calendar.current.date(bySettingHour: targetBedtimeHour, minute: targetBedtimeMinute, second: 0, of: Date()) ?? Date()
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            targetBedtimeHour = components.hour ?? 22
            targetBedtimeMinute = components.minute ?? 0
        }
    }
    
    var targetWakeTime: Date {
        get {
            Calendar.current.date(bySettingHour: targetWakeTimeHour, minute: targetWakeTimeMinute, second: 0, of: Date()) ?? Date()
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            targetWakeTimeHour = components.hour ?? 7
            targetWakeTimeMinute = components.minute ?? 0
        }
    }
}

final class SettingsStore: Observable {
    private let userDefaults = UserDefaults.standard
    private let settingsKey = "com.deepsleep.settings"
    
    @Published var settings: UserSettings {
        didSet {
            save()
        }
    }
    
    init() {
        if let data = userDefaults.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(UserSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = .default
        }
    }
    
    private func save() {
        if let encoded = try? JSONEncoder().encode(settings) {
            userDefaults.set(encoded, forKey: settingsKey)
        }
    }
    
    func reset() {
        settings = .default
    }
}
