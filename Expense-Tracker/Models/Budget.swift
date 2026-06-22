//
//  Budget.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

@Model
final class Budget {
    var monthlyLimit: Decimal = Decimal.zero
    var category: Category?
    var createdAt: Date = Date()

    init(monthlyLimit: Decimal, category: Category? = nil, createdAt: Date = Date()) {
        self.monthlyLimit = monthlyLimit
        self.category = category
        self.createdAt = createdAt
    }
}

extension Budget {
    /// Fraction of the budget used in the given interval (0...1+, clamped lower bound only).
    func progress(in interval: DateInterval) -> Double {
        guard monthlyLimit > 0, let category else { return 0 }
        let spent = NSDecimalNumber(decimal: category.spent(in: interval)).doubleValue
        let limit = NSDecimalNumber(decimal: monthlyLimit).doubleValue
        return max(0, spent / limit)
    }

    func isOverBudget(in interval: DateInterval) -> Bool {
        guard let category else { return false }
        return category.spent(in: interval) > monthlyLimit
    }
}
