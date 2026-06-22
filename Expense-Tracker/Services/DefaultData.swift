//
//  DefaultData.swift
//  Expense-Tracker
//

import Foundation
import SwiftData

/// Seeds a useful set of starter categories the first time the app runs.
enum DefaultData {
    struct CategorySeed {
        let name: String
        let symbol: String
        let hex: String
    }

    static let categories: [CategorySeed] = [
        .init(name: "Food & Drink", symbol: "fork.knife", hex: "#FF6B35"),
        .init(name: "Transport", symbol: "car.fill", hex: "#0A84FF"),
        .init(name: "Shopping", symbol: "bag.fill", hex: "#AF52DE"),
        .init(name: "Bills", symbol: "bolt.fill", hex: "#FFD60A"),
        .init(name: "Entertainment", symbol: "gamecontroller.fill", hex: "#FF2D77"),
        .init(name: "Health", symbol: "heart.fill", hex: "#34C759"),
    ]

    static func seedIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<Category>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        for seed in categories {
            context.insert(Category(name: seed.name, symbolName: seed.symbol, colorHex: seed.hex))
        }
        try? context.save()
    }
}
