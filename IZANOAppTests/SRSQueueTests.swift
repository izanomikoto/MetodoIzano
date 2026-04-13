import SwiftData
import XCTest
@testable import IZANOApp

final class SRSQueueTests: XCTestCase {
    @MainActor
    func testDueCardsAreOrderedByNextReviewThenCreationDate() throws {
        let container = try IZANOStore.makeInMemoryContainer()
        let context = ModelContext(container)
        let now = Date(timeIntervalSince1970: 20_000)

        let profile = UserProfile(name: "Test")
        profile.id = "test-profile"
        context.insert(profile)
        
        let first = SRSCard(
            id: "one",
            front: "一",
            back: "um",
            sourceType: "kanji",
            sourceID: "k1",
            scheduledReview: now.addingTimeInterval(-300),
            createdAt: now.addingTimeInterval(-200)
        )
        first.profile = profile
        
        let second = SRSCard(
            id: "two",
            front: "二",
            back: "dois",
            sourceType: "kanji",
            sourceID: "k2",
            scheduledReview: now.addingTimeInterval(-300),
            createdAt: now.addingTimeInterval(-100)
        )
        second.profile = profile
        
        let future = SRSCard(
            id: "three",
            front: "三",
            back: "três",
            sourceType: "kanji",
            sourceID: "k3",
            scheduledReview: now.addingTimeInterval(600),
            createdAt: now
        )
        future.profile = profile

        context.insert(second)
        context.insert(future)
        context.insert(first)
        try context.save()

        let queue = try SRSRepository(context: context).dueCards(for: "test-profile", now: now)
        XCTAssertEqual(queue.map(\.id), ["one", "two"])
    }
}
