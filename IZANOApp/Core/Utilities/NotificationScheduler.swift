import Foundation
import SwiftData
import UserNotifications

enum NotificationScheduler {
    static func requestAuthorization() async throws {
        let center = UNUserNotificationCenter.current()
        _ = try await center.requestAuthorization(options: [.alert, .badge, .sound])
    }

    @MainActor
    static func refreshReviewReminder(in context: ModelContext, profileID: String) throws {
        let dueCount = try SRSRepository(context: context).dueCount(for: profileID)
        let progress = try ProgressRepository(context: context).currentProgress(for: profileID)
        guard progress.prefersNotifications else { return }

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["izano.review.pending"])

        guard dueCount > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Revisão pendente"
        content.body = "Você tem \(dueCount) cartas prontas para revisar no Método IZANO."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        let request = UNNotificationRequest(identifier: "izano.review.pending", content: content, trigger: trigger)
        center.add(request)
    }
}
