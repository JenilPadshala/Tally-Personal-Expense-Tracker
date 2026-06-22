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
    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \PaymentMethod.name) private var paymentMethods: [PaymentMethod]

    @State private var showingAdd = false
    @State private var editingExpense: Expense?
    @State private var searchText = ""
    @State private var categoryFilter: Category?
    @State private var paymentFilter: PaymentMethod?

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
                    } else if filteredExpenses.isEmpty {
                        EmptyStateView(
                            symbol: "line.3.horizontal.decrease.circle",
                            title: "No Matches",
                            message: "No expenses match your search or filters."
                        )
                    } else {
                        expenseList
                    }
                }
            }
            .navigationTitle("Expenses")
            .searchable(text: $searchText, prompt: "Search title or notes")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    filterMenu
                }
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

    private var filterMenu: some View {
        Menu {
            Menu("Category") {
                Button {
                    categoryFilter = nil
                } label: {
                    Label("All Categories", systemImage: categoryFilter == nil ? "checkmark" : "")
                }
                ForEach(categories) { category in
                    Button {
                        categoryFilter = category
                    } label: {
                        if categoryFilter?.persistentModelID == category.persistentModelID {
                            Label(category.name, systemImage: "checkmark")
                        } else {
                            Label(category.name, systemImage: category.symbolName)
                        }
                    }
                }
            }

            Menu("Payment") {
                Button {
                    paymentFilter = nil
                } label: {
                    Label("All Payment Methods", systemImage: paymentFilter == nil ? "checkmark" : "")
                }
                ForEach(paymentMethods) { method in
                    Button {
                        paymentFilter = method
                    } label: {
                        if paymentFilter?.persistentModelID == method.persistentModelID {
                            Label(method.name, systemImage: "checkmark")
                        } else {
                            Label(method.name, systemImage: method.symbolName)
                        }
                    }
                }
            }

            if hasActiveFilters {
                Divider()
                Button(role: .destructive) {
                    categoryFilter = nil
                    paymentFilter = nil
                } label: {
                    Label("Clear Filters", systemImage: "xmark.circle")
                }
            }
        } label: {
            Label("Filter", systemImage: hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
        }
    }

    private var hasActiveFilters: Bool {
        categoryFilter != nil || paymentFilter != nil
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

    private var filteredExpenses: [Expense] {
        let query = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        return expenses.filter { expense in
            if let categoryFilter, expense.category?.persistentModelID != categoryFilter.persistentModelID {
                return false
            }
            if let paymentFilter, expense.paymentMethod?.persistentModelID != paymentFilter.persistentModelID {
                return false
            }
            if !query.isEmpty {
                let haystack = "\(expense.title) \(expense.notes)".lowercased()
                if !haystack.contains(query) { return false }
            }
            return true
        }
    }

    private var monthExpenses: [Expense] {
        filteredExpenses.filter { currentMonth.contains($0.date) }
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }
    }

    private var monthCount: Int { monthExpenses.count }

    private var groupedByDay: [(Date, [Expense])] {
        let calendar = Calendar.current
        let groups = Dictionary(grouping: filteredExpenses) { calendar.startOfDay(for: $0.date) }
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
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
