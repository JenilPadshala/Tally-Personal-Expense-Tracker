//
//  RecurringRule.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

enum RecurrenceFrequency: String, Codable, CaseIterable, Identifiable {
    case weekly
    case monthly

    var id: String { rawValue }

    var label: String {
        switch self {
        case .weekly: "Weekly"
        case .monthly: "Monthly"
        }
    }

    /// Advances a date by one occurrence of this frequency.
    func nextDate(after date: Date, calendar: Calendar = .current) -> Date {
        switch self {
        case .weekly:
            calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
        case .monthly:
            calendar.date(byAdding: .month, value: 1, to: date) ?? date
        }
    }
}

@Model
final class RecurringRule {
    var id: UUID = UUID()
    var title: String = ""
    var amount: Decimal = Decimal.zero
    var notes: String = ""
    var frequencyRaw: String = RecurrenceFrequency.monthly.rawValue
    var nextRunDate: Date = Date()
    var isActive: Bool = true
    var category: Category?

    @Relationship(deleteRule: .nullify, inverse: \Expense.recurringRule)
    var generatedExpenses: [Expense] = []

    var frequency: RecurrenceFrequency {
        get { RecurrenceFrequency(rawValue: frequencyRaw) ?? .monthly }
        set { frequencyRaw = newValue.rawValue }
    }

    init(
        title: String,
        amount: Decimal,
        notes: String = "",
        frequency: RecurrenceFrequency = .monthly,
        nextRunDate: Date = Date(),
        isActive: Bool = true,
        category: Category? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.amount = amount
        self.notes = notes
        self.frequencyRaw = frequency.rawValue
        self.nextRunDate = nextRunDate
        self.isActive = isActive
        self.category = category
    }
}
