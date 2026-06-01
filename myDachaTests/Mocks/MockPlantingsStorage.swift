import Foundation
@testable import myDacha

@MainActor
final class MockPlantingsStorage: PlantingsStorage {
    var plantings: [Planting] = []
    var shouldThrow: Bool = false

    func fetchAll() async throws -> [Planting] {
        if shouldThrow { throw MockError.fetchFailed }
        return plantings
    }

    func add(_ planting: Planting) async throws {
        if shouldThrow { throw MockError.saveFailed }
        plantings.append(planting)
    }

    func update(_ planting: Planting) async throws {
        if shouldThrow { throw MockError.saveFailed }
    }

    func delete(_ planting: Planting) async throws {
        if shouldThrow { throw MockError.deleteFailed }
        plantings.removeAll { $0.id == planting.id }
    }
}
