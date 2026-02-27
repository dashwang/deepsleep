import Foundation

struct SleepData: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let inBedStart: Date?
    let inBedEnd: Date?
    let asleepStart: Date?
    let asleepEnd: Date?
    let duration: TimeInterval
    let sleepScore: Int
    
    var durationDisplay: String {
        duration.displayString
    }
    
    var inBedTimeString: String? {
        guard let start = inBedStart, let end = inBedEnd else { return nil }
        return "\(start.timeString) - \(end.timeString)"
    }
    
    var hasData: Bool {
        duration > 0
    }
    
    static let empty = SleepData(
        date: Date(),
        inBedStart: nil,
        inBedEnd: nil,
        asleepStart: nil,
        asleepEnd: nil,
        duration: 0,
        sleepScore: 0
    )
}

struct ScreenTimeData: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let totalDuration: TimeInterval
    let isOverLimit: Bool
    
    var durationDisplay: String {
        totalDuration.displayString
    }
    
    static let empty = ScreenTimeData(
        date: Date(),
        totalDuration: 0,
        isOverLimit: false
    )
}

struct BedtimeRecommendation: Identifiable, Equatable {
    let id = UUID()
    let targetBedtime: Date
    let targetWakeTime: Date
    let recommendedBedtime: Date
    
    var bedtimeDisplay: String {
        targetBedtime.timeString
    }
    
    var wakeTimeDisplay: String {
        targetWakeTime.timeString
    }
    
    static let `default` = BedtimeRecommendation(
        targetBedtime: Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date(),
        targetWakeTime: Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date(),
        recommendedBedtime: Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date()
    )
}

struct AIRecord: Identifiable, Equatable {
    let id = UUID()
    let date: Date
    let summary: String
    let suggestions: [String]
    let precautions: String
    
    static let placeholder = AIRecord(
        date: Date(),
        summary: "昨晚睡眠数据获取中...",
        suggestions: ["确保卧室光线昏暗", "睡前30分钟远离电子设备"],
        precautions: "睡前避免摄入咖啡因"
    )
}
