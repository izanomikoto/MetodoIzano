import SwiftUI
import SwiftData

struct ProfileSelectorView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var profileManager = ProfileManager.shared
    
    @State private var showingCreateSheet = false
    @State private var showingEditSheet = false
    @State private var selectedProfile: UserProfile?
    @State private var pinInput = ""
    @State private var showingPINError = false
    
    private let avatars = ["🎓", "👨‍🏫", "👩‍🏫", "🧑‍💻", "📚", "🌸", "🎌", "🏯", "🐱", "🐼", "🦊", "🐰"]
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "1a1a2e"), Color(hex: "16213e")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            if profileManager.profiles.isEmpty {
                emptyStateView
            } else {
                profileManagementView
            }
        }
        .sheet(isPresented: $showingCreateSheet) {
            CreateProfileSheet(avatars: avatars)
        }
        .sheet(isPresented: $showingEditSheet) {
            if let profile = selectedProfile {
                EditProfileSheet(profile: profile, avatars: avatars)
            }
        }
        .onAppear {
            profileManager.configure(with: modelContext)
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 80))
                .foregroundStyle(.white.opacity(0.8))
            
            Text("Bem-vindo ao IZANO")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.white)
            
            Text("Crie um perfil para começar a aprender japonês")
                .font(.body)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            
            Button {
                showingCreateSheet = true
            } label: {
                Label("Criar Perfil", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "6366f1"))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.top, 20)
            .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var profileManagementView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                profileListSection
                    .frame(width: 320)
                
                Divider()
                    .background(Color.white.opacity(0.1))
                
                if let profile = selectedProfile ?? profileManager.currentProfile {
                    profileDetailSection(profile: profile)
                } else {
                    Text("Selecione um perfil")
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            bottomBar
        }
    }
    
    private var bottomBar: some View {
        HStack {
            if let profile = profileManager.currentProfile {
                HStack(spacing: 8) {
                    Text(profile.avatar)
                    Text("Usando: \(profile.name)")
                        .font(.subheadline.weight(.medium))
                }
                .foregroundStyle(.white.opacity(0.8))
            }
            
            Spacer()
            
            Button {
                closeProfileSelector()
            } label: {
                HStack {
                    Image(systemName: "arrow.right.circle.fill")
                    Text("Voltar ao Curso")
                }
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color(hex: "6366f1"))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(hex: "1a1a2e"))
    }
    
    private func closeProfileSelector() {
        NotificationCenter.default.post(name: .closeProfileSelector, object: nil)
    }
    
    private var profileListSection: some View {
        VStack(spacing: 16) {
            Text("Perfis")
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 24)
            
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(profileManager.profiles) { profile in
                        ProfileListRow(
                            profile: profile,
                            isSelected: profile.id == (selectedProfile ?? profileManager.currentProfile)?.id,
                            onTap: {
                                selectProfile(profile)
                            }
                        )
                    }
                    
                    Button {
                        showingCreateSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                            Text("Novo Perfil")
                                .font(.body.weight(.medium))
                            Spacer()
                        }
                        .foregroundStyle(Color(hex: "6366f1"))
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
            }
            
            Spacer()
        }
    }
    
    private func profileDetailSection(profile: UserProfile) -> some View {
        ScrollView {
            VStack(spacing: 32) {
                VStack(spacing: 16) {
                    Text(profile.avatar)
                        .font(.system(size: 80))
                    
                    Text(profile.name)
                        .font(.title.weight(.bold))
                        .foregroundStyle(.white)
                    
                    if profile.pinHash != nil {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                            Text("Protegido por PIN")
                        }
                        .font(.caption)
                        .foregroundStyle(.yellow.opacity(0.8))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.yellow.opacity(0.15))
                        .clipShape(Capsule())
                    }
                    
                    Button {
                        profileManager.switchToProfile(profile)
                    } label: {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Usar este perfil")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "6366f1"))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }
                .padding(24)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 20))
                
                if let progress = profile.progress {
                    statsSection(progress: progress)
                }
                
                HStack(spacing: 12) {
                    Button {
                        selectedProfile = profile
                        showingEditSheet = true
                    } label: {
                        HStack {
                            Image(systemName: "pencil")
                            Text("Editar")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    
                    Button(role: .destructive) {
                        profileManager.deleteProfile(profile)
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Excluir")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
            }
            .padding(24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func statsSection(progress: UserProgress) -> some View {
        VStack(spacing: 16) {
            Text("Estatísticas")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ProfileStatCard(
                    icon: "flame.fill",
                    iconColor: .orange,
                    title: "Sequência",
                    value: "\(progress.currentStreak) dias"
                )
                
                ProfileStatCard(
                    icon: "star.fill",
                    iconColor: .yellow,
                    title: "Nível",
                    value: "\(progress.level)"
                )
                
                ProfileStatCard(
                    icon: "rectangle.stack.fill",
                    iconColor: .blue,
                    title: "Cartões",
                    value: "\(progress.totalCardsReviewed)"
                )
                
                ProfileStatCard(
                    icon: "bolt.fill",
                    iconColor: .purple,
                    title: "XP Total",
                    value: "\(progress.totalXP)"
                )
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func selectProfile(_ profile: UserProfile) {
        if profile.pinHash != nil {
            selectedProfile = profile
            pinInput = ""
            showingPINError = false
            showPINEntry(for: profile)
        } else {
            selectedProfile = profile
            profileManager.switchToProfile(profile)
        }
    }
    
    private func showPINEntry(for profile: UserProfile) {
        let alert = NSAlert()
        alert.messageText = "Digite o PIN"
        alert.informativeText = "Perfil: \(profile.name)"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "Entrar")
        alert.addButton(withTitle: "Cancelar")
        
        let input = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        alert.accessoryView = input
        
        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            let enteredPIN = input.stringValue
            if profileManager.verifyPIN(enteredPIN, for: profile) {
                selectedProfile = profile
                profileManager.switchToProfile(profile)
            } else {
                showingPINError = true
            }
        }
    }
}

struct ProfileListRow: View {
    let profile: UserProfile
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Text(profile.avatar)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.name)
                        .font(.body.weight(.medium))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    
                    if let progress = profile.progress {
                        Text("Nível \(progress.level)")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                }
                
                Spacer()
                
                if profile.pinHash != nil {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow.opacity(0.7))
                }
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color(hex: "6366f1"))
                }
            }
            .padding(12)
            .background(
                isSelected ? 
                Color(hex: "6366f1").opacity(0.2) : 
                Color.white.opacity(0.05)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(
                        isSelected ? Color(hex: "6366f1") : Color.clear,
                        lineWidth: 2
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct ProfileStatCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(iconColor)
            
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct CreateProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var profileManager = ProfileManager.shared
    
    let avatars: [String]
    
    @State private var name = ""
    @State private var selectedAvatar = "🎓"
    @State private var pin = ""
    @State private var confirmPIN = ""
    @State private var showPINFields = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancelar") {
                    dismiss()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                
                Spacer()
                
                Text("Novo Perfil")
                    .font(.headline)
                
                Spacer()
                
                Button("Criar") {
                    createProfile()
                }
                .disabled(name.isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            Form {
                Section("Nome") {
                    TextField("Seu nome", text: $name)
                }
                
                Section("Avatar") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                        ForEach(avatars, id: \.self) { avatar in
                            Button {
                                selectedAvatar = avatar
                            } label: {
                                Text(avatar)
                                    .font(.title)
                                    .padding(8)
                                    .background(
                                        selectedAvatar == avatar ?
                                        Color(hex: "6366f1").opacity(0.3) :
                                        Color.clear
                                    )
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section {
                    Toggle("Proteger com PIN", isOn: $showPINFields)
                }
                
                if showPINFields {
                    Section("PIN") {
                        SecureField("Digite o PIN", text: $pin)
                        SecureField("Confirme o PIN", text: $confirmPIN)
                    }
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 450, height: 500)
    }
    
    private func createProfile() {
        if showPINFields {
            if pin.count < 4 {
                errorMessage = "PIN deve ter pelo menos 4 dígitos"
                return
            }
            if pin != confirmPIN {
                errorMessage = "Os PINs não conferem"
                return
            }
        }
        
        _ = profileManager.createProfile(
            name: name,
            avatar: selectedAvatar,
            pin: showPINFields ? pin : nil
        )
        dismiss()
    }
}

struct EditProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var profileManager = ProfileManager.shared
    
    let profile: UserProfile
    let avatars: [String]
    
    @State private var name: String
    @State private var selectedAvatar: String
    @State private var hasPIN: Bool
    @State private var newPIN = ""
    @State private var confirmPIN = ""
    @State private var showChangePIN = false
    @State private var errorMessage: String?
    
    init(profile: UserProfile, avatars: [String]) {
        self.profile = profile
        self.avatars = avatars
        _name = State(initialValue: profile.name)
        _selectedAvatar = State(initialValue: profile.avatar)
        _hasPIN = State(initialValue: profile.pinHash != nil)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancelar") {
                    dismiss()
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                
                Spacer()
                
                Text("Editar Perfil")
                    .font(.headline)
                
                Spacer()
                
                Button("Salvar") {
                    saveProfile()
                }
                .disabled(name.isEmpty)
                .buttonStyle(.borderedProminent)
            }
            .padding()
            
            Divider()
            
            Form {
                Section("Nome") {
                    TextField("Seu nome", text: $name)
                }
                
                Section("Avatar") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                        ForEach(avatars, id: \.self) { avatar in
                            Button {
                                selectedAvatar = avatar
                            } label: {
                                Text(avatar)
                                    .font(.title)
                                    .padding(8)
                                    .background(
                                        selectedAvatar == avatar ?
                                        Color(hex: "6366f1").opacity(0.3) :
                                        Color.clear
                                    )
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                Section {
                    Toggle("Proteger com PIN", isOn: $hasPIN)
                        .onChange(of: hasPIN) { _, newValue in
                            if !newValue {
                                profile.pinHash = nil
                            }
                        }
                }
                
                if hasPIN {
                    Section {
                        Button(showChangePIN ? "Cancelar" : "Alterar PIN") {
                            showChangePIN.toggle()
                        }
                    }
                    
                    if showChangePIN {
                        Section("Novo PIN") {
                            SecureField("Digite o PIN", text: $newPIN)
                            SecureField("Confirme o PIN", text: $confirmPIN)
                        }
                    }
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 450, height: 500)
    }
    
    private func saveProfile() {
        if showChangePIN && !newPIN.isEmpty {
            if newPIN.count < 4 {
                errorMessage = "PIN deve ter pelo menos 4 dígitos"
                return
            }
            if newPIN != confirmPIN {
                errorMessage = "Os PINs não conferem"
                return
            }
        }
        
        profileManager.updateProfile(
            profile,
            name: name,
            avatar: selectedAvatar,
            pin: hasPIN ? (newPIN.isEmpty ? nil : newPIN) : nil
        )
        dismiss()
    }
}
