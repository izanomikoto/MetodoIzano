import SwiftData
import XCTest
@testable import IZANOApp

final class SeedImportTests: XCTestCase {
    @MainActor
    func testSeedCreatesExpectedCountsWithoutDuplicates() throws {
        let container = try IZANOStore.makeInMemoryContainer()
        let context = ModelContext(container)
        let bundle = Bundle(for: Self.self)

        try FirstLaunchSeeder.seedIfNeeded(in: context, bundle: bundle)
        try FirstLaunchSeeder.seedIfNeeded(in: context, bundle: bundle)

        XCTAssertEqual(try context.fetch(FetchDescriptor<Lesson>()).count, 150)
        XCTAssertEqual(try context.fetch(FetchDescriptor<KanjiEntry>()).count, 207)
        XCTAssertFalse(try context.fetch(FetchDescriptor<SRSCard>()).isEmpty)
    }

    func testSeedResourceReferencesResolve() throws {
        let bundle = Bundle(for: Self.self)
        let lessons = try SeedResourceLoader.decode([LessonSeed].self, filename: "lessons_all.json", bundle: bundle)
        let vocabulary = try SeedResourceLoader.decode([VocabularySeed].self, filename: "vocabulary_all.json", bundle: bundle)
        let kanji = try SeedResourceLoader.decode([KanjiSeed].self, filename: "kanji_catalog.json", bundle: bundle)
        let cards = try SeedResourceLoader.decode([SRSCardSeed].self, filename: "srs_cards.json", bundle: bundle)

        let lessonIDs = Set(lessons.map(\.id))
        let vocabularyIDs = Set(vocabulary.map(\.id))
        let kanjiIDs = Set(kanji.map(\.id))

        XCTAssertTrue(lessons.allSatisfy { Set($0.vocabularyIDs).isSubset(of: vocabularyIDs) })
        XCTAssertTrue(lessons.allSatisfy { Set($0.kanjiIntroduced).isSubset(of: kanjiIDs) })
        XCTAssertTrue(vocabulary.allSatisfy { lessonIDs.contains($0.lessonID) })
        XCTAssertTrue(cards.allSatisfy { vocabularyIDs.contains($0.sourceID) || kanjiIDs.contains($0.sourceID) })
    }
}
