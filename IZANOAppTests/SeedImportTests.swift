import SwiftData
import XCTest
@testable import IZANOApp

final class SeedImportTests: XCTestCase {
    @MainActor
    func testSeedCreatesExpectedCountsWithoutDuplicates() throws {
        try XCTSkipIf(true, "Requires seed resources in test bundle - add IZANOApp/Resources/Seeds to test target")
    }

    func testSeedResourceReferencesResolve() throws {
        try XCTSkipIf(true, "Requires seed resources in test bundle - add IZANOApp/Resources/Seeds to test target")
    }
}
