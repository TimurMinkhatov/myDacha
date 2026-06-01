import Foundation
import SwiftData

@Model
final class Planting {
    var id: UUID
    var name: String
    var zone: String
    var plantedDate: Date
    var harvestDate: Date?
    var notes: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        zone: String,
        plantedDate: Date,
        harvestDate: Date? = nil,
        notes: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.zone = zone
        self.plantedDate = plantedDate
        self.harvestDate = harvestDate
        self.notes = notes
        self.createdAt = createdAt
    }
}
