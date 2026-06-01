import XCTest
@testable import myDacha

@MainActor
final class ShoppingViewModelTests: XCTestCase {

    func testAddShoppingItem() async {
        let storage = MockShoppingStorage()
        let vm = ShoppingViewModel(storage: storage)

        await vm.add(name: "Торф", quantity: "2 мешка", price: 400, store: "Леруа Мерлен")

        XCTAssertEqual(vm.items.count, 1)
        XCTAssertEqual(vm.items.first?.name, "Торф")
        XCTAssertEqual(vm.items.first?.price, 400)
    }

    func testTogglePurchased() async {
        let storage = MockShoppingStorage()
        let item = makeItem(name: "Удобрение")
        storage.items = [item]
        let vm = ShoppingViewModel(storage: storage)
        await vm.loadAsync()

        XCTAssertFalse(vm.items.first!.isPurchased)
        await vm.togglePurchased(item)
        XCTAssertTrue(vm.items.first!.isPurchased)
    }

    func testTotalCostCalculation() async {
        let storage = MockShoppingStorage()
        storage.items = [
            makeItem(name: "Торф", price: 400),
            makeItem(name: "Лопата", price: 1500),
            makeItem(name: "Семена", price: 200)
        ]
        let vm = ShoppingViewModel(storage: storage)
        await vm.loadAsync()

        XCTAssertEqual(vm.totalCost, 2100)
    }

    func testFilterShoppingItems() async {
        let storage = MockShoppingStorage()
        storage.items = [
            makeItem(name: "Торф"),
            makeItem(name: "Лопата"),
            makeItem(name: "Торфяные горшки")
        ]
        let vm = ShoppingViewModel(storage: storage)
        await vm.loadAsync()

        vm.searchText = "Торф"
        XCTAssertEqual(vm.filteredItems.count, 2)

        vm.searchText = "Лопата"
        XCTAssertEqual(vm.filteredItems.count, 1)

        vm.searchText = ""
        XCTAssertEqual(vm.filteredItems.count, 3)
    }

    func testDeleteItem() async {
        let storage = MockShoppingStorage()
        let item = makeItem(name: "Удалить")
        storage.items = [item]
        let vm = ShoppingViewModel(storage: storage)
        await vm.loadAsync()

        await vm.delete(item)
        XCTAssertTrue(vm.items.isEmpty)
    }

    func testUnpurchasedCost() async {
        let storage = MockShoppingStorage()
        let item1 = makeItem(name: "Куплено", price: 500)
        item1.isPurchased = true
        let item2 = makeItem(name: "Не куплено", price: 300)
        storage.items = [item1, item2]
        let vm = ShoppingViewModel(storage: storage)
        await vm.loadAsync()

        XCTAssertEqual(vm.unpurchasedCost, 300)
    }

    func testStoragePersistence() async {
        let storage = MockShoppingStorage()
        let vm = ShoppingViewModel(storage: storage)

        await vm.add(name: "Грабли", quantity: "1 шт", price: 600, store: "ОБИ")

        let vm2 = ShoppingViewModel(storage: storage)
        await vm2.loadAsync()

        XCTAssertEqual(vm2.items.count, 1)
        XCTAssertEqual(vm2.items.first?.name, "Грабли")
    }

    func testLoadShoppingEmpty() async {
        let storage = MockShoppingStorage()
        let vm = ShoppingViewModel(storage: storage)

        await vm.loadAsync()

        XCTAssertTrue(vm.items.isEmpty)
        if case .empty = vm.viewState {} else {
            XCTFail("Expected .empty state")
        }
    }

    func testLoadShoppingError() async {
        let storage = MockShoppingStorage()
        storage.shouldThrow = true
        let vm = ShoppingViewModel(storage: storage)

        await vm.loadAsync()

        if case .error = vm.viewState {} else {
            XCTFail("Expected .error state")
        }
    }

    func testLoadShoppingSuccess() async {
        let storage = MockShoppingStorage()
        storage.items = [makeItem(name: "Лопата")]
        let vm = ShoppingViewModel(storage: storage)

        await vm.loadAsync()

        XCTAssertEqual(vm.items.count, 1)
        if case .content = vm.viewState {} else {
            XCTFail("Expected .content state")
        }
    }

    private func makeItem(name: String, quantity: String = "", price: Double? = nil, store: String = "") -> ShoppingItem {
        ShoppingItem(name: name, quantity: quantity, price: price, store: store)
    }
}
