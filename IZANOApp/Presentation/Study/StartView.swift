import SwiftUI
import SwiftData

struct StartView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(AppRouter.self) private var router
    @Query(sort: \Lesson.number) private var lessons: [Lesson]
    @Query private var vocabulary: [Vocabulary]
    @Query private var kanjiEntries: [KanjiEntry]
    
    @State private var errorMessage: String?
    @State private var showError = false
    
    private var srsCards: [SRSCard] {
        ProfileManager.shared.currentProfile?.srsCards ?? []
    }
    
    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    private var currentLesson: Lesson? {
        lessons.first { !$0.isCompleted } ?? lessons.first
    }
    
    private var dueCardsCount: Int {
        let now = Date()
        return srsCards.filter { $0.scheduledReview <= now }.count
    }
    
    private var completedLessons: Int {
        lessons.filter(\.isCompleted).count
    }
    
    private var currentBlock: Int {
        currentLesson?.block ?? 1
    }
    
    private var blockTitle: String {
        switch currentBlock {
        case 1: return "Entrada Perceptiva"
        case 2: return "Alfabetização Funcional"
        case 3: return "Comunicação Cotidiana"
        case 4: return "Estruturas Intermediárias"
        case 5: return "Fluência Funcional"
        case 6: return "Consolidação"
        default: return "Bloco \(currentBlock)"
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                headerSection
                quickActionsSection
                statsSection
                continueSection
            }
            .padding(32)
        }
        .background(Color(hex: "2C2C2E"))
        .alert("Erro", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "Ocorreu um erro desconhecido")
        }
        .onAppear {
            progress?.recordStudySession()
            do {
                try modelContext.save()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
    
    private var headerSection: some View {
        HStack(spacing: 24) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 90, height: 90)
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.white)
            }
            .shadow(color: .orange.opacity(0.4), radius: 15, x: 0, y: 5)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Bem-vindo ao")
                    .font(.title3)
                    .foregroundStyle(.gray)
                Text("Método IZANO")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                Text("Sua jornada de japonês começa aqui")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }
        }
    }
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ações rápidas")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            
            HStack(spacing: 16) {
                quickActionButton(
                    icon: "book.fill",
                    title: "Continuar lição",
                    subtitle: currentLesson.map { "Lição \($0.number): \($0.title)" } ?? "Nenhuma lição",
                    color: .blue
                ) {
                    router.selection = .study
                }
                
                quickActionButton(
                    icon: "rectangle.stack.fill",
                    title: "Revisar flashcards",
                    subtitle: dueCardsCount > 0 ? "\(dueCardsCount) cartões pendentes" : "Nenhum cartão pendente",
                    color: .purple
                ) {
                    router.selection = .flashcards
                }
                
                quickActionButton(
                    icon: "brain.head.profile",
                    title: "Modo foco",
                    subtitle: "Técnica Pomodoro",
                    color: .red
                ) {
                    router.selection = .focus
                }
            }
        }
    }
    
    private func quickActionButton(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(color.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundStyle(color)
                }
                .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 3)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.gray)
                        .lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(hex: "3A3A3C"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Seu progresso")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            
            HStack(spacing: 16) {
                statCard(
                    title: "Lições",
                    value: "\(completedLessons)/\(lessons.count)",
                    subtitle: "concluídas",
                    icon: "book.closed.fill",
                    color: .green
                )
                statCard(
                    title: "Streak",
                    value: "\(progress?.currentStreak ?? 0)",
                    subtitle: "dias",
                    icon: "flame.fill",
                    color: .orange
                )
                statCard(
                    title: "XP Total",
                    value: "\(progress?.totalXP ?? 0)",
                    subtitle: "pontos",
                    icon: "bolt.fill",
                    color: .purple
                )
            }
        }
    }
    
    private func statCard(title: String, value: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundStyle(color)
                }
                
                Spacer()
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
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
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "3A3A3C"))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.05), lineWidth: 1)
                )
        )
    }
    
    private var continueSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Bloco atual")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(blockTitle)
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                    Text("Bloco \(currentBlock)")
                        .font(.caption)
                        .foregroundStyle(.gray)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .clipShape(Capsule())
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 10)
                        
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geometry.size.width * progressPercentage, height: 10)
                    }
                }
                .frame(height: 10)
                
                if let lesson = currentLesson {
                    HStack {
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundStyle(.orange)
                        Text("Próxima lição: \(lesson.title)")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                    }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(hex: "3A3A3C"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.orange.opacity(0.2), lineWidth: 1)
                    )
            )
            
            Button(action: { router.selection = .lessons }) {
                HStack {
                    Image(systemName: "arrow.right")
                    Text("Ir para lições")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                )
            }
            .buttonStyle(.plain)
            .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 4)
        }
    }
    
    private var progressPercentage: Double {
        guard !lessons.isEmpty else { return 0 }
        return Double(completedLessons) / Double(lessons.count)
    }
}

#Preview {
    StartView()
        .modelContainer(IZANOStore.shared.container)
}
