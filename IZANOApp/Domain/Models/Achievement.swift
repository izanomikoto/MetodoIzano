import Foundation
import SwiftData

enum AchievementType: String, Codable {
    case cardsReviewed
    case lessonsCompleted
    case streakDays
    case kanjiMastered
    case perfectReviews
    case totalXPEarned
    case blocksCompleted
    case firstLesson
}

enum AchievementTier: String, Codable {
    case bronze
    case silver
    case gold
    case platinum
    
    var threshold: Int {
        switch self {
        case .bronze: return 1
        case .silver: return 2
        case .gold: return 3
        case .platinum: return 4
        }
    }
}

@Model
final class Achievement {
    @Attribute(.unique) var id: String = ""
    var type: String = ""
    var tier: String = ""
    var requirement: Int = 0
    var titleKey: String = ""
    var descriptionKey: String = ""
    var iconName: String = ""
    var xpReward: Int = 0
    
    init(
        id: String,
        type: AchievementType,
        tier: AchievementTier,
        requirement: Int,
        titleKey: String,
        descriptionKey: String,
        iconName: String,
        xpReward: Int
    ) {
        self.id = id
        self.type = type.rawValue
        self.tier = tier.rawValue
        self.requirement = requirement
        self.titleKey = titleKey
        self.descriptionKey = descriptionKey
        self.iconName = iconName
        self.xpReward = xpReward
    }
    
    var achievementType: AchievementType? {
        AchievementType(rawValue: type)
    }
    
    var achievementTier: AchievementTier? {
        AchievementTier(rawValue: tier)
    }
}

@Model
final class UserAchievement {
    @Attribute(.unique) var id: String = ""
    var achievementID: String = ""
    var earnedAt: Date = Foundation.Date.now
    
    @Relationship(deleteRule: .nullify, inverse: \UserProfile.achievements)
    var profile: UserProfile?
    
    init(id: String = UUID().uuidString, achievementID: String, earnedAt: Date = Foundation.Date.now) {
        self.id = id
        self.achievementID = achievementID
        self.earnedAt = earnedAt
    }
}
