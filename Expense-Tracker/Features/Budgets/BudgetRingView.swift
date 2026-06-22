//
//  BudgetRingView.swift
//  Expense-Tracker
//

import SwiftUI

/// A circular progress ring that turns red once the budget is exceeded.
struct BudgetRingView: View {
    let progress: Double
    let color: Color
    var lineWidth: CGFloat = 8

    private var clamped: Double { min(progress, 1) }
    private var isOver: Bool { progress > 1 }
    private var ringColor: Color { isOver ? .red : color }

    var body: some View {
        ZStack {
            Circle()
                .stroke(ringColor.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(ringColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(progress, format: .percent.precision(.fractionLength(0)))
                .font(.caption2.weight(.bold))
                .foregroundStyle(ringColor)
        }
        .animation(.smooth, value: progress)
    }
}
