import Foundation
@testable import myDacha

final class MockTipsService: TipsService {
    var result: Result<[SeasonTip], Error>

    init(result: Result<[SeasonTip], Error> = .success(MockTipsService.mockTips)) {
        self.result = result
    }

    func fetchTips() async throws -> [SeasonTip] {
        switch result {
        case .success(let tips):
            return tips
        case .failure(let error):
            throw error
        }
    }

    static let mockTips: [SeasonTip] = [
        SeasonTip(month: 1, title: "Январь", body: "Время планировать сезон."),
        SeasonTip(month: 5, title: "Май", body: "Посев огурцов и кабачков."),
        SeasonTip(month: 6, title: "Июнь", body: "Регулярный полив."),
        SeasonTip(month: 9, title: "Сентябрь", body: "Уборка корнеплодов.")
    ]
}
