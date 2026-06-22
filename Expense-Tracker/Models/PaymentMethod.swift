//
//  PaymentMethod.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

@Model
final class PaymentMethod {
    var name: String = ""
    var symbolName: String = "creditcard.fill"
    var colorHex: String = "#0A84FF"
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \Expense.paymentMethod)
    var expenses: [Expense] = []

    init(
        name: String,
        symbolName: String = "creditcard.fill",
        colorHex: String = "#0A84FF",
        createdAt: Date = Date()
    ) {
        self.name = name
        self.symbolName = symbolName
        self.colorHex = colorHex
        self.createdAt = createdAt
    }
}

extension PaymentMethod {
    /// Total spent with this payment method within the given interval.
    func spent(in interval: DateInterval) -> Decimal {
        expenses
            .filter { interval.contains($0.date) }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }
}
