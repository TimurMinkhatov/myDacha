import SwiftUI
import SwiftData

@main
struct DachaApp: App {
    let container: ModelContainer

    init() {
        do {
            container = try ModelContainer(for: Planting.self, DachaTask.self, ShoppingItem.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(container)
        }
    }
}
