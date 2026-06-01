import Foundation

@MainActor
protocol ShoppingStorage {
    func fetchAll() async throws -> [ShoppingItem]
    func add(_ item: ShoppingItem) async throws
    func update(_ item: ShoppingItem) async throws
    func delete(_ item: ShoppingItem) async throws
}
