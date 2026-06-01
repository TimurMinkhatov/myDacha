import Foundation
import SwiftData

final class PlantingsStorageImpl: PlantingsStorage {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() async throws -> [Planting] {
        let descriptor = FetchDescriptor<Planting>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func add(_ planting: Planting) async throws {
        modelContext.insert(planting)
        try modelContext.save()
    }

    func update(_ planting: Planting) async throws {
        try modelContext.save()
    }

    func delete(_ planting: Planting) async throws {
        modelContext.delete(planting)
        try modelContext.save()
    }
}
