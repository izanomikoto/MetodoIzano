import Foundation

struct SRSAlgorithm {
    static func review(card: SRSCard, quality q: Int, calendar: Calendar = .current, now: Date = .now) {
        guard (0...5).contains(q) else { return }

        if q >= 3 {
            switch card.repetitions {
            case 0:
                card.interval = 1
            case 1:
                card.interval = 6
            default:
                card.interval = max(1, Int(Double(card.interval) * card.easeFactor.rounded(.toNearestOrEven)))
            }
            card.repetitions += 1
        } else {
            card.repetitions = 0
            card.interval = 1
        }

        let penalty = Double(5 - q)
        card.easeFactor = max(1.3, card.easeFactor + 0.1 - penalty * (0.08 + penalty * 0.02))
        card.lastReviewedAt = now
        card.scheduledReview = calendar.date(byAdding: .day, value: card.interval, to: now) ?? now
    }
}
