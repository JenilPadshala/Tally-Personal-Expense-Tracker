//
//  RecurringEngine.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

/// Materializes due recurring expenses. Run on launch: for every active rule
/// whose `nextRunDate` is in the past, an `Expense` is created and the rule's
/// `nextRunDate` is advanced until it is in the future.
enum RecurringEngine {
    @discardableResult
    static func run(in context: ModelContext, now: Date = Date()) -> Int {
        let descriptor = FetchDescriptor<RecurringRule>(
            predicate: #Predicate { $0.isActive }
        )
        guard let rules = try? context.fetch(descriptor) else { return 0 }

        var created = 0
        for rule in rules {
            var guardCounter = 0
            while rule.nextRunDate <= now && guardCounter < 240 {
                let expense = Expense(
                    title: rule.title,
                    amount: rule.amount,
                    date: rule.nextRunDate,
                    notes: rule.notes,
                    category: rule.category,
                    isRecurring: true,
                    recurringRule: rule
                )
                context.insert(expense)
                created += 1
                rule.nextRunDate = rule.frequency.nextDate(after: rule.nextRunDate)
                guardCounter += 1
            }
        }

        if created > 0 {
            try? context.save()
        }
        return created
    }
}
