import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: String = UUID().uuidString
    var name: String = ""
    var avatar: String = "🎓"
    var createdAt: Date = Date()
    var isActive: Bool = false
    var pinHash: String?

    @Relationship(deleteRule: .cascade)
    var progress: UserProgress?

    @Relationship(deleteRule: .cascade)
    var srsCards: [SRSCard]?

    @Relationship(deleteRule: .cascade)
    var pomodoroSessions: [PomodoroSession]?

    @Relationship(deleteRule: .cascade)
    var achievements: [UserAchievement]?

    @Relationship(deleteRule: .cascade)
    var lessons: [Lesson]?

    @Relationship(deleteRule: .cascade)
    var kanjiEntries: [KanjiEntry]?

    init(name: String = "", avatar: String = "🎓", isActive: Bool = false, pinHash: String? = nil) {
        self.name = name
        self.avatar = avatar
        self.isActive = isActive
        self.pinHash = pinHash
    }
}
