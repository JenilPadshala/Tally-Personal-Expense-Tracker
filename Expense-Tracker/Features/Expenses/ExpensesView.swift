//
//  ExpensesView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct ExpensesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(ThemeManager.self) private var theme
    @Environment(CurrencyStore.self) private var currency

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    @State private var showingAdd = false
    @State private var editingExpense: Expense?

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                Group {
                    if expenses.isEmpty {
                        EmptyStateView(
                            symbol: "tray",
                            title: "No Expenses Yet",
                            message: "Tap the plus button to record your first expense."
                        )
                    } else {
                        expenseList
                    }
                }
            }
            .navigationTitle("Expenses")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Label("Add Expense", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEditExpenseView()
            }
            .sheet(item: $editingExpense) { expense in
                AddEditExpenseView(expense: expense)
            }
        }
    }

    private var expenseList: some View {
        List {
            Section {
                summaryHeader
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            ForEach(groupedByDay, id: \.0) { day, items in
                Section(day.formatted(.dateTime.weekday(.wide).month().day())) {
                    ForEach(items) { expense in
                        Button {
                            editingExpense = expense
                        } label: {
                            ExpenseRow(expense: expense)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { offsets in
                        delete(items: items, at: offsets)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
    }

    private var summaryHeader: some View {
        GlassCard(tint: theme.accentColor) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Spent this month")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(currency.format(monthTotal))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text("\(monthCount) transactions")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var currentMonth: DateInterval { .currentMonth() }

    private var monthExpenses: [Expense] {
        expenses.filter { currentMonth.contains($0.date) }
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var monthCount: Int { monthExpenses.count }

    private var groupedByDay: [(Date, [Expense])] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: expenses) { calendar.startOfDay(for: $0.date) }
        return groups.sorted { $0.key > $1.key }
    }

    private func delete(items: [Expense], at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(items[index])
        }
        try? modelContext.save()
    }
}

#Preview {
    ExpensesView()
        .environment(ThemeManager())
        .environment(CurrencyStore())
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self], inMemory: true)
}
