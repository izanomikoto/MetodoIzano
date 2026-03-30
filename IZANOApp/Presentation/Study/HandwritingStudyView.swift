import SwiftUI

struct HandwritingStudyView: View {
    let lesson: Lesson?
    let kanjiEntries: [KanjiEntry]
    
    @State private var selectedMode: PhysicalHandwritingMode = .worksheet
    @State private var currentIndex = 0
    @State private var completedCharacters: Set<String> = []
    
    var lessonKanji: [KanjiEntry] {
        guard let lesson = lesson else { return Array(kanjiEntries.prefix(20)) }
        let kanjiIDs = lesson.kanjiIntroduced
        return kanjiEntries.filter { kanjiIDs.contains($0.id) }
    }
    
    var practiceCharacters: [KanjiEntry] {
        if let lesson = lesson, !lesson.writingPractice.isEmpty {
            let chars = lesson.writingPractice
            return kanjiEntries.filter { chars.contains($0.character) }
        }
        return lessonKanji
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
                Label("Escrever a Punho", systemImage: "pencil.and.outline")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Exercícios físicos em papel")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Progresso")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(completedCharacters.count)/\(practiceCharacters.count)")
                    .font(.headline)
                    .foregroundColor(.orange)
            }
        }
        .padding()
    }
    
    var modeSelector: some View {
        HStack(spacing: 12) {
            ForEach(PhysicalHandwritingMode.allCases) { mode in
                Button(action: { selectedMode = mode }) {
                    HStack {
                        Image(systemName: mode.icon)
                        Text(mode.title)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedMode == mode ? Color.orange : Color.gray.opacity(0.1))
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
        case .worksheet:
            worksheetView
        case .practice:
            practiceGuideView
        case .blank:
            blankPaperView
        }
    }
    
    var worksheetView: some View {
        VStack(spacing: 20) {
            if practiceCharacters.isEmpty {
                EmptyStateView(
                    icon: "pencil.and.outline",
                    title: "Sem kanji para praticar",
                    message: "Selecione uma lição com kanji"
                )
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        worksheetHeader
                        
                        worksheetGrid
                    }
                    .padding()
                }
            }
        }
    }
    
    var worksheetHeader: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Folha de Exercícios")
                        .font(.headline)
                    Text("Use como referência no tablet ou屏幕上")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding()
            .background(Color.orange.opacity(0.15))
            .cornerRadius(12)
        }
    }
    
    var worksheetGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 5), spacing: 16) {
            ForEach(practiceCharacters) { kanji in
                WorksheetCard(
                    kanji: kanji,
                    isCompleted: completedCharacters.contains(kanji.character),
                    onMarkComplete: {
                        completedCharacters.insert(kanji.character)
                    }
                )
            }
        }
    }
    
    var practiceGuideView: some View {
        VStack(spacing: 20) {
            if let currentKanji = practiceCharacters[safe: currentIndex] {
                ScrollView {
                    VStack(spacing: 24) {
                        kanjiDetailCard(currentKanji)
                        
                        writingInstructions(currentKanji)
                        
                        strokeOrderGuide(currentKanji)
                    }
                    .padding()
                }
                
                navigationButtons
            } else {
                EmptyStateView(
                    icon: "pencil.and.outline",
                    title: "Sem kanji para praticar",
                    message: "Selecione uma lição com kanji"
                )
            }
        }
    }
    
    func kanjiDetailCard(_ kanji: KanjiEntry) -> some View {
        VStack(spacing: 20) {
            HStack(spacing: 40) {
                VStack {
                    Text(kanji.character)
                        .font(.system(size: 120))
                        .foregroundColor(.orange)
                    
                    Text("Caractere")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Significados")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(kanji.meanings.joined(separator: ", "))
                            .font(.body)
                    }
                    
                    if !kanji.onyomi.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("On'yomi (leitura china)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(kanji.onyomi.joined(separator: ", "))
                                .font(.body)
                                .foregroundColor(.blue)
                        }
                    }
                    
                    if !kanji.kunyomi.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Kun'yomi (leitura japonesa)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(kanji.kunyomi.joined(separator: ", "))
                                .font(.body)
                                .foregroundColor(.green)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Número de traços")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(kanji.strokeAssetID.isEmpty ? "?" : kanji.strokeAssetID)
                            .font(.body)
                    }
                }
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(12)
    }
    
    func writingInstructions(_ kanji: KanjiEntry) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Instruções de Escrita")
                .font(.headline)
            
            Text("Para este kanji, pratique em papel seguindo estes passos:")
                .font(.body)
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 8) {
                InstructionRow(number: 1, text: "Desenhe uma caixa de 3x3cm no papel (ou use papel quadriculado)")
                InstructionRow(number: 2, text: "Copie o kanji 参考 do exemplo acima")
                InstructionRow(number: 3, text: "Pratique várias vezes o caractere")
                InstructionRow(number: 4, text: "Para cada tentativa, tente melhorar a proporção e os traços")
            }
            .padding()
            .background(Color.orange.opacity(0.05))
            .cornerRadius(8)
        }
    }
    
    func strokeOrderGuide(_ kanji: KanjiEntry) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ordem dos Traços")
                .font(.headline)
            
            HStack(spacing: 20) {
                ForEach(1...min(Int(kanji.strokeAssetID) ?? 1, 9), id: \.self) { stroke in
                    VStack {
                        ZStack {
                            Circle()
                                .fill(Color.orange.opacity(0.2))
                                .frame(width: 40, height: 40)
                            Text("\(stroke)")
                                .font(.headline)
                                .foregroundColor(.orange)
                        }
                        Text("Traço \(stroke)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(12)
        }
    }
    
    var navigationButtons: some View {
        HStack {
            Button(action: { if currentIndex > 0 { currentIndex -= 1 } }) {
                Label("Anterior", systemImage: "chevron.left")
            }
            .disabled(currentIndex == 0)
            .buttonStyle(.bordered)
            
            Spacer()
            
            Text("\(currentIndex + 1) / \(practiceCharacters.count)")
                .font(.headline)
            
            Spacer()
            
            Button(action: {
                if let kanji = practiceCharacters[safe: currentIndex] {
                    completedCharacters.insert(kanji.character)
                }
                if currentIndex < practiceCharacters.count - 1 {
                    currentIndex += 1
                }
            }) {
                Label("Próximo", systemImage: "chevron.right")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }
    
    var blankPaperView: some View {
        VStack(spacing: 20) {
            VStack(spacing: 12) {
                Image(systemName: "doc.text")
                    .font(.system(size: 60))
                    .foregroundColor(.orange)
                
                Text("Papel em Branco")
                    .font(.headline)
                
                Text("Use esta área como referência para criar seus próprios exercícios em papel.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            VStack(spacing: 16) {
                ReferenceCard(
                    title: "Caixa de 3×3cm",
                    description: "Desenhe quadrados de 3cm para praticar kanji com proporção correta"
                )
                
                ReferenceCard(
                    title: "Linhas Guia",
                    description: "Use linhas horizontais como guia para a altura dos kanji"
                )
                
                ReferenceCard(
                    title: "Papel Semipastel",
                    description: "O papel com pontos ou quadrados ajuda a manter a proporção"
                )
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .padding()
    }
}

struct WorksheetCard: View {
    let kanji: KanjiEntry
    let isCompleted: Bool
    let onMarkComplete: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 8) {
                    Text(kanji.character)
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                    
                    Text(kanji.meanings.first ?? "")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Text("\(kanji.strokeAssetID.isEmpty ? "?" : kanji.strokeAssetID) traços")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .background(isCompleted ? Color.green.opacity(0.1) : Color(nsColor: .controlBackgroundColor))
                .cornerRadius(8)
                
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .offset(x: 4, y: -4)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                onMarkComplete()
            }
            
            ForEach(0..<4, id: \.self) { _ in
                Rectangle()
                    .fill(Color.gray.opacity(0.1))
                    .frame(height: 24)
            }
        }
        .padding(8)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
}

struct ReferenceCard: View {
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.title2)
                .foregroundColor(.orange)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct InstructionRow: View {
    let number: Int
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 24, height: 24)
                Text("\(number)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Text(text)
                .font(.body)
        }
    }
}

enum PhysicalHandwritingMode: String, CaseIterable, Identifiable {
    case worksheet = "worksheet"
    case practice = "practice"
    case blank = "blank"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .worksheet: return "Folha"
        case .practice: return "Prática"
        case .blank: return "Papel"
        }
    }
    
    var icon: String {
        switch self {
        case .worksheet: return "doc.on.doc"
        case .practice: return "pencil.and.outline"
        case .blank: return "doc.text"
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

#Preview {
    HandwritingStudyView(lesson: nil, kanjiEntries: [])
}
