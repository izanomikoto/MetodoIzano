import SwiftData
import SwiftUI

struct ProgressDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Lesson.number) private var lessons: [Lesson]
    @Query(sort: \KanjiEntry.reviewRank) private var kanji: [KanjiEntry]
    @Query private var vocabulary: [Vocabulary]
    @Query private var achievements: [Achievement]
    
    @State private var showingAchievements = false

    private var cards: [SRSCard] {
        ProfileManager.shared.currentProfile?.srsCards ?? []
    }
    
    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    private var userAchievements: [UserAchievement] {
        ProfileManager.shared.currentProfile?.achievements ?? []
    }

    private let darkBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    private let cardBackground = Color(red: 0.23, green: 0.23, blue: 0.24)
    private let secondaryBackground = Color(red: 0.17, green: 0.17, blue: 0.18)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                xpCard
                metricsGrid
                achievementsSection
                exportCard
                progressCard
            }
            .padding(24)
        }
        .background(darkBackground.ignoresSafeArea())
        .navigationTitle("Progresso")
        .sheet(isPresented: $showingAchievements) {
            AchievementsView()
        }
    }
    
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Painel")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("Visão geral do percurso")
                .font(.largeTitle.weight(.semibold))
            Text("Resumo de lições concluídas, carga de revisão e exportação local.")
                .foregroundStyle(.secondary)
        }
    }
    
    private var xpCard: some View {
        GroupBox {
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "bolt.fill")
                            .font(.title2)
                            .foregroundStyle(.purple)
                        Text("Nível \(progress?.level ?? 1)")
                            .font(.title2.weight(.bold))
                    }
                    Text("\(progress?.totalXP ?? 0) XP total")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(userAchievements.count)/\(achievements.count)")
                        .font(.title3.weight(.semibold))
                    Text("conquistas")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Button {
                    showingAchievements = true
                } label: {
                    Image(systemName: "trophy.fill")
                        .font(.title2)
                }
                .buttonStyle(.bordered)
            }
            .padding(.top, 4)
        }
    }

    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 220), spacing: 16)], spacing: 16) {
            metricCard(title: "Lições concluídas", value: "\(lessons.filter(\.isCompleted).count)/\(lessons.count)")
            metricCard(title: "Vocabulário dominado", value: "\(completedVocab)/\(vocabulary.count)")
            metricCard(title: "Kanji dominado", value: "\(completedKanji)/\(kanji.count)")
            metricCard(title: "Cartas vencidas", value: "\(cards.filter(\.isDue).count)")
            metricCard(title: "Total revisado", value: "\(progress?.totalCardsReviewed ?? 0)")
            metricCard(title: "Streak atual", value: "\(progress?.currentStreak ?? 0) dias")
            metricCard(title: "Maior streak", value: "\(progress?.longestStreak ?? 0) dias")
            metricCard(title: "Revisões perfeitas", value: "\(progress?.perfectReviews ?? 0)")
        }
    }
    
    private var achievementsSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Conquistas")
                        .font(.headline)
                    Spacer()
                    Button("Ver todas") {
                        showingAchievements = true
                    }
                    .buttonStyle(.link)
                }
                
                let earnedIDs = Set(userAchievements.map { $0.achievementID })
                let recentAchievements = achievements
                    .filter { earnedIDs.contains($0.id) }
                    .prefix(4)
                
                if recentAchievements.isEmpty {
                    Text("Complete lições e revise cards para desbloquear conquistas!")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 20)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 180), spacing: 12)], spacing: 12) {
                        ForEach(Array(recentAchievements), id: \.id) { achievement in
                            AchievementBadge(achievement: achievement, isEarned: true)
                        }
                    }
                }
            }
            .padding(.top, 4)
        }
    }
    
    private var completedVocab: Int {
        let reviewedVocabIDs = Set(cards.filter { $0.repetitions > 0 }.map { $0.sourceID })
        return vocabulary.filter { reviewedVocabIDs.contains($0.id) }.count
    }
    
    private var completedKanji: Int {
        let reviewedKanjiIDs = Set(cards.filter { $0.repetitions > 0 }.map { $0.sourceID })
        return kanji.filter { reviewedKanjiIDs.contains($0.id) }.count
    }

    private func metricCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title2.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(cardBackground, in: RoundedRectangle(cornerRadius: 12))
    }

    private var exportCard: some View {
        GroupBox("Exportação") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Exporte o progresso atual em JSON ou CSV usando `NSSavePanel`.")
                    .foregroundStyle(.secondary)

                HStack {
                    Button("Exportar JSON") {
                        exportJSON()
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Exportar CSV") {
                        exportCSV()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        }
    }

    private var progressCard: some View {
        GroupBox("Última sessão") {
            VStack(alignment: .leading, spacing: 8) {
                Text(progress?.lastStudiedDate?.formatted(date: .abbreviated, time: .shortened) ?? "Sem sessão registrada")
                Text("Notificações: \((progress?.prefersNotifications ?? true) ? "ativas" : "desligadas")")
                    .foregroundStyle(.secondary)
                Text("Cloud sync: \((progress?.prefersCloudSync ?? true) ? "preparado" : "desligado")")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        }
    }

    private func exportJSON() {
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        do {
            try ProgressExporter.exportJSON(in: modelContext, profileID: profileID)
            progress?.lastExportedAt = .now
            try modelContext.save()
        } catch {
            assertionFailure("Falha ao exportar JSON: \(error)")
        }
    }

    private func exportCSV() {
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        do {
            try ProgressExporter.exportCSV(in: modelContext, profileID: profileID)
            progress?.lastExportedAt = .now
            try modelContext.save()
        } catch {
            assertionFailure("Falha ao exportar CSV: \(error)")
        }
    }
}
