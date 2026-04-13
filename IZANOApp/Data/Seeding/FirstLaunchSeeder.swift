import Foundation
import SwiftData

enum FirstLaunchSeeder {
    @MainActor
    static func seedIfNeeded(in context: ModelContext, profileID: String, bundle: Bundle = .main) throws {
        let profileDescriptor = FetchDescriptor<UserProfile>(
            predicate: #Predicate { $0.id == profileID }
        )
        guard let profile = try context.fetch(profileDescriptor).first else {
            throw RepositoryError.profileNotFound
        }

        let lessonDescriptor = FetchDescriptor<Lesson>(
            predicate: #Predicate { $0.profile?.id == profileID }
        )
        let existingLessons = try context.fetch(lessonDescriptor)
        guard existingLessons.isEmpty else {
            return
        }

        let lessons = try SeedResourceLoader.decode([LessonSeed].self, filename: "lessons_all.json", bundle: bundle)
        let vocabularies = try SeedResourceLoader.decode([VocabularySeed].self, filename: "vocabulary_all.json", bundle: bundle)
        let kanji = try SeedResourceLoader.decode([KanjiSeed].self, filename: "kanji_catalog.json", bundle: bundle)
        let cards = try SeedResourceLoader.decode([SRSCardSeed].self, filename: "srs_cards.json", bundle: bundle)

        for seed in lessons {
            let lesson = Lesson(
                id: seed.id,
                block: seed.block,
                number: seed.number,
                title: seed.title,
                blockTitle: seed.blockTitle,
                summary: seed.summary,
                narrativeEntry: seed.narrativeEntry,
                textBase: seed.textBase,
                grammarPoints: seed.grammarPoints,
                vocabularyIDs: seed.vocabularyIDs,
                kanjiIntroduced: seed.kanjiIntroduced,
                readingJP: seed.readingJP,
                readingPT: seed.readingPT,
                notebookExercises: seed.notebookExercises,
                masteryChecks: seed.masteryChecks,
                isCompleted: seed.isCompleted
            )
            lesson.profile = profile
            
            if let dialogue = seed.dialogueScript {
                let items = dialogue.enumerated().map { index, item in
                    DialogueItem(id: item.id ?? "\(lesson.id)_dialogue_\(index)", speaker: item.speaker, japanese: item.japanese, portuguese: item.portuguese)
                }
                lesson.dialogueScript = items
            }
            if let audio = seed.audioFiles {
                lesson.audioFiles = audio
            }
            if let writing = seed.writingPractice {
                lesson.writingPractice = writing
            }
            
            context.insert(lesson)
        }

        for seed in vocabularies {
            context.insert(
                Vocabulary(
                    id: seed.id,
                    lessonID: seed.lessonID,
                    surface: seed.surface,
                    reading: seed.reading,
                    meaningPT: seed.meaningPT,
                    tags: seed.tags
                )
            )
        }

        for seed in kanji {
            let entry = KanjiEntry(
                id: seed.id,
                character: seed.character,
                jlptLevel: seed.jlptLevel,
                meanings: seed.meanings,
                onyomi: seed.onyomi,
                kunyomi: seed.kunyomi,
                lessonIDs: seed.lessonIDs,
                strokeAssetID: seed.strokeAssetID,
                reviewRank: seed.reviewRank
            )
            entry.profile = profile
            context.insert(entry)
        }

        for seed in cards {
            let card = SRSCard(
                id: seed.id,
                front: seed.front,
                back: seed.back,
                reading: seed.reading,
                sourceType: seed.sourceType,
                sourceID: seed.sourceID
            )
            card.profile = profile
            context.insert(card)
        }

        try seedAchievements(in: context)
        try context.save()
    }

    @MainActor
    private static func ensureProgressExists(in context: ModelContext, profile: UserProfile) throws {
        guard let progress = profile.progress else {
            let newProgress = UserProgress()
            profile.progress = newProgress
            context.insert(newProgress)
            return
        }
    }
    
    @MainActor
    private static func seedAchievements(in context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<Achievement>())
        guard existing.isEmpty else { return }
        
        let achievements: [Achievement] = [
            Achievement(id: "first_lesson", type: .firstLesson, tier: .bronze, requirement: 1, titleKey: "achievement.firstLesson.title", descriptionKey: "achievement.firstLesson.desc", iconName: "book.fill", xpReward: 50),
            
            Achievement(id: "cards_10", type: .cardsReviewed, tier: .bronze, requirement: 10, titleKey: "achievement.cards10.title", descriptionKey: "achievement.cards10.desc", iconName: "rectangle.stack.fill", xpReward: 25),
            Achievement(id: "cards_100", type: .cardsReviewed, tier: .silver, requirement: 100, titleKey: "achievement.cards100.title", descriptionKey: "achievement.cards100.desc", iconName: "rectangle.stack.fill", xpReward: 50),
            Achievement(id: "cards_500", type: .cardsReviewed, tier: .gold, requirement: 500, titleKey: "achievement.cards500.title", descriptionKey: "achievement.cards500.desc", iconName: "rectangle.stack.fill", xpReward: 100),
            Achievement(id: "cards_1000", type: .cardsReviewed, tier: .platinum, requirement: 1000, titleKey: "achievement.cards1000.title", descriptionKey: "achievement.cards1000.desc", iconName: "rectangle.stack.fill", xpReward: 200),
            
            Achievement(id: "streak_7", type: .streakDays, tier: .bronze, requirement: 7, titleKey: "achievement.streak7.title", descriptionKey: "achievement.streak7.desc", iconName: "flame.fill", xpReward: 50),
            Achievement(id: "streak_30", type: .streakDays, tier: .silver, requirement: 30, titleKey: "achievement.streak30.title", descriptionKey: "achievement.streak30.desc", iconName: "flame.fill", xpReward: 100),
            Achievement(id: "streak_100", type: .streakDays, tier: .gold, requirement: 100, titleKey: "achievement.streak100.title", descriptionKey: "achievement.streak100.desc", iconName: "flame.fill", xpReward: 250),
            Achievement(id: "streak_365", type: .streakDays, tier: .platinum, requirement: 365, titleKey: "achievement.streak365.title", descriptionKey: "achievement.streak365.desc", iconName: "flame.fill", xpReward: 500),
            
            Achievement(id: "lessons_5", type: .lessonsCompleted, tier: .bronze, requirement: 5, titleKey: "achievement.lessons5.title", descriptionKey: "achievement.lessons5.desc", iconName: "book.closed.fill", xpReward: 50),
            Achievement(id: "lessons_15", type: .lessonsCompleted, tier: .silver, requirement: 15, titleKey: "achievement.lessons15.title", descriptionKey: "achievement.lessons15.desc", iconName: "book.closed.fill", xpReward: 100),
            Achievement(id: "lessons_all", type: .lessonsCompleted, tier: .platinum, requirement: 90, titleKey: "achievement.lessonsAll.title", descriptionKey: "achievement.lessonsAll.desc", iconName: "book.closed.fill", xpReward: 500),
            
            Achievement(id: "kanji_50", type: .kanjiMastered, tier: .bronze, requirement: 50, titleKey: "achievement.kanji50.title", descriptionKey: "achievement.kanji50.desc", iconName: "character.book.closed.fill", xpReward: 50),
            Achievement(id: "kanji_200", type: .kanjiMastered, tier: .silver, requirement: 200, titleKey: "achievement.kanji200.title", descriptionKey: "achievement.kanji200.desc", iconName: "character.book.closed.fill", xpReward: 150),
            Achievement(id: "kanji_500", type: .kanjiMastered, tier: .gold, requirement: 500, titleKey: "achievement.kanji500.title", descriptionKey: "achievement.kanji500.desc", iconName: "character.book.closed.fill", xpReward: 300),
            Achievement(id: "kanji_all", type: .kanjiMastered, tier: .platinum, requirement: 2136, titleKey: "achievement.kanjiAll.title", descriptionKey: "achievement.kanjiAll.desc", iconName: "character.book.closed.fill", xpReward: 1000),
            
            Achievement(id: "perfect_10", type: .perfectReviews, tier: .bronze, requirement: 10, titleKey: "achievement.perfect10.title", descriptionKey: "achievement.perfect10.desc", iconName: "star.fill", xpReward: 25),
            Achievement(id: "perfect_50", type: .perfectReviews, tier: .silver, requirement: 50, titleKey: "achievement.perfect50.title", descriptionKey: "achievement.perfect50.desc", iconName: "star.fill", xpReward: 75),
            Achievement(id: "perfect_200", type: .perfectReviews, tier: .gold, requirement: 200, titleKey: "achievement.perfect200.title", descriptionKey: "achievement.perfect200.desc", iconName: "star.fill", xpReward: 200),
            
            Achievement(id: "xp_500", type: .totalXPEarned, tier: .bronze, requirement: 500, titleKey: "achievement.xp500.title", descriptionKey: "achievement.xp500.desc", iconName: "bolt.fill", xpReward: 0),
            Achievement(id: "xp_2000", type: .totalXPEarned, tier: .silver, requirement: 2000, titleKey: "achievement.xp2000.title", descriptionKey: "achievement.xp2000.desc", iconName: "bolt.fill", xpReward: 0),
            Achievement(id: "xp_10000", type: .totalXPEarned, tier: .gold, requirement: 10000, titleKey: "achievement.xp10000.title", descriptionKey: "achievement.xp10000.desc", iconName: "bolt.fill", xpReward: 0),
            
            Achievement(id: "block_1", type: .blocksCompleted, tier: .bronze, requirement: 1, titleKey: "achievement.block1.title", descriptionKey: "achievement.block1.desc", iconName: "square.stack.3d.up.fill", xpReward: 100),
            Achievement(id: "block_all", type: .blocksCompleted, tier: .gold, requirement: 6, titleKey: "achievement.blockAll.title", descriptionKey: "achievement.blockAll.desc", iconName: "square.stack.3d.up.fill", xpReward: 500),
        ]
        
        for achievement in achievements {
            context.insert(achievement)
        }
    }
}
