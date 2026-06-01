import Foundation

@MainActor
protocol PlantingsStorage {
    func fetchAll() async throws -> [Planting]
    func add(_ planting: Planting) async throws
    func update(_ planting: Planting) async throws
    func delete(_ planting: Planting) async throws
}
