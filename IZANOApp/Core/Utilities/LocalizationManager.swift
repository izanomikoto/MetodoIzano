import Foundation
import SwiftUI

enum AppLanguage: String, CaseIterable, Identifiable {
    case portuguese = "pt"
    case japanese = "ja"
    case korean = "ko"
    case english = "en"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .portuguese: return NSLocalizedString("language.portuguese", comment: "")
        case .japanese: return NSLocalizedString("language.japanese", comment: "")
        case .korean: return NSLocalizedString("language.korean", comment: "")
        case .english: return "English"
        }
    }
    
    var locale: Locale {
        Locale(identifier: rawValue)
    }
}

struct LocalizedKey: ViewModifier {
    let key: String
    
    func body(content: Content) -> some View {
        Text(NSLocalizedString(key, comment: ""))
    }
}

extension View {
    func localized(_ key: String) -> some View {
        modifier(LocalizedKey(key: key))
    }
}

func localized(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}
