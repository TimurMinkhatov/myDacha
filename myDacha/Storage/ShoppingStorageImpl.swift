import Foundation
import SwiftData

final class ShoppingStorageImpl: ShoppingStorage {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() async throws -> [ShoppingItem] {
        let descriptor = FetchDescriptor<ShoppingItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func add(_ item: ShoppingItem) async throws {
        modelContext.insert(item)
        try modelContext.save()
    }

    func update(_ item: ShoppingItem) async throws {
        try modelContext.save()
    }

    func delete(_ item: ShoppingItem) async throws {
        modelContext.delete(item)
        try modelContext.save()
    }
}
