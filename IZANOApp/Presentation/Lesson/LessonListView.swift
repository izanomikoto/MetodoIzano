import SwiftData
import SwiftUI

struct LessonListView: View {
    @Environment(AppRouter.self) private var router
    @Query(sort: \Lesson.number) private var lessons: [Lesson]
    @Query private var progressItems: [UserProgress]
    @State private var selectedBlock: Int? = nil
    
    private var currentProgress: UserProgress? {
        progressItems.first
    }
    
    private var blocks: [Int] {
        Array(Set(lessons.map { $0.block })).sorted()
    }
    
    private var filteredLessons: [Lesson] {
        if let block = selectedBlock {
            return lessons.filter { $0.block == block }
        }
        return lessons
    }
    
    var body: some View {
        HSplitView {
            leftPanel
                .frame(minWidth: 280, maxWidth: 350)
            
            detailPanel
                .frame(maxWidth: .infinity)
        }
        .background(Color(hex: "2C2C2E"))
        .onAppear {
            if router.selectedLessonID == nil {
                router.selectedLessonID = lessons.first?.id
            }
        }
    }
    
    var leftPanel: some View {
        VStack(spacing: 0) {
            headerSection
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            blockFilterSection
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filteredLessons) { lesson in
                        LessonCard(
                            lesson: lesson,
                            isSelected: router.selectedLessonID == lesson.id,
                            onTap: { router.selectedLessonID = lesson.id }
                        )
                    }
                }
                .padding(16)
            }
        }
        .background(Color(hex: "1C1C1E"))
    }
    
    var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 40, height: 40)
                    Image(systemName: "book.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lições")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("\(lessons.filter { $0.isCompleted }.count) de \(lessons.count) concluídas")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                
                Spacer()
            }
            
            overallProgressBar
        }
        .padding(16)
    }
    
    var overallProgressBar: some View {
        VStack(spacing: 6) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [.blue, .cyan], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geometry.size.width * progressPercentage, height: 8)
                }
            }
            .frame(height: 8)
            
            HStack {
                Text("\(Int(progressPercentage * 100))% completo")
                    .font(.caption2)
                    .foregroundStyle(.gray)
                Spacer()
                Text("\(lessons.filter { $0.isCompleted }.count)/\(lessons.count)")
                    .font(.caption2)
                    .foregroundStyle(.gray)
            }
        }
    }
    
    var progressPercentage: Double {
        guard !lessons.isEmpty else { return 0 }
        return Double(lessons.filter { $0.isCompleted }.count) / Double(lessons.count)
    }
    
    var blockFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                BlockFilterChip(
                    title: "Todos",
                    isSelected: selectedBlock == nil,
                    action: { selectedBlock = nil }
                )
                
                ForEach(blocks, id: \.self) { block in
                    BlockFilterChip(
                        title: "Bloco \(block)",
                        isSelected: selectedBlock == block,
                        action: { selectedBlock = block }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
    
    var detailPanel: some View {
        Group {
            if let lesson = selectedLesson {
                LessonDetailView(lesson: lesson)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 60))
                        .foregroundStyle(.gray)
                    Text("Selecione uma lição")
                        .font(.title3)
                        .foregroundStyle(.gray)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(hex: "2C2C2E"))
            }
        }
    }
    
    private var selectedLesson: Lesson? {
        if let selectedID = router.selectedLessonID,
           let lesson = lessons.first(where: { $0.id == selectedID }) {
            return lesson
        }
        return lessons.first
    }
}

struct BlockFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .medium)
                .foregroundStyle(isSelected ? .white : .gray)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.blue : Color.white.opacity(0.05))
                )
        }
        .buttonStyle(.plain)
    }
}

struct LessonCard: View {
    let lesson: Lesson
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(lesson.isCompleted 
                              ? LinearGradient(colors: [.green, .teal], startPoint: .topLeading, endPoint: .bottomTrailing)
                              : LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 44, height: 44)
                    
                    if lesson.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                    } else {
                        Text("\(lesson.number)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }
                .shadow(color: (lesson.isCompleted ? Color.green : Color.orange).opacity(0.3), radius: 6, x: 0, y: 2)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(lesson.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    
                    HStack(spacing: 8) {
                        Text(lesson.blockTitle)
                            .font(.caption2)
                            .foregroundStyle(.gray)
                        
                        if !lesson.vocabularyIDs.isEmpty {
                            Text("•")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                            Text("\(lesson.vocabularyIDs.count) vocab")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                        }
                        
                        if !lesson.kanjiIntroduced.isEmpty {
                            Text("•")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                            Text("\(lesson.kanjiIntroduced.count) kanji")
                                .font(.caption2)
                                .foregroundStyle(.gray)
                        }
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color.blue.opacity(0.15) : Color(hex: "2C2C2E"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? Color.blue.opacity(0.5) : Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    LessonListView()
        .modelContainer(for: [Lesson.self, UserProgress.self])
}
