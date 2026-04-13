import SwiftUI
import SwiftData

struct PomodoroView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State private var isRunning = false
    @State private var timeRemaining: Int = 25 * 60
    @State private var timer: Timer?
    @State private var currentPhase: PomodoroPhase = .focus
    @State private var currentSession: PomodoroSession?
    
    @State private var sessionsCompleted = 0
    @State private var showSettings = false
    
    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    private var sessions: [PomodoroSession] {
        ProfileManager.shared.currentProfile?.pomodoroSessions ?? []
    }
    
    private let phases: [PomodoroPhase] = [.focus, .shortBreak, .focus, .shortBreak, .focus, .longBreak]
    
    enum PomodoroPhase: String, CaseIterable {
        case focus = "Foco"
        case shortBreak = "Pausa Curta"
        case longBreak = "Pausa Longa"
        
        var duration: Int {
            switch self {
            case .focus: return 25 * 60
            case .shortBreak: return 5 * 60
            case .longBreak: return 15 * 60
            }
        }
        
        var color: Color {
            switch self {
            case .focus: return .red
            case .shortBreak: return .green
            case .longBreak: return .blue
            }
        }
        
        var icon: String {
            switch self {
            case .focus: return "brain.head.profile"
            case .shortBreak: return "cup.and.saucer.fill"
            case .longBreak: return "moon.fill"
            }
        }
    }
    
    var formattedTime: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: currentPhase.icon)
                    .foregroundStyle(currentPhase.color)
                Text(currentPhase.rawValue)
                    .font(.headline)
                Spacer()
                Text("\(sessionsCompleted)/\(phases.filter { $0 == .focus }.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                
                Circle()
                    .trim(from: 0, to: timerProgress)
                    .stroke(currentPhase.color.gradient, lineWidth: 8)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: timerProgress)
                
                Text(formattedTime)
                    .font(.system(size: 36, weight: .bold, design: .monospaced))
                    .foregroundStyle(.primary)
            }
            .frame(width: 140, height: 140)
            
            HStack(spacing: 16) {
                Button(action: resetTimer) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title3)
                }
                .buttonStyle(.bordered)
                .help("Reiniciar")
                
                Button(action: toggleTimer) {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.title2)
                }
                .buttonStyle(.borderedProminent)
                .tint(currentPhase.color)
                .help(isRunning ? "Pausar" : "Iniciar")
                
                Button(action: skipPhase) {
                    Image(systemName: "forward.fill")
                        .font(.title3)
                }
                .buttonStyle(.bordered)
                .help("Pular")
            }
            
            if showSettings {
                phaseSettings
            }
            
            Button(action: { showSettings.toggle() }) {
                Image(systemName: showSettings ? "chevron.up" : "chevron.down")
                    .font(.caption)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(20)
        .background(Color(nsColor: .controlBackgroundColor).opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    private var timerProgress: Double {
        Double(timeRemaining) / Double(currentPhase.duration)
    }
    
    private var phaseSettings: some View {
        VStack(spacing: 8) {
            ForEach(PomodoroPhase.allCases, id: \.self) { phase in
                HStack {
                    Circle()
                        .fill(phase.color)
                        .frame(width: 8, height: 8)
                    Text(phase.rawValue)
                        .font(.caption)
                    Spacer()
                    Text("\(phase.duration / 60) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func toggleTimer() {
        if isRunning {
            timer?.invalidate()
            isRunning = false
        } else {
            isRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [self] _ in
                Task { @MainActor in
                    if timeRemaining > 0 {
                        timeRemaining -= 1
                    } else {
                        completePhase()
                    }
                }
            }
        }
    }
    
    private func resetTimer() {
        timer?.invalidate()
        isRunning = false
        timeRemaining = currentPhase.duration
    }
    
    private func skipPhase() {
        completePhase()
    }
    
    private func completePhase() {
        timer?.invalidate()
        isRunning = false
        
        if currentPhase == .focus {
            sessionsCompleted += 1
            
            let session = PomodoroSession(sessionType: "focus")
            session.complete()
            modelContext.insert(session)
            
            progress?.addXP(25)
            if let profileID = ProfileManager.shared.currentProfile?.id {
                try? AchievementChecker.checkAndAward(in: modelContext, profileID: profileID)
            }
            try? modelContext.save()
        }
        
        moveToNextPhase()
    }
    
    private func moveToNextPhase() {
        let currentIndex = phases.firstIndex(of: currentPhase) ?? 0
        let nextIndex = (currentIndex + 1) % phases.count
        currentPhase = phases[nextIndex]
        timeRemaining = currentPhase.duration
    }
}

#Preview {
    PomodoroView()
        .frame(width: 200)
}
