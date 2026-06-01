import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var plantingsVM: PlantingsViewModel?
    @State private var tasksVM: TasksViewModel?
    @State private var shoppingVM: ShoppingViewModel?

    var body: some View {
        if let plantingsVM, let tasksVM, let shoppingVM {
            TabView {
                PlantingsListView()
                    .tabItem { Label("Посадки", systemImage: "leaf.fill") }
                    .environment(plantingsVM)

                TasksView()
                    .tabItem { Label("Задачи", systemImage: "checkmark.circle.fill") }
                    .environment(tasksVM)

                ShoppingListView()
                    .tabItem { Label("Покупки", systemImage: "cart.fill") }
                    .environment(shoppingVM)
            }
            .tint(.green)
        } else {
            ProgressView()
                .onAppear { setupViewModels() }
        }
    }

    private func setupViewModels() {
        let tipsService = TipsServiceImpl()
        plantingsVM = PlantingsViewModel(
            storage: PlantingsStorageImpl(modelContext: modelContext),
            tipsService: tipsService
        )
        tasksVM = TasksViewModel(storage: TasksStorageImpl(modelContext: modelContext))
        shoppingVM = ShoppingViewModel(storage: ShoppingStorageImpl(modelContext: modelContext))
    }
}
