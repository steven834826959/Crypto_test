//
//  AllPriceUseCaseTests.swift
//  CDC_InterviewTests
//
//  Created by Steven on 2025/11/13.
//

import XCTest
import RxSwift
@testable import CDC_Interview

final class AllPriceUseCaseTests: XCTestCase {
    private enum AllPriceError: Error {
        case networkError
    }

    func testFetchItemsAsyncSuccess() async throws {
        let expected = [
            AllPrice.Price(
                id: 1,
                name: "BTC",
                price: .init(usd: Decimal(68000), eur: Decimal(62000)),
                tags: [.deposit]
            )
        ]
        let useCase = StubAllPriceUseCase(stubbedObservable: .just(expected))

        let result = try await useCase.fetchItemsAsync()

        XCTAssertEqual(result.first!.price.usd, 68000)
        XCTAssertEqual(result.first!.price.eur, 62000)
    }

    func testFetchItemsAsyncFailed() async {
        let useCase = StubAllPriceUseCase(stubbedObservable: .error(AllPriceError.networkError))

        do {
            _ = try await useCase.fetchItemsAsync()
            XCTFail("Expected error")
        } catch let error as AllPriceError {
            XCTAssertEqual(error, .networkError)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // Mock All price use case
    private final class StubAllPriceUseCase: AllPriceUseCase {
        private let stubbedObservable: Observable<[AllPrice.Price]>

        init(stubbedObservable: Observable<[AllPrice.Price]>) {
            self.stubbedObservable = stubbedObservable
            super.init()
        }

        override func fetchItems() -> Observable<[AllPrice.Price]> {
            stubbedObservable
        }
    }
}

// MARK: test fetchItems
extension AllPriceUseCaseTests {}
