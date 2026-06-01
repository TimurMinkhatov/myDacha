import Foundation
import Observation

@Observable
@MainActor
final class PlantingsViewModel {
    private let storage: PlantingsStorage
    private let tipsService: TipsService

    var plantings: [Planting] = []
    var selectedZone: String = ""
    var viewState: ViewState = .loading
    var currentTip: SeasonTip?
    var tipError: String?

    private var loadTask: Task<Void, Never>?

    init(storage: PlantingsStorage, tipsService: TipsService) {
        self.storage = storage
        self.tipsService = tipsService
    }

    var zones: [String] {
        let all = plantings.map { $0.zone }
        return Array(Set(all)).sorted()
    }

    var filteredPlantings: [Planting] {
        guard !selectedZone.isEmpty else { return plantings }
        return plantings.filter { $0.zone == selectedZone }
    }

    func load() {
        loadTask?.cancel()
        loadTask = Task {
            await loadAsync()
        }
        Task { await loadTip() }
    }

    func loadAsync() async {
        viewState = .loading
        do {
            plantings = try await storage.fetchAll()
            viewState = plantings.isEmpty ? .empty : .content
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func loadTip() async {
        let month = Calendar.current.component(.month, from: Date())
        do {
            let tips = try await tipsService.fetchTips()
            currentTip = tips.first(where: { $0.month == month }) ?? tips.first
            tipError = nil
        } catch {
            tipError = error.localizedDescription
        }
    }

    func add(name: String, zone: String, plantedDate: Date, harvestDate: Date?, notes: String) async {
        let planting = Planting(
            name: name,
            zone: zone,
            plantedDate: plantedDate,
            harvestDate: harvestDate,
            notes: notes
        )
        do {
            try await storage.add(planting)
            plantings.insert(planting, at: 0)
            viewState = .content
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func update(_ planting: Planting, name: String, zone: String, plantedDate: Date, harvestDate: Date?, notes: String) async {
        planting.name = name
        planting.zone = zone
        planting.plantedDate = plantedDate
        planting.harvestDate = harvestDate
        planting.notes = notes
        do {
            try await storage.update(planting)
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func delete(_ planting: Planting) async {
        do {
            try await storage.delete(planting)
            plantings.removeAll { $0.id == planting.id }
            if plantings.isEmpty { viewState = .empty }
        } catch {
            viewState = .error(error.localizedDescription)
        }
    }

    func cancelLoad() {
        loadTask?.cancel()
    }
}
