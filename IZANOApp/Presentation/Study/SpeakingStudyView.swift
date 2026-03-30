import SwiftUI
import AVFoundation

struct SpeakingStudyView: View {
    let lesson: Lesson?
    let vocabulary: [Vocabulary]
    
    @State private var selectedMode: SpeakingMode = .practice
    @State private var recordingState: RecordingState = .idle
    @State private var recordedText: String = ""
    @State private var targetText: String = ""
    @State private var speechSynthesizer: JapaneseSpeechSynthesizer? = nil
    @State private var permissionDenied = false
    @State private var comparisonResult: ComparisonResult = .none
    
    var lessonVocab: [Vocabulary] {
        guard let lesson = lesson else { return [] }
        let vocabIDs = lesson.vocabularyIDs
        return vocabulary.filter { vocabIDs.contains($0.id) }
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
        .onAppear {
            checkPermissions()
        }
        .onDisappear {
            speechSynthesizer?.stop()
        }
    }
    
    private func checkPermissions() {
        // Speech recognition is simplified in this version
        permissionDenied = false
    }
    
    var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Label("Falar", systemImage: "waveform")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Pratique sua pronúncia e fluência")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            
            if permissionDenied {
                Label("Reconhecimento bloqueado", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption)
                    .foregroundColor(.red)
            } else {
                Label("Pratique pronúncia", systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .padding()
    }
    
    var modeSelector: some View {
        HStack(spacing: 12) {
            ForEach(SpeakingMode.allCases) { mode in
                Button(action: { selectedMode = mode }) {
                    HStack {
                        Image(systemName: mode.icon)
                        Text(mode.title)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedMode == mode ? Color.green : Color.gray.opacity(0.1))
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
        if permissionDenied {
            permissionDeniedView
        } else {
            switch selectedMode {
            case .practice:
                pronunciationPracticeView
            case .dialogue:
                dialoguePracticeView
            case .shadowing:
                shadowingView
            case .recording:
                recordingView
            }
        }
    }
    
    var permissionDeniedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "mic.slash.fill")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            Text("Reconhecimento de fala bloqueado")
                .font(.headline)
            
            Text("Por favor, permita o acesso ao reconhecimento de fala e microfone nas Configurações do Sistema para usar os exercícios de fala.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button("Abrir Configurações") {
                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_SpeechRecognition") {
                    NSWorkspace.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    var pronunciationPracticeView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Pratique a pronúncia")
                    .font(.headline)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Dicas de pronúncia:")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    PronunciationTip(
                        icon: "1.circle.fill",
                        title: "Mantenha o ritmo",
                        description: "O japonês tem um ritmo uniforme. Não prolongue vogais."
                    )
                    
                    PronunciationTip(
                        icon: "2.circle.fill",
                        title: "Vogais curtas",
                        description: "お (o) é curto como em 'coisa', não prolongado."
                    )
                    
                    PronunciationTip(
                        icon: "3.circle.fill",
                        title: "Consoantes duplas",
                        description: "きって (kitte) tem pausa entre consoantes. Pratique!"
                    )
                }
                .padding()
                .background(Color.green.opacity(0.15))
                .cornerRadius(12)
                
                if !lessonVocab.isEmpty {
                    Text("Vocabulário para praticar")
                        .font(.headline)
                        .padding(.top)
                    
                    ForEach(lessonVocab.prefix(10)) { vocab in
                        SpeakingPracticeCard(
                            vocabulary: vocab,
                            onSpeak: { speakJapanese(vocab.surface) },
                            onRecord: { startRecording(target: vocab.surface) }
                        )
                    }
                }
            }
            .padding()
        }
    }
    
    var dialoguePracticeView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Pratique diálogos")
                    .font(.headline)
                
                if let lesson = lesson, !lesson.dialogueScript.isEmpty {
                    ForEach(lesson.dialogueScript) { line in
                        DialoguePracticeCard(
                            line: line,
                            onSpeak: { speakJapanese(line.japanese) },
                            onRecord: { startRecording(target: line.japanese) }
                        )
                    }
                } else {
                    EmptyStateView(
                        icon: "bubble.left.and.bubble.right",
                        title: "Sem diálogos",
                        message: "Selecione uma lição com diálogos"
                    )
                }
            }
            .padding()
        }
    }
    
    var shadowingView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Shadowing (Sombra)")
                    .font(.headline)
                
                VStack(spacing: 12) {
                    Text("Ouça e repita imediatamente")
                        .foregroundColor(.secondary)
                    
                    Text("Isso ajuda a desenvolver o ritmo natural do japonês.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green.opacity(0.15))
                .cornerRadius(12)
                
                if let lesson = lesson, !lesson.dialogueScript.isEmpty {
                    ForEach(lesson.dialogueScript) { line in
                        ShadowingCard(
                            line: line,
                            onPlay: { speakJapanese(line.japanese) }
                        )
                    }
                } else {
                    EmptyStateView(
                        icon: "person.wave.2",
                        title: "Sem diálogos",
                        message: "Selecione uma lição com diálogos"
                    )
                }
            }
            .padding()
        }
    }
    
    var recordingView: some View {
        VStack(spacing: 24) {
            Text("Gravação")
                .font(.headline)
            
            VStack(spacing: 16) {
                Circle()
                    .fill(recordingState == .recording ? Color.red : Color.gray.opacity(0.3))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: recordingState == .recording ? "stop.fill" : "mic.fill")
                            .font(.title)
                            .foregroundColor(.white)
                    )
                    .onTapGesture {
                        if recordingState == .recording {
                            stopRecording()
                        } else {
                            startRecording(target: "")
                        }
                    }
                
                Text("Toque para gravar (funcionalidade limitada no macOS)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if !targetText.isEmpty {
                    VStack(spacing: 8) {
                        Text("Diga:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(targetText)
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                }
                
                if !recordedText.isEmpty {
                    VStack(spacing: 8) {
                        Text("Você disse:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(recordedText)
                            .font(.body)
                        
                        if comparisonResult != .none {
                            HStack(spacing: 8) {
                                Image(systemName: comparisonResult == .match ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(comparisonResult == .match ? .green : .red)
                                Text(comparisonResult == .match ? "Correto!" : "Tente novamente")
                                    .foregroundColor(comparisonResult == .match ? .green : .red)
                            }
                            .font(.headline)
                        }
                    }
                    .padding()
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(8)
                }
                
                if recordingState == .processing {
                    ProgressView("Processando...")
                        .font(.caption)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.green.opacity(0.15))
            .cornerRadius(12)
            
            Spacer()
        }
        .padding()
    }
    
    func speakJapanese(_ text: String) {
        if speechSynthesizer == nil {
            speechSynthesizer = JapaneseSpeechSynthesizer()
        }
        speechSynthesizer?.speak(text)
    }
    
    func startRecording(target: String) {
        targetText = target
        recordedText = ""
        comparisonResult = .none
        recordingState = .recording
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [self] in
            stopRecording()
        }
    }
    
    func stopRecording() {
        recordingState = .idle
        recordedText = "Gravação disponível apenas no iOS"
    }
    
    private func compareResults(target: String, result: String) {
        let normalizedTarget = target.lowercased().replacingOccurrences(of: " ", with: "")
        let normalizedResult = result.lowercased().replacingOccurrences(of: " ", with: "")
        
        if normalizedTarget == normalizedResult {
            comparisonResult = .match
        } else if normalizedResult.contains(normalizedTarget) || normalizedTarget.contains(normalizedResult) {
            comparisonResult = .partial
        } else {
            comparisonResult = .noMatch
        }
    }
}

enum ComparisonResult {
    case none
    case match
    case partial
    case noMatch
}

struct PronunciationTip: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct SpeakingPracticeCard: View {
    let vocabulary: Vocabulary
    let onSpeak: () -> Void
    let onRecord: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(vocabulary.surface)
                        .font(.title3)
                        .fontWeight(.semibold)
                    Text(vocabulary.reading)
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text(vocabulary.meaningPT)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                }
                .buttonStyle(.plain)
                
                Button(action: onRecord) {
                    Image(systemName: "mic.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct DialoguePracticeCard: View {
    let line: DialogueItem
    let onSpeak: () -> Void
    let onRecord: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(line.speaker)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                Spacer()
                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.2.fill")
                        .foregroundColor(.green)
                }
                .buttonStyle(.plain)
            }
            
            Text(line.japanese)
                .font(.body)
                .fontWeight(.medium)
            
            Text(line.portuguese)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: onRecord) {
                Label("Gravar", systemImage: "mic.fill")
                    .font(.caption)
            }
            .buttonStyle(.plain)
            .foregroundColor(.green)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct ShadowingCard: View {
    let line: DialogueItem
    let onPlay: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(line.japanese)
                    .font(.body)
                    .fontWeight(.medium)
                Text(line.portuguese)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onPlay) {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.green.opacity(0.15))
        .cornerRadius(8)
    }
}

enum SpeakingMode: String, CaseIterable, Identifiable {
    case practice = "practice"
    case dialogue = "dialogue"
    case shadowing = "shadowing"
    case recording = "recording"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .practice: return "Prática"
        case .dialogue: return "Diálogos"
        case .shadowing: return "Shadowing"
        case .recording: return "Gravação"
        }
    }
    
    var icon: String {
        switch self {
        case .practice: return "waveform"
        case .dialogue: return "bubble.left.and.bubble.right"
        case .shadowing: return "person.wave.2"
        case .recording: return "mic.fill"
        }
    }
}

enum RecordingState {
    case idle
    case recording
    case processing
}

#Preview {
    SpeakingStudyView(lesson: nil, vocabulary: [])
}
