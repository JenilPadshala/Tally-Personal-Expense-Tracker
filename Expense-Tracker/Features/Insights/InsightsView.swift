//
//  InsightsView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(CurrencyStore.self) private var currency

    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    @State private var monthOffset = 0

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                if expenses.isEmpty {
                    EmptyStateView(
                        symbol: "chart.bar.xaxis",
                        title: "Nothing to Chart",
                        message: "Add some expenses to see your spending insights."
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 18) {
                            monthSelector
                            categoryBreakdownCard
                            paymentBreakdownCard
                            trendCard
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Insights")
        }
    }

    // MARK: Month selector

    private var monthSelector: some View {
        HStack {
            Button {
                monthOffset -= 1
            } label: {
                Image(systemName: "chevron.left")
            }
            .buttonStyle(.glass)

            Spacer()

            Text(selectedMonthDate.monthYearLabel())
                .font(.headline)

            Spacer()

            Button {
                monthOffset += 1
            } label: {
                Image(systemName: "chevron.right")
            }
            .buttonStyle(.glass)
            .disabled(monthOffset >= 0)
        }
    }

    // MARK: Category breakdown (donut)

    private var categoryBreakdownCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                cardTitle("By Category", systemImage: "chart.pie.fill")

                if categoryTotals.isEmpty {
                    Text("No spending this month.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 30)
                } else {
                    Chart(categoryTotals) { slice in
                        SectorMark(
                            angle: .value("Amount", slice.plotAmount),
                            innerRadius: .ratio(0.6),
                            angularInset: 1.5
                        )
                        .cornerRadius(4)
                        .foregroundStyle(slice.color)
                    }
                    .frame(height: 220)
                    .overlay {
                        VStack {
                            Text("Total")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(currency.format(monthTotal))
                                .font(.headline)
                        }
                    }

                    legend
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var legend: some View {
        VStack(spacing: 8) {
            ForEach(categoryTotals) { slice in
                HStack(spacing: 10) {
                    Circle()
                        .fill(slice.color)
                        .frame(width: 10, height: 10)
                    Text(slice.name)
                        .font(.subheadline)
                    Spacer()
                    Text(currency.format(slice.amount))
                        .font(.subheadline.weight(.medium))
                        .monospacedDigit()
                }
            }
        }
    }

    // MARK: Payment method breakdown (bars)

    private var paymentBreakdownCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                cardTitle("By Payment Method", systemImage: "creditcard.fill")

                if paymentTotals.isEmpty {
                    Text("No spending this month.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 30)
                } else {
                    Chart(paymentTotals) { slice in
                        BarMark(
                            x: .value("Spent", slice.plotAmount),
                            y: .value("Method", slice.name)
                        )
                        .cornerRadius(6)
                        .foregroundStyle(slice.color)
                        .annotation(position: .trailing, alignment: .leading) {
                            Text(currency.format(slice.amount))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(height: CGFloat(paymentTotals.count) * 44 + 20)
                    .chartXAxis(.hidden)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Trend (bars over months)

    private var trendCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                cardTitle("Last 6 Months", systemImage: "chart.bar.fill")

                Chart(monthlyTotals) { point in
                    BarMark(
                        x: .value("Month", point.label),
                        y: .value("Spent", point.plotAmount)
                    )
                    .cornerRadius(6)
                    .foregroundStyle(theme.accentColor.gradient)
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func cardTitle(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
    }

    // MARK: Data

    private var calendar: Calendar { .current }

    private var selectedMonthDate: Date {
        calendar.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
    }

    private var selectedMonthInterval: DateInterval {
        selectedMonthDate.monthInterval(calendar: calendar)
    }

    private var monthExpenses: [Expense] {
        expenses.filter { selectedMonthInterval.contains($0.date) }
    }

    private var monthTotal: Decimal {
        monthExpenses.reduce(Decimal.zero) { $0 + $1.amount }
    }

    struct CategorySlice: Identifiable {
        let id: String
        let name: String
        let amount: Decimal
        let color: Color
        var plotAmount: Double { NSDecimalNumber(decimal: amount).doubleValue }
    }

    private var categoryTotals: [CategorySlice] {
        let groups = Dictionary(grouping: monthExpenses) { $0.category?.name ?? "Uncategorized" }
        return groups
            .map { name, items in
                let total = items.reduce(Decimal.zero) { $0 + $1.amount }
                let hex = items.first?.category?.colorHex ?? "#8E8E93"
                return CategorySlice(id: name, name: name, amount: total, color: Color(hex: hex))
            }
            .sorted { $0.amount > $1.amount }
    }

    private var paymentTotals: [CategorySlice] {
        let groups = Dictionary(grouping: monthExpenses) { $0.paymentMethod?.name ?? "Unspecified" }
        return groups
            .map { name, items in
                let total = items.reduce(Decimal.zero) { $0 + $1.amount }
                let hex = items.first?.paymentMethod?.colorHex ?? "#8E8E93"
                return CategorySlice(id: name, name: name, amount: total, color: Color(hex: hex))
            }
            .sorted { $0.amount > $1.amount }
    }

    struct MonthPoint: Identifiable {
        let id: Date
        let label: String
        let amount: Decimal
        var plotAmount: Double { NSDecimalNumber(decimal: amount).doubleValue }
    }

    private var monthlyTotals: [MonthPoint] {
        (0..<6).reversed().compactMap { offset -> MonthPoint? in
            guard let monthDate = calendar.date(byAdding: .month, value: -offset, to: Date()) else {
                return nil
            }
            let interval = monthDate.monthInterval(calendar: calendar)
            let total = expenses
                .filter { interval.contains($0.date) }
                .reduce(Decimal.zero) { $0 + $1.amount }
            let label = monthDate.formatted(.dateTime.month(.abbreviated))
            return MonthPoint(id: interval.start, label: label, amount: total)
        }
    }
}

#Preview {
    InsightsView()
        .environment(ThemeManager())
        .environment(CurrencyStore())
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
