import Foundation
import Observation

@Observable
@MainActor
final class TasksViewModel {
    private let storage: TasksStorage

    var tasks: [DachaTask] = []
    var selectedSeason: Season?
    var viewState: ViewState = .loading
    var version: Int = 0

    private var loadTask: Task<Void, Never>?

    init(storage: TasksStorage) {
        self.storage = storage
    }

    var filteredTasks: [DachaTask] {
        guard let season = selectedSeason else { return tasks }
        return tasks.filter { $0.seasonEnum == season }
    }

    func load() {
        loadTask?.cancel()
        loadTask = Task { await loadAsync() }
    }

    func loadAsync() async {
        viewState = .loading
        do {
            tasks = try await storage.fetchAll()
            viewState = tasks.isEmpty ? .empty : .content
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func add(title: String, description: String, date: Date, season: Season) async {
        let task = DachaTask(title: title, taskDescription: description, date: date, season: season)
        do {
            try await storage.add(task)
            tasks.append(task)
            tasks.sort { $0.date < $1.date }
            viewState = .content
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func update(_ task: DachaTask, title: String, description: String, date: Date, season: Season) async {
        task.title = title
        task.taskDescription = description
        task.date = date
        task.seasonEnum = season
        do {
            try await storage.update(task)
            version += 1
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func toggleCompletion(_ task: DachaTask) async {
        task.isCompleted.toggle()
        do {
            try await storage.update(task)
            version += 1
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func delete(_ task: DachaTask) async {
        do {
            try await storage.delete(task)
            tasks.removeAll { $0.id == task.id }
            if tasks.isEmpty { viewState = .empty }
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func cancelLoad() {
        loadTask?.cancel()
    }
}
