import Foundation
import SwiftData

final class TasksStorageImpl: TasksStorage {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func fetchAll() async throws -> [DachaTask] {
        let descriptor = FetchDescriptor<DachaTask>(
            sortBy: [SortDescriptor(\.date)]
        )
        return try modelContext.fetch(descriptor)
    }

    func add(_ task: DachaTask) async throws {
        modelContext.insert(task)
        try modelContext.save()
    }

    func update(_ task: DachaTask) async throws {
        try modelContext.save()
    }

    func delete(_ task: DachaTask) async throws {
        modelContext.delete(task)
        try modelContext.save()
    }
}
