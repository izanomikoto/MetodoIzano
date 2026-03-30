import Foundation

enum SeedResourceLoader {
    static func decode<T: Decodable>(_ type: T.Type, filename: String, bundle: Bundle = .main) throws -> T {
        let url = try fileURL(filename: filename, bundle: bundle)
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(type, from: data)
    }

    static func fileURL(filename: String, bundle: Bundle = .main) throws -> URL {
        if let direct = bundle.url(forResource: filename, withExtension: nil) {
            return direct
        }

        if let inResources = bundle.url(forResource: filename, withExtension: nil, subdirectory: "Resources") {
            return inResources
        }

        throw SeedResourceError.missingFile(filename)
    }
}

enum SeedResourceError: LocalizedError {
    case missingFile(String)

    var errorDescription: String? {
        switch self {
        case .missingFile(let filename):
            return "Arquivo de seed não encontrado: \(filename)"
        }
    }
}
