import SwiftUI
import Combine

struct CryptoListView: View {
    @StateObject private var viewModel = ListViewModel()

    var body: some View {
        NavigationView {
            VStack {
                TextField("Search for a token", text: $viewModel.searchText)
                    .padding(8)
                List(viewModel.filteredItems) { priceItem in
                    ItemView(usdPrice: priceItem)
                }
            }
            .task {
                await viewModel.fetchItems()
            }
        }
    }
}

struct ItemView: View {
    private let formatter = CryptoFormatter.shared
    let usdPrice: USDPrice.Price

    var body: some View {
        VStack(alignment: .leading) {
            Text(usdPrice.name)
                .font(.headline)
            Text("Price: \(formatter.format(value: usdPrice.usd))")
                .font(.subheadline)
                .foregroundColor(.secondary)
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
    
    @Published var filteredItems: [USDPrice.Price] = []
    @Published var displayItems: [USDPrice.Price] = [] {
        didSet {
            // when displayItems set, trans to filterItems
            filterDatas()
        }
    }

    private let dependency: Dependency = .shared
    private let useCase: USDPriceUseCase = .shared
    private let featureFlagProvider: FeatureFlagProvider

    init() {
        self.featureFlagProvider = dependency.resolve(FeatureFlagProvider.self)!
    }

    func fetchItems() async {
        let items = try? await useCase.fetchItemsAsync()
        displayItems = items ?? []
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
