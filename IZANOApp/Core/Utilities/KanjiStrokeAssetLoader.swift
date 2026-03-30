import Foundation

enum KanjiStrokeAssetLoader {
    static func assetURL(for strokeAssetID: String, bundle: Bundle = .main) -> URL? {
        bundle.url(forResource: strokeAssetID, withExtension: "svg", subdirectory: "Resources/KanjiVG")
        ?? bundle.url(forResource: strokeAssetID, withExtension: "svg", subdirectory: "KanjiVG")
    }
}
