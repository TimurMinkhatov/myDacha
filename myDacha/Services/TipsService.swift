import Foundation

enum NetworkError: Error, LocalizedError {
    case badURL
    case badStatusCode(Int)
    case decodingFailed(Error)
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .badURL:
            return "Неверный URL"
        case .badStatusCode(let code):
            return "Ошибка сервера: \(code)"
        case .decodingFailed:
            return "Ошибка чтения данных"
        case .unknown(let error):
            return error.localizedDescription
        }
    }
}

protocol TipsService {
    func fetchTips() async throws -> [SeasonTip]
}

final class TipsServiceImpl: TipsService {
    func fetchTips() async throws -> [SeasonTip] {
        guard let url = Bundle.main.url(forResource: "tips", withExtension: "json") else {
            throw NetworkError.badURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        if let httpResponse = response as? HTTPURLResponse {
            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.badStatusCode(httpResponse.statusCode)
            }
        }

        do {
            return try JSONDecoder().decode([SeasonTip].self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
}
