//
//  SettingViewModel.swift
//  CDC_Interview
//
//  Created by Steven on 2025/11/13.
//

import Combine
import Foundation

class SettingViewModel: ObservableObject {
    @Published var supportEUR: Bool = false {
        didSet {
            featureFlagProvider.update(flag: .supportEUR, newValue: supportEUR)
        }
    }
    
    let featureFlagProvider: FeatureFlagProvider
    
    init() {
        self.featureFlagProvider = Dependency.shared.resolve(FeatureFlagProvider.self)!
        self.supportEUR = self.featureFlagProvider.getValue(flag: .supportEUR)
    }
}
