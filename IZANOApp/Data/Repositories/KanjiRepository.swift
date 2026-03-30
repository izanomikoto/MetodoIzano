import Foundation
import SwiftData

struct KanjiRepository {
    let context: ModelContext

    func allKanji() throws -> [KanjiEntry] {
        return try context.fetch(FetchDescriptor<KanjiEntry>(sortBy: [SortDescriptor(\.reviewRank)]))
    }

    func kanji(id: String) throws -> KanjiEntry? {
        let descriptor = FetchDescriptor<KanjiEntry>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }
}
