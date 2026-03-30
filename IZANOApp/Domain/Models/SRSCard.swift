import Foundation
import SwiftData

@Model
final class SRSCard {
    var id: String = ""
    var front: String = ""
    var back: String = ""
    var reading: String?
    var sourceType: String = ""
    var sourceID: String = ""
    var interval: Int = 1
    var easeFactor: Double = 2.5
    var repetitions: Int = 0
    var scheduledReview: Date = Foundation.Date(timeIntervalSinceReferenceDate: 0)
    var createdAt: Date = Foundation.Date(timeIntervalSinceReferenceDate: 0)
    var lastReviewedAt: Date?

    @Relationship(deleteRule: .nullify, inverse: \UserProfile.srsCards)
    var profile: UserProfile?

    init(
        id: String,
        front: String,
        back: String,
        reading: String? = nil,
        sourceType: String,
        sourceID: String,
        interval: Int = 1,
        easeFactor: Double = 2.5,
        repetitions: Int = 0,
        scheduledReview: Date = .now,
        createdAt: Date = .now,
        lastReviewedAt: Date? = nil
    ) {
        self.id = id.isEmpty ? UUID().uuidString : id
        self.front = front.isEmpty ? "Frente vazia" : front
        self.back = back.isEmpty ? "Verso vazio" : back
        self.reading = reading
        self.sourceType = sourceType.isEmpty ? "unknown" : sourceType
        self.sourceID = sourceID.isEmpty ? UUID().uuidString : sourceID
        self.interval = max(1, interval)
        self.easeFactor = max(1.3, min(3.0, easeFactor))
        self.repetitions = max(0, repetitions)
        self.scheduledReview = scheduledReview
        self.createdAt = createdAt
        self.lastReviewedAt = lastReviewedAt
    }

    var isDue: Bool {
        scheduledReview <= .now
    }
}
