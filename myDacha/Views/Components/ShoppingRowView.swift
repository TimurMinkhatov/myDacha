import SwiftUI

struct ShoppingRowView: View {
    let item: ShoppingItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: item.isPurchased ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundStyle(item.isPurchased ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body)
                    .strikethrough(item.isPurchased)
                    .foregroundStyle(item.isPurchased ? .secondary : .primary)

                HStack(spacing: 8) {
                    if !item.quantity.isEmpty {
                        Text(item.quantity)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if !item.store.isEmpty {
                        Text("В \(item.store)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            if let price = item.price {
                Text("\(Int(price)) ₽")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(item.isPurchased ? .secondary : .primary)
            }
        }
        .padding(.vertical, 4)
    }
}
