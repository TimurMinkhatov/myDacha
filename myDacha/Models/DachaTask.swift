import Foundation
import SwiftData

enum Season: String, Codable, CaseIterable {
    case spring = "Весна"
    case summer = "Лето"
    case autumn = "Осень"
    case winter = "Зима"
}

@Model
final class DachaTask {
    var id: UUID
    var title: String
    var taskDescription: String
    var date: Date
    var season: String
    var isCompleted: Bool
    var createdAt: Date

    var seasonEnum: Season {
        get { Season(rawValue: season) ?? .spring }
        set { season = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        title: String,
        taskDescription: String = "",
        date: Date,
        season: Season,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.taskDescription = taskDescription
        self.date = date
        self.season = season.rawValue
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}
