//
//  CategoryIcon.swift
//  Expense-Tracker
//

import SwiftUI

/// A rounded, tinted icon badge for a category (or a neutral fallback).
struct CategoryIcon: View {
    let symbolName: String
    let colorHex: String
    var size: CGFloat = 40

    init(category: Category?, size: CGFloat = 40) {
        self.symbolName = category?.symbolName ?? "questionmark"
        self.colorHex = category?.colorHex ?? "#8E8E93"
        self.size = size
    }

    init(symbolName: String, colorHex: String, size: CGFloat = 40) {
        self.symbolName = symbolName
        self.colorHex = colorHex
        self.size = size
    }

    var body: some View {
        let color = Color(hex: colorHex)
        Image(systemName: symbolName)
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(color)
            .frame(width: size, height: size)
            .background(color.opacity(0.18), in: .rect(cornerRadius: size * 0.3))
    }
}
