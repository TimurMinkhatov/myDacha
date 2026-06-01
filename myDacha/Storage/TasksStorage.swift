import Foundation

@MainActor
protocol TasksStorage {
    func fetchAll() async throws -> [DachaTask]
    func add(_ task: DachaTask) async throws
    func update(_ task: DachaTask) async throws
    func delete(_ task: DachaTask) async throws
}
