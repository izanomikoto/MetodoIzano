import Observation
import SwiftData
import SwiftUI

@main
struct IZANOApp: App {
    @State private var router = AppRouter()
    @State private var hasCheckedProfile = false
    @State private var isProfileSelected = false
    @State private var showProfileSelector = false

    var body: some Scene {
        WindowGroup {
            Group {
                if hasCheckedProfile {
                    if isProfileSelected && !showProfileSelector {
                        ContentView()
                            .environment(router)
                            .modelContainer(IZANOStore.shared.container)
                            .frame(minWidth: 1100, minHeight: 800)
                    } else {
                        ProfileSelectorView()
                            .modelContainer(IZANOStore.shared.container)
                            .frame(minWidth: 800, minHeight: 600)
                            .onReceive(ProfileManager.shared.$currentProfile) { profile in
                                if let profile = profile, !showProfileSelector {
                                    isProfileSelected = true
                                    hasCheckedProfile = true
                                }
                            }
                            .onAppear {
                                checkProfileStatus()
                            }
                    }
                } else {
                    Color.clear
                        .onAppear {
                            checkProfileStatus()
                        }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .showProfileSelector)) { _ in
                showProfileSelector = true
            }
            .onReceive(NotificationCenter.default.publisher(for: .closeProfileSelector)) { _ in
                showProfileSelector = false
            }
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
    
    private func checkProfileStatus() {
        ProfileManager.shared.configure(with: IZANOStore.shared.container.mainContext)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if ProfileManager.shared.currentProfile != nil {
                isProfileSelected = true
            } else {
                isProfileSelected = false
            }
            hasCheckedProfile = true
        }
    }
}

extension Notification.Name {
    static let showProfileSelector = Notification.Name("showProfileSelector")
    static let closeProfileSelector = Notification.Name("closeProfileSelector")
}
