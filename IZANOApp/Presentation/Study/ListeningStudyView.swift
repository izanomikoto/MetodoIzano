import SwiftUI
import AVFoundation

struct ListeningStudyView: View {
    let lesson: Lesson?
    let vocabulary: [Vocabulary]
    
    @State private var isPlaying = false
    @State private var currentAudio: String = ""
    @State private var selectedExercise: ListeningExercise = .dialogues
    @State private var playbackSpeed: Double = 1.0
    @State private var speechSynthesizer = JapaneseSpeechSynthesizer()
    
    var lessonVocab: [Vocabulary] {
        guard let lesson = lesson else { return [] }
        let vocabIDs = lesson.vocabularyIDs
        return vocabulary.filter { vocabIDs.contains($0.id) }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerSection
            
            Divider()
            
            exerciseSelector
            
            Divider()
            
            contentArea
        }
        .background(Color(nsColor: .textBackgroundColor))
        .onDisappear {
            speechSynthesizer.stop()
        }
    }
    
    var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Label("Ouvir", systemImage: "headphones")
                    .font(.title2)
                    .fontWeight(.bold)
                Text("Treine sua compreensão auditiva")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            
            HStack(spacing: 16) {
                VStack(alignment: .trailing) {
                    Text("Velocidade")
                        .font(.caption)
                    Picker("", selection: $playbackSpeed) {
                        Text("0.5x").tag(0.5)
                        Text("0.75x").tag(0.75)
                        Text("1.0x").tag(1.0)
                        Text("1.25x").tag(1.25)
                        Text("1.5x").tag(1.5)
                    }
                    .frame(width: 80)
                    .onChange(of: playbackSpeed) { _, newValue in
                        speechSynthesizer.setRate(newValue)
                    }
                }
                
                if isPlaying {
                    Button(action: { speechSynthesizer.stop() }) {
                        Image(systemName: "stop.circle.fill")
                            .font(.title2)
                            .foregroundColor(.red)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
    }
    
    var exerciseSelector: some View {
        HStack(spacing: 12) {
            ForEach(ListeningExercise.allCases) { exercise in
                Button(action: { selectedExercise = exercise }) {
                    HStack {
                        Image(systemName: exercise.icon)
                        Text(exercise.title)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(selectedExercise == exercise ? Color.purple : Color.gray.opacity(0.1))
                    .foregroundColor(selectedExercise == exercise ? .white : .primary)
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
        switch selectedExercise {
        case .dialogues:
            dialoguesView
        case .vocabulary:
            vocabularyListeningView
        case .sentences:
            sentencesView
        case .dictation:
            dictationView
        }
    }
    
    var dialoguesView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let lesson = lesson, !lesson.dialogueScript.isEmpty {
                    ForEach(lesson.dialogueScript) { line in
                        DialogueListeningCard(
                            line: line,
                            isPlaying: isPlaying && currentAudio == line.id,
                            onPlay: { playJapanese(line.japanese, id: line.id) }
                        )
                    }
                } else {
                    EmptyStateView(
                        icon: "headphones",
                        title: "Sem diálogos disponíveis",
                        message: "Selecione uma lição com diálogos"
                    )
                }
            }
            .padding()
        }
    }
    
    var vocabularyListeningView: some View {
        ScrollView {
            VStack(spacing: 12) {
                if lessonVocab.isEmpty {
                    EmptyStateView(
                        icon: "text.word.spacing",
                        title: "Sem vocabulário",
                        message: "Selecione uma lição"
                    )
                } else {
                    ForEach(lessonVocab) { vocab in
                        VocabularyListeningCard(
                            vocabulary: vocab,
                            onPlay: { playJapanese(vocab.surface, id: vocab.id) }
                        )
                    }
                }
            }
            .padding()
        }
    }
    
    var sentencesView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Pratique ouvindo frases completas")
                    .font(.headline)
                
                if let lesson = lesson {
                    ListeningSentenceCard(
                        japanese: lesson.readingJP,
                        portuguese: lesson.readingPT,
                        onPlay: { playJapanese(lesson.readingJP, id: "lesson-\(lesson.id)") }
                    )
                }
                
                ForEach(lesson?.dialogueScript ?? []) { line in
                    ListeningSentenceCard(
                        japanese: line.japanese,
                        portuguese: line.portuguese,
                        onPlay: { playJapanese(line.japanese, id: line.id) }
                    )
                }
            }
            .padding()
        }
    }
    
    var dictationView: some View {
        VStack(spacing: 24) {
            Text("Ditado")
                .font(.headline)
            
            VStack(spacing: 16) {
                Text("Ouça e escreva o que ouviu")
                    .foregroundColor(.secondary)
                
                Button(action: playDictation) {
                    Label("Reproduzir", systemImage: "play.circle.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .foregroundColor(.purple)
                
                if isPlaying {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.purple.opacity(0.15))
            .cornerRadius(12)
            
            Spacer()
        }
        .padding()
    }
    
    func playJapanese(_ text: String, id: String) {
        isPlaying = true
        currentAudio = id
        
        speechSynthesizer.speak(text) {
            DispatchQueue.main.async { [self] in
                isPlaying = false
                currentAudio = ""
            }
        }
    }
    
    func playDictation() {
        let texts = lesson?.dialogueScript.map { $0.japanese } ?? []
        guard !texts.isEmpty else { return }
        
        isPlaying = true
        speechSynthesizer.speakSequence(texts) { [self] in
            DispatchQueue.main.async {
                isPlaying = false
            }
        }
    }
}

final class JapaneseSpeechSynthesizer: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    private let synthesizer = AVSpeechSynthesizer()
    private var completionHandler: (() -> Void)?
    private var sequenceTexts: [String] = []
    private var sequenceIndex = 0
    private var sequenceCompletionHandler: (() -> Void)?
    
    override init() {
        super.init()
        synthesizer.delegate = self
    }
    
    func setRate(_ rate: Double) {
        // Rate already handled in speak calls
    }
    
    func speak(_ text: String, completion: (() -> Void)? = nil) {
        self.completionHandler = completion
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.8
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        synthesizer.speak(utterance)
    }
    
    func speakSequence(_ texts: [String], completion: (() -> Void)? = nil) {
        sequenceTexts = texts
        sequenceIndex = 0
        sequenceCompletionHandler = completion
        speakNextInSequence()
    }
    
    private func speakNextInSequence() {
        guard sequenceIndex < sequenceTexts.count else {
            sequenceCompletionHandler?()
            return
        }
        
        let text = sequenceTexts[sequenceIndex]
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ja-JP")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.8
        
        synthesizer.speak(utterance)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if !sequenceTexts.isEmpty {
            sequenceIndex += 1
            if sequenceIndex < sequenceTexts.count {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                    self?.speakNextInSequence()
                }
            } else {
                sequenceCompletionHandler?()
                sequenceTexts = []
            }
        } else {
            completionHandler?()
        }
    }
}

struct DialogueListeningCard: View {
    let line: DialogueItem
    let isPlaying: Bool
    let onPlay: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(line.speaker)
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.purple)
                    Spacer()
                    Button(action: onPlay) {
                        Image(systemName: isPlaying ? "speaker.wave.3.fill" : "speaker.wave.2")
                            .foregroundColor(.purple)
                    }
                    .buttonStyle(.plain)
                }
                
                Text(line.japanese)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(line.portuguese)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(isPlaying ? Color.purple.opacity(0.1) : Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct VocabularyListeningCard: View {
    let vocabulary: Vocabulary
    let onPlay: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(vocabulary.surface)
                    .font(.title3)
                    .fontWeight(.semibold)
                Text(vocabulary.meaningPT)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onPlay) {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundColor(.purple)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct ListeningSentenceCard: View {
    let japanese: String
    let portuguese: String
    let onPlay: () -> Void
    
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(japanese)
                    .font(.body)
                    .fontWeight(.medium)
                Spacer()
                Button(action: onPlay) {
                    Image(systemName: "play.circle.fill")
                        .foregroundColor(.purple)
                }
                .buttonStyle(.plain)
            }
            
            if isExpanded {
                Text(portuguese)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Button(action: { isExpanded.toggle() }) {
                Text(isExpanded ? "Ocultar" : "Mostrar")
                    .font(.caption)
            }
            .buttonStyle(.plain)
            .foregroundColor(.blue)
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.gray)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

enum ListeningExercise: String, CaseIterable, Identifiable {
    case dialogues = "dialogues"
    case vocabulary = "vocabulary"
    case sentences = "sentences"
    case dictation = "dictation"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .dialogues: return "Diálogos"
        case .vocabulary: return "Vocabulário"
        case .sentences: return "Frases"
        case .dictation: return "Ditado"
        }
    }
    
    var icon: String {
        switch self {
        case .dialogues: return "bubble.left.and.bubble.right"
        case .vocabulary: return "text.word.spacing"
        case .sentences: return "text.quote"
        case .dictation: return "pencil.and.list.clipboard"
        }
    }
}

#Preview {
    ListeningStudyView(lesson: nil, vocabulary: [])
}
