import HealthKit

class HealthKitManager: ObservableObject {
    let healthStore = HKHealthStore()
    @Published var todaySteps: Int = 0
    
    func requestAuthorization() async throws {
        let stepType = HKQuantityType.quantityType(
            forIdentifier: .stepCount
        )!
        
        try await healthStore.requestAuthorization(
            toShare: [],
            read: [stepType]
        )
    }
    
    func fetchTodaySteps() async throws -> Int {
        let stepType = HKQuantityType.quantityType(
            forIdentifier: .stepCount
        )!
        
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: now,
            options: .strictStartDate
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let steps = result?.sumQuantity()?.doubleValue(
                    for: HKUnit.count()
                ) ?? 0
                
                continuation.resume(returning: Int(steps))
            }
            
            healthStore.execute(query)
        }
    }
    
    // NEW: Fetch steps for a specific date
    func fetchSteps(for date: Date) async throws -> Int {
        let stepType = HKQuantityType.quantityType(
            forIdentifier: .stepCount
        )!
        
        let startOfDay = Calendar.current.startOfDay(for: date)
        let endOfDay = Calendar.current.date(
            byAdding: .day,
            value: 1,
            to: startOfDay
        )!
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startOfDay,
            end: endOfDay,
            options: .strictStartDate
        )
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let steps = result?.sumQuantity()?.doubleValue(
                    for: HKUnit.count()
                ) ?? 0
                
                continuation.resume(returning: Int(steps))
            }
            
            healthStore.execute(query)
        }
    }
    
    // NEW: Fetch historical steps for multiple days
    func fetchHistoricalSteps(daysBack: Int) async throws -> [Date: Int] {
        let stepType = HKQuantityType.quantityType(
            forIdentifier: .stepCount
        )!
        
        let endDate = Date()
        let startDate = Calendar.current.date(
            byAdding: .day,
            value: -daysBack,
            to: Calendar.current.startOfDay(for: endDate)
        )!
        
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: endDate,
            options: .strictStartDate
        )
        
        var anchor = HKQueryAnchor(fromValue: Int(
            startDate.timeIntervalSinceReferenceDate
        ))
        
        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: stepType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum,
                anchorDate: startDate,
                intervalComponents: DateComponents(day: 1)
            )
            
            query.initialResultsHandler = { query, results, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                var stepsByDate: [Date: Int] = [:]
                
                results?.enumerateStatistics(
                    from: startDate,
                    to: endDate
                ) { statistics, _ in
                    let steps = statistics.sumQuantity()?.doubleValue(
                        for: HKUnit.count()
                    ) ?? 0
                    let date = Calendar.current.startOfDay(
                        for: statistics.startDate
                    )
                    stepsByDate[date] = Int(steps)
                }
                
                continuation.resume(returning: stepsByDate)
            }
            
            healthStore.execute(query)
        }
    }
}
