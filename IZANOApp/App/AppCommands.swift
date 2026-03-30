import Observation
import SwiftData
import SwiftUI

struct AppCommands: Commands {
    @Bindable var router: AppRouter

    var body: some Commands {
        CommandMenu("Navegação") {
            Button("Iniciar") {
                router.selection = .start
            }
            .keyboardShortcut("0", modifiers: [.command])

            Button("Estudar") {
                router.selection = .study
            }
            .keyboardShortcut("1", modifiers: [.command])

            Button("Lições") {
                router.selection = .lessons
            }
            .keyboardShortcut("2", modifiers: [.command])

            Button("Flashcards") {
                router.selection = .flashcards
            }
            .keyboardShortcut("3", modifiers: [.command])

            Button("Kanji") {
                router.selection = .kanji
            }
            .keyboardShortcut("4", modifiers: [.command])

            Button("Progresso") {
                router.selection = .progress
            }
            .keyboardShortcut("5", modifiers: [.command])

            Divider()

            Button("Configurações") {
                router.selection = .settings
            }
            .keyboardShortcut(",", modifiers: [.command])
        }

        CommandGroup(replacing: .newItem) {
            Button("Nova Flashcard") {
                router.selection = .flashcards
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
        }

        CommandGroup(after: .toolbar) {
            Button("Entrar em Tela Cheia") {
                NSApp.keyWindow?.toggleFullScreen(nil)
            }
            .keyboardShortcut("f", modifiers: [.control, .command])
        }
    }
}
