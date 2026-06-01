import SwiftUI

struct PlantingDetailView: View {
    @Environment(PlantingsViewModel.self) private var viewModel
    let planting: Planting
    @State private var showEditSheet = false

    var body: some View {
        List {
            Section("Основное") {
                DetailRow(label: "Культура", value: planting.name, icon: "leaf")
                DetailRow(label: "Зона", value: planting.zone, icon: "mappin")
            }

            Section("Даты") {
                DetailRow(
                    label: "Посадка",
                    value: planting.plantedDate.formatted(date: .long, time: .omitted),
                    icon: "calendar"
                )
                if let harvest = planting.harvestDate {
                    DetailRow(
                        label: "Урожай",
                        value: harvest.formatted(date: .long, time: .omitted),
                        icon: "basket"
                    )
                }
            }

            if !planting.notes.isEmpty {
                Section("Заметки") {
                    Text(planting.notes)
                        .font(.body)
                }
            }

            Section("Добавлено") {
                DetailRow(
                    label: "Дата записи",
                    value: planting.createdAt.formatted(date: .abbreviated, time: .shortened),
                    icon: "clock"
                )
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(planting.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Изменить") {
                    showEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            AddEditPlantingView(planting: planting)
                .environment(viewModel)
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .foregroundStyle(.primary)
                .multilineTextAlignment(.trailing)
        }
    }
}
