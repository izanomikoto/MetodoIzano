import Foundation
import SwiftData

@Model
final class Vocabulary {
    var id: String = ""
    var lessonID: String = ""
    var surface: String = ""
    var reading: String = ""
    var meaningPT: String = ""
    var tagsRaw: String = "[]"
    var generatesFlashcard: Bool = true

    init(
        id: String,
        lessonID: String,
        surface: String,
        reading: String,
        meaningPT: String,
        tags: [String],
        generatesFlashcard: Bool = true
    ) {
        self.id = id
        self.lessonID = lessonID
        self.surface = surface
        self.reading = reading
        self.meaningPT = meaningPT
        self.tagsRaw = StringArrayCodec.encode(tags)
        self.generatesFlashcard = generatesFlashcard
    }

    var tags: [String] {
        get { StringArrayCodec.decode(tagsRaw) }
        set { tagsRaw = StringArrayCodec.encode(newValue) }
    }
}
