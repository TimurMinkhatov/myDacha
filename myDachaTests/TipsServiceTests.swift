import XCTest
@testable import myDacha

final class TipsServiceTests: XCTestCase {

    func testFetchTipsSuccess() async throws {
        let service = MockTipsService()

        let tips = try await service.fetchTips()

        XCTAssertFalse(tips.isEmpty)
    }

    func testFetchTipsError() async {
        let service = MockTipsService(result: .failure(NetworkError.badURL))

        do {
            _ = try await service.fetchTips()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }

    func testFetchTipsFromBundle() async throws {
        let service = TipsServiceImpl()

        let tips = try await service.fetchTips()

        XCTAssertEqual(tips.count, 12)
        XCTAssertTrue(tips.allSatisfy { $0.month >= 1 && $0.month <= 12 })
    }

    func testTipsHaveAllMonths() async throws {
        let service = TipsServiceImpl()

        let tips = try await service.fetchTips()
        let months = Set(tips.map { $0.month })

        XCTAssertEqual(months, Set(1...12))
    }

    func testNetworkErrorDescription() {
        XCTAssertNotNil(NetworkError.badURL.errorDescription)
        XCTAssertNotNil(NetworkError.badStatusCode(404).errorDescription)
        XCTAssertTrue(NetworkError.badStatusCode(500).errorDescription?.contains("500") ?? false)
    }
}
