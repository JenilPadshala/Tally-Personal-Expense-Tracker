//
//  PaymentMethodManagementView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct PaymentMethodManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PaymentMethod.name) private var methods: [PaymentMethod]

    @State private var editingMethod: PaymentMethod?
    @State private var showingAdd = false

    var body: some View {
        List {
            ForEach(methods) { method in
                Button {
                    editingMethod = method
                } label: {
                    HStack(spacing: 14) {
                        CategoryIcon(symbolName: method.symbolName, colorHex: method.colorHex)
                        Text(method.name)
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(method.expenses.count)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
            .onDelete(perform: delete)
        }
        .navigationTitle("Payment Methods")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingAdd = true
                } label: {
                    Label("Add Payment Method", systemImage: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAdd) {
            PaymentMethodEditorView()
        }
        .sheet(item: $editingMethod) { method in
            PaymentMethodEditorView(method: method)
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(methods[index])
        }
        try? modelContext.save()
    }
}
