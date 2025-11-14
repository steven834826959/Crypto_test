//
//  UsdPriceUseCaseTests.swift
//  CDC_InterviewTests
//
//  Created by Steven on 2025/11/13.
//

import XCTest
import RxSwift
@testable import CDC_Interview

final class USDPriceUseCaseTests: XCTestCase {
    private enum USDPriceError: Error {
        case networkError
    }

    func testFetchItemsSuccess() async throws {
        let expected = [
            USDPrice.Price(
                id: 42,
                name: "ETH",
                usd: Decimal(3200),
                tags: [.withdrawal]
            )
        ]
        let useCase = StubUSDPriceUseCase(stubbedObservable: .just(expected))

        let result = try await useCase.fetchItemsAsync()

        XCTAssertEqual(result.first?.usd, 3200)
    }

    func testFetchItemsAsyncPropagatesError() async {
        let useCase = StubUSDPriceUseCase(stubbedObservable: .error(USDPriceError.networkError))

        do {
            _ = try await useCase.fetchItemsAsync()
            XCTFail("Expected error")
        } catch let error as USDPriceError {
            XCTAssertEqual(error, .networkError)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // Mock USD price use case
    private final class StubUSDPriceUseCase: USDPriceUseCase {
        private let stubbedObservable: Observable<[USDPrice.Price]>

        init(stubbedObservable: Observable<[USDPrice.Price]>) {
            self.stubbedObservable = stubbedObservable
            super.init()
        }

        override func fetchItems() -> Observable<[USDPrice.Price]> {
            stubbedObservable
        }
    }
}
