import SwiftUI
import SwiftData

@Model
class DailyRecord {
    var date: Date
    var steps: Int
    var streakCount: Int
    var hasStreakSaver: Bool
    var streakSaverUsed: Bool
    var goalSteps: Int  // NEW: Store goal for this day
    
    init(
        date: Date,
        steps: Int,
        streakCount: Int,
        hasStreakSaver: Bool,
        streakSaverUsed: Bool = false,
        goalSteps: Int = 10000
    ) {
        self.date = date
        self.steps = steps
        self.streakCount = streakCount
        self.hasStreakSaver = hasStreakSaver
        self.streakSaverUsed = streakSaverUsed
        self.goalSteps = goalSteps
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
    var currentGoalSteps: Int  // NEW: Current goal
    var hideHealthStats: Bool  // NEW: Toggle for health stats
    var lastStreakMilestoneRewarded: Int?  // NEW: Track last streak milestone that was rewarded (optional)
    
    init(
        height: Double,
        totalStreakSavers: Int = 0,
        currentGoalSteps: Int = 10000,
        hideHealthStats: Bool = false,
        lastStreakMilestoneRewarded: Int? = nil
    ) {
        self.height = height
        self.totalStreakSavers = totalStreakSavers
        self.currentGoalSteps = currentGoalSteps
        self.hideHealthStats = hideHealthStats
        self.lastStreakMilestoneRewarded = lastStreakMilestoneRewarded
    }
}
