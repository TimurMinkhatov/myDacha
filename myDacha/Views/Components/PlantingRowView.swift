import SwiftUI

struct PlantingRowView: View {
    let planting: Planting

    private var daysUntilHarvest: Int? {
        guard let harvest = planting.harvestDate else { return nil }
        let days = Calendar.current.dateComponents([.day], from: Date(), to: harvest).day ?? 0
        return days
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(planting.name)
                    .font(.headline)
                Spacer()
                Text(planting.zone)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.green.opacity(0.15))
                    .foregroundStyle(.green)
                    .clipShape(Capsule())
            }

            HStack(spacing: 4) {
                Image(systemName: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("Посадка: \(planting.plantedDate.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let days = daysUntilHarvest {
                HStack(spacing: 4) {
                    Image(systemName: days >= 0 ? "clock" : "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(days >= 0 ? .orange : .green)
                    Text(days >= 0 ? "До урожая: \(days) дн." : "Урожай собран")
                        .font(.caption)
                        .foregroundStyle(days >= 0 ? .orange : .green)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
