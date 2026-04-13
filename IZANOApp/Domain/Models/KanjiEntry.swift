import Foundation
import SwiftData

@Model
final class KanjiEntry {
    var id: String = ""
    var character: String = ""
    var jlptLevel: String = ""
    var meaningsRaw: String = "[]"
    var onyomiRaw: String = "[]"
    var kunyomiRaw: String = "[]"
    var lessonIDsRaw: String = "[]"
    var strokeAssetID: String = ""
    var reviewRank: Int = 0

    @Relationship(deleteRule: .nullify, inverse: \UserProfile.kanjiEntries)
    var profile: UserProfile?

    init(
        id: String,
        character: String,
        jlptLevel: String,
        meanings: [String],
        onyomi: [String],
        kunyomi: [String],
        lessonIDs: [String],
        strokeAssetID: String,
        reviewRank: Int
    ) {
        self.id = id
        self.character = character
        self.jlptLevel = jlptLevel
        self.meaningsRaw = StringArrayCodec.encode(meanings)
        self.onyomiRaw = StringArrayCodec.encode(onyomi)
        self.kunyomiRaw = StringArrayCodec.encode(kunyomi)
        self.lessonIDsRaw = StringArrayCodec.encode(lessonIDs)
        self.strokeAssetID = strokeAssetID
        self.reviewRank = reviewRank
    }

    var meanings: [String] {
        get { StringArrayCodec.decode(meaningsRaw) }
        set { meaningsRaw = StringArrayCodec.encode(newValue) }
    }

    var onyomi: [String] {
        get { StringArrayCodec.decode(onyomiRaw) }
        set { onyomiRaw = StringArrayCodec.encode(newValue) }
    }

    var kunyomi: [String] {
        get { StringArrayCodec.decode(kunyomiRaw) }
        set { kunyomiRaw = StringArrayCodec.encode(newValue) }
    }

    var lessonIDs: [String] {
        get { StringArrayCodec.decode(lessonIDsRaw) }
        set { lessonIDsRaw = StringArrayCodec.encode(newValue) }
    }
}
