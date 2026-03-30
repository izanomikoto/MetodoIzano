import SwiftUI
import SwiftData

struct FlashcardStudyView: View {
    @Environment(\.modelContext) private var modelContext
    
    private var allCards: [SRSCard] {
        ProfileManager.shared.currentProfile?.srsCards ?? []
    }
    
    private var dueCards: [SRSCard] {
        let now = Date()
        return allCards.filter { $0.scheduledReview <= now }
    }
    
    private var totalCardsCount: Int {
        allCards.count
    }
    
    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var showingAnswer = false
    @State private var sessionComplete = false
    
    @State private var newFront = ""
    @State private var newBack = ""
    @State private var newReading = ""
    @State private var showAddCard = false
    @State private var errorMessage: String?
    @State private var showError = false
    
    var currentCard: SRSCard? {
        guard currentIndex < dueCards.count else { return nil }
        return dueCards[currentIndex]
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
            
            Divider()
            
            if dueCards.isEmpty {
                emptyStateView
            } else if sessionComplete {
                sessionCompleteView
            } else {
                flashcardArea
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .sheet(isPresented: $showAddCard) {
            AddCardSheet(
                front: $newFront,
                back: $newBack,
                reading: $newReading,
                onSave: addCard,
                onCancel: { showAddCard = false }
            )
        }
        .alert("Erro", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "Ocorreu um erro desconhecido")
        }
    }
    
    var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Label("Flashcards", systemImage: "rectangle.stack.fill")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("\(dueCards.count) cartões para revisar hoje")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if !dueCards.isEmpty {
                Text("\(currentIndex + 1) / \(dueCards.count)")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            
            Button(action: { showAddCard = true }) {
                Label("Novo cartão", systemImage: "plus")
            }
            .buttonStyle(.bordered)
        }
        .padding()
    }
    
    var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("Parabéns!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Você revisou todos os cartões de hoje.")
                .font(.body)
                .foregroundColor(.secondary)
            
            if !allCards.isEmpty {
                VStack(spacing: 8) {
                    Text("Total de cartões: \(allCards.count)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Button("Revisar todos novamente") {
                        resetAllCards()
                    }
                    .buttonStyle(.bordered)
                }
            }
            
            Button(action: { showAddCard = true }) {
                Label("Criar novo cartão", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
            .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    var sessionCompleteView: some View {
        VStack(spacing: 20) {
            Image(systemName: "star.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)
            
            Text("Sessão completa!")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Você revisou \(currentIndex) cartões")
                .font(.body)
                .foregroundColor(.secondary)
            
            HStack(spacing: 20) {
                Button("Voltar ao início") {
                    currentIndex = 0
                    sessionComplete = false
                }
                .buttonStyle(.borderedProminent)
                
                Button("Criar mais cartões") {
                    showAddCard = true
                }
                .buttonStyle(.bordered)
            }
            .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    var flashcardArea: some View {
        VStack(spacing: 24) {
            progressBar
            
            Spacer()
            
            if let card = currentCard {
                flashcardCard(card: card)
                
                Spacer()
                
                if showingAnswer {
                    ratingButtons
                } else {
                    Button("Mostrar resposta") {
                        withAnimation(.spring(response: 0.5)) {
                            showingAnswer = true
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.bottom, 40)
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(height: 6)
                    .cornerRadius(3)
                
                Rectangle()
                    .fill(Color.orange)
                    .frame(width: geometry.size.width * CGFloat(currentIndex) / CGFloat(max(dueCards.count, 1)), height: 6)
                    .cornerRadius(3)
                    .animation(.linear, value: currentIndex)
            }
        }
        .frame(height: 6)
    }
    
    func flashcardCard(card: SRSCard) -> some View {
        Button(action: { withAnimation { isFlipped.toggle() } }) {
            VStack(spacing: 20) {
                Spacer()
                
                if isFlipped {
                    VStack(spacing: 12) {
                        Text(card.back)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        if let reading = card.reading, !reading.isEmpty {
                            Text(reading)
                                .font(.title3)
                                .foregroundColor(.blue)
                        }
                    }
                } else {
                    Text(card.front)
                        .font(.system(size: 48))
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                Text("Toque para virar")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(width: 400, height: 280)
            .background(isFlipped ? Color.green.opacity(0.2) : Color.orange.opacity(0.2))
            .foregroundColor(isFlipped ? Color(red: 0, green: 0.5, blue: 0) : Color(red: 0.8, green: 0.4, blue: 0))
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(isFlipped ? "Resposta: \(card.back)" : "Frente: \(card.front)")
        .accessibilityHint("Toque duas vezes para virar")
    }
    
    var ratingButtons: some View {
        VStack(spacing: 12) {
            Text("Quão bem você lembrou?")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                ForEach([0, 1, 2, 3, 4, 5], id: \.self) { quality in
                    Button(action: { rateCard(quality: quality) }) {
                        Text("\(quality)")
                            .font(.headline)
                            .frame(width: 50, height: 50)
                            .background(qualityColor(quality))
                            .foregroundColor(.white)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(qualityLabel(quality))
                }
            }
            
            HStack(spacing: 4) {
                ForEach(["Novamente", "Difícil", "Ok", "Fácil", "Perfeito"], id: \.self) { label in
                    Text(label)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .frame(width: 60)
                }
            }
        }
        .padding(.bottom, 40)
    }
    
    func qualityColor(_ quality: Int) -> Color {
        switch quality {
        case 0: return .red
        case 1: return .orange
        case 2: return .yellow
        case 3: return .blue
        case 4: return .green
        case 5: return .green
        default: return .gray
        }
    }
    
    func qualityLabel(_ quality: Int) -> String {
        switch quality {
        case 0: return "Novamente"
        case 1: return "Difícil"
        case 2: return "Ok"
        case 3: return "Bom"
        case 4: return "Fácil"
        case 5: return "Perfeito"
        default: return "\(quality)"
        }
    }
    
    func rateCard(quality: Int) {
        guard let card = currentCard else { return }
        
        SRSAlgorithm.review(card: card, quality: quality)
        
        withAnimation {
            showingAnswer = false
            isFlipped = false
            
            if currentIndex + 1 >= dueCards.count {
                sessionComplete = true
            } else {
                currentIndex += 1
            }
        }
        
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
    
    func addCard() {
        guard !newFront.isEmpty, !newBack.isEmpty else { return }
        
        let card = SRSCard(
            id: UUID().uuidString,
            front: newFront,
            back: newBack,
            reading: newReading.isEmpty ? nil : newReading,
            sourceType: "manual",
            sourceID: UUID().uuidString
        )
        
        if let profile = ProfileManager.shared.currentProfile {
            card.profile = profile
        }
        
        modelContext.insert(card)
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
        
        newFront = ""
        newBack = ""
        newReading = ""
        showAddCard = false
    }
    
    func resetAllCards() {
        for card in allCards {
            card.scheduledReview = Date()
            card.repetitions = 0
            card.interval = 1
        }
        do {
            try modelContext.save()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

struct AddCardSheet: View {
    @Binding var front: String
    @Binding var back: String
    @Binding var reading: String
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Novo Cartão")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Frente (Japonês)")
                    .font(.caption)
                TextField("例: 食べる", text: $front)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Verso (Português)")
                    .font(.caption)
                TextField("例: comer", text: $back)
                    .textFieldStyle(.roundedBorder)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Leitura (opcional)")
                    .font(.caption)
                TextField("例: たべる", text: $reading)
                    .textFieldStyle(.roundedBorder)
            }
            
            HStack {
                Button("Cancelar", action: onCancel)
                    .buttonStyle(.bordered)
                
                Spacer()
                
                Button("Salvar", action: onSave)
                    .buttonStyle(.borderedProminent)
                    .disabled(front.isEmpty || back.isEmpty)
            }
        }
        .padding()
        .frame(width: 400)
    }
}

#Preview {
    FlashcardStudyView()
        .modelContainer(for: [SRSCard.self])
}
