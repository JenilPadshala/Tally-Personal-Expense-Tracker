//
//  CategoryEditorView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct CategoryEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private let existingCategory: Category?

    @State private var name: String
    @State private var symbolName: String
    @State private var colorHex: String

    init(category: Category? = nil) {
        self.existingCategory = category
        _name = State(initialValue: category?.name ?? "")
        _symbolName = State(initialValue: category?.symbolName ?? Self.symbols.first!)
        _colorHex = State(initialValue: category?.colorHex ?? Self.palette.first!)
    }

    static let symbols = [
        "fork.knife", "car.fill", "bag.fill", "bolt.fill", "gamecontroller.fill",
        "heart.fill", "house.fill", "airplane", "cup.and.saucer.fill", "gift.fill",
        "creditcard.fill", "pawprint.fill", "book.fill", "dumbbell.fill", "tram.fill",
        "wifi", "phone.fill", "tshirt.fill", "fuelpump.fill", "pills.fill",
    ]

    static let palette = [
        "#FF6B35", "#0A84FF", "#AF52DE", "#FFD60A", "#FF2D77",
        "#34C759", "#5AC8FA", "#FF9500", "#BF5AF2", "#8E8E93",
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
                    TextField("Category name", text: $name)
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
            .navigationTitle(existingCategory == nil ? "New Category" : "Edit Category")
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
        if let existingCategory {
            existingCategory.name = trimmed
            existingCategory.symbolName = symbolName
            existingCategory.colorHex = colorHex
        } else {
            modelContext.insert(Category(name: trimmed, symbolName: symbolName, colorHex: colorHex))
        }
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    CategoryEditorView()
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
