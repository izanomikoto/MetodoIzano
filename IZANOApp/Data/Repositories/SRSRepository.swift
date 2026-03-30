import Foundation
import SwiftData

struct SRSRepository {
    let context: ModelContext

    func dueCards(now: Date = .now) throws -> [SRSCard] {
        let descriptor = FetchDescriptor<SRSCard>(sortBy: [SortDescriptor(\.scheduledReview)])
        return try context.fetch(descriptor)
            .filter { $0.scheduledReview <= now }
            .sorted {
                if $0.scheduledReview == $1.scheduledReview {
                    return $0.createdAt < $1.createdAt
                }
                return $0.scheduledReview < $1.scheduledReview
            }
    }

    func dueCount(now: Date = .now) throws -> Int {
        try dueCards(now: now).count
    }

    @MainActor
    func review(_ card: SRSCard, quality: Int) throws {
        SRSAlgorithm.review(card: card, quality: quality)

        let progress = try ProgressRepository(context: context).currentProgress()
        progress.totalCardsReviewed += 1
        progress.recordStudySession()
        
        var xpEarned = 10
        if quality == 5 {
            xpEarned += 5
            progress.perfectReviews += 1
        }
        progress.addXP(xpEarned)

        try AchievementChecker.checkAndAward(in: context)

        try context.save()
        try NotificationScheduler.refreshReviewReminder(in: context)
    }
}
