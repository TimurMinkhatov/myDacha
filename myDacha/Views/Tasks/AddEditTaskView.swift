import SwiftUI

struct AddEditTaskView: View {
    @Environment(TasksViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    var task: DachaTask?
    var initialDate: Date = Date()

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var date: Date = Date()
    @State private var season: Season = .spring

    private var isEditing: Bool { task != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Задача") {
                    TextField("Название", text: $title)
                    TextField("Описание (необязательно)", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Дата и сезон") {
                    DatePicker("Дата", selection: $date, displayedComponents: .date)
                    Picker("Сезон", selection: $season) {
                        ForEach(Season.allCases, id: \.self) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Редактировать" : "Новая задача")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let t = task {
                    title = t.title
                    description = t.taskDescription
                    date = t.date
                    season = t.seasonEnum
                } else {
                    date = initialDate
                    season = currentSeason()
                }
            }
        }
    }

    private func save() {
        Task {
            if let t = task {
                await viewModel.update(t, title: title, description: description, date: date, season: season)
            } else {
                await viewModel.add(title: title, description: description, date: date, season: season)
            }
            dismiss()
        }
    }

    private func currentSeason() -> Season {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .autumn
        default: return .winter
        }
    }
}
