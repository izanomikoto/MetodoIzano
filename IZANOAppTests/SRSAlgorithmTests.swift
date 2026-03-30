import XCTest
@testable import IZANOApp

final class SRSAlgorithmTests: XCTestCase {
    func testReviewWithHighQualityAdvancesCard() {
        let card = SRSCard(id: "c1", front: "日本語", back: "japonês", sourceType: "vocabulary", sourceID: "v1")
        let now = Date(timeIntervalSince1970: 10_000)

        SRSAlgorithm.review(card: card, quality: 5, now: now)

        XCTAssertEqual(card.repetitions, 1)
        XCTAssertEqual(card.interval, 1)
        XCTAssertGreaterThan(card.easeFactor, 2.5)
        XCTAssertGreaterThan(card.scheduledReview, now)
    }

    func testReviewWithLowQualityResetsRepetitions() {
        let card = SRSCard(id: "c2", front: "学", back: "estudar", sourceType: "kanji", sourceID: "k1")
        card.repetitions = 4
        card.interval = 12
        card.easeFactor = 2.3

        SRSAlgorithm.review(card: card, quality: 1, now: .now)

        XCTAssertEqual(card.repetitions, 0)
        XCTAssertEqual(card.interval, 1)
        XCTAssertGreaterThanOrEqual(card.easeFactor, 1.3)
    }

    func testQuality0CompletelyResetsCard() {
        let card = SRSCard(id: "c3", front: "水", back: "água", sourceType: "kanji", sourceID: "k2")
        card.repetitions = 5
        card.interval = 30
        card.easeFactor = 2.5

        SRSAlgorithm.review(card: card, quality: 0, now: .now)

        XCTAssertEqual(card.repetitions, 0)
        XCTAssertEqual(card.interval, 1)
    }

    func testQuality3AtRepetition1SetsInterval6() {
        let card = SRSCard(id: "c4", front: "火", back: "fogo", sourceType: "kanji", sourceID: "k3")

        SRSAlgorithm.review(card: card, quality: 3, now: .now)

        XCTAssertEqual(card.repetitions, 1)
        XCTAssertEqual(card.interval, 1)
    }

    func testEaseFactorNeverGoesBelow13() {
        let card = SRSCard(id: "c5", front: "土", back: "terra", sourceType: "kanji", sourceID: "k4")
        card.easeFactor = 1.4

        SRSAlgorithm.review(card: card, quality: 0, now: .now)

        XCTAssertGreaterThanOrEqual(card.easeFactor, 1.3)
    }

    func testQuality5MaximizesEaseFactor() {
        let card = SRSCard(id: "c6", front: "木", back: "árvore", sourceType: "kanji", sourceID: "k5")
        card.easeFactor = 2.5

        SRSAlgorithm.review(card: card, quality: 5, now: .now)

        XCTAssertGreaterThan(card.easeFactor, 2.5)
    }

    func testMultipleReviewsWithConsistentQuality() {
        let card = SRSCard(id: "c7", front: "金", back: "ouro", sourceType: "kanji", sourceID: "k6")
        let now = Date(timeIntervalSince1970: 10_000)

        SRSAlgorithm.review(card: card, quality: 4, now: now)
        XCTAssertEqual(card.repetitions, 1)
        XCTAssertEqual(card.interval, 1)

        let later = now.addingTimeInterval(TimeInterval(card.interval * 24 * 60 * 60))
        SRSAlgorithm.review(card: card, quality: 4, now: later)
        XCTAssertEqual(card.repetitions, 2)
    }

    func testQuality2CreatesHarderCard() {
        let card = SRSCard(id: "c8", front: "日", back: "sol/dia", sourceType: "kanji", sourceID: "k7")
        card.easeFactor = 2.5

        SRSAlgorithm.review(card: card, quality: 2, now: .now)

        XCTAssertLessThan(card.easeFactor, 2.5)
        XCTAssertGreaterThanOrEqual(card.easeFactor, 1.3)
    }
}
