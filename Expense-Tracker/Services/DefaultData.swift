//
//  DefaultData.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

/// Seeds a useful set of starter categories and payment methods the first time
/// the app runs.
enum DefaultData {
    struct Seed {
        let name: String
        let symbol: String
        let hex: String
    }

    static let categories: [Seed] = [
        .init(name: "Food & Drink", symbol: "fork.knife", hex: "#FF6B35"),
        .init(name: "Transport", symbol: "car.fill", hex: "#0A84FF"),
        .init(name: "Shopping", symbol: "bag.fill", hex: "#AF52DE"),
        .init(name: "Bills", symbol: "bolt.fill", hex: "#FFD60A"),
        .init(name: "Entertainment", symbol: "gamecontroller.fill", hex: "#FF2D77"),
        .init(name: "Health", symbol: "heart.fill", hex: "#34C759"),
    ]

    static let paymentMethods: [Seed] = [
        .init(name: "Cash", symbol: "banknote.fill", hex: "#34C759"),
        .init(name: "Card", symbol: "creditcard.fill", hex: "#0A84FF"),
        .init(name: "UPI", symbol: "indianrupeesign.circle.fill", hex: "#AF52DE"),
        .init(name: "Bank Transfer", symbol: "building.columns.fill", hex: "#5AC8FA"),
    ]

    static func seedIfNeeded(in context: ModelContext) {
        seedCategoriesIfNeeded(in: context)
        seedPaymentMethodsIfNeeded(in: context)
    }

    private static func seedCategoriesIfNeeded(in context: ModelContext) {
        let existingCount = (try? context.fetchCount(FetchDescriptor<Category>())) ?? 0
        guard existingCount == 0 else { return }

        for seed in categories {
            context.insert(Category(name: seed.name, symbolName: seed.symbol, colorHex: seed.hex))
        }
        try? context.save()
    }

    private static func seedPaymentMethodsIfNeeded(in context: ModelContext) {
        let existingCount = (try? context.fetchCount(FetchDescriptor<PaymentMethod>())) ?? 0
        guard existingCount == 0 else { return }

        for seed in paymentMethods {
            context.insert(PaymentMethod(name: seed.name, symbolName: seed.symbol, colorHex: seed.hex))
        }
        try? context.save()
    }
}
