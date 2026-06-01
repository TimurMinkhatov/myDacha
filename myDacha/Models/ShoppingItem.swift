import Foundation
import SwiftData

@Model
final class ShoppingItem {
    var id: UUID
    var name: String
    var quantity: String
    var price: Double?
    var store: String
    var isPurchased: Bool
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        quantity: String = "",
        price: Double? = nil,
        store: String = "",
        isPurchased: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.price = price
        self.store = store
        self.isPurchased = isPurchased
        self.createdAt = createdAt
    }
}
