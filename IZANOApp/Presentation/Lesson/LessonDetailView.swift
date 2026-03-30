import SwiftData
import SwiftUI

struct LessonDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Vocabulary.id) private var allVocabulary: [Vocabulary]
    @Query(sort: \KanjiEntry.reviewRank) private var allKanji: [KanjiEntry]
    
    let lesson: Lesson
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                
                if !lesson.summary.isEmpty {
                    summaryCard
                }
                
                textCard(title: "Entrada narrativa", body: lesson.narrativeEntry, icon: "text.book.closed")
                
                textCard(title: "Texto-base", body: lesson.textBase, icon: "doc.text")
                
                bulletsCard(title: "Pontos gramaticais", items: lesson.grammarPoints, icon: "list.bullet")
                
                vocabularyCard
                
                kanjiCard
                
                readingCard
                
                bulletsCard(title: "Exercícios de caderno", items: lesson.notebookExercises, icon: "pencil.and.list.clipboard")
                
                bulletsCard(title: "Checklist de domínio", items: lesson.masteryChecks, icon: "checkmark.circle")
                
                completionCard
            }
            .padding(24)
        }
        .background(Color(hex: "2C2C2E"))
    }
    
    var header: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                Circle()
                    .fill(lesson.isCompleted
                          ? LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing)
                          : LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 60, height: 60)
                
                if lesson.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                } else {
                    Text("\(lesson.number)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
            .shadow(color: (lesson.isCompleted ? Color.green : Color.orange).opacity(0.4), radius: 10, x: 0, y: 4)
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text("Lição \(lesson.number)")
                        .font(.caption)
                        .foregroundStyle(.gray)
                    
                    Text("•")
                        .foregroundStyle(.gray)
                    
                    Text(lesson.blockTitle)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.orange)
                }
                
                Text(lesson.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                if lesson.isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.caption)
                        Text("Concluída")
                            .font(.caption)
                    }
                    .foregroundStyle(.green)
                }
            }
            
            Spacer()
        }
    }
    
    var summaryCard: some View {
        Text(lesson.summary)
            .font(.body)
            .foregroundStyle(.gray)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "3A3A3C"))
            )
    }
    
    @ViewBuilder
    private var vocabularyCard: some View {
        let items = allVocabulary.filter { lesson.vocabularyIDs.contains($0.id) }
        
        if items.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "textformat.abc")
                        .foregroundStyle(.blue)
                    Text("Vocabulário (\(items.count))")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(items) { vocabulary in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(vocabulary.surface)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text(vocabulary.reading)
                                .font(.caption)
                                .foregroundStyle(.gray)
                            Text(vocabulary.meaningPT)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: "3A3A3C"))
                        )
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private var kanjiCard: some View {
        let items = allKanji.filter { lesson.kanjiIntroduced.contains($0.id) }
        
        if items.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "character.textbox")
                        .foregroundStyle(.red)
                    Text("Kanji (\(items.count))")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: min(items.count, 6)), spacing: 12) {
                    ForEach(items) { kanji in
                        VStack(spacing: 6) {
                            Text(kanji.character)
                                .font(.system(size: 36, weight: .regular, design: .serif))
                                .foregroundStyle(.white)
                            Text(kanji.jlptLevel)
                                .font(.caption2)
                                .foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: "3A3A3C"))
                        )
                    }
                }
            }
        }
    }
    
    private var readingCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "headphones")
                    .foregroundStyle(.purple)
                Text("Leitura guiada")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(lesson.readingJP)
                    .font(.title3)
                    .foregroundStyle(.white)
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                Text(lesson.readingPT)
                    .font(.body)
                    .foregroundStyle(.gray)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "3A3A3C"))
            )
        }
    }
    
    private var completionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: lesson.isCompleted ? "checkmark.seal.fill" : "circle")
                    .foregroundStyle(lesson.isCompleted ? .green : .gray)
                Text(lesson.isCompleted ? "Concluída" : "Em andamento")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            
            Button(action: toggleCompleted) {
                HStack {
                    Image(systemName: lesson.isCompleted ? "arrow.counterclockwise" : "checkmark")
                    Text(lesson.isCompleted ? "Reabrir lição" : "Marcar como concluída")
                }
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(lesson.isCompleted ? Color.gray : Color.green)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "3A3A3C"))
        )
    }
    
    @ViewBuilder
    private func textCard(title: String, body: String, icon: String) -> some View {
        if body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: icon)
                        .foregroundStyle(.blue)
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                Text(body)
                    .font(.body)
                    .foregroundStyle(.gray)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(hex: "3A3A3C"))
                    )
            }
        }
    }
    
    @ViewBuilder
    private func bulletsCard(title: String, items: [String], icon: String) -> some View {
        if items.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: icon)
                        .foregroundStyle(.orange)
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(items, id: \.self) { item in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(Color.orange)
                                .frame(width: 6, height: 6)
                                .padding(.top, 6)
                            Text(item)
                                .font(.body)
                                .foregroundStyle(.gray)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: "3A3A3C"))
                )
            }
        }
    }
    
    private func toggleCompleted() {
        do {
            try LessonRepository(context: modelContext).toggleCompleted(lesson)
        } catch {
            assertionFailure("Falha ao atualizar lição: \(error)")
        }
    }
}
