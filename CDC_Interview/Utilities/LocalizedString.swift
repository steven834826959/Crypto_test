//
//  LocalizedString.swift
//  CDC_Interview
//
//  Created for localization support
//

import Foundation

// add extension method to simplify string creation
extension String {
    // localized string
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
    
    // localized string with arguments
    func localized(with arguments: CVarArg...) -> String {
        return String(format: self.localized, arguments: arguments)
    }
}

// MARK: Localization Keys
enum LocalizedString {
    enum Price {
        static let usd = "price.usd".localized
        static let eur = "price.eur".localized
    }
    
    enum NavTitle {
        static let priceList = "navtitle.price_list".localized
        static let settings = "navtitle.settings".localized
    }
    
    enum List {
        static let searchPlaceholder = "list.search_placeholder".localized
        static let loading = "loading".localized
        static let retry = "retry".localized
        static func errorMessage(_ message: String) -> String {
            return "list.error_message".localized(with: message)
        }
    }
    
    enum Settings {
        static let supportEUR = "settings.support_eur".localized
    }
    
    enum Detail {
        static func priceLabel(_ currency: String) -> String {
            return "detail.price_label".localized(with: currency)
        }
    }
}

