import SwiftData
import SwiftUI

struct ContentView: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.modelContext) private var modelContext

    @State private var hasBootstrapped = false
    @State private var bootstrapError: String?
    @State private var hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")

    var body: some View {
        Group {
            if hasSeenOnboarding {
                mainContent
            } else {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
                    .onChange(of: hasSeenOnboarding) { _, newValue in
                        if newValue {
                            UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
                        }
                    }
            }
        }
        .task {
            await bootstrapIfNeeded()
        }
    }

    private var mainContent: some View {
        NavigationSplitView {
            SidebarView(selection: bindingForSelection)
                .navigationSplitViewColumnWidth(min: 230, ideal: 250, max: 270)
        } detail: {
            detailView
        }
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Image(systemName: "graduationcap.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.orange)
                    Text("Método IZANO")
                        .font(.system(size: 15, weight: .semibold))
                }
            }
            
            ToolbarItemGroup(placement: .primaryAction) {
                Button(action: { router.selection = .focus }) {
                    Label("Foco", systemImage: "brain.head.profile")
                }
                .help("Modo Foco (Pomodoro)")
                
                Button(action: { router.selection = .settings }) {
                    Label("Configurações", systemImage: "gearshape")
                }
                .help("Configurações")
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if let bootstrapError {
                Text(bootstrapError)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding()
            }
        }
    }

    private var bindingForSelection: Binding<SidebarItem> {
        Binding(
            get: { router.selection },
            set: { router.selection = $0 }
        )
    }

    @ViewBuilder
    private var detailView: some View {
        Group {
            switch router.selection {
            case .start:
                StartView()
            case .study:
                StudyDashboardView()
            case .lessons:
                LessonListView()
            case .flashcards:
                FlashcardDeckView()
            case .kanji:
                KanjiGridView()
            case .progress:
                ProgressDashboardView()
            case .focus:
                FocusView()
            case .settings:
                SettingsView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(hex: "2C2C2E"))
    }

    @MainActor
    private func bootstrapIfNeeded() async {
        guard !hasBootstrapped else { return }
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        do {
            try FirstLaunchSeeder.seedIfNeeded(in: modelContext, profileID: profileID)
            try NotificationScheduler.refreshReviewReminder(in: modelContext, profileID: profileID)
            hasBootstrapped = true
        } catch {
            bootstrapError = "Falha ao inicializar os dados locais."
        }
    }
}
