import Foundation
import FamilyControls
import DeviceActivity

@MainActor
final class ScreenTimeService: ObservableObject {
    private let center = AuthorizationCenter.shared
    
    @Published var isAuthorized = false
    @Published var isAvailable = true
    
    func requestAuthorization() async throws {
        do {
            try await center.requestAuthorization(for: .individual)
            isAuthorized = true
        } catch {
            isAuthorized = false
            throw ScreenTimeError.notAuthorized
        }
    }
    
    func fetchTodayScreenTime() async throws -> ScreenTimeData {
        guard isAuthorized else {
            throw ScreenTimeError.notAuthorized
        }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfDay = calendar.startOfDay(for: now)
        
        let activityCenter = DeviceActivityCenter()
        
        let activityName = DeviceActivityName("daily")
        
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: false
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            var hasCalledBack = false
            
            let observer = DeviceActivityObserver()
            
            observer.activityDidStart = { activity in
                print("Activity started: \(activity)")
            }
            
            let task = Task {
                do {
                    let usage = try await activityCenter.activityUsage(activityName, between: startOfDay, and: now)
                    
                    var totalDuration: TimeInterval = 0
                    
                    for report in usage.application {
                        totalDuration += report.duration
                    }
                    
                    for report in usage.category {
                        totalDuration += report.duration
                    }
                    
                    let isOverLimit = totalDuration > 7200
                    
                    let screenTimeData = ScreenTimeData(
                        date: now,
                        totalDuration: totalDuration,
                        isOverLimit: isOverLimit
                    )
                    
                    if !hasCalledBack {
                        hasCalledBack = true
                        continuation.resume(returning: screenTimeData)
                    }
                } catch {
                    if !hasCalledBack {
                        hasCalledBack = true
                        continuation.resume(returning: ScreenTimeData.empty)
                    }
                }
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                if !hasCalledBack {
                    hasCalledBack = true
                    continuation.resume(returning: ScreenTimeData.empty)
                }
                task.cancel()
            }
        }
    }
    
    func checkAuthorizationStatus() {
        switch center.authorizationStatus {
        case .approved:
            isAuthorized = true
        case .denied:
            isAuthorized = false
        case .notDetermined:
            isAuthorized = false
        @unknown default:
            isAuthorized = false
        }
    }
}

enum ScreenTimeError: LocalizedError {
    case notAuthorized
    case notAvailable
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Screen Time authorization was denied"
        case .notAvailable:
            return "Screen Time is not available"
        }
    }
}
