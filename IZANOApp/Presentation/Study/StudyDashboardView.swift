import SwiftUI
import SwiftData

struct StudyDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Lesson.number) private var lessons: [Lesson]
    @Query private var vocabulary: [Vocabulary]
    @Query private var kanjiEntries: [KanjiEntry]
    
    @State private var selectedSkill: StudySkill = .lesson
    @State private var currentLesson: Lesson?
    @State private var hoveredSkill: StudySkill?
    @State private var selectedCard: Int? = nil
    
    private var srsCards: [SRSCard] {
        ProfileManager.shared.currentProfile?.srsCards ?? []
    }
    
    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    var currentLessonData: Lesson? {
        lessons.first { !$0.isCompleted } ?? lessons.first
    }
    
    private var dueCardsCount: Int {
        let now = Date()
        return srsCards.filter { $0.scheduledReview <= now }.count
    }
    
    private var currentProgress: UserProgress? {
        progress
    }
    
    private var currentBlock: Int {
        currentLessonData?.block ?? 1
    }
    
    private var nextLesson: Lesson? {
        lessons.first { !$0.isCompleted && ($0.number > (currentLessonData?.number ?? 0)) }
    }
    
    private var completedLessonsInBlock: Int {
        guard let current = currentLessonData else { return 0 }
        return lessons.filter { $0.block == current.block && $0.isCompleted }.count
    }
    
    private var totalLessonsInBlock: Int {
        guard let current = currentLessonData else { return 0 }
        return lessons.filter { $0.block == current.block }.count
    }
    
    private var blockProgress: Double {
        guard totalLessonsInBlock > 0 else { return 0 }
        return Double(completedLessonsInBlock) / Double(totalLessonsInBlock)
    }
    
    var body: some View {
        HStack(spacing: 0) {
            leftSidebar
                .frame(width: 280)
            
            Divider()
                .opacity(0.3)
            
            mainContent
                .frame(maxWidth: .infinity)
        }
        .background(Color(hex: "2C2C2E"))
        .onAppear {
            if currentLessonData != nil && currentLesson == nil {
                currentLesson = currentLessonData
            }
        }
    }
    
    var leftSidebar: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerSection
                
                statsCards
                
                skillsGrid
                
                quickActions
            }
            .padding(20)
        }
        .background(Color(hex: "1C1C1E"))
    }
    
    var headerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 50, height: 50)
                    Image(systemName: "book.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .shadow(color: .orange.opacity(0.4), radius: 10, x: 0, y: 4)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Método Japonês")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("Continue sua jornada!")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }
            
            if let lesson = currentLesson {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Lição \(lesson.number)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.orange)
                            .clipShape(Capsule())
                        
                        Spacer()
                        
                        Text("Bloco \(lesson.block)")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    }
                    
                    Text(lesson.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    
                    if nextLesson != nil {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.right")
                                .font(.caption2)
                            Text("Próxima: \(nextLesson?.title ?? "")")
                                .font(.caption)
                        }
                        .foregroundStyle(.gray)
                    }
                }
                .padding(14)
                .background(Color(hex: "3A3A3C"))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    var statsCards: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                StatCard(
                    icon: "flame.fill",
                    iconColor: .red,
                    title: "Sequência",
                    value: "\(currentProgress?.currentStreak ?? 0)",
                    subtitle: "dias",
                    gradient: [Color.red.opacity(0.1), Color.orange.opacity(0.1)]
                )
                
                StatCard(
                    icon: "trophy.fill",
                    iconColor: .yellow,
                    title: "Recorde",
                    value: "\(currentProgress?.longestStreak ?? 0)",
                    subtitle: "dias",
                    gradient: [Color.yellow.opacity(0.1), Color.orange.opacity(0.1)]
                )
            }
            
            xpCard
            
            HStack(spacing: 12) {
                StatCard(
                    icon: "checkmark.circle.fill",
                    iconColor: .green,
                    title: "Lições",
                    value: "\(lessons.filter { $0.isCompleted }.count)",
                    subtitle: "/ \(lessons.count)",
                    gradient: [Color.green.opacity(0.1), Color.teal.opacity(0.1)]
                )
                
                StatCard(
                    icon: "rectangle.stack.fill",
                    iconColor: .pink,
                    title: "Pendentes",
                    value: "\(dueCardsCount)",
                    subtitle: "cards",
                    gradient: [Color.pink.opacity(0.1), Color.purple.opacity(0.1)]
                )
            }
        }
    }
    
    var xpCard: some View {
        VStack(spacing: 10) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.subheadline)
                        .foregroundStyle(.purple)
                    Text("Nível \(currentProgress?.level ?? 1)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                }
                Spacer()
                Text("\(currentProgress?.totalXP ?? 0) XP total")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 6)
                        .fill(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geometry.size.width * CGFloat((currentProgress?.xpInCurrentLevel ?? 0)) / 100, height: 12)
                        .animation(.easeInOut(duration: 0.5), value: currentProgress?.xpInCurrentLevel)
                }
            }
            .frame(height: 12)
            
            HStack {
                Text("\(currentProgress?.xpInCurrentLevel ?? 0) / 100 XP neste nível")
                    .font(.caption2)
                    .foregroundStyle(.gray)
                Spacer()
                if let progress = currentProgress, progress.xpInCurrentLevel >= 100 {
                    Text("Level up!")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(.purple)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "2C2C2E"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.purple.opacity(0.3), lineWidth: 1)
        )
    }
    
    var skillsGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Modalidades de Estudo")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.gray)
                .padding(.horizontal, 4)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(StudySkill.allCases) { skill in
                    SkillCard(
                        skill: skill,
                        isSelected: selectedSkill == skill,
                        isHovered: hoveredSkill == skill,
                        badge: skill == .flashcards ? dueCardsCount : nil,
                        action: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedSkill = skill
                            }
                        }
                    )
                    .onHover { hovering in
                        hoveredSkill = hovering ? skill : nil
                    }
                }
            }
        }
    }
    
    var quickActions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Ações Rápidas")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.gray)
                .padding(.horizontal, 4)
            
            HStack(spacing: 10) {
                QuickActionButton(icon: "clock.fill", title: "Pomodoro", color: .red) {
                }
                QuickActionButton(icon: "chart.bar.fill", title: "Progresso", color: .blue) {
                }
                QuickActionButton(icon: "gearshape.fill", title: "Config", color: .gray) {
                }
            }
        }
    }
    
    var mainContent: some View {
        Group {
            switch selectedSkill {
            case .lesson:
                if let lesson = currentLesson {
                    LessonStudyView(lesson: lesson)
                } else {
                    emptyState
                }
            case .reading:
                ReadingStudyView(lesson: currentLesson)
            case .listening:
                ListeningStudyView(lesson: currentLesson, vocabulary: vocabulary)
            case .speaking:
                SpeakingStudyView(lesson: currentLesson, vocabulary: vocabulary)
            case .handwriting:
                HandwritingStudyView(lesson: currentLesson, kanjiEntries: kanjiEntries)
            case .flashcards:
                FlashcardStudyView()
            }
        }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.98)),
            removal: .opacity
        ))
    }
    
    var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.green.opacity(0.2), .teal.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 120, height: 120)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.green)
            }
            
            Text("Parabéns!")
                .font(.title)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            Text("Você completou todas as lições do método.")
                .font(.body)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct StatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String
    let gradient: [Color]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(iconColor)
                Spacer()
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.gray)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: "2C2C2E"))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
}

struct SkillCard: View {
    let skill: StudySkill
    let isSelected: Bool
    let isHovered: Bool
    let badge: Int?
    let action: () -> Void
    
    private var skillColor: Color {
        switch skill {
        case .lesson: return .blue
        case .reading: return .green
        case .listening: return .purple
        case .speaking: return .orange
        case .handwriting: return .red
        case .flashcards: return .pink
        }
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? skillColor : (isHovered ? skillColor.opacity(0.15) : Color(hex: "2C2C2E")))
                        .frame(height: 60)
                    
                    Image(systemName: skill.icon)
                        .font(.title2)
                        .foregroundStyle(isSelected ? .white : skillColor)
                }
                
                Text(skill.title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? skillColor : .white)
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: "2C2C2E"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(isSelected ? skillColor.opacity(0.5) : Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        }
        .buttonStyle(.plain)
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .foregroundStyle(color)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "2C2C2E"))
            )
        }
        .buttonStyle(.plain)
    }
}

enum StudySkill: String, CaseIterable, Identifiable {
    case lesson = "lesson"
    case reading = "reading"
    case listening = "listening"
    case speaking = "speaking"
    case handwriting = "handwriting"
    case flashcards = "flashcards"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .lesson: return "Lição"
        case .reading: return "Leitura"
        case .listening: return "Ouvir"
        case .speaking: return "Falar"
        case .handwriting: return "Escrever"
        case .flashcards: return "Cards"
        }
    }
    
    var icon: String {
        switch self {
        case .lesson: return "book.fill"
        case .reading: return "text.book.closed.fill"
        case .listening: return "headphones"
        case .speaking: return "waveform"
        case .handwriting: return "pencil.line"
        case .flashcards: return "rectangle.stack.fill"
        }
    }
}

#Preview {
    StudyDashboardView()
        .modelContainer(for: [Lesson.self, Vocabulary.self, KanjiEntry.self, SRSCard.self, UserProgress.self])
}
