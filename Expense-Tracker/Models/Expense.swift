//
//  Expense.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

@Model
final class Expense {
    var id: UUID = UUID()
    var title: String = ""
    var amount: Decimal = Decimal.zero
    var date: Date = Date()
    var notes: String = ""
    var category: Category?
    var paymentMethod: PaymentMethod?

    /// True when this expense was generated from a `RecurringRule`.
    var isRecurring: Bool = false

    /// The rule that generated this expense, if any.
    var recurringRule: RecurringRule?

    init(
        title: String,
        amount: Decimal,
        date: Date = Date(),
        notes: String = "",
        category: Category? = nil,
        paymentMethod: PaymentMethod? = nil,
        isRecurring: Bool = false,
        recurringRule: RecurringRule? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.date = date
        self.notes = notes
        self.category = category
        self.paymentMethod = paymentMethod
        self.isRecurring = isRecurring
        self.recurringRule = recurringRule
    }
}
