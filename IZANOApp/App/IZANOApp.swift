import Observation
import SwiftData
import SwiftUI

@main
struct IZANOApp: App {
    @State private var router = AppRouter()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(router)
                .modelContainer(IZANOStore.shared.container)
                .frame(minWidth: 1100, minHeight: 800)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unifiedCompact)
        .defaultSize(width: 1300, height: 900)
        .windowResizability(.contentSize)
        .commands {
            AppCommands(router: router)
        }

        Settings {
            SettingsView()
                .environment(router)
                .modelContainer(IZANOStore.shared.container)
                .frame(width: 520, height: 420)
        }
    }
}
