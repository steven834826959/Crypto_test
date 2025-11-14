//
//  ListViewModelTests.swift
//  CDC_InterviewTests
//
//  Created by Steven on 2025/11/13.
//

import XCTest
import RxSwift
@testable import CDC_Interview

@MainActor
final class ListViewModelTests: XCTestCase {
    private enum NetworkError: Error {
        case networkError
    }

    private var usdMock: USDPriceMock!
    private var allMock: AllPriceMock!
    private var featureFlagProvider: FeatureFlagProvider!

    override func setUp() {
        super.setUp()
        usdMock = USDPriceMock()
        allMock = AllPriceMock()
        featureFlagProvider = FeatureFlagProvider()
    }

    override func tearDown() {
        // clean all
        featureFlagProvider = nil
        usdMock = nil
        allMock = nil
        super.tearDown()
    }

    func testFetchUSDItems() async throws {
        let usdPrices = [
            USDPrice.Price(id: 1, name: "BTC", usd: Decimal(68000), tags: [.deposit]),
            USDPrice.Price(id: 2, name: "ETH", usd: Decimal(3200), tags: [.withdrawal])
        ]
        usdMock.stubbedResult = .success(usdPrices)
        featureFlagProvider.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: usdMock,
            allPriceUseCase: allMock,
            featureFlagProvider: featureFlagProvider
        )

        await viewModel.fetchItems()

        guard case .loaded(let models) = viewModel.viewStatus else {
            return XCTFail("Expected error status,\(viewModel.viewStatus)")
        }

        XCTAssertEqual(models.count, usdPrices.count)
        XCTAssertTrue(models.allSatisfy { $0.eur == nil })
    }

    func testFetchALLPriceItems() async throws {
        let allPrices = [
            AllPrice.Price(
                id: 10,
                name: "BTC",
                price: .init(usd: Decimal(68000), eur: Decimal(62000)),
                tags: [.deposit]
            )
        ]
        allMock.stubbedResult = .success(allPrices)
        featureFlagProvider.update(flag: .supportEUR, newValue: true)

        let viewModel = ListViewModel(
            usdUseCase: usdMock,
            allPriceUseCase: allMock,
            featureFlagProvider: featureFlagProvider
        )

        await viewModel.fetchItems()

        guard case .loaded(let models) = viewModel.viewStatus else {
            return XCTFail("Expected error status,\(viewModel.viewStatus)")
        }

        XCTAssertEqual(models.count, allPrices.count)
        XCTAssertEqual(models.first?.eur, allPrices.first?.price.eur)
    }

    func testFetchItemsPropagatesError() async {
        usdMock.stubbedResult = .failure(NetworkError.networkError)
        featureFlagProvider.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: usdMock,
            allPriceUseCase: allMock,
            featureFlagProvider: featureFlagProvider
        )

        await viewModel.fetchItems()

        guard case .error(let message) = viewModel.viewStatus else {
            return XCTFail("Expected error status,\(viewModel.viewStatus)")
        }
        print(message)

        XCTAssertTrue(message.contains("network error"))
    }

    func testSearchFilterItems() async throws {
        let usdPrices = [
            USDPrice.Price(id: 1, name: "BTC", usd: Decimal(68000), tags: [.deposit]),
            USDPrice.Price(id: 2, name: "ETH", usd: Decimal(3200), tags: [.withdrawal])
        ]
        usdMock.stubbedResult = .success(usdPrices)
        featureFlagProvider.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: usdMock,
            allPriceUseCase: allMock,
            featureFlagProvider: featureFlagProvider
        )

        await viewModel.fetchItems()

        viewModel.searchText = "eth"

        guard case .loaded(let models) = viewModel.viewStatus else {
            return XCTFail("Expected error status after search, \(viewModel.viewStatus)")
        }

        XCTAssertEqual(models.count, 1)
        XCTAssertEqual(models.first?.name.lowercased(), "eth")
    }

    // MARK: Mock USD price use case
    private final class USDPriceMock: USDPriceUseCase {
        var stubbedResult: Result<[USDPrice.Price], Error> = .success([])

        override func fetchItemsAsync() async throws -> [USDPrice.Price] {
            try stubbedResult.get()
        }
    }

    // MARK: Mock ALL price use case
    private final class AllPriceMock: AllPriceUseCase {
        var stubbedResult: Result<[AllPrice.Price], Error> = .success([])

        override func fetchItemsAsync() async throws -> [AllPrice.Price] {
            try stubbedResult.get()
        }
    }
}
