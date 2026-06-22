//
//  CurrencyStore.swift
//  Expense-Tracker
//

import Foundation

/// App-wide selected currency, persisted across launches.
@Observable
final class CurrencyStore {
    private static let storageKey = "selectedCurrencyCode"

    var code: String {
        didSet {
            UserDefaults.standard.set(code, forKey: Self.storageKey)
        }
    }

    init() {
        let stored = UserDefaults.standard.string(forKey: Self.storageKey)
        self.code = stored ?? Locale.current.currency?.identifier ?? "USD"
    }

    /// Common currency codes offered in Settings.
    static let supportedCodes = ["USD", "EUR", "GBP", "INR", "JPY", "CAD", "AUD", "CNY"]

    func format(_ amount: Decimal) -> String {
        amount.formatted(.currency(code: code))
    }

    func symbol(for currencyCode: String) -> String {
        let locale = Locale(identifier: "en_US")
        return locale.localizedCurrencySymbol(forCurrencyCode: currencyCode) ?? currencyCode
    }
}

private extension Locale {
    func localizedCurrencySymbol(forCurrencyCode code: String) -> String? {
        guard let symbol = (self as NSLocale).displayName(forKey: .currencySymbol, value: code) else {
            return nil
        }
        return symbol
    }
}
