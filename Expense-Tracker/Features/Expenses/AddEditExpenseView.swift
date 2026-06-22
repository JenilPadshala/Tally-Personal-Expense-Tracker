//
//  AddEditExpenseView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct AddEditExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(CurrencyStore.self) private var currency

    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \PaymentMethod.name) private var paymentMethods: [PaymentMethod]

    /// When non-nil, the form edits an existing expense; otherwise it creates one.
    private let existingExpense: Expense?

    @State private var title: String
    @State private var amount: Decimal?
    @State private var date: Date
    @State private var notes: String
    @State private var selectedCategory: Category?
    @State private var selectedPaymentMethod: PaymentMethod?
    @State private var makeRecurring: Bool
    @State private var frequency: RecurrenceFrequency

    init(expense: Expense? = nil) {
        self.existingExpense = expense
        _title = State(initialValue: expense?.title ?? "")
        _amount = State(initialValue: expense.map(\.amount))
        _date = State(initialValue: expense?.date ?? Date())
        _notes = State(initialValue: expense?.notes ?? "")
        _selectedCategory = State(initialValue: expense?.category)
        _selectedPaymentMethod = State(initialValue: expense?.paymentMethod)
        _makeRecurring = State(initialValue: false)
        _frequency = State(initialValue: .monthly)
    }

    private var isEditing: Bool { existingExpense != nil }

    private var isValid: Bool {
        guard let amount else { return false }
        return amount > 0 && !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Title", text: $title)

                    HStack {
                        Text(currency.symbol(for: currency.code))
                            .foregroundStyle(.secondary)
                        TextField("Amount", value: $amount, format: .number.precision(.fractionLength(0...2)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }

                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }

                Section("Category") {
                    categoryPicker
                }

                Section("Payment") {
                    paymentPicker
                }

                Section("Notes") {
                    TextField("Optional notes", text: $notes, axis: .vertical)
                        .lineLimit(2...5)
                }

                if !isEditing {
                    Section {
                        Toggle("Repeat automatically", isOn: $makeRecurring.animation())
                        if makeRecurring {
                            Picker("Frequency", selection: $frequency) {
                                ForEach(RecurrenceFrequency.allCases) { freq in
                                    Text(freq.label).tag(freq)
                                }
                            }
                        }
                    } footer: {
                        if makeRecurring {
                            Text("A new expense will be added automatically every \(frequency == .weekly ? "week" : "month").")
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Expense" : "New Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!isValid)
                }
            }
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories) { category in
                    categoryChip(category)
                }
            }
            .padding(.vertical, 4)
        }
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }

    private func categoryChip(_ category: Category) -> some View {
        let isSelected = selectedCategory?.persistentModelID == category.persistentModelID
        return Button {
            selectedCategory = isSelected ? nil : category
        } label: {
            VStack(spacing: 6) {
                CategoryIcon(category: category, size: 44)
                Text(category.name)
                    .font(.caption2)
                    .lineLimit(1)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .frame(width: 72)
            .padding(.vertical, 8)
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(hex: category.colorHex), lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var paymentPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(paymentMethods) { method in
                    paymentChip(method)
                }
            }
            .padding(.vertical, 4)
        }
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
    }

    private func paymentChip(_ method: PaymentMethod) -> some View {
        let isSelected = selectedPaymentMethod?.persistentModelID == method.persistentModelID
        return Button {
            selectedPaymentMethod = isSelected ? nil : method
        } label: {
            VStack(spacing: 6) {
                CategoryIcon(symbolName: method.symbolName, colorHex: method.colorHex, size: 44)
                Text(method.name)
                    .font(.caption2)
                    .lineLimit(1)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .frame(width: 72)
            .padding(.vertical, 8)
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(hex: method.colorHex), lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func save() {
        guard let amount else { return }
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)

        if let existingExpense {
            existingExpense.title = trimmedTitle
            existingExpense.amount = amount
            existingExpense.date = date
            existingExpense.notes = notes
            existingExpense.category = selectedCategory
            existingExpense.paymentMethod = selectedPaymentMethod
        } else {
            let expense = Expense(
                title: trimmedTitle,
                amount: amount,
                date: date,
                notes: notes,
                category: selectedCategory,
                paymentMethod: selectedPaymentMethod
            )
            modelContext.insert(expense)

            if makeRecurring {
                let rule = RecurringRule(
                    title: trimmedTitle,
                    amount: amount,
                    notes: notes,
                    frequency: frequency,
                    nextRunDate: frequency.nextDate(after: date),
                    category: selectedCategory
                )
                modelContext.insert(rule)
                expense.isRecurring = true
                expense.recurringRule = rule
            }
        }

        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddEditExpenseView()
        .environment(CurrencyStore())
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
