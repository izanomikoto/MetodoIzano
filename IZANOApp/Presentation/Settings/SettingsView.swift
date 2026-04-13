import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @Query private var lessons: [Lesson]
    @Query private var vocabulary: [Vocabulary]
    @Query private var kanjiEntries: [KanjiEntry]

    @State private var statusMessage = "Configure suas preferências."
    @State private var showResetConfirmation = false
    @State private var showAbout = false

    private var progress: UserProgress? {
        ProfileManager.shared.currentProfile?.progress
    }
    
    private var srsCards: [SRSCard] {
        ProfileManager.shared.currentProfile?.srsCards ?? []
    }
    
    private var progressItems: [UserProgress] {
        if let p = ProfileManager.shared.currentProfile?.progress {
            return [p]
        }
        return []
    }

    private let darkBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    private let cardBackground = Color(red: 0.23, green: 0.23, blue: 0.24)

    var body: some View {
        Form {
            Section("Idioma") {
                Picker("Idioma do app", selection: languageBinding) {
                    Text("Português").tag("pt")
                    Text("日本語").tag("ja")
                    Text("한국어").tag("ko")
                }
                .pickerStyle(.menu)
                
                Text("Reinicie o app para aplicar a mudança.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Section("Notificações") {
                Toggle("Notificações de revisão", isOn: notificationsBinding)
                
                HStack {
                    Text("Horário das notificações")
                    Spacer()
                    TextField("HH:mm", text: Binding(
                        get: { progress?.notificationTime ?? "09:00" },
                        set: { progress?.notificationTime = $0 }
                    ))
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 80)
                }
                
                Button("Pedir permissão de notificações") {
                    requestNotifications()
                }
                .buttonStyle(.bordered)
            }
            
            Section("Sincronização") {
                Toggle("Sincronizar com iCloud", isOn: cloudSyncBinding)
                
                if progress?.prefersCloudSync == true {
                    HStack {
                        Text("Última sincronização")
                        Spacer()
                        Text(progress?.lastSyncedAt?.formatted(date: .abbreviated, time: .shortened) ?? "Nunca")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Section("Ações") {
                Button("Exportar dados (JSON)") {
                    exportJSON()
                }
                .buttonStyle(.bordered)
                
                Button("Exportar dados (CSV)") {
                    exportCSV()
                }
                .buttonStyle(.bordered)
                
                Button("Reimportar种子 dados") {
                    reimportSeedData()
                }
                .buttonStyle(.bordered)
            }
            
            Section("Estatísticas") {
                HStack {
                    Text("Lições concluídas")
                    Spacer()
                    Text("\(lessons.filter(\.isCompleted).count)/\(lessons.count)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Vocabulário aprendido")
                    Spacer()
                    Text("\(srsCards.filter { $0.repetitions > 0 }.count)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Kanji dominados")
                    Spacer()
                    Text("\(srsCards.filter { $0.repetitions > 0 && $0.sourceType == "KanjiEntry" }.count)")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Streak atual")
                    Spacer()
                    Text("\(progress?.currentStreak ?? 0) dias")
                        .foregroundStyle(.secondary)
                }
                HStack {
                    Text("Total de revisões")
                    Spacer()
                    Text("\(progress?.totalCardsReviewed ?? 0)")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Dados do app") {
                HStack {
                    Text("Lições")
                    Spacer()
                    Text("\(lessons.count)").foregroundStyle(.secondary)
                }
                HStack {
                    Text("Vocabulário")
                    Spacer()
                    Text("\(vocabulary.count)").foregroundStyle(.secondary)
                }
                HStack {
                    Text("Kanji")
                    Spacer()
                    Text("\(kanjiEntries.count)").foregroundStyle(.secondary)
                }
                HStack {
                    Text("Flashcards")
                    Spacer()
                    Text("\(srsCards.count)").foregroundStyle(.secondary)
                }
                
                Button("Zerar todo o progresso") {
                    showResetConfirmation = true
                }
                .buttonStyle(.bordered)
                .foregroundStyle(.red)
            }
            
            Section("Sobre") {
                Button("Sobre o Método IZANO") {
                    showAbout = true
                }
                .buttonStyle(.bordered)
                
                Link("Visitar site do curso", destination: URL(string: "https://metodoizano.com")!)
                    .buttonStyle(.bordered)
                
                HStack {
                    Text("Versão")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }
            }

            Section("Status") {
                Text(statusMessage)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .background(darkBackground.ignoresSafeArea())
        .padding(20)
        .frame(minWidth: 450, minHeight: 600)
        .onAppear {
            ensureProgressExists()
        }
        .alert("Zerar todo o progresso?", isPresented: $showResetConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Zerar", role: .destructive) {
                resetAllData()
            }
        } message: {
            Text("Isso excluirá todo o progresso de estudos. Os dados das lições, vocabulário e kanji serão mantidos.")
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
    }

    private var notificationsBinding: Binding<Bool> {
        Binding(
            get: { progress?.prefersNotifications ?? true },
            set: {
                progress?.prefersNotifications = $0
                saveStatus("Preferência de notificações atualizada.")
            }
        )
    }
    
    private var languageBinding: Binding<String> {
        Binding(
            get: { progress?.preferredLanguage ?? "pt" },
            set: {
                progress?.preferredLanguage = $0
                saveStatus("Idioma atualizado. Reinicie o app.")
            }
        )
    }
    
    private var cloudSyncBinding: Binding<Bool> {
        Binding(
            get: { progress?.prefersCloudSync ?? true },
            set: {
                progress?.prefersCloudSync = $0
                saveStatus("Preferência de cloud atualizada.")
            }
        )
    }

private func ensureProgressExists() {
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        if progress == nil {
            do {
                _ = try ProgressRepository(context: modelContext).currentProgress(for: profileID)
            } catch {
                statusMessage = "Falha ao criar o perfil local."
            }
        }
    }

    private func requestNotifications() {
        Task {
            do {
                try await NotificationScheduler.requestAuthorization()
                statusMessage = "Permissão de notificações была solicitada."
            } catch {
                statusMessage = "Não foi possível solicitar notificações."
            }
        }
    }

    private func exportJSON() {
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        do {
            try ProgressExporter.exportJSON(in: modelContext, profileID: profileID)
            saveStatus("Exportação JSON concluída.")
        } catch {
            statusMessage = "Falha ao exportar JSON: \(error.localizedDescription)"
        }
    }

    private func exportCSV() {
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        do {
            try ProgressExporter.exportCSV(in: modelContext, profileID: profileID)
            saveStatus("Exportação CSV concluída.")
        } catch {
            statusMessage = "Falha ao exportar CSV: \(error.localizedDescription)"
        }
    }
    
    private func reimportSeedData() {
        guard let profileID = ProfileManager.shared.currentProfile?.id else { return }
        do {
            try FirstLaunchSeeder.seedIfNeeded(in: modelContext, profileID: profileID)
            saveStatus("Dados reimportados com sucesso.")
        } catch {
            statusMessage = "Falha ao reimportar: \(error.localizedDescription)"
        }
    }

    private func resetAllData() {
        do {
            for card in srsCards {
                modelContext.delete(card)
            }
            for p in progressItems {
                modelContext.delete(p)
            }
            
            try modelContext.save()
            
            if let profileID = ProfileManager.shared.currentProfile?.id {
                _ = try ProgressRepository(context: modelContext).currentProgress(for: profileID)
            }
            
statusMessage = "Progresso zerado. Dados das lições mantidos."
        } catch {
            statusMessage = "Falha ao zerar dados: \(error.localizedDescription)"
        }
    }

    private func saveStatus(_ message: String) {
        do {
            progress?.lastExportedAt = .now
            try modelContext.save()
        } catch {
            statusMessage = "Falha ao salvar: \(error.localizedDescription)"
            return
        }
        statusMessage = message
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    private let darkBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    private let cardBackground = Color(red: 0.23, green: 0.23, blue: 0.24)
    
    var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button("Fechar") { dismiss() }
            }
            
            ZStack {
                Circle()
                    .fill(.orange.gradient)
                    .frame(width: 100, height: 100)
                Image(systemName: "graduationcap.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.white)
            }
            
            Text("Método IZANO")
                .font(.largeTitle.weight(.bold))
            
            Text("Um método estruturado para aprender japonês do zero ao nível intermediário.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
            
            VStack(alignment: .leading, spacing: 12) {
                Label("150 lições estruturadas", systemImage: "book.closed.fill")
                Label("Sistema SRS para memorização", systemImage: "rectangle.stack.fill")
                Label("Modo Pomodoro integrado", systemImage: "brain.head.profile")
                Label("Kanji com stroke order", systemImage: "pencil")
            }
            .padding()
            
            Spacer()
        }
        .padding(24)
        .frame(width: 400, height: 450)
        .background(darkBackground.ignoresSafeArea())
    }
}
