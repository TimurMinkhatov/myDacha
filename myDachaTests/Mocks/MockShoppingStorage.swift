import Foundation
@testable import myDacha

@MainActor
final class MockShoppingStorage: ShoppingStorage {
    var items: [ShoppingItem] = []
    var shouldThrow: Bool = false

    func fetchAll() async throws -> [ShoppingItem] {
        if shouldThrow { throw MockError.fetchFailed }
        return items
    }

    func add(_ item: ShoppingItem) async throws {
        if shouldThrow { throw MockError.saveFailed }
        items.append(item)
    }

    func update(_ item: ShoppingItem) async throws {
        if shouldThrow { throw MockError.saveFailed }
    }

    func delete(_ item: ShoppingItem) async throws {
        if shouldThrow { throw MockError.deleteFailed }
        items.removeAll { $0.id == item.id }
    }
}
