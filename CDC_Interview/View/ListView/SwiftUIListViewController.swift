import SwiftUI
import RxSwift
import Combine

struct CryptoListView: View {
    @StateObject private var viewModel = ListViewModel()

    var body: some View {
        VStack {
            switch viewModel.viewStatus {
            case .loaded(let items):
                // content list
                VStack {
                    TextField("Search for a token", text: $viewModel.searchText)
                        .padding(16)
                    List(items) { priceItem in
                        NavigationLink(
                            destination: CryptoDetailView(priceItem: priceItem)
                        ) {
                            ItemView(priceItem: priceItem)
                        }
                    }
                }
            case .error(let errorString):
                // show Error view
                VStack {
                    Image(systemName: "xmark.octagon.fill").font(.largeTitle)
                    Text("error: \(errorString)")
                    Button("Tap to retry") {
                        // retry action
                        Task {
                            await viewModel.fetchItems()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.white)
            case .loading:
                // show loading view
                ProgressView("Loading...")
                    .padding(20)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }
            
        }
        .onlyOnceTask { // make sure when back from detail page, will not request again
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
