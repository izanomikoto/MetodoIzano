import SwiftUI
import SwiftData

struct AchievementsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var achievements: [Achievement]
    
    private var userAchievements: [UserAchievement] {
        ProfileManager.shared.currentProfile?.achievements ?? []
    }
    
    private var earnedIDs: Set<String> {
        Set(userAchievements.map { $0.achievementID })
    }
    
    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    xpOverview
                    
                    achievementsList
                }
                .padding(24)
            }
            .navigationTitle("Conquistas")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var xpOverview: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.title)
                        .foregroundStyle(.purple)
                    Text("Nível \(progress?.level ?? 1)")
                        .font(.title.weight(.bold))
                }
                Text("\(progress?.totalXP ?? 0) XP total")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(userAchievements.count)/\(achievements.count)")
                    .font(.title2.weight(.semibold))
                Text("conquistas")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
        .background(Color.purple.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var achievementsList: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Todas as conquistas")
                .font(.headline)
            
            let sortedAchievements = achievements.sorted { a, b in
                let aEarned = earnedIDs.contains(a.id)
                let bEarned = earnedIDs.contains(b.id)
                if aEarned != bEarned {
                    return aEarned
                }
                return a.requirement < b.requirement
            }
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), spacing: 16)], spacing: 16) {
                ForEach(sortedAchievements, id: \.id) { achievement in
                    AchievementDetailCard(
                        achievement: achievement,
                        isEarned: earnedIDs.contains(achievement.id),
                        progress: progressValue(for: achievement)
                    )
                }
            }
        }
    }
    
    private func progressValue(for achievement: Achievement) -> Int {
        guard let progress = progress else { return 0 }
        
        switch achievement.achievementType {
        case .cardsReviewed:
            return progress.totalCardsReviewed
        case .lessonsCompleted:
            return progress.lessonsCompleted.count
        case .streakDays:
            return progress.longestStreak
        case .kanjiMastered:
            return progress.kanjiMastered.count
        case .perfectReviews:
            return progress.perfectReviews
        case .totalXPEarned:
            return progress.totalXP
        case .blocksCompleted:
            return progress.blocksCompleted.count
        case .firstLesson:
            return progress.lessonsCompleted.isEmpty ? 0 : 1
        case .none:
            return 0
        }
    }
}

struct AchievementDetailCard: View {
    let achievement: Achievement
    let isEarned: Bool
    let progress: Int
    
    var progressPercentage: Double {
        guard achievement.requirement > 0 else { return 0 }
        return min(1.0, Double(progress) / Double(achievement.requirement))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .fill(isEarned ? tierColor.opacity(0.2) : Color.gray.opacity(0.1))
                        .frame(width: 40, height: 40)
                    Image(systemName: achievement.iconName)
                        .font(.title3)
                        .foregroundStyle(isEarned ? tierColor : .gray)
                }
                
                Spacer()
                
                if isEarned {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else {
                    Text("\(Int(progressPercentage * 100))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Text(NSLocalizedString(achievement.titleKey, comment: ""))
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            
            Text(NSLocalizedString(achievement.descriptionKey, comment: ""))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            
            if !isEarned {
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.gray.opacity(0.2))
                        RoundedRectangle(cornerRadius: 3)
                            .fill(tierColor.opacity(0.5))
                            .frame(width: geometry.size.width * progressPercentage)
                    }
                }
                .frame(height: 6)
                
                Text("\(progress)/\(achievement.requirement)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            } else {
                if achievement.xpReward > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "bolt.fill")
                            .font(.caption2)
                        Text("+\(achievement.xpReward) XP")
                            .font(.caption2)
                    }
                    .foregroundStyle(.purple)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isEarned ? tierColor.opacity(0.08) : Color(nsColor: .controlBackgroundColor).opacity(0.4))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isEarned ? tierColor.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
    
    private var tierColor: Color {
        switch achievement.achievementTier {
        case .bronze: return .orange
        case .silver: return .gray
        case .gold: return .yellow
        case .platinum: return .purple
        case .none: return .gray
        }
    }
}

struct AchievementBadge: View {
    let achievement: Achievement
    let isEarned: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(isEarned ? tierColor.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 32, height: 32)
                Image(systemName: achievement.iconName)
                    .font(.subheadline)
                    .foregroundStyle(isEarned ? tierColor : .gray)
            }
            
            Text(NSLocalizedString(achievement.titleKey, comment: ""))
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
                .foregroundStyle(isEarned ? .primary : .secondary)
            
            Spacer()
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isEarned ? tierColor.opacity(0.08) : Color(nsColor: .controlBackgroundColor).opacity(0.4))
        )
    }
    
    private var tierColor: Color {
        switch achievement.achievementTier {
        case .bronze: return .orange
        case .silver: return .gray
        case .gold: return .yellow
        case .platinum: return .purple
        case .none: return .gray
        }
    }
}
