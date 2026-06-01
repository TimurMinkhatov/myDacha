import XCTest
@testable import myDacha

@MainActor
final class TasksViewModelTests: XCTestCase {

    func testLoadTasksSuccess() async {
        let storage = MockTasksStorage()
        storage.tasks = [makeTask(title: "Полить")]
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()

        XCTAssertEqual(vm.tasks.count, 1)
        if case .content = vm.viewState {} else {
            XCTFail("Expected .content state")
        }
    }

    func testLoadTasksEmpty() async {
        let storage = MockTasksStorage()
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()

        XCTAssertTrue(vm.tasks.isEmpty)
        if case .empty = vm.viewState {} else {
            XCTFail("Expected .empty state")
        }
    }

    func testLoadTasksError() async {
        let storage = MockTasksStorage()
        storage.shouldThrow = true
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()

        if case .error = vm.viewState {} else {
            XCTFail("Expected .error state")
        }
    }

    func testAddTask() async {
        let storage = MockTasksStorage()
        let vm = TasksViewModel(storage: storage)

        await vm.add(title: "Прополоть", description: "", date: Date(), season: .summer)

        XCTAssertEqual(vm.tasks.count, 1)
        XCTAssertEqual(vm.tasks.first?.title, "Прополоть")
    }

    func testToggleTaskCompletion() async {
        let storage = MockTasksStorage()
        let task = makeTask(title: "Полить")
        storage.tasks = [task]
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()

        XCTAssertFalse(vm.tasks.first!.isCompleted)
        await vm.toggleCompletion(task)
        XCTAssertTrue(vm.tasks.first!.isCompleted)
    }

    func testFilterTasksBySeason() async {
        let storage = MockTasksStorage()
        storage.tasks = [
            makeTask(title: "Весенняя", season: .spring),
            makeTask(title: "Летняя", season: .summer),
            makeTask(title: "Ещё весенняя", season: .spring)
        ]
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()

        vm.selectedSeason = .spring
        XCTAssertEqual(vm.filteredTasks.count, 2)

        vm.selectedSeason = .summer
        XCTAssertEqual(vm.filteredTasks.count, 1)

        vm.selectedSeason = nil
        XCTAssertEqual(vm.filteredTasks.count, 3)
    }

    func testDeleteTask() async {
        let storage = MockTasksStorage()
        let task = makeTask(title: "Удалить меня")
        storage.tasks = [task]
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()
        await vm.delete(task)

        XCTAssertTrue(vm.tasks.isEmpty)
        if case .empty = vm.viewState {} else {
            XCTFail("Expected .empty after delete")
        }
    }

    func testUpdateTask() async {
        let storage = MockTasksStorage()
        let task = makeTask(title: "Старое название")
        storage.tasks = [task]
        let vm = TasksViewModel(storage: storage)

        await vm.loadAsync()
        await vm.update(task, title: "Новое название", description: "Описание", date: Date(), season: .autumn)

        XCTAssertEqual(vm.tasks.first?.title, "Новое название")
        XCTAssertEqual(vm.tasks.first?.seasonEnum, .autumn)
    }

    func testTasksSortedByDateAfterAdd() async {
        let storage = MockTasksStorage()
        let vm = TasksViewModel(storage: storage)

        let earlier = Date(timeIntervalSinceNow: -86400)
        let later = Date(timeIntervalSinceNow: 86400)

        await vm.add(title: "Поздняя", description: "", date: later, season: .summer)
        await vm.add(title: "Ранняя", description: "", date: earlier, season: .summer)

        XCTAssertEqual(vm.tasks.first?.title, "Ранняя")
        XCTAssertEqual(vm.tasks.last?.title, "Поздняя")
    }

    private func makeTask(title: String, season: Season = .spring) -> DachaTask {
        DachaTask(title: title, date: Date(), season: season)
    }
}
