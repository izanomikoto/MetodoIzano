import Foundation
import SwiftUI

enum SidebarItem: String, CaseIterable, Identifiable, Hashable {
    case start = "Iniciar"
    case study = "Estudar"
    case lessons = "Lições"
    case flashcards = "Flashcards"
    case kanji = "Kanji"
    case progress = "Progresso"
    case focus = "Foco"
    case settings = "Configurações"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .start:
            return "house.fill"
        case .study:
            return "graduationcap.fill"
        case .lessons:
            return "book.closed.fill"
        case .flashcards:
            return "rectangle.stack.fill"
        case .kanji:
            return "character.book.closed.ja"
        case .progress:
            return "chart.bar.xaxis"
        case .focus:
            return "brain.head.profile"
        case .settings:
            return "gearshape.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .start: return .orange
        case .study: return .blue
        case .lessons: return .green
        case .flashcards: return .purple
        case .kanji: return .red
        case .progress: return .orange
        case .focus: return .red
        case .settings: return .gray
        }
    }

    var subtitle: String {
        switch self {
        case .start:
            return "Bem-vindo ao Método IZANO"
        case .study:
            return "Ambiente completo de estudo"
        case .lessons:
            return "Mapa completo com 150 lições"
        case .flashcards:
            return "Fila SRS ordenada por revisão"
        case .kanji:
            return "Catálogo com stroke assets locais"
        case .progress:
            return "Streak, exportação e revisões"
        case .focus:
            return "Técnica Pomodoro para focar"
        case .settings:
            return "Preferências do app"
        }
    }
}
