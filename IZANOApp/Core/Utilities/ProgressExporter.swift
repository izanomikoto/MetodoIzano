import AppKit
import SwiftData

enum ProgressExporter {
    @MainActor
    static func exportJSON(in context: ModelContext, profileID: String) throws {
        let snapshot = try ProgressRepository(context: context).snapshot(for: profileID)
        let data = try JSONEncoder().encode(snapshot)
        try writeExport(data: data, defaultName: "izano-progress.json")
    }

    @MainActor
    static func exportCSV(in context: ModelContext, profileID: String) throws {
        let snapshot = try ProgressRepository(context: context).snapshot(for: profileID)
        let csv = snapshot.csvRepresentation
        guard let data = csv.data(using: .utf8) else { return }
        try writeExport(data: data, defaultName: "izano-progress.csv")
    }

    @MainActor
    private static func writeExport(data: Data, defaultName: String) throws {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = defaultName
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false

        guard panel.runModal() == .OK, let url = panel.url else { return }
        try data.write(to: url, options: .atomic)
    }
}
