//
//  RecurringRulesView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct RecurringRulesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(CurrencyStore.self) private var currency

    @Query(sort: \RecurringRule.nextRunDate) private var rules: [RecurringRule]

    var body: some View {
        Group {
            if rules.isEmpty {
                ContentUnavailableView {
                    Label("No Recurring Expenses", systemImage: "arrow.triangle.2.circlepath")
                } description: {
                    Text("Turn on \"Repeat automatically\" when adding an expense to create one.")
                }
            } else {
                List {
                    ForEach(rules) { rule in
                        ruleRow(rule)
                    }
                    .onDelete(perform: delete)
                }
            }
        }
        .navigationTitle("Recurring")
    }

    private func ruleRow(_ rule: RecurringRule) -> some View {
        HStack(spacing: 14) {
            CategoryIcon(category: rule.category)

            VStack(alignment: .leading, spacing: 3) {
                Text(rule.title.isEmpty ? "Untitled" : rule.title)
                    .font(.body.weight(.medium))
                Text("\(rule.frequency.label) · next \(rule.nextRunDate.formatted(.dateTime.month().day()))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(currency.format(rule.amount))
                    .font(.body.weight(.semibold))
                    .monospacedDigit()
                Toggle("Active", isOn: activeBinding(for: rule))
                    .labelsHidden()
                    .scaleEffect(0.8)
            }
        }
        .padding(.vertical, 4)
    }

    private func activeBinding(for rule: RecurringRule) -> Binding<Bool> {
        Binding(
            get: { rule.isActive },
            set: { newValue in
                rule.isActive = newValue
                try? modelContext.save()
            }
        )
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(rules[index])
        }
        try? modelContext.save()
    }
}
