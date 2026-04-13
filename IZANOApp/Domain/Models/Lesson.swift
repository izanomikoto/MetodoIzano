import Foundation
import SwiftData

struct DialogueItem: Codable, Identifiable {
    let id: String
    let speaker: String
    let japanese: String
    let portuguese: String
}

@Model
final class Lesson {
    var id: String = ""
    var block: Int = 0
    var number: Int = 0
    var title: String = ""
    var blockTitle: String = ""
    var summary: String = ""
    var narrativeEntry: String = ""
    var textBase: String = ""
    var grammarPointsRaw: String = "[]"
    var vocabularyIDsRaw: String = "[]"
    var kanjiIntroducedRaw: String = "[]"
    var readingJP: String = ""
    var readingPT: String = ""
    var notebookExercisesRaw: String = "[]"
    var masteryChecksRaw: String = "[]"
    var dialogueScriptRaw: String = "[]"
    var audioFilesRaw: String = "[]"
    var writingPracticeRaw: String = "[]"
    var isCompleted: Bool = false
    var completedAt: Date?

    @Relationship(deleteRule: .nullify, inverse: \UserProfile.lessons)
    var profile: UserProfile?

    init(
        id: String,
        block: Int,
        number: Int,
        title: String,
        blockTitle: String,
        summary: String,
        narrativeEntry: String,
        textBase: String,
        grammarPoints: [String],
        vocabularyIDs: [String],
        kanjiIntroduced: [String],
        readingJP: String,
        readingPT: String,
        notebookExercises: [String],
        masteryChecks: [String],
        isCompleted: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id.isEmpty ? UUID().uuidString : id
        self.block = max(0, block)
        self.number = max(0, number)
        self.title = title.isEmpty ? "Lição sem título" : title
        self.blockTitle = blockTitle
        self.summary = summary
        self.narrativeEntry = narrativeEntry
        self.textBase = textBase
        self.grammarPointsRaw = StringArrayCodec.encode(grammarPoints)
        self.vocabularyIDsRaw = StringArrayCodec.encode(vocabularyIDs)
        self.kanjiIntroducedRaw = StringArrayCodec.encode(kanjiIntroduced)
        self.readingJP = readingJP
        self.readingPT = readingPT
        self.notebookExercisesRaw = StringArrayCodec.encode(notebookExercises)
        self.masteryChecksRaw = StringArrayCodec.encode(masteryChecks)
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }

    var grammarPoints: [String] {
        get { StringArrayCodec.decode(grammarPointsRaw) }
        set { grammarPointsRaw = StringArrayCodec.encode(newValue) }
    }

    var vocabularyIDs: [String] {
        get { StringArrayCodec.decode(vocabularyIDsRaw) }
        set { vocabularyIDsRaw = StringArrayCodec.encode(newValue) }
    }

    var kanjiIntroduced: [String] {
        get { StringArrayCodec.decode(kanjiIntroducedRaw) }
        set { kanjiIntroducedRaw = StringArrayCodec.encode(newValue) }
    }

    var notebookExercises: [String] {
        get { StringArrayCodec.decode(notebookExercisesRaw) }
        set { notebookExercisesRaw = StringArrayCodec.encode(newValue) }
    }

    var masteryChecks: [String] {
        get { StringArrayCodec.decode(masteryChecksRaw) }
        set { masteryChecksRaw = StringArrayCodec.encode(newValue) }
    }
    
    var dialogueScript: [DialogueItem] {
        get {
            guard let data = dialogueScriptRaw.data(using: .utf8) else {
                return []
            }
            do {
                return try JSONDecoder().decode([DialogueItem].self, from: data)
            } catch {
                #if DEBUG
                print("Failed to decode dialogueScript for lesson \(id): \(error)")
                #endif
                return []
            }
        }
        set {
            do {
                let data = try JSONEncoder().encode(newValue)
                if let string = String(data: data, encoding: .utf8) {
                    dialogueScriptRaw = string
                }
            } catch {
                #if DEBUG
                print("Failed to encode dialogueScript: \(error)")
                #endif
            }
        }
    }
    
    var audioFiles: [String] {
        get { StringArrayCodec.decode(audioFilesRaw) }
        set { audioFilesRaw = StringArrayCodec.encode(newValue) }
    }
    
    var writingPractice: [String] {
        get { StringArrayCodec.decode(writingPracticeRaw) }
        set { writingPracticeRaw = StringArrayCodec.encode(newValue) }
    }
}
