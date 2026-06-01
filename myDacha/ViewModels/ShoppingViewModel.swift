import Foundation
import Observation

@Observable
@MainActor
final class ShoppingViewModel {
    private let storage: ShoppingStorage

    var items: [ShoppingItem] = []
    var searchText: String = ""
    var viewState: ViewState = .loading

    private var loadTask: Task<Void, Never>?

    init(storage: ShoppingStorage) {
        self.storage = storage
    }

    var filteredItems: [ShoppingItem] {
        guard !searchText.isEmpty else { return items }
        return items.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.store.localizedCaseInsensitiveContains(searchText)
        }
    }

    var totalCost: Double {
        items.compactMap { $0.price }.reduce(0, +)
    }

    var unpurchasedCost: Double {
        items.filter { !$0.isPurchased }.compactMap { $0.price }.reduce(0, +)
    }

    func load() {
        loadTask?.cancel()
        loadTask = Task { await loadAsync() }
    }

    func loadAsync() async {
        viewState = .loading
        do {
            items = try await storage.fetchAll()
            viewState = items.isEmpty ? .empty : .content
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func add(name: String, quantity: String, price: Double?, store: String) async {
        let item = ShoppingItem(name: name, quantity: quantity, price: price, store: store)
        do {
            try await storage.add(item)
            items.insert(item, at: 0)
            viewState = .content
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func update(_ item: ShoppingItem, name: String, quantity: String, price: Double?, store: String) async {
        item.name = name
        item.quantity = quantity
        item.price = price
        item.store = store
        do {
            try await storage.update(item)
        } catch {}
    }

    func togglePurchased(_ item: ShoppingItem) async {
        item.isPurchased.toggle()
        do {
            try await storage.update(item)
        } catch {}
    }

    func delete(_ item: ShoppingItem) async {
        do {
            try await storage.delete(item)
            items.removeAll { $0.id == item.id }
            if items.isEmpty { viewState = .empty }
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func cancelLoad() {
        loadTask?.cancel()
    }
}
