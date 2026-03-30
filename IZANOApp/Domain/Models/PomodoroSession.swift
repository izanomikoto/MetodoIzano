import Foundation
import SwiftData

@Model
final class PomodoroSession {
    var id: String = UUID().uuidString
    var startTime: Date = Foundation.Date.now
    var endTime: Date?
    var durationMinutes: Int = 0
    var sessionType: String = "focus"
    var completed: Bool = false
    
    @Relationship(deleteRule: .nullify, inverse: \UserProfile.pomodoroSessions)
    var profile: UserProfile?
    
    init(
        id: String = UUID().uuidString,
        startTime: Date = Foundation.Date.now,
        endTime: Date? = nil,
        durationMinutes: Int = 0,
        sessionType: String = "focus",
        completed: Bool = false
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.durationMinutes = durationMinutes
        self.sessionType = sessionType
        self.completed = completed
    }
    
    func complete() {
        endTime = Foundation.Date.now
        if let end = endTime {
            durationMinutes = Int(end.timeIntervalSince(startTime) / 60)
        }
        completed = true
    }
}
