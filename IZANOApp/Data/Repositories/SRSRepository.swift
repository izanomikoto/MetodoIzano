import Foundation
import SwiftData

struct SRSRepository {
    let context: ModelContext

    func dueCards(for profileID: String, now: Date = .now) throws -> [SRSCard] {
        let descriptor = FetchDescriptor<SRSCard>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.scheduledReview)]
        )
        return try context.fetch(descriptor)
            .filter { $0.scheduledReview <= now }
            .sorted {
                if $0.scheduledReview == $1.scheduledReview {
                    return $0.createdAt < $1.createdAt
                }
                return $0.scheduledReview < $1.scheduledReview
            }
    }

    func dueCount(for profileID: String, now: Date = .now) throws -> Int {
        try dueCards(for: profileID, now: now).count
    }

    @MainActor
    func review(_ card: SRSCard, quality: Int) throws {
        guard let profileID = card.profile?.id else {
            throw RepositoryError.missingProfile
        }

        SRSAlgorithm.review(card: card, quality: quality)

        let progress = try progress(for: profileID)
        progress.totalCardsReviewed += 1
        progress.recordStudySession()
        
        var xpEarned = 10
        if quality == 5 {
            xpEarned += 5
            progress.perfectReviews += 1
        }
        progress.addXP(xpEarned)

        try AchievementChecker.checkAndAward(in: context, profileID: profileID)

        try context.save()
        try NotificationScheduler.refreshReviewReminder(in: context, profileID: profileID)
    }

    private func progress(for profileID: String) throws -> UserProgress {
        let descriptor = FetchDescriptor<UserProgress>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        if let progress = try context.fetch(descriptor).first {
            return progress
        }
        throw RepositoryError.progressNotFound
    }
}

enum RepositoryError: Error, LocalizedError {
    case missingProfile
    case progressNotFound
    case profileNotFound

    var errorDescription: String? {
        switch self {
        case .missingProfile:
            return "Card has no associated profile"
        case .progressNotFound:
            return "Progress not found for profile"
        case .profileNotFound:
            return "Profile not found"
        }
    }
}
