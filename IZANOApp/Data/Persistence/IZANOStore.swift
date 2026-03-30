import Foundation
import Security
import SwiftData

enum IZANOStoreError: Error, LocalizedError {
    case containerInitializationFailed(Error)
    case cloudKitNotAvailable

    var errorDescription: String? {
        switch self {
        case .containerInitializationFailed(let error):
            return "Falha ao inicializar o banco de dados: \(error.localizedDescription)"
        case .cloudKitNotAvailable:
            return "CloudKit não está disponível neste dispositivo"
        }
    }
}

@MainActor
final class IZANOStore {
    static let shared = IZANOStore()

    let container: ModelContainer

    private static let cloudKitContainerID = Bundle.main.object(forInfoDictionaryKey: "CloudKitContainerID") as? String ?? "iCloud.com.izano.IZANOApp"

    private init() {
        let schema = Schema([
            Lesson.self,
            Vocabulary.self,
            KanjiEntry.self,
            SRSCard.self,
            UserProgress.self,
            Achievement.self,
            UserAchievement.self,
            PomodoroSession.self,
            UserProfile.self,
        ])

        let configuration = ModelConfiguration(
            Self.supportsCloudKit ? "IZANOCloud" : "IZANOLocal",
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true,
            cloudKitDatabase: Self.supportsCloudKit ? .private(Self.cloudKitContainerID) : .none
        )

        do {
            container = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            container = IZANOStore.createFallbackContainer()
        }
    }

    private static func createFallbackContainer() -> ModelContainer {
        let schema = Schema([
            Lesson.self,
            Vocabulary.self,
            KanjiEntry.self,
            SRSCard.self,
            UserProgress.self,
            Achievement.self,
            UserAchievement.self,
            PomodoroSession.self,
            UserProfile.self,
        ])

        let configuration = ModelConfiguration(
            "IZANOFallback",
            schema: schema,
            isStoredInMemoryOnly: true,
            allowsSave: true,
            cloudKitDatabase: .none
        )

        return (try? ModelContainer(for: schema, configurations: [configuration])) ?? {
            fatalError("Nem mesmo o container fallback pôde ser criado")
        }()
    }

    static func makeInMemoryContainer() throws -> ModelContainer {
        let schema = Schema([
            Lesson.self,
            Vocabulary.self,
            KanjiEntry.self,
            SRSCard.self,
            UserProgress.self,
            Achievement.self,
            UserAchievement.self,
            PomodoroSession.self,
        ])

        let configuration = ModelConfiguration(
            "IZANOInMemory",
            schema: schema,
            isStoredInMemoryOnly: true,
            allowsSave: true,
            cloudKitDatabase: .none
        )

        return try ModelContainer(for: schema, configurations: [configuration])
    }

    private static var supportsCloudKit: Bool {
        guard let task = SecTaskCreateFromSelf(nil) else { return false }
        let entitlement = SecTaskCopyValueForEntitlement(task, "com.apple.developer.icloud-services" as CFString, nil)
        guard let values = entitlement as? [String] else { return false }
        return values.contains("CloudKit") || values.contains("CloudKit-Anonymous")
    }
}
