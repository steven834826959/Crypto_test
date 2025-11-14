import XCTest
import RxSwift
@testable import CDC_Interview

final class UseCaseAsyncBridgeSpec: XCTestCase {
    private enum SpecError: Error, Equatable {
        case sample
    }

    func testAllPriceUseCaseAsyncDeliversFirstValue() async throws {
        let expected = [
            AllPrice.Price(
                id: 1,
                name: "BTC",
                price: .init(usd: Decimal(68000), eur: Decimal(62000)),
                tags: [.deposit]
            )
        ]
        let sut = StubAllPriceUseCase(stub: .just(expected))

        let result = try await sut.fetchItemsAsync()

        XCTAssertEqual(result, expected)
    }

    func testAllPriceUseCaseAsyncPropagatesError() async {
        let sut = StubAllPriceUseCase(stub: .error(SpecError.sample))

        do {
            _ = try await sut.fetchItemsAsync()
            XCTFail("Expected error")
        } catch let error as SpecError {
            XCTAssertEqual(error, .sample)
        } catch {
            XCTFail("Unexpected error \(error)")
        }
    }

    func testUSDPriceUseCaseAsyncDeliversFirstValue() async throws {
        let expected = [
            USDPrice.Price(id: 42, name: "ETH", usd: Decimal(3200), tags: [.withdrawal])
        ]
        let sut = StubUSDPriceUseCase(stub: .just(expected))

        let result = try await sut.fetchItemsAsync()

        XCTAssertEqual(result, expected)
    }

    private final class StubAllPriceUseCase: AllPriceUseCase {
        private let stub: Observable<[AllPrice.Price]>

        init(stub: Observable<[AllPrice.Price]>) {
            self.stub = stub
            super.init()
        }

        override func fetchItems() -> Observable<[AllPrice.Price]> {
            stub
        }
    }

    private final class StubUSDPriceUseCase: USDPriceUseCase {
        private let stub: Observable<[USDPrice.Price]>

        init(stub: Observable<[USDPrice.Price]>) {
            self.stub = stub
            super.init()
        }

        override func fetchItems() -> Observable<[USDPrice.Price]> {
            stub
        }
    }
}

@MainActor
final class ListViewModelInjectionSpec: XCTestCase {
    private enum SpecError: Error {
        case sample
    }

    private var usdUseCase: USDMock!
    private var allPriceUseCase: AllMock!
    private var featureFlagProvider: FeatureFlagProvider!

    override func setUp() {
        super.setUp()
        usdUseCase = USDMock()
        allPriceUseCase = AllMock()
        featureFlagProvider = FeatureFlagProvider()
    }

    override func tearDown() {
        featureFlagProvider = nil
        usdUseCase = nil
        allPriceUseCase = nil
        super.tearDown()
    }

    func testFetchUSDPriceSuccess() async throws {
        let usdPrices = [
            USDPrice.Price(id: 1, name: "BTC", usd: Decimal(79000), tags: [.deposit]),
            USDPrice.Price(id: 2, name: "ETH", usd: Decimal(5000), tags: [.withdrawal])
        ]
        usdUseCase.fetchItemsAsyncResult = .success(usdPrices)
        featureFlagProvider.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: usdUseCase,
            allPriceUseCase: allPriceUseCase,
            featureFlagProvider: featureFlagProvider
        )
        await viewModel.fetchItems()

        guard case .loaded(let models) = viewModel.viewStatus else {
            return XCTFail("Unexpected status \(viewModel.viewStatus)")
        }

        XCTAssertEqual(models.count, usdPrices.count)
        XCTAssertTrue(models.allSatisfy { $0.eur == nil })
    }

    func testFetchItemsPropagatesErrors() async {
        usdUseCase.fetchItemsAsyncResult = .failure(SpecError.sample)
        featureFlagProvider.update(flag: .supportEUR, newValue: false)

        let viewModel = ListViewModel(
            usdUseCase: usdUseCase,
            allPriceUseCase: allPriceUseCase,
            featureFlagProvider: featureFlagProvider
        )
        await viewModel.fetchItems()

        guard case .error(let message) = viewModel.viewStatus else {
            return XCTFail("Unexpected status \(viewModel.viewStatus)")
        }

        XCTAssertFalse(message.isEmpty)
    }

    private final class USDMock: USDPriceUseCase {
        var fetchItemsAsyncResult: Result<[USDPrice.Price], Error> = .success([])

        override func fetchItemsAsync() async throws -> [USDPrice.Price] {
            return try fetchItemsAsyncResult.get()
        }
    }

    private final class AllMock: AllPriceUseCase {
        var fetchItemsAsyncResult: Result<[AllPrice.Price], Error> = .success([])

        override func fetchItemsAsync() async throws -> [AllPrice.Price] {
            return try fetchItemsAsyncResult.get()
        }
    }
}

