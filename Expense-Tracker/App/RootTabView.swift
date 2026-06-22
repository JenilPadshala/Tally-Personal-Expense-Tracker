//
//  RootTabView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            Tab("Expenses", systemImage: "list.bullet.rectangle") {
                ExpensesView()
            }

            Tab("Budgets", systemImage: "chart.pie") {
                BudgetsView()
            }

            Tab("Insights", systemImage: "chart.bar.xaxis") {
                InsightsView()
            }

            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
        }
        .task {
            // Seed default categories on first launch, then materialize any due
            // recurring expenses.
            DefaultData.seedIfNeeded(in: modelContext)
            RecurringEngine.run(in: modelContext)
        }
    }
}

#Preview {
    RootTabView()
        .environment(ThemeManager())
        .environment(CurrencyStore())
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
