//
//  BudgetsView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct BudgetsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ThemeManager.self) private var theme
    @Environment(CurrencyStore.self) private var currency

    @Query(sort: \Category.name) private var categories: [Category]

    @State private var editingCategory: Category?

    private let month = DateInterval.currentMonth()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                if categories.isEmpty {
                    EmptyStateView(
                        symbol: "chart.pie",
                        title: "No Categories",
                        message: "Add categories in Settings to start budgeting."
                    )
                } else {
                    list
                }
            }
            .navigationTitle("Budgets")
            .sheet(item: $editingCategory) { category in
                BudgetEditorView(category: category)
                    .presentationDetents([.medium])
            }
        }
    }

    private var list: some View {
        List {
            Section {
                overviewHeader
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            Section("Categories") {
                ForEach(categories) { category in
                    Button {
                        editingCategory = category
                    } label: {
                        budgetRow(category)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var overviewHeader: some View {
        GlassCard(tint: theme.accentColor) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Monthly budget used")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(currency.format(totalSpent))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                    if totalBudget > 0 {
                        Text("of \(currency.format(totalBudget))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                if totalBudget > 0 {
                    ProgressView(value: min(totalProgress, 1))
                        .tint(totalProgress > 1 ? .red : theme.accentColor)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func budgetRow(_ category: Category) -> some View {
        let spent = category.spent(in: month)
        let limit = category.budget?.monthlyLimit
        return HStack(spacing: 14) {
            CategoryIcon(category: category)

            VStack(alignment: .leading, spacing: 3) {
                Text(category.name)
                    .font(.body.weight(.medium))
                if let limit, limit > 0 {
                    Text("\(currency.format(spent)) of \(currency.format(limit))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Text("Tap to set a budget")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            if let limit, limit > 0 {
                BudgetRingView(
                    progress: progress(spent: spent, limit: limit),
                    color: Color(hex: category.colorHex)
                )
                .frame(width: 46, height: 46)
            } else {
                Image(systemName: "plus.circle")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func progress(spent: Decimal, limit: Decimal) -> Double {
        guard limit > 0 else { return 0 }
        return NSDecimalNumber(decimal: spent).doubleValue / NSDecimalNumber(decimal: limit).doubleValue
    }

    private var totalSpent: Decimal {
        categories
            .filter { ($0.budget?.monthlyLimit ?? 0) > 0 }
            .reduce(Decimal.zero) { $0 + $1.spent(in: month) }
    }

    private var totalBudget: Decimal {
        categories.reduce(Decimal.zero) { $0 + ($1.budget?.monthlyLimit ?? 0) }
    }

    private var totalProgress: Double {
        guard totalBudget > 0 else { return 0 }
        return NSDecimalNumber(decimal: totalSpent).doubleValue / NSDecimalNumber(decimal: totalBudget).doubleValue
    }
}

#Preview {
    BudgetsView()
        .environment(ThemeManager())
        .environment(CurrencyStore())
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
