import XCTest
@testable import myDacha

@MainActor
final class PlantingsViewModelTests: XCTestCase {

    func testLoadPlantingsSuccess() async {
        let storage = MockPlantingsStorage()
        storage.plantings = [makePlanting(name: "Томаты")]
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadAsync()

        XCTAssertEqual(vm.plantings.count, 1)
        if case .content = vm.viewState {} else {
            XCTFail("Expected .content state")
        }
    }

    func testLoadPlantingsEmpty() async {
        let storage = MockPlantingsStorage()
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadAsync()

        XCTAssertTrue(vm.plantings.isEmpty)
        if case .empty = vm.viewState {} else {
            XCTFail("Expected .empty state")
        }
    }

    func testLoadTipsError() async {
        let storage = MockPlantingsStorage()
        let tipsService = MockTipsService(result: .failure(NetworkError.badURL))
        let vm = PlantingsViewModel(storage: storage, tipsService: tipsService)

        await vm.loadTip()

        XCTAssertNil(vm.currentTip)
        XCTAssertNotNil(vm.tipError)
    }

    func testLoadTipsSuccess() async {
        let storage = MockPlantingsStorage()
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadTip()

        XCTAssertNotNil(vm.currentTip)
        XCTAssertNil(vm.tipError)
    }

    func testAddPlanting() async {
        let storage = MockPlantingsStorage()
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.add(name: "Огурцы", zone: "Грядка 1", plantedDate: Date(), harvestDate: nil, notes: "")

        XCTAssertEqual(vm.plantings.count, 1)
        XCTAssertEqual(vm.plantings.first?.name, "Огурцы")
    }

    func testDeletePlanting() async {
        let storage = MockPlantingsStorage()
        let planting = makePlanting(name: "Перец")
        storage.plantings = [planting]
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadAsync()
        await vm.delete(planting)

        XCTAssertTrue(vm.plantings.isEmpty)
    }

    func testFilterPlantingsByZone() async {
        let storage = MockPlantingsStorage()
        storage.plantings = [
            makePlanting(name: "Томаты", zone: "Теплица"),
            makePlanting(name: "Огурцы", zone: "Грядка 1"),
            makePlanting(name: "Перец", zone: "Теплица")
        ]
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadAsync()

        vm.selectedZone = "Теплица"
        XCTAssertEqual(vm.filteredPlantings.count, 2)

        vm.selectedZone = "Грядка 1"
        XCTAssertEqual(vm.filteredPlantings.count, 1)

        vm.selectedZone = ""
        XCTAssertEqual(vm.filteredPlantings.count, 3)
    }

    func testLoadError() async {
        let storage = MockPlantingsStorage()
        storage.shouldThrow = true
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadAsync()

        if case .error = vm.viewState {} else {
            XCTFail("Expected .error state")
        }
    }

    func testUpdatePlanting() async {
        let storage = MockPlantingsStorage()
        let planting = makePlanting(name: "Томаты")
        storage.plantings = [planting]
        let vm = PlantingsViewModel(storage: storage, tipsService: MockTipsService())

        await vm.loadAsync()
        await vm.update(planting, name: "Черри", zone: "Теплица", plantedDate: Date(), harvestDate: nil, notes: "Обновлено")

        XCTAssertEqual(vm.plantings.first?.name, "Черри")
        XCTAssertEqual(vm.plantings.first?.notes, "Обновлено")
    }

    private func makePlanting(name: String, zone: String = "Теплица") -> Planting {
        Planting(name: name, zone: zone, plantedDate: Date())
    }
}
