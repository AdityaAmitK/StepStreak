import SwiftUI
import SwiftData
import UserNotifications

@main
struct StepStreakApp: App {
    init() {
        Task {
            await NotificationManager.shared.requestAuthorization()
        }
        
        UNUserNotificationCenter.current().delegate =
            NotificationDelegate.shared
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(for: [
            DailyRecord.self,
            WeightEntry.self,
            UserProfile.self
        ])
    }
}

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
        @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Clear badge when notification is tapped
        Task {
            await NotificationManager.shared.clearBadge()
        }
        completionHandler()
    }
}
