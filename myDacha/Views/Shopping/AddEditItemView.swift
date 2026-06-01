import SwiftUI

struct AddEditItemView: View {
    @Environment(ShoppingViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss

    var item: ShoppingItem?
    var isPresentedAsSheet: Bool = false

    @State private var name: String = ""
    @State private var quantity: String = ""
    @State private var priceText: String = ""
    @State private var store: String = ""

    private var isEditing: Bool { item != nil }

    private var parsedPrice: Double? {
        Double(priceText.replacingOccurrences(of: ",", with: "."))
    }

    var body: some View {
        Form {
            Section("Товар") {
                TextField("Название (напр. Торф)", text: $name)
                TextField("Количество (напр. 2 мешка)", text: $quantity)
            }

            Section("Стоимость и магазин") {
                HStack {
                    TextField("Цена", text: $priceText)
                        .keyboardType(.decimalPad)
                    Text("₽")
                        .foregroundStyle(.secondary)
                }
                TextField("Магазин (напр. Леруа Мерлен)", text: $store)
            }
        }
        .navigationTitle(isEditing ? "Редактировать" : "Новый товар")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if isPresentedAsSheet {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Сохранить") { save() }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .onAppear {
            if let i = item {
                name = i.name
                quantity = i.quantity
                priceText = i.price.map { String(Int($0)) } ?? ""
                store = i.store
            }
        }
    }

    private func save() {
        Task {
            if let i = item {
                await viewModel.update(i, name: name, quantity: quantity, price: parsedPrice, store: store)
            } else {
                await viewModel.add(name: name, quantity: quantity, price: parsedPrice, store: store)
            }
            dismiss()
        }
    }
}
