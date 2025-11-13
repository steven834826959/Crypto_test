//
//  ListViewModel.swift
//  CDC_Interview
//
//  Created by Steven on 2025/11/13.
//

import Foundation
import RxSwift

enum ListViewStatus {
    case loaded([CryptoPriceModel])
    case error(String)
    case loading
}

class ListViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            // filter items
            filterDatas()
        }
    }
    
    // set a tag to monitor flag changed, need private set by viewModel
    @Published private(set) var featureFlagChanged: Bool = false
    @Published private(set) var viewStatus: ListViewStatus = .loading
    
    private let dependency: Dependency = .shared
    private let usdUseCase: USDPriceUseCase = .shared
    private let allPriceUseCase: AllPriceUseCase = .shared
    private let featureFlagProvider: FeatureFlagProvider
    private var disposeBag = DisposeBag()
    private var displayItems: [CryptoPriceModel] = []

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

    // don't need to add MainActor on top of class
    @MainActor
    func fetchItems() async {
        let featureFlag: Bool = Dependency.shared.resolve(FeatureFlagProvider.self)!.getValue(flag: .supportEUR)
        // startLoading
        viewStatus = .loading
        
        do {
            // judge is support EUR
            if !featureFlag {
                let items = try await usdUseCase.fetchItemsAsync()
                // transform to unified model
                displayItems = items.map { CryptoPriceModel(from: $0) }
            } else {
                let items = try await allPriceUseCase.fetchItemsAsync()
                displayItems = items.map { CryptoPriceModel(from: $0) }
            }

            viewStatus = .loaded(displayItems)
            
        } catch (let error) {
            viewStatus = .error(error.localizedDescription)
        }
    }
    
    // MARK: filter datas
    private func filterDatas() {
        var filterItems: [CryptoPriceModel] = []
        if searchText.isEmpty {
            filterItems = displayItems
        } else {
            // filter all searched datas, use lowercase string
            let searchLowerString = searchText.lowercased()
            filterItems = displayItems.filter { item in
                item.name.lowercased().contains(searchLowerString)
            }
        }
        viewStatus = .loaded(filterItems)
    }
}
