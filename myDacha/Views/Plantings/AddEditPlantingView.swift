import SwiftUI

struct AddEditPlantingView: View {
    @Environment(PlantingsViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    var planting: Planting?

    @State private var name: String = ""
    @State private var zone: String = ""
    @State private var plantedDate: Date = Date()
    @State private var hasHarvestDate: Bool = false
    @State private var harvestDate: Date = Date()
    @State private var notes: String = ""

    private var isEditing: Bool { planting != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Культура") {
                    TextField("Название (напр. Томаты Черри)", text: $name)
                    TextField("Зона (напр. Теплица)", text: $zone)
                }

                Section("Даты") {
                    DatePicker("Дата посадки", selection: $plantedDate, displayedComponents: .date)
                    Toggle("Ожидаемый урожай", isOn: $hasHarvestDate)
                    if hasHarvestDate {
                        DatePicker("Дата урожая", selection: $harvestDate, displayedComponents: .date)
                    }
                }

                Section("Заметки") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle(isEditing ? "Редактировать" : "Новая посадка")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty ||
                              zone.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let p = planting {
                    name = p.name
                    zone = p.zone
                    plantedDate = p.plantedDate
                    hasHarvestDate = p.harvestDate != nil
                    harvestDate = p.harvestDate ?? Date()
                    notes = p.notes
                }
            }
        }
    }

    private func save() {
        let harvest = hasHarvestDate ? harvestDate : nil
        Task {
            if let p = planting {
                await viewModel.update(p, name: name, zone: zone, plantedDate: plantedDate, harvestDate: harvest, notes: notes)
            } else {
                await viewModel.add(name: name, zone: zone, plantedDate: plantedDate, harvestDate: harvest, notes: notes)
            }
            dismiss()
        }
    }
}
