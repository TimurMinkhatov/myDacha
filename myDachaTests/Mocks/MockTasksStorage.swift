import Foundation
@testable import myDacha

@MainActor
final class MockTasksStorage: TasksStorage {
    var tasks: [DachaTask] = []
    var shouldThrow: Bool = false

    func fetchAll() async throws -> [DachaTask] {
        if shouldThrow { throw MockError.fetchFailed }
        return tasks
    }

    func add(_ task: DachaTask) async throws {
        if shouldThrow { throw MockError.saveFailed }
        tasks.append(task)
    }

    func update(_ task: DachaTask) async throws {
        if shouldThrow { throw MockError.saveFailed }
    }

    func delete(_ task: DachaTask) async throws {
        if shouldThrow { throw MockError.deleteFailed }
        tasks.removeAll { $0.id == task.id }
    }
}
