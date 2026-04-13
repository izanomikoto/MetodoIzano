import Foundation
import SwiftData

struct KanjiRepository {
    let context: ModelContext

    func allKanji(for profileID: String) throws -> [KanjiEntry] {
        let descriptor = FetchDescriptor<KanjiEntry>(
            predicate: #Predicate { $0.profile?.id == profileID },
            sortBy: [SortDescriptor(\.reviewRank)]
        )
        return try context.fetch(descriptor)
    }

    func kanji(id: String, profileID: String) throws -> KanjiEntry? {
        let descriptor = FetchDescriptor<KanjiEntry>(
            predicate: #Predicate { $0.id == id && $0.profile?.id == profileID }
        )
        return try context.fetch(descriptor).first
    }
}
