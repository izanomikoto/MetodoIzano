import Foundation
import SwiftData

@Model
final class UserProgress {
    var id: String = "user-progress"
    var totalCardsReviewed: Int = 0
    var currentStreak: Int = 0
    var longestStreak: Int = 0
    var lastStudiedDate: Date?
    var lessonsCompletedRaw: String = "[]"
    var kanjiMasteredRaw: String = "[]"
    var prefersNotifications: Bool = true
    var prefersCloudSync: Bool = true
    var lastExportedAt: Date?
    var notificationTime: String = "09:00"
    var lastSyncedAt: Date?
    var totalXP: Int = 0
    var perfectReviews: Int = 0
    var blocksCompletedRaw: String = "[]"
    var preferredLanguage: String = "pt"

    @Relationship(deleteRule: .cascade, inverse: \UserProfile.progress)
    var profile: UserProfile?

    init(
        id: String = "user-progress",
        totalCardsReviewed: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastStudiedDate: Date? = nil,
        lessonsCompleted: [String] = [],
        kanjiMastered: [String] = [],
        prefersNotifications: Bool = true,
        prefersCloudSync: Bool = true,
        lastExportedAt: Date? = nil,
        notificationTime: String = "09:00",
        lastSyncedAt: Date? = nil,
        totalXP: Int = 0,
        perfectReviews: Int = 0,
        blocksCompleted: [String] = [],
        preferredLanguage: String = "pt"
    ) {
        self.id = id
        self.totalCardsReviewed = totalCardsReviewed
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastStudiedDate = lastStudiedDate
        self.lessonsCompletedRaw = StringArrayCodec.encode(lessonsCompleted)
        self.kanjiMasteredRaw = StringArrayCodec.encode(kanjiMastered)
        self.prefersNotifications = prefersNotifications
        self.prefersCloudSync = prefersCloudSync
        self.lastExportedAt = lastExportedAt
        self.notificationTime = notificationTime
        self.lastSyncedAt = lastSyncedAt
        self.totalXP = totalXP
        self.perfectReviews = perfectReviews
        self.blocksCompletedRaw = StringArrayCodec.encode(blocksCompleted)
        self.preferredLanguage = preferredLanguage
    }

    var lessonsCompleted: [String] {
        get { StringArrayCodec.decode(lessonsCompletedRaw) }
        set { lessonsCompletedRaw = StringArrayCodec.encode(newValue) }
    }

    var kanjiMastered: [String] {
        get { StringArrayCodec.decode(kanjiMasteredRaw) }
        set { kanjiMasteredRaw = StringArrayCodec.encode(newValue) }
    }
    
    var blocksCompleted: [String] {
        get { StringArrayCodec.decode(blocksCompletedRaw) }
        set { blocksCompletedRaw = StringArrayCodec.encode(newValue) }
    }
    
    var level: Int {
        (totalXP / 100) + 1
    }
    
    var xpInCurrentLevel: Int {
        totalXP % 100
    }
    
    var xpToNextLevel: Int {
        100 - xpInCurrentLevel
    }
    
    func addXP(_ amount: Int) {
        totalXP += amount
    }
    
    func recordStudySession(now: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: now)

        if let lastStudiedDate {
            let lastDay = calendar.startOfDay(for: lastStudiedDate)
            let diff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0

            switch diff {
            case 0:
                break
            case 1:
                currentStreak += 1
            default:
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }

        longestStreak = max(longestStreak, currentStreak)
        lastStudiedDate = now
    }
}
