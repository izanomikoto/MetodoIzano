import Foundation
import SwiftData

struct ProgressRepository {
    let context: ModelContext

    @MainActor
    func currentProgress() throws -> UserProgress {
        if let current = try context.fetch(FetchDescriptor<UserProgress>()).first {
            return current
        }

        let progress = UserProgress()
        context.insert(progress)
        try context.save()
        return progress
    }

    @MainActor
    func snapshot() throws -> ProgressSnapshot {
        let lessons = try context.fetch(FetchDescriptor<Lesson>(sortBy: [SortDescriptor(\.number)]))
        let kanji = try context.fetch(FetchDescriptor<KanjiEntry>(sortBy: [SortDescriptor(\.reviewRank)]))
        let cards = try context.fetch(FetchDescriptor<SRSCard>(sortBy: [SortDescriptor(\.scheduledReview)]))
        let progress = try currentProgress()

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
