//
//  BudgetEditorView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct BudgetEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(CurrencyStore.self) private var currency

    let category: Category

    @State private var limit: Decimal?

    init(category: Category) {
        self.category = category
        _limit = State(initialValue: category.budget?.monthlyLimit)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        CategoryIcon(category: category, size: 36)
                        Text(category.name)
                            .font(.headline)
                    }
                }

                Section("Monthly limit") {
                    HStack {
                        Text(currency.symbol(for: currency.code))
                            .foregroundStyle(.secondary)
                        TextField("Amount", value: $limit, format: .number.precision(.fractionLength(0...2)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                if category.budget != nil {
                    Section {
                        Button("Remove Budget", role: .destructive, action: removeBudget)
                    }
                }
            }
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled((limit ?? 0) <= 0)
                }
            }
        }
    }

    private func save() {
        guard let limit, limit > 0 else { return }
        if let budget = category.budget {
            budget.monthlyLimit = limit
        } else {
            let budget = Budget(monthlyLimit: limit, category: category)
            modelContext.insert(budget)
            category.budget = budget
        }
        try? modelContext.save()
        dismiss()
    }

    private func removeBudget() {
        if let budget = category.budget {
            modelContext.delete(budget)
            category.budget = nil
            try? modelContext.save()
        }
        dismiss()
    }
}
