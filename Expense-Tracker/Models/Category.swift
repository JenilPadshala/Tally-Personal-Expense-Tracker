//
//  Category.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

@Model
final class Category {
    var name: String = ""
    var symbolName: String = "tag.fill"
    var colorHex: String = "#0A84FF"
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \Expense.category)
    var expenses: [Expense] = []

    @Relationship(deleteRule: .cascade, inverse: \Budget.category)
    var budget: Budget?

    init(
        name: String,
        symbolName: String = "tag.fill",
        colorHex: String = "#0A84FF",
        createdAt: Date = Date()
    ) {
        self.name = name
        self.symbolName = symbolName
        self.colorHex = colorHex
        self.createdAt = createdAt
    }
}

extension Category {
    /// Total spent in this category within the given month interval.
    func spent(in interval: DateInterval) -> Decimal {
        expenses
            .filter { interval.contains($0.date) }
            .reduce(Decimal.zero) { $0 + $1.amount }
    }
}
