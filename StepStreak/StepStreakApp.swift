import SwiftUI
import SwiftData
import UserNotifications

@main
struct StepStreakApp: App {
    init() {
        // Request notification permissions on app launch
        Task {
            await NotificationManager.shared.requestAuthorization()
        }
        
        // Set up notification delegate
        UNUserNotificationCenter.current().delegate =
            NotificationDelegate.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            DailyRecord.self,
            WeightEntry.self,
            UserProfile.self
        ])
    }
}

// Handle notifications when app is in foreground
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
        @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is open
        completionHandler([.banner, .sound, .badge])
    }
}
