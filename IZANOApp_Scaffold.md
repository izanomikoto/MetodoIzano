# Método IZANO — macOS App Scaffold

## Estrutura de Pastas

```
IZANOApp/
├── IZANOApp.swift                  # Entry point (@main)
├── ContentView.swift               # Root NavigationSplitView
│
├── Domain/
│   ├── Models/
│   │   ├── Lesson.swift
│   │   ├── KanjiEntry.swift
│   │   ├── Vocabulary.swift
│   │   ├── SRSCard.swift
│   │   └── UserProgress.swift
│   └── ViewModels/
│       ├── LessonViewModel.swift
│       ├── SRSViewModel.swift
│       ├── KanjiViewModel.swift
│       └── ProgressViewModel.swift
│
├── Data/
│   ├── Repositories/
│   │   ├── LessonRepository.swift
│   │   ├── SRSRepository.swift
│   │   ├── KanjiRepository.swift
│   │   └── ProgressRepository.swift
│   ├── Persistence/
│   │   └── IZANOStore.swift        # SwiftData ModelContainer
│   └── Resources/
│       ├── lessons_n5.json
│       ├── kanji_n5.json
│       └── kanji_n4.json
│
├── Presentation/
│   ├── Sidebar/
│   │   └── SidebarView.swift
│   ├── Lesson/
│   │   ├── LessonListView.swift
│   │   └── LessonDetailView.swift
│   ├── Flashcard/
│   │   ├── FlashcardView.swift
│   │   └── FlashcardDeckView.swift
│   ├── Kanji/
│   │   ├── KanjiGridView.swift
│   │   └── KanjiDetailView.swift
│   ├── Progress/
│   │   └── ProgressDashboardView.swift
│   └── Settings/
│       └── SettingsView.swift
│
└── Core/
    ├── Extensions/
    │   ├── Color+IZANO.swift
    │   └── Font+IZANO.swift
    └── Algorithms/
        └── SRSAlgorithm.swift      # SM-2 implementation
```

---

## IZANOApp.swift

```swift
import SwiftUI
import SwiftData

@main
struct IZANOApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(IZANOStore.shared.container)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .defaultSize(width: 1200, height: 780)

        Settings {
            SettingsView()
        }
    }
}
```

---

## ContentView.swift

```swift
import SwiftUI

struct ContentView: View {
    @State private var selection: SidebarItem? = .lessons

    var body: some View {
        NavigationSplitView {
            SidebarView(selection: $selection)
                .navigationSplitViewColumnWidth(min: 200, ideal: 220)
        } detail: {
            switch selection {
            case .lessons:   LessonListView()
            case .flashcards: FlashcardDeckView()
            case .kanji:     KanjiGridView()
            case .progress:  ProgressDashboardView()
            case .none:      EmptyView()
            }
        }
    }
}

enum SidebarItem: String, CaseIterable, Identifiable {
    case lessons    = "Lições"
    case flashcards = "Flashcards"
    case kanji      = "Kanji"
    case progress   = "Progresso"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .lessons:    return "book.fill"
        case .flashcards: return "rectangle.stack.fill"
        case .kanji:      return "character.ja"
        case .progress:   return "chart.bar.fill"
        }
    }
}
```

---

## Domain/Models/SRSCard.swift

```swift
import Foundation
import SwiftData

@Model
final class SRSCard {
    var id: UUID
    var front: String           // Kanji / expressão japonesa
    var back: String            // Tradução / leitura
    var reading: String?        // Furigana
    var interval: Int           // Dias até próxima revisão
    var easeFactor: Double      // Fator de facilidade (SM-2), default 2.5
    var repetitions: Int        // Quantas vezes acertou consecutivamente
    var nextReview: Date
    var createdAt: Date

    init(front: String, back: String, reading: String? = nil) {
        self.id = UUID()
        self.front = front
        self.back = back
        self.reading = reading
        self.interval = 1
        self.easeFactor = 2.5
        self.repetitions = 0
        self.nextReview = Date()
        self.createdAt = Date()
    }

    var isDue: Bool {
        nextReview <= Date()
    }
}
```

---

## Core/Algorithms/SRSAlgorithm.swift

```swift
import Foundation

/// Implementação do algoritmo SM-2 (SuperMemo 2)
/// q: qualidade da resposta de 0 a 5
///   5 - resposta perfeita
///   4 - resposta correta após breve hesitação
///   3 - resposta correta com dificuldade
///   2 - resposta errada, mas a resposta correta era familiar
///   1 - resposta errada, a resposta correta foi lembrada
///   0 - resposta errada, não lembrou
struct SRSAlgorithm {

    static func review(card: SRSCard, quality q: Int) {
        guard (0...5).contains(q) else { return }

        if q >= 3 {
            switch card.repetitions {
            case 0:  card.interval = 1
            case 1:  card.interval = 6
            default: card.interval = Int(Double(card.interval) * card.easeFactor)
            }
            card.repetitions += 1
        } else {
            // Abaixo do threshold: reinicia repetições
            card.repetitions = 0
            card.interval = 1
        }

        // Atualiza ease factor
        card.easeFactor = max(1.3,
            card.easeFactor + 0.1 - Double(5 - q) * (0.08 + Double(5 - q) * 0.02)
        )

        card.nextReview = Calendar.current.date(
            byAdding: .day,
            value: card.interval,
            to: Date()
        ) ?? Date()
    }
}
```

---

## Data/Persistence/IZANOStore.swift

```swift
import SwiftData

@MainActor
final class IZANOStore {
    static let shared = IZANOStore()

    let container: ModelContainer

    private init() {
        let schema = Schema([
            SRSCard.self,
            UserProgress.self,
        ])
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Falha ao inicializar ModelContainer: \(error)")
        }
    }
}
```

---

## Domain/Models/UserProgress.swift

```swift
import Foundation
import SwiftData

@Model
final class UserProgress {
    var totalCardsReviewed: Int
    var currentStreak: Int          // Dias consecutivos estudando
    var longestStreak: Int
    var lastStudiedDate: Date?
    var lessonsCompleted: [String]  // IDs das lições concluídas
    var kanjiMastered: [String]     // Kanji dominados

    init() {
        self.totalCardsReviewed = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.lastStudiedDate = nil
        self.lessonsCompleted = []
        self.kanjiMastered = []
    }

    /// Atualiza streak ao final de uma sessão de estudos
    func recordStudySession() {
        let today = Calendar.current.startOfDay(for: Date())

        if let last = lastStudiedDate {
            let lastDay = Calendar.current.startOfDay(for: last)
            let diff = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

            switch diff {
            case 0: break               // Já estudou hoje
            case 1: currentStreak += 1  // Dia consecutivo
            default: currentStreak = 1  // Quebrou o streak
            }
        } else {
            currentStreak = 1
        }

        longestStreak = max(longestStreak, currentStreak)
        lastStudiedDate = Date()
    }
}
```

---

## Domain/Models/Lesson.swift

```swift
import Foundation
import SwiftData

/// Representa uma lição do Método IZANO (1 de 150 lições)
@Model
final class Lesson {
    var id: String              // Ex: "lesson_001"
    var block: Int              // Bloco pedagógico 1–5
    var number: Int             // Número da lição 1–150
    var title: String
    var narrativeEntry: String  // Entrada narrativa psicológica
    var grammarPoints: [String] // Pontos gramaticais da lição
    var vocabulary: [String]    // IDs do vocabulário introduzido
    var kanjiIntroduced: [String]
    var isCompleted: Bool
    var completedAt: Date?

    init(id: String, block: Int, number: Int, title: String,
         narrativeEntry: String = "",
         grammarPoints: [String] = [],
         vocabulary: [String] = [],
         kanjiIntroduced: [String] = []) {
        self.id = id
        self.block = block
        self.number = number
        self.title = title
        self.narrativeEntry = narrativeEntry
        self.grammarPoints = grammarPoints
        self.vocabulary = vocabulary
        self.kanjiIntroduced = kanjiIntroduced
        self.isCompleted = false
    }
}
```

---

## Próximos passos sugeridos

### Fase 1 — Fundação (esta semana)
1. Criar o projeto no Xcode: **File → New → Project → macOS → App**
2. Ativar SwiftData no target
3. Copiar os arquivos acima na estrutura de pastas
4. Implementar `SidebarView` e navegação base
5. Popular `lessons_n5.json` com os dados do PDF do curso

### Fase 2 — Flashcard engine
1. `FlashcardView` com flip animation (3D card turn)
2. Botões de qualidade 0–5 mapeados para gestos de teclado
3. Fila de cartas ordenada por `nextReview`

### Fase 3 — Conteúdo
1. Parser do JSON para popular o banco na primeira inicialização
2. 150 lições estruturadas conforme o blueprint IZANO
3. 2000 kanji com stroke order (integração com KanjiVG)

### Fase 4 — Polimento macOS
1. Menu bar com atalhos globais (`⌘1`–`⌘4`)
2. Notificações nativas (revisão pendente)
3. iCloud sync via CloudKit
4. Exportação de progresso (CSV/JSON)
