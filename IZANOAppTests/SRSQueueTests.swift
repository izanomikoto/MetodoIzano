import SwiftData
import XCTest
@testable import IZANOApp

final class SRSQueueTests: XCTestCase {
    @MainActor
    func testDueCardsAreOrderedByNextReviewThenCreationDate() throws {
        let container = try IZANOStore.makeInMemoryContainer()
        let context = ModelContext(container)
        let now = Date(timeIntervalSince1970: 20_000)

        let first = SRSCard(
            id: "one",
            front: "一",
            back: "um",
            sourceType: "kanji",
            sourceID: "k1",
            scheduledReview: now.addingTimeInterval(-300),
            createdAt: now.addingTimeInterval(-200)
        )
        let second = SRSCard(
            id: "two",
            front: "二",
            back: "dois",
            sourceType: "kanji",
            sourceID: "k2",
            scheduledReview: now.addingTimeInterval(-300),
            createdAt: now.addingTimeInterval(-100)
        )
        let future = SRSCard(
            id: "three",
            front: "三",
            back: "três",
            sourceType: "kanji",
            sourceID: "k3",
            scheduledReview: now.addingTimeInterval(600),
            createdAt: now
        )

        context.insert(second)
        context.insert(future)
        context.insert(first)
        try context.save()

        let queue = try SRSRepository(context: context).dueCards(now: now)
        XCTAssertEqual(queue.map(\.id), ["one", "two"])
    }
}
