//
//  HomeView.swift
//  StepStreak
//
//  Created by Aditya Amit Kinjawadekar on 07/10/25.
//


import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \DailyRecord.date) private var dailyRecords: [DailyRecord]
    @Query private var userProfiles: [UserProfile]
    @StateObject private var healthKit = HealthKitManager()
    @StateObject private var notificationManager = NotificationManager.shared
    @State private var currentStreak = 0
    @State private var isImportingHistory = false
    @State private var hasImportedHistory = false
    @State private var showingStreakSaverSheet = false
    @State private var has10kNotified = false
    @State private var refreshTrigger = false
    
    var userProfile: UserProfile? {
        userProfiles.first
    }
    
    var currentGoal: Int {
        userProfile?.currentGoalSteps ?? 10000
    }
    
    var availableStreakSavers: Int {
        userProfile?.totalStreakSavers ?? 0
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    // Import History Banner
                    if !hasImportedHistory && !isImportingHistory {
                        importHistoryBanner
                    }
                    
                    if isImportingHistory {
                        ProgressView("Importing historical data...")
                            .padding()
                    }
                    
                    // Steps Card
                    StepsCard(steps: healthKit.todaySteps, goal: currentGoal)
                    
                    // Streak Display
                    StreakCard(
                        streak: currentStreak,
                        hasStreakSaver: hasStreakSaver
                    )
                    
                    // Recent History
                    if !dailyRecords.isEmpty {
                        recentHistorySection
                    }
                }
                .padding(.top)
            }
            .navigationTitle("StepStreak")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    streakSaverButton
                }
            }
            .task {
                await requestPermissions()
                checkIfHistoryImported()
                await refreshSteps()
                calculateStreak()
                ensureUserProfile()

            }
            .refreshable {
                await refreshSteps()
                calculateStreak()
                refreshTrigger.toggle()
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                if newPhase == .active {
                    Task {
                        await notificationManager.clearBadge()
                        await refreshSteps()
                        calculateStreak()
                        refreshTrigger.toggle()
                    }
                }
            }
            .sheet(isPresented: $showingStreakSaverSheet) {
                StreakSaverView(
                    availableSavers: availableStreakSavers,
                    currentStreak: currentStreak,
                    onUse: {
                        useStreakSaver()
                    }
                )
            }
        }
    }
    
    var hasStreakSaver: Bool {
        dailyRecords.first(where: { 
            Calendar.current.isDateInToday($0.date) 
        })?.hasStreakSaver ?? false
    }
    
    // MARK: - Streak Saver Button
    
    var streakSaverButton: some View {
        Button {
            showingStreakSaverSheet = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "shield.fill")
                    .foregroundColor(.green)
                Text("\(availableStreakSavers)")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.green.opacity(0.2))
            .cornerRadius(20)
        }
    }
    
    // MARK: - Import History Banner
    
    var importHistoryBanner: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.title2)
                Text("Import Past Data")
                    .font(.headline)
                Spacer()
            }
            
            Text("Load your step history from Apple Health to see your actual streak")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Button {
                Task {
                    await importHistoricalData()
                }
            } label: {
                HStack {
                    Image(systemName: "square.and.arrow.down")
                    Text("Import Last 90 Days")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    // MARK: - Recent History Section
    
    var recentHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Reverse the order so today is leftmost
                    ForEach(Array(getLastDays(14).reversed().enumerated()), id: \.offset) { _, date in
                        let existingRecord = dailyRecords.first { record in
                            Calendar.current.isDate(record.date, inSameDayAs: date)
                        }

                        let isToday = Calendar.current.isDate(date, inSameDayAs: Date())

                        if isToday {
                            // Always show live steps and current goal on today's card, merging flags from storage
                            let mergedToday = DailyRecord(
                                date: date,
                                steps: healthKit.todaySteps,
                                streakCount: existingRecord?.streakCount ?? currentStreak,
                                hasStreakSaver: hasStreakSaver,
                                streakSaverUsed: existingRecord?.streakSaverUsed ?? false,
                                goalSteps: currentGoal
                            )
                            DayCard(record: mergedToday)
                        } else if let record = existingRecord {
                            DayCard(record: record)
                        } else {
                            // Empty day card
                            EmptyDayCard(date: date)
                        }
                    }
                }
                .padding(.horizontal)
            }
            .id("\(currentGoal)-\(healthKit.todaySteps)-\(currentStreak)-\(refreshTrigger)")
        }
    }
    
    // MARK: - Functions
    
    func getLastDays(_ count: Int) -> [Date] {
        let calendar = Calendar.current
        return (0..<count).compactMap { daysBack in
            calendar.date(byAdding: .day, value: -daysBack, to: Date())
        }.reversed()
    }
    
    func ensureUserProfile() {
        if userProfile == nil {
            let profile = UserProfile(
                height: 170,
                totalStreakSavers: 0,
                currentGoalSteps: 10000,
                hideHealthStats: false,
                lastStreakMilestoneRewarded: nil
            )
            modelContext.insert(profile)
            try? modelContext.save()
        }
    }
    
    func requestPermissions() async {
        let granted = await notificationManager.requestAuthorization()
        if granted {
            await notificationManager.clearBadge()
        }
        await requestHealthKitAccess()
    }
    
    func checkIfHistoryImported() {
        let twoDaysAgo = Calendar.current.date(
            byAdding: .day,
            value: -2,
            to: Date()
        )!
        
        hasImportedHistory = dailyRecords.contains { record in
            record.date < twoDaysAgo
        }
    }
    
    func requestHealthKitAccess() async {
        try? await healthKit.requestAuthorization()
    }
    
    func refreshSteps() async {
        let steps = try? await healthKit.fetchTodaySteps()
        let previousSteps = healthKit.todaySteps
        healthKit.todaySteps = steps ?? 0
        
        // Check for goal notification
        if healthKit.todaySteps >= currentGoal && 
           previousSteps < currentGoal && 
           !has10kNotified {
            notificationManager.send10kNotification()
            has10kNotified = true
        }
        
        if healthKit.todaySteps >= currentGoal {
            updateTodayRecord(steps: healthKit.todaySteps)
        }
    }
    
    func importHistoricalData() async {
        isImportingHistory = true
        
        do {
            let historicalSteps = try await healthKit.fetchHistoricalSteps(
                daysBack: 90
            )
            
            for (date, steps) in historicalSteps {
                let existingRecord = dailyRecords.first { record in
                    Calendar.current.isDate(record.date, inSameDayAs: date)
                }
                
                if existingRecord == nil && steps > 0 {
                    let record = DailyRecord(
                        date: date,
                        steps: steps,
                        streakCount: 0,
                        hasStreakSaver: false,
                        goalSteps: 10000
                    )
                    modelContext.insert(record)
                }
            }
            
            try? modelContext.save()
            
            // Calculate streaks and grant streak savers for existing active streaks
            await grantStreakSaversForExistingStreaks()
            
            calculateStreak()
            hasImportedHistory = true
            
        } catch {
            print("Error importing historical data: \(error)")
        }
        
        isImportingHistory = false
    }
    
    func grantStreakSaversForExistingStreaks() async {
        guard let profile = userProfile else { return }
        
        // Calculate the longest active streak from imported data
        let calendar = Calendar.current
        let sortedRecords = dailyRecords.sorted { $0.date > $1.date }
        
        var longestStreak = 0
        var currentStreakLength = 0
        var lastDate: Date?
        
        for record in sortedRecords {
            let recordDate = calendar.startOfDay(for: record.date)
            
            // Check if this record meets the goal
            if record.steps >= record.goalSteps {
                if let last = lastDate {
                    let daysBetween = calendar.dateComponents([.day], from: recordDate, to: last).day ?? 0
                    
                    if daysBetween == 1 {
                        // Consecutive day
                        currentStreakLength += 1
                    } else {
                        // Streak broken, reset
                        longestStreak = max(longestStreak, currentStreakLength)
                        currentStreakLength = 1
                    }
                } else {
                    currentStreakLength = 1
                }
                lastDate = recordDate
            } else {
                // Goal not met, streak broken
                longestStreak = max(longestStreak, currentStreakLength)
                currentStreakLength = 0
                lastDate = nil
            }
        }
        
        // Check final streak length
        longestStreak = max(longestStreak, currentStreakLength)
        
        // Grant streak savers based on the longest streak found
        let streakSaversToGrant = longestStreak / 5
        if streakSaversToGrant > 0 {
            profile.totalStreakSavers += streakSaversToGrant
            profile.lastStreakMilestoneRewarded = (streakSaversToGrant * 5)
            try? modelContext.save()
            
            print("Granted \(streakSaversToGrant) streak savers for existing \(longestStreak)-day streak")
        }
    }
    
    func updateTodayRecord(steps: Int) {
        let today = Calendar.current.startOfDay(for: Date())
        
        if let existingRecord = dailyRecords.first(
            where: { Calendar.current.isDate($0.date, inSameDayAs: today) }
        ) {
            existingRecord.steps = steps
            existingRecord.goalSteps = currentGoal
        } else {
            let newRecord = DailyRecord(
                date: today,
                steps: steps,
                streakCount: currentStreak + 1,
                hasStreakSaver: false,
                goalSteps: currentGoal
            )
            modelContext.insert(newRecord)
        }
        
        try? modelContext.save()
        calculateStreak()
    }
    
    func useStreakSaver() {
        guard let profile = userProfile, profile.totalStreakSavers > 0 else {
            return
        }
        
        let today = Calendar.current.startOfDay(for: Date())
        
        if let existingRecord = dailyRecords.first(
            where: { Calendar.current.isDate($0.date, inSameDayAs: today) }
        ) {
            existingRecord.streakSaverUsed = true
            existingRecord.steps = max(existingRecord.steps, currentGoal)
        } else {
            let newRecord = DailyRecord(
                date: today,
                steps: currentGoal,
                streakCount: currentStreak + 1,
                hasStreakSaver: false,
                streakSaverUsed: true,
                goalSteps: currentGoal
            )
            modelContext.insert(newRecord)
        }
        
        profile.totalStreakSavers -= 1
        try? modelContext.save()
        
        calculateStreak()
        notificationManager.sendStreakSaverUsedNotification()
    }
    
    func calculateStreak() {
        var streak = 0
        var consecutiveDays = 0
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: Date())
        let previousStreak = currentStreak
        
        let todayRecord = dailyRecords.first { record in
            calendar.isDate(record.date, inSameDayAs: currentDate)
        }
        
        let todayGoal = todayRecord?.goalSteps ?? currentGoal
        
        if let record = todayRecord, 
           (record.steps >= todayGoal || record.streakSaverUsed) {
            streak = 1
            consecutiveDays = 1
            currentDate = calendar.date(
                byAdding: .day,
                value: -1,
                to: currentDate
            )!
        } else {
            let yesterday = calendar.date(
                byAdding: .day,
                value: -1,
                to: currentDate
            )!
            
            if let yesterdayRecord = dailyRecords.first(where: { 
                calendar.isDate($0.date, inSameDayAs: yesterday) 
            }) {
                let yesterdayGoal = yesterdayRecord.goalSteps
                if yesterdayRecord.steps >= yesterdayGoal || 
                   yesterdayRecord.streakSaverUsed {
                    streak = 1
                    consecutiveDays = 1
                    currentDate = calendar.date(
                        byAdding: .day,
                        value: -2,
                        to: Date()
                    )!
                } else {
                    currentStreak = 0
                    return
                }
            } else {
                currentStreak = 0
                return
            }
        }
        
        while true {
            if let record = dailyRecords.first(where: { 
                calendar.isDate($0.date, inSameDayAs: currentDate) 
            }) {
                let recordGoal = record.goalSteps
                if record.steps >= recordGoal || record.streakSaverUsed {
                    streak += 1
                    consecutiveDays += 1
                    currentDate = calendar.date(
                        byAdding: .day,
                        value: -1,
                        to: currentDate
                    )!
                } else {
                    break
                }
            } else {
                break
            }
            
            if consecutiveDays > 365 {
                break
            }
        }
        
        currentStreak = streak
        
        // Check if we've reached a new streak milestone that hasn't been rewarded yet
        if streak % 5 == 0 && streak > 0 && streak > (userProfile?.lastStreakMilestoneRewarded ?? 0) {
            if let profile = userProfile {
                profile.totalStreakSavers += 1
                profile.lastStreakMilestoneRewarded = streak
                try? modelContext.save()
                
                notificationManager.sendStreakSaverNotification()
            }
        }
    }
    

}

// MARK: - Day Card Component

struct DayCard: View {
    let record: DailyRecord
    
    var isGoalMet: Bool {
        record.steps >= record.goalSteps || record.streakSaverUsed
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(record.date, format: .dateTime.day())
                .font(.caption)
                .foregroundColor(.secondary)
            
            ZStack {
                Circle()
                    .fill(isGoalMet ? Color.green : Color.gray.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                if record.streakSaverUsed {
                    Image(systemName: "shield.fill")
                        .foregroundColor(.white)
                        .font(.title3)
                } else if isGoalMet {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.title3)
                } else {
                    Text("\(record.steps / 1000)k")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(record.date, format: .dateTime.weekday(.abbreviated))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(width: 60)
    }
}

struct EmptyDayCard: View {
    let date: Date
    
    var body: some View {
        VStack(spacing: 8) {
            Text(date, format: .dateTime.day())
                .font(.caption)
                .foregroundColor(.secondary)
            
            Circle()
                .fill(Color.gray.opacity(0.1))
                .frame(width: 50, height: 50)
                .overlay(
                    Text("—")
                        .font(.caption)
                        .foregroundColor(.secondary)
                )
            
            Text(date, format: .dateTime.weekday(.abbreviated))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(width: 60)
    }
}
