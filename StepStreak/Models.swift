import SwiftUI
import SwiftData

@Model
class DailyRecord {
    var date: Date
    var steps: Int
    var streakCount: Int
    var hasStreakSaver: Bool
    var streakSaverUsed: Bool
    
    init(
        date: Date,
        steps: Int,
        streakCount: Int,
        hasStreakSaver: Bool,
        streakSaverUsed: Bool = false
    ) {
        self.date = date
        self.steps = steps
        self.streakCount = streakCount
        self.hasStreakSaver = hasStreakSaver
        self.streakSaverUsed = streakSaverUsed
    }
}

@Model
class WeightEntry {
    var date: Date
    var weight: Double
    
    init(date: Date, weight: Double) {
        self.date = date
        self.weight = weight
    }
}

@Model
class UserProfile {
    var height: Double
    var totalStreakSavers: Int
    
    init(height: Double, totalStreakSavers: Int = 0) {  // Changed from 1 to 0
        self.height = height
        self.totalStreakSavers = totalStreakSavers
    }
}
