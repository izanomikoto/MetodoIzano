import SwiftUI
import SwiftData

struct ReadingStudyView: View {
    let lesson: Lesson?
    @Query(sort: \Vocabulary.surface) private var allVocabulary: [Vocabulary]
    @Query private var kanjiEntries: [KanjiEntry]
    
    @State private var selectedMode: ReadingMode = .lesson
    @State private var selectedText: String = ""
    @State private var showTranslation = false
    
    var vocabulary: [Vocabulary] {
        guard let lesson = lesson else { return Array(allVocabulary.prefix(50)) }
        return allVocabulary.filter { lesson.vocabularyIDs.contains($0.id) }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
            
            Divider()
            
            modeSelector
            
            Divider()
            
            contentArea
        }
        .background(Color(nsColor: .textBackgroundColor))
    }
    
    var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Label("Leitura", systemImage: "text.book.closed.fill")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Pratique leitura em japonês")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .padding()
    }
    
    var modeSelector: some View {
        HStack(spacing: 12) {
            ForEach(ReadingMode.allCases) { mode in
                Button(action: { selectedMode = mode }) {
                    HStack {
                        Image(systemName: mode.icon)
                        Text(mode.title)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedMode == mode ? Color.blue : Color.gray.opacity(0.1))
                    .foregroundColor(selectedMode == mode ? .white : .primary)
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding()
    }
    
    @ViewBuilder
    var contentArea: some View {
        switch selectedMode {
        case .lesson:
            lessonReadingView
        case .vocabulary:
            vocabularyReadingView
        case .kanji:
            kanjiReadingView
        case .free:
            freeReadingView
        }
    }
    
    var lessonReadingView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if let lesson = lesson {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(lesson.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text(lesson.readingJP)
                                .font(.title)
                                .lineSpacing(8)
                            
                            Button(action: { showTranslation.toggle() }) {
                                Label("Mostrar tradução", systemImage: showTranslation ? "eye.slash" : "eye")
                                    .font(.caption)
                            }
                            .buttonStyle(.plain)
                            .foregroundColor(.blue)
                            
                            if showTranslation {
                                Text(lesson.readingPT)
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color(nsColor: .controlBackgroundColor))
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(12)
                    }
                    
                    if !lesson.dialogueScript.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Diálogos")
                                .font(.headline)
                            
                            ForEach(lesson.dialogueScript) { line in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(line.japanese)
                                        .font(.body)
                                    Text(line.portuguese)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(nsColor: .controlBackgroundColor))
                                .cornerRadius(8)
                            }
                        }
                    }
                } else {
                    Text("Selecione uma lição para praticar leitura")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .padding()
        }
    }
    
    var vocabularyReadingView: some View {
        ScrollView {
            VStack(spacing: 16) {
                if vocabulary.isEmpty {
                    Text("Vocabulário não disponível")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(vocabulary) { vocab in
                        VocabularyReadingCard(vocabulary: vocab)
                    }
                }
            }
            .padding()
        }
    }
    
    var kanjiReadingView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(kanjiEntries.prefix(20)) { kanji in
                    KanjiReadingCard(kanji: kanji)
                }
            }
            .padding()
        }
    }
    
    var freeReadingView: some View {
        VStack {
            TextEditor(text: $selectedText)
                .font(.body)
                .padding(8)
                .background(Color(nsColor: .textBackgroundColor))
            
            if !selectedText.isEmpty {
                Text("Digite texto em japonês para praticar")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct VocabularyReadingCard: View {
    let vocabulary: Vocabulary
    @State private var showReading = false
    
    var body: some View {
        Button(action: { showReading.toggle() }) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(vocabulary.surface)
                        .font(.title2)
                        .fontWeight(.bold)
                    Spacer()
                    if showReading {
                        Text(vocabulary.reading)
                            .font(.body)
                            .foregroundColor(.blue)
                    }
                }
                
                if showReading {
                    Text(vocabulary.meaningPT)
                        .font(.body)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}

struct KanjiReadingCard: View {
    let kanji: KanjiEntry
    
    var body: some View {
        HStack(spacing: 16) {
            Text(kanji.character)
                .font(.system(size: 40))
                .frame(width: 60)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(kanji.meanings.joined(separator: ", "))
                    .font(.headline)
                
                if !kanji.onyomi.isEmpty {
                    Text("On: \(kanji.onyomi.joined(separator: ", "))")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                if !kanji.kunyomi.isEmpty {
                    Text("Kun: \(kanji.kunyomi.joined(separator: ", "))")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

enum ReadingMode: String, CaseIterable, Identifiable {
    case lesson = "lesson"
    case vocabulary = "vocabulary"
    case kanji = "kanji"
    case free = "free"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .lesson: return "Lição"
        case .vocabulary: return "Vocabulário"
        case .kanji: return "Kanji"
        case .free: return "Livre"
        }
    }
    
    var icon: String {
        switch self {
        case .lesson: return "book.fill"
        case .vocabulary: return "text.word.spacing"
        case .kanji: return "character.ja"
        case .free: return "pencil"
        }
    }
}

#Preview {
    ReadingStudyView(lesson: nil)
        .modelContainer(for: [Lesson.self, Vocabulary.self, KanjiEntry.self])
}
