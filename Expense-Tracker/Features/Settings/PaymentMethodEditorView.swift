//
//  PaymentMethodEditorView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct PaymentMethodEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let existingMethod: PaymentMethod?

    @State private var name: String
    @State private var symbolName: String
    @State private var colorHex: String

    init(method: PaymentMethod? = nil) {
        self.existingMethod = method
        _name = State(initialValue: method?.name ?? "")
        _symbolName = State(initialValue: method?.symbolName ?? Self.symbols.first!)
        _colorHex = State(initialValue: method?.colorHex ?? Self.palette.first!)
    }

    static let symbols = [
        "banknote.fill", "creditcard.fill", "indianrupeesign.circle.fill", "building.columns.fill",
        "dollarsign.circle.fill", "wallet.bifold.fill", "qrcode", "iphone",
        "applelogo", "giftcard.fill", "bitcoinsign.circle.fill", "checkmark.seal.fill",
    ]

    static let palette = [
        "#34C759", "#0A84FF", "#AF52DE", "#5AC8FA", "#FF6B35",
        "#FFD60A", "#FF2D77", "#FF9500", "#BF5AF2", "#8E8E93",
    ]

    private let symbolColumns = [GridItem(.adaptive(minimum: 52), spacing: 12)]
    private let colorColumns = [GridItem(.adaptive(minimum: 44), spacing: 12)]

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        CategoryIcon(symbolName: symbolName, colorHex: colorHex, size: 64)
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section("Name") {
                    TextField("Payment method name", text: $name)
                }

                Section("Icon") {
                    LazyVGrid(columns: symbolColumns, spacing: 12) {
                        ForEach(Self.symbols, id: \.self) { symbol in
                            Image(systemName: symbol)
                                .font(.title3)
                                .frame(width: 48, height: 48)
                                .foregroundStyle(symbol == symbolName ? Color(hex: colorHex) : .secondary)
                                .background(
                                    symbol == symbolName ? Color(hex: colorHex).opacity(0.18) : Color.clear,
                                    in: .rect(cornerRadius: 12)
                                )
                                .onTapGesture { symbolName = symbol }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Color") {
                    LazyVGrid(columns: colorColumns, spacing: 12) {
                        ForEach(Self.palette, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 36, height: 36)
                                .overlay {
                                    if hex == colorHex {
                                        Image(systemName: "checkmark")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .onTapGesture { colorHex = hex }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(existingMethod == nil ? "New Payment Method" : "Edit Payment Method")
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

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let existingMethod {
            existingMethod.name = trimmed
            existingMethod.symbolName = symbolName
            existingMethod.colorHex = colorHex
        } else {
            modelContext.insert(PaymentMethod(name: trimmed, symbolName: symbolName, colorHex: colorHex))
        }
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    PaymentMethodEditorView()
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
