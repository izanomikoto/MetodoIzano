import Foundation
import SwiftData

struct ProgressRepository {
    let context: ModelContext

    @MainActor
    func currentProgress(for profileID: String) throws -> UserProgress {
        let descriptor = FetchDescriptor<UserProgress>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        if let current = try context.fetch(descriptor).first {
            return current
        }
        throw RepositoryError.progressNotFound
    }

    @MainActor
    func snapshot(for profileID: String) throws -> ProgressSnapshot {
        let lessonDescriptor = FetchDescriptor<Lesson>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.number)]
        )
        let kanjiDescriptor = FetchDescriptor<KanjiEntry>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.reviewRank)]
        )
        let cardDescriptor = FetchDescriptor<SRSCard>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.scheduledReview)]
        )
        
        let lessons = try context.fetch(lessonDescriptor)
        let kanji = try context.fetch(kanjiDescriptor)
        let cards = try context.fetch(cardDescriptor)
        let progress = try currentProgress(for: profileID)

        return ProgressSnapshot(
            exportedAt: .now,
            totalLessons: lessons.count,
            completedLessons: lessons.filter(\.isCompleted).count,
            totalKanji: kanji.count,
            dueCards: cards.filter(\.isDue).count,
            totalCardsReviewed: progress.totalCardsReviewed,
            currentStreak: progress.currentStreak,
            longestStreak: progress.longestStreak,
            lastStudiedDate: progress.lastStudiedDate
        )
    }
}

struct ProgressSnapshot: Codable {
    let exportedAt: Date
    let totalLessons: Int
    let completedLessons: Int
    let totalKanji: Int
    let dueCards: Int
    let totalCardsReviewed: Int
    let currentStreak: Int
    let longestStreak: Int
    let lastStudiedDate: Date?

    var csvRepresentation: String {
        [
            "metric,value",
            "exportedAt,\(exportedAt.ISO8601Format())",
            "totalLessons,\(totalLessons)",
            "completedLessons,\(completedLessons)",
            "totalKanji,\(totalKanji)",
            "dueCards,\(dueCards)",
            "totalCardsReviewed,\(totalCardsReviewed)",
            "currentStreak,\(currentStreak)",
            "longestStreak,\(longestStreak)",
            "lastStudiedDate,\(lastStudiedDate?.ISO8601Format() ?? "")",
        ].joined(separator: "\n")
    }
}
