import SwiftUI
import SwiftData

struct LessonStudyView: View {
    let lesson: Lesson
    @Environment(\.modelContext) private var modelContext
    @Query private var vocabulary: [Vocabulary]
    @Query private var kanjiEntries: [KanjiEntry]
    @Query(sort: \Lesson.number) private var allLessons: [Lesson]
    
    @State private var currentSection: LessonSection = .narrative
    @State private var showAnswer = false
    
    private var currentProgress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    private var lessonsInCurrentBlock: [Lesson] {
        allLessons.filter { $0.block == lesson.block }
    }
    
    var lessonVocab: [Vocabulary] {
        vocabulary.filter { lesson.vocabularyIDs.contains($0.id) }
    }
    
    var lessonKanji: [KanjiEntry] {
        kanjiEntries.filter { lesson.kanjiIntroduced.contains($0.id) }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                
                sectionTabs
                
                sectionContent
                
                if currentSection == .exercises && !lesson.notebookExercises.isEmpty {
                    exercisesSection
                }
                
                if currentSection == .mastery && !lesson.masteryChecks.isEmpty {
                    masterySection
                }
                
                if currentSection == .dialogue && !lesson.dialogueScript.isEmpty {
                    dialogueSection
                }
                
                Spacer()
                
                navigationButtons
            }
            .padding(32)
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
    
    var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lição \(lesson.number)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.orange)
            
            Text(lesson.title)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(lesson.summary)
                .font(.body)
                .foregroundStyle(.secondary)
            
            if !lessonKanji.isEmpty {
                HStack {
                    Image(systemName: "character.ja")
                    Text("\(lessonKanji.count) kanji introduzidos")
                }
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(.blue)
            }
        }
    }
    
    var sectionTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LessonSection.allCases) { section in
                    SectionTab(
                        section: section,
                        isSelected: currentSection == section,
                        count: section.count(for: lesson),
                        action: { currentSection = section }
                    )
                }
            }
        }
    }
    
    @ViewBuilder
    var sectionContent: some View {
        switch currentSection {
        case .narrative:
            narrativeSection
        case .text:
            textSection
        case .grammar:
            grammarSection
        case .vocabulary:
            vocabularySection
        case .dialogue:
            dialogueSection
        case .exercises:
            exercisesSection
        case .mastery:
            masterySection
        }
    }
    
    var narrativeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Entrada Narrativa", systemImage: "book.fill")
                .font(.headline)
                .foregroundColor(.orange)
            
            Text(lesson.narrativeEntry)
                .font(.body)
                .lineSpacing(8)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(nsColor: .controlBackgroundColor))
                .cornerRadius(8)
        }
    }
    
    var textSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Texto Base", systemImage: "doc.text.fill")
                .font(.headline)
                .foregroundColor(.blue)
            
            VStack(alignment: .leading, spacing: 12) {
                Text(lesson.textBase)
                    .font(.body)
                    .lineSpacing(6)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
            
            if !lesson.readingJP.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Leitura em Japonês")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(lesson.readingJP)
                        .font(.title3)
                        .foregroundColor(.primary)
                }
                .padding()
                .background(Color.blue.opacity(0.15))
                .cornerRadius(8)
            }
            
            if !lesson.readingPT.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Tradução")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(lesson.readingPT)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(nsColor: .controlBackgroundColor))
                .cornerRadius(8)
            }
        }
    }
    
    var grammarSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Pontos Gramaticais", systemImage: "list.bullet.rectangle.fill")
                .font(.headline)
                .foregroundColor(.green)
            
            if !lesson.grammarPoints.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(lesson.grammarPoints, id: \.self) { point in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            Text(point)
                                .font(.body)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.green.opacity(0.15))
                .cornerRadius(8)
            } else {
                Text("Nenhum ponto gramatical específico nesta lição.")
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
    }
    
    var vocabularySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Vocabulário", systemImage: "text.word.spacing")
                .font(.headline)
                .foregroundColor(.purple)
            
            if !lessonVocab.isEmpty {
                VStack(spacing: 12) {
                    ForEach(lessonVocab) { vocab in
                        VocabularyCard(vocabulary: vocab)
                    }
                }
            } else {
                Text("Nenhum vocabulário específico nesta lição.")
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
    }
    
    var dialogueSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Diálogo", systemImage: "bubble.left.and.bubble.right.fill")
                .font(.headline)
                .foregroundColor(.cyan)
            
            if !lesson.dialogueScript.isEmpty {
                VStack(spacing: 8) {
                    ForEach(lesson.dialogueScript, id: \.speaker) { line in
                        DialogueLine(line: line)
                    }
                }
            } else {
                Text("Nenhum diálogo nesta lição.")
                    .foregroundColor(.secondary)
                    .padding()
            }
        }
    }
    
    var exercisesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Exercícios do Caderno", systemImage: "pencil.and.list.clipboard")
                .font(.headline)
                .foregroundColor(.orange)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(lesson.notebookExercises, id: \.self) { exercise in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "circle.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                            .padding(.top, 4)
                        Text(exercise)
                            .font(.body)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.15))
            .cornerRadius(8)
        }
    }
    
    var masterySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Checkpoint de Proficiência", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundColor(.green)
            
            VStack(alignment: .leading, spacing: 12) {
                ForEach(lesson.masteryChecks, id: \.self) { check in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "questionmark.circle.fill")
                            .foregroundColor(.green)
                            .padding(.top, 2)
                        Text(check)
                            .font(.body)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.green.opacity(0.15))
            .cornerRadius(8)
        }
    }
    
    var navigationButtons: some View {
        HStack {
            Spacer()
            Button(action: completeLesson) {
                Label("Marcar como Concluída", systemImage: "checkmark.circle.fill")
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
    }
    
    func completeLesson() {
        lesson.isCompleted = true
        lesson.completedAt = Foundation.Date.now
        currentProgress?.recordStudySession()
        
        if !currentProgress!.lessonsCompleted.contains(lesson.id) {
            currentProgress?.lessonsCompleted.append(lesson.id)
            currentProgress?.addXP(50)
            
            let blockNum = String(lesson.block)
            if !currentProgress!.blocksCompleted.contains(blockNum) {
                if lessonsInCurrentBlock.allSatisfy({ $0.isCompleted }) {
                    currentProgress?.blocksCompleted.append(blockNum)
                }
            }
        }
        
        if let profileID = ProfileManager.shared.currentProfile?.id {
            try? AchievementChecker.checkAndAward(in: modelContext, profileID: profileID)
        }
        try? modelContext.save()
    }
}

struct SectionTab: View {
    let section: LessonSection
    let isSelected: Bool
    let count: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: section.icon)
                Text(section.title)
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color.white.opacity(0.3) : Color.gray.opacity(0.15))
                        .cornerRadius(4)
                }
            }
            .font(.subheadline)
            .fontWeight(isSelected ? .semibold : .regular)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.orange.opacity(0.9) : Color.gray.opacity(0.08))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

struct VocabularyCard: View {
    let vocabulary: Vocabulary
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(vocabulary.surface)
                    .font(.title3)
                    .fontWeight(.semibold)
                Text(vocabulary.reading)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text(vocabulary.meaningPT)
                .font(.body)
                .foregroundStyle(.primary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct DialogueLine: View {
    let line: DialogueItem
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(line.speaker)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.blue)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(line.japanese)
                    .font(.body)
                    .fontWeight(.medium)
                Text(line.portuguese)
                    .font(.caption)
                    .foregroundStyle(Color.primary.opacity(0.75))
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

enum LessonSection: String, CaseIterable, Identifiable {
    case narrative
    case text
    case grammar
    case vocabulary
    case dialogue
    case exercises
    case mastery
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .narrative: return "Narrativa"
        case .text: return "Texto"
        case .grammar: return "Gramática"
        case .vocabulary: return "Vocab"
        case .dialogue: return "Diálogo"
        case .exercises: return "Exercícios"
        case .mastery: return "Checkpoint"
        }
    }
    
    var icon: String {
        switch self {
        case .narrative: return "book.fill"
        case .text: return "doc.text.fill"
        case .grammar: return "list.bullet.rectangle"
        case .vocabulary: return "text.word.spacing"
        case .dialogue: return "bubble.left.and.bubble.right"
        case .exercises: return "pencil.and.list.clipboard"
        case .mastery: return "checkmark.seal"
        }
    }
    
    func count(for lesson: Lesson) -> Int {
        switch self {
        case .narrative: return 0
        case .text: return 0
        case .grammar: return lesson.grammarPoints.count
        case .vocabulary: return lesson.vocabularyIDs.count
        case .dialogue: return lesson.dialogueScript.count
        case .exercises: return lesson.notebookExercises.count
        case .mastery: return lesson.masteryChecks.count
        }
    }
}

#Preview {
    LessonStudyView(lesson: Lesson(
        id: "lesson_001",
        block: 1,
        number: 1,
        title: "A língua existe",
        blockTitle: "Ouvir Antes de Decifrar",
        summary: "Introdução ao método",
        narrativeEntry: "Texto narrativo...",
        textBase: "Texto base...",
        grammarPoints: ["は", "です"],
        vocabularyIDs: ["vocab_001_01"],
        kanjiIntroduced: [],
        readingJP: "日本語",
        readingPT: "Japonês",
        notebookExercises: ["Exercício 1"],
        masteryChecks: ["Check 1"]
    ))
}
