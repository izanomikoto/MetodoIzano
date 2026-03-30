import SwiftUI

enum StudyTheme {
    static let primaryBackground = Color(nsColor: .windowBackgroundColor)
    static let secondaryBackground = Color(nsColor: .controlBackgroundColor)
    static let tertiaryBackground = Color(nsColor: .textBackgroundColor)
    
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary
    static let tertiaryText = Color(nsColor: .tertiaryLabelColor)
    
    static let accent = Color.blue
    static let success = Color.green
    static let warning = Color.orange
    static let error = Color.red
    
    enum Skill {
        case lesson, reading, listening, speaking, handwriting, flashcards
        
        var color: Color {
            switch self {
            case .lesson: return .blue
            case .reading: return .green
            case .listening: return .purple
            case .speaking: return .orange
            case .handwriting: return .red
            case .flashcards: return .pink
            }
        }
        
        var gradient: LinearGradient {
            LinearGradient(
                colors: [color, color.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    enum StudyMode {
        case focused, relaxed
        
        var backgroundOpacity: Double {
            switch self {
            case .focused: return 0.02
            case .relaxed: return 0.08
            }
        }
        
        var cardBackground: Color {
            Color(nsColor: .controlBackgroundColor)
        }
    }
}

extension Color {
    static let studyBackground = Color(nsColor: .windowBackgroundColor)
    static let studyCard = Color(nsColor: .controlBackgroundColor)
    static let studyElevated = Color(nsColor: .textBackgroundColor)
    
    static let studyLesson = Color.blue
    static let studyReading = Color.green
    static let studyListening = Color.purple
    static let studySpeaking = Color.orange
    static let studyHandwriting = Color.red
    static let studyFlashcards = Color.pink
    
    static let studySuccess = Color.green
    static let studyWarning = Color.orange
    static let studyError = Color.red
}
