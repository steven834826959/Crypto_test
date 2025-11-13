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

#Preview {
    CryptoListView()
}
