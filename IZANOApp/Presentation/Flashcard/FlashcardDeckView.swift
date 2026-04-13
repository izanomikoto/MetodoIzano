import SwiftData
import SwiftUI

struct FlashcardDeckView: View {
    @Environment(\.modelContext) private var modelContext

    @FocusState private var isDeckFocused: Bool
    @State private var showingBack = false
    @State private var feedbackText = "Pressione ESPAÇO para revelar a resposta."
    
    private var allCards: [SRSCard] {
        ProfileManager.shared.currentProfile?.srsCards ?? []
    }
    
    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    private var dueCards: [SRSCard] {
        let now = Date()
        return allCards
            .filter { $0.scheduledReview <= now }
            .sorted {
                if $0.scheduledReview == $1.scheduledReview {
                    return $0.createdAt < $1.createdAt
                }
                return $0.scheduledReview < $1.scheduledReview
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            header

            if let card = currentCard {
                FlashcardView(card: card, showingBack: showingBack)
                    .frame(maxWidth: .infinity)
                    .focusable()
                    .focused($isDeckFocused)
                    .onAppear { isDeckFocused = true }
                    .onKeyPress(.space) {
                        showingBack.toggle()
                        feedbackText = showingBack ? "Agora registre 0–5." : "Verso oculto novamente."
                        return .handled
                    }
                    .simultaneousGesture(
                        TapGesture()
                            .onEnded {
                                showingBack.toggle()
                                feedbackText = showingBack ? "Agora registre 0–5." : "Verso oculto novamente."
                            }
                    )

                if showingBack {
                    qualityButtons(for: card)
                }
            } else {
                emptyState
            }

            HStack {
                Image(systemName: "keyboard")
                    .font(.caption)
                Text(feedbackText)
                    .font(.callout)
            }
            .foregroundStyle(.gray)
        }
        .padding(32)
        .background(Color(hex: "2C2C2E"))
        .onChange(of: currentCard?.id) {
            showingBack = false
            isDeckFocused = true
        }
    }

    private var currentCard: SRSCard? {
        dueCards.first
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 50, height: 50)
                    Image(systemName: "rectangle.stack.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                .shadow(color: .purple.opacity(0.4), radius: 10, x: 0, y: 4)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Flashcards SRS")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("\(dueCards.count) cartões pendentes")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
                
                Spacer()
                
                if let progress = progress {
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "bolt.fill")
                                .foregroundStyle(.purple)
                            Text("\(progress.totalXP) XP")
                                .font(.caption)
                                .foregroundStyle(.white)
                        }
                        Text("\(progress.totalCardsReviewed) revisões")
                            .font(.caption)
                            .foregroundStyle(.gray)
                    }
                }
            }
        }
    }
    
    private var emptyState: some View {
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
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
            Text("Não há cartões pendentes para revisão.")
                .font(.body)
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(40)
    }

    private func qualityButtons(for card: SRSCard) -> some View {
        VStack(spacing: 12) {
            Text("Quão bem você lembrou?")
                .font(.subheadline)
                .foregroundStyle(.gray)
            
            HStack(spacing: 10) {
                ForEach(0...5, id: \.self) { quality in
                    Button(action: { registerQuality(quality, for: card) }) {
                        VStack(spacing: 6) {
                            Text("\(quality)")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text(label(for: quality))
                                .font(.caption2)
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(qualityColor(quality).opacity(0.15))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(qualityColor(quality).opacity(0.3), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func qualityColor(_ quality: Int) -> Color {
        switch quality {
        case 0: return .red
        case 1: return .orange
        case 2: return .yellow
        case 3: return .blue
        case 4: return .green
        case 5: return .purple
        default: return .gray
        }
    }

    private func label(for quality: Int) -> String {
        switch quality {
        case 0: return "Apagou"
        case 1: return "Muito\nfraco"
        case 2: return "Quase"
        case 3: return "Com\nesforço"
        case 4: return "Bom"
        case 5: return "Perfeito"
        default: return ""
        }
    }

    private func registerQuality(_ quality: Int, for card: SRSCard) {
        guard let profileID = ProfileManager.shared.currentProfile?.id else {
            feedbackText = "Nenhum perfil ativo."
            return
        }
        do {
            try SRSRepository(context: modelContext).review(card, quality: quality)
            feedbackText = "Resposta \(quality) registrada. \(dueCards.count - 1) cartões restantes."
        } catch {
            feedbackText = "Não foi possível registrar a resposta."
        }
    }
}
