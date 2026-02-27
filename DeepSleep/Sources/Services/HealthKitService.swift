import Foundation
import HealthKit

@MainActor
final class HealthKitService: ObservableObject {
    private let healthStore = HKHealthStore()
    
    @Published var isAuthorized = false
    @Published var authorizationStatus: HKAuthorizationStatus = .notDetermined
    
    private let sleepType = HKObjectType.categoryType(forIdentifier: .sleep)!
    
    var isHealthKitAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    func requestAuthorization() async throws {
        guard isHealthKitAvailable else {
            throw HealthKitError.notAvailable
        }
        
        let typesToRead: Set<HKObjectType> = [sleepType]
        
        try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
        
        let status = healthStore.authorizationStatus(for: sleepType)
        authorizationStatus = status
        isAuthorized = status == .sharingAuthorized
    }
    
    func fetchLastNightSleep() async throws -> SleepData {
        guard isHealthKitAvailable else {
            throw HealthKitError.notAvailable
        }
        
        let calendar = Calendar.current
        let now = Date()
        let startOfYesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now))!
        let endOfYesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: now).addingTimeInterval(86400 - 1))!
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfYesterday,
            end: now,
            options: .strictStartDate
        )
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let sleepSamples = samples as? [HKCategorySample] else {
                    let emptyData = SleepData(
                        date: Date(),
                        inBedStart: nil,
                        inBedEnd: nil,
                        asleepStart: nil,
                        asleepEnd: nil,
                        duration: 0,
                        sleepScore: 0
                    )
                    continuation.resume(returning: emptyData)
                    return
                }
                
                var inBedStart: Date?
                var inBedEnd: Date?
                var asleepStart: Date?
                var asleepEnd: Date?
                
                for sample in sleepSamples {
                    if sample.value == HKCategoryValueSleepAnalysis.inBed.rawValue {
                        if inBedStart == nil || sample.startDate < inBedStart! {
                            inBedStart = sample.startDate
                        }
                        if inBedEnd == nil || sample.endDate > inBedEnd! {
                            inBedEnd = sample.endDate
                        }
                    } else if sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                              sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                              sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue ||
                              sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue {
                        if asleepStart == nil || sample.startDate < asleepStart! {
                            asleepStart = sample.startDate
                        }
                        if asleepEnd == nil || sample.endDate > asleepEnd! {
                            asleepEnd = sample.endDate
                        }
                    }
                }
                
                let duration: TimeInterval
                if let start = asleepStart, let end = asleepEnd {
                    duration = end.timeIntervalSince(start)
                } else if let start = inBedStart, let end = inBedEnd {
                    duration = end.timeIntervalSince(start)
                } else {
                    duration = 0
                }
                
                let sleepScore = Self.calculateSleepScore(duration: duration)
                
                let sleepData = SleepData(
                    date: Date(),
                    inBedStart: inBedStart,
                    inBedEnd: inBedEnd,
                    asleepStart: asleepStart,
                    asleepEnd: asleepEnd,
                    duration: duration,
                    sleepScore: sleepScore
                )
                
                continuation.resume(returning: sleepData)
            }
            
            healthStore.execute(query)
        }
    }
    
    private static func calculateSleepScore(duration: TimeInterval) -> Int {
        let hours = duration / 3600
        var score: Int
        
        if hours >= 7 && hours <= 9 {
            score = 70 + Int((hours - 7) * 15)
        } else if hours >= 6 && hours < 7 {
            score = 60 + Int((hours - 6) * 10)
        } else if hours >= 5 && hours < 6 {
            score = 50 + Int((hours - 5) * 10)
        } else if hours >= 4 && hours < 5 {
            score = 40 + Int((hours - 4) * 10)
        } else if hours >= 3 && hours < 4 {
            score = 30 + Int((hours - 3) * 10)
        } else if hours > 9 {
            score = 70 - Int((hours - 9) * 5)
        } else {
            score = Int(min(max(hours * 10, 0), 30))
        }
        
        return min(max(score, 0), 100)
    }
}

enum HealthKitError: LocalizedError {
    case notAvailable
    case notAuthorized
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        case .notAuthorized:
            return "HealthKit authorization was denied"
        }
    }
}
