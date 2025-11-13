import SwiftUI
import RxSwift
import Combine

struct CryptoListView: View {
    @StateObject private var viewModel = ListViewModel()

    var body: some View {
        VStack {
            TextField("Search for a token", text: $viewModel.searchText)
                .padding(8)
            List(viewModel.filteredItems) { priceItem in
                NavigationLink(
                    destination: CryptoDetailView(priceItem: priceItem)
                ) {
                    ItemView(priceItem: priceItem)
                }
            }
        }
        .task {
            await viewModel.fetchItems()
        }
        .onChange(of: viewModel.featureFlagChanged) { _ in
            Task {
                await viewModel.fetchItems()
            }
        }
        .navigationTitle("Price List")
    }
}

struct ItemView: View {
    private let formatter = CryptoFormatter.shared
    let priceItem: CryptoPriceModel

    var body: some View {
        VStack(alignment: .leading) {
            Text(priceItem.name)
                .font(.headline)
            VStack(alignment: .leading) {
                Text("USD: \(formatter.format(value: priceItem.usd))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                // if feature flag is on, show EUR value
                if let eur = priceItem.eur {
                    Text("EUR: \(formatter.format(value: eur))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

@MainActor
class ListViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            // filter items
            filterDatas()
        }
    }
    
    @Published var filteredItems: [CryptoPriceModel] = []
    @Published var displayItems: [CryptoPriceModel] = [] {
        didSet {
            // when displayItems set, trans to filterItems
            filterDatas()
        }
    }
    // set a tag to monitor flag changed
    @Published var featureFlagChanged: Bool = false
    
    private let dependency: Dependency = .shared
    private let usdUseCase: USDPriceUseCase = .shared
    private let allPriceUseCase: AllPriceUseCase = .shared
    private let featureFlagProvider: FeatureFlagProvider
    private var disposeBag = DisposeBag()

    init() {
        self.featureFlagProvider = dependency.resolve(FeatureFlagProvider.self)!
        
        // observed on feature flag changed
        featureFlagProvider.observeFlagValue(flag: .supportEUR)
            .skip(1) // Skip initial value
            .observe(on: MainScheduler.instance) // keep this in main thread
            .subscribe(onNext: { [weak self] _ in
                // toggle flag
                self?.featureFlagChanged.toggle()
            })
            .disposed(by: disposeBag) // easy to cancel task
    }

    func fetchItems() async {
        let featureFlag: Bool = Dependency.shared.resolve(FeatureFlagProvider.self)!.getValue(flag: .supportEUR)
        
        // judge is support EUR
        if !featureFlag {
            let items = try? await usdUseCase.fetchItemsAsync()
            // transform to unified model
            displayItems = items?.map { CryptoPriceModel(from: $0) } ?? []
        } else {
            let items = try? await allPriceUseCase.fetchItemsAsync()
            displayItems = items?.map { CryptoPriceModel(from: $0) } ?? []
        }
    }
    
    // MARK: filter datas
    private func filterDatas() {
        if searchText.isEmpty {
            filteredItems = displayItems
        } else {
            // filter all searched datas, use lowercase string
            let searchLowerString = searchText.lowercased()
            filteredItems = displayItems.filter { item in
                item.name.lowercased().contains(searchLowerString)
            }
        }
    }
}

#Preview {
    CryptoListView()
}
