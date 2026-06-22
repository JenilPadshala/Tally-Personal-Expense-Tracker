//
//  ExpenseRow.swift
//  Expense-Tracker
//

import SwiftUI

struct ExpenseRow: View {
    let expense: Expense
    @Environment(CurrencyStore.self) private var currency

    var body: some View {
        HStack(spacing: 14) {
            CategoryIcon(category: expense.category)

            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title.isEmpty ? "Untitled" : expense.title)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(expense.category?.name ?? "Uncategorized")
                    if let method = expense.paymentMethod {
                        Text("·")
                        Label(method.name, systemImage: method.symbolName)
                            .labelStyle(.titleAndIcon)
                            .foregroundStyle(Color(hex: method.colorHex))
                    }
                    if expense.isRecurring {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.caption2)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer()

            Text(currency.format(expense.amount))
                .font(.body.weight(.semibold))
                .monospacedDigit()
        }
        .padding(.vertical, 4)
    }
}
