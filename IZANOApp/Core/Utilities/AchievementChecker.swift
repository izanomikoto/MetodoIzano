import Foundation
import SwiftData

enum AchievementChecker {
    @MainActor
    static func checkAndAward(in context: ModelContext) throws {
        let progress = try ProgressRepository(context: context).currentProgress()
        let achievements = try context.fetch(FetchDescriptor<Achievement>())
        let earnedIDs = try context.fetch(FetchDescriptor<UserAchievement>()).map { $0.achievementID }
        
        for achievement in achievements {
            guard !earnedIDs.contains(achievement.id) else { continue }
            
            let progressValue: Int
            switch achievement.achievementType {
            case .cardsReviewed:
                progressValue = progress.totalCardsReviewed
            case .lessonsCompleted:
                progressValue = progress.lessonsCompleted.count
            case .streakDays:
                progressValue = progress.longestStreak
            case .kanjiMastered:
                progressValue = progress.kanjiMastered.count
            case .perfectReviews:
                progressValue = progress.perfectReviews
            case .totalXPEarned:
                progressValue = progress.totalXP
            case .blocksCompleted:
                progressValue = progress.blocksCompleted.count
            case .firstLesson:
                progressValue = progress.lessonsCompleted.isEmpty ? 0 : 1
            case .none:
                continue
            }
            
            if progressValue >= achievement.requirement {
                let userAchievement = UserAchievement(achievementID: achievement.id)
                context.insert(userAchievement)
                progress.addXP(achievement.xpReward)
            }
        }
    }
}
