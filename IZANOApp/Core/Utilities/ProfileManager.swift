import Foundation
import SwiftData
import CryptoKit

@MainActor
final class ProfileManager: ObservableObject {
    static let shared = ProfileManager()

    @Published var profiles: [UserProfile] = []
    @Published var currentProfile: UserProfile?
    @Published var profileProgress: UserProgress?

    private var modelContext: ModelContext?

    private let activeProfileIDKey = "activeProfileID"

    private init() {}

    func configure(with modelContext: ModelContext) {
        self.modelContext = modelContext
        loadProfiles()
    }

    func loadProfiles() {
        guard let modelContext else { return }

        let descriptor = FetchDescriptor<UserProfile>(sortBy: [SortDescriptor(\.createdAt)])

        do {
            profiles = try modelContext.fetch(descriptor)
            
            if profiles.isEmpty {
                return
            }
            
            migrateExistingDataToFirstProfile()
            restoreActiveProfile()
            loadProfileProgress()
        } catch {
            print("Erro ao carregar perfis: \(error)")
        }
    }

    private func migrateExistingDataToFirstProfile() {
        guard let firstProfile = profiles.first, let modelContext else { return }

        let cardDescriptor = FetchDescriptor<SRSCard>()
        let progressDescriptor = FetchDescriptor<UserProgress>()
        let sessionDescriptor = FetchDescriptor<PomodoroSession>()
        let achievementDescriptor = FetchDescriptor<UserAchievement>()

        do {
            let cards = try modelContext.fetch(cardDescriptor)
            let allProgress = try modelContext.fetch(progressDescriptor)
            let sessions = try modelContext.fetch(sessionDescriptor)
            let achievements = try modelContext.fetch(achievementDescriptor)

            var hasChanges = false

            for card in cards where card.profile == nil {
                card.profile = firstProfile
                hasChanges = true
            }

            for progress in allProgress where progress.profile == nil {
                progress.profile = firstProfile
                hasChanges = true
            }

            for session in sessions where session.profile == nil {
                session.profile = firstProfile
                hasChanges = true
            }

            for achievement in achievements where achievement.profile == nil {
                achievement.profile = firstProfile
                hasChanges = true
            }

            if hasChanges {
                try modelContext.save()
            }
        } catch {
            print("Erro ao migrar dados: \(error)")
        }
    }

    private func restoreActiveProfile() {
        guard let activeID = UserDefaults.standard.string(forKey: activeProfileIDKey) else {
            return
        }
        
        if let profile = profiles.first(where: { $0.id == activeID }) {
            currentProfile = profile
        }
    }

    private func loadProfileProgress() {
        guard let profile = currentProfile else {
            profileProgress = nil
            return
        }

        if let progress = profile.progress {
            profileProgress = progress
        } else {
            let newProgress = UserProgress()
            profile.progress = newProgress
            modelContext?.insert(newProgress)
            saveContext()
            profileProgress = newProgress
        }
    }

    func switchToProfile(_ profile: UserProfile) {
        profiles.forEach { $0.isActive = false }
        profile.isActive = true
        currentProfile = profile
        UserDefaults.standard.set(profile.id, forKey: activeProfileIDKey)
        loadProfileProgress()
        saveContext()
    }

    func createProfile(name: String, avatar: String, pin: String?) -> UserProfile? {
        guard let modelContext else { return nil }

        let profile = UserProfile(
            name: name,
            avatar: avatar,
            isActive: profiles.isEmpty,
            pinHash: pin != nil ? hashPIN(pin!) : nil
        )

        let progress = UserProgress()
        profile.progress = progress
        
        modelContext.insert(profile)
        modelContext.insert(progress)
        saveContext()
        loadProfiles()

        if profile.isActive {
            currentProfile = profile
            profileProgress = progress
        }

        return profile
    }

    func updateProfile(_ profile: UserProfile, name: String, avatar: String, pin: String?) {
        profile.name = name
        profile.avatar = avatar
        profile.pinHash = pin != nil ? hashPIN(pin!) : nil
        saveContext()
        loadProfiles()
    }

    func deleteProfile(_ profile: UserProfile) {
        guard let modelContext else { return }

        let wasActive = profile.isActive

        modelContext.delete(profile)
        saveContext()
        loadProfiles()

        if wasActive, let newProfile = profiles.first {
            switchToProfile(newProfile)
        } else if profiles.isEmpty {
            currentProfile = nil
            profileProgress = nil
        }
    }

    func verifyPIN(_ pin: String, for profile: UserProfile) -> Bool {
        guard let hash = profile.pinHash else { return false }
        return hashPIN(pin) == hash
    }

    private func hashPIN(_ pin: String) -> String {
        let data = Data(pin.utf8)
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }

    private func saveContext() {
        guard let modelContext else { return }
        do {
            try modelContext.save()
        } catch {
            print("Erro ao salvar contexto: \(error)")
        }
    }
}
