import Foundation

enum StringArrayCodec {
    static func encode(_ values: [String]) -> String {
        guard let data = try? JSONEncoder().encode(values),
              let string = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return string
    }

    static func decode(_ rawValue: String) -> [String] {
        guard let data = rawValue.data(using: .utf8),
              let value = try? JSONDecoder().decode([String].self, from: data) else {
            return []
        }
        return value
    }
}
