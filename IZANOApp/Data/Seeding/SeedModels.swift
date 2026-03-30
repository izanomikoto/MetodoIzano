import Foundation

struct LessonSeed: Decodable {
    let id: String
    let block: Int
    let number: Int
    let title: String
    let blockTitle: String
    let summary: String
    let narrativeEntry: String
    let textBase: String
    let grammarPoints: [String]
    let vocabularyIDs: [String]
    let kanjiIntroduced: [String]
    let readingJP: String
    let readingPT: String
    let notebookExercises: [String]
    let masteryChecks: [String]
    let isCompleted: Bool
    let dialogueScript: [DialogueItemSeed]?
    let audioFiles: [String]?
    let writingPractice: [String]?
}

struct DialogueItemSeed: Codable {
    let id: String?
    let speaker: String
    let japanese: String
    let portuguese: String
}

struct VocabularySeed: Decodable {
    let id: String
    let lessonID: String
    let surface: String
    let reading: String
    let meaningPT: String
    let tags: [String]
}

struct KanjiSeed: Decodable {
    let id: String
    let character: String
    let jlptLevel: String
    let meanings: [String]
    let onyomi: [String]
    let kunyomi: [String]
    let lessonIDs: [String]
    let strokeAssetID: String
    let reviewRank: Int
}

struct SRSCardSeed: Decodable {
    let id: String
    let front: String
    let back: String
    let reading: String?
    let sourceType: String
    let sourceID: String
}
