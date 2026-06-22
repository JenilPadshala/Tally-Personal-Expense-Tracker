//
//  SettingsView.swift
//  Expense-Tracker
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(ThemeManager.self) private var theme
    @Environment(CurrencyStore.self) private var currency

    var body: some View {
        @Bindable var currency = currency

        NavigationStack {
            ZStack {
                AppBackground()

                List {
                    Section("Appearance") {
                        ThemePickerView()
                            .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                    }

                    Section("General") {
                        Picker("Currency", selection: $currency.code) {
                            ForEach(CurrencyStore.supportedCodes, id: \.self) { code in
                                Text("\(code) (\(currency.symbol(for: code)))").tag(code)
                            }
                        }
                    }

                    Section("Manage") {
                        NavigationLink {
                            CategoryManagementView()
                        } label: {
                            Label("Categories", systemImage: "tag")
                        }

                        NavigationLink {
                            PaymentMethodManagementView()
                        } label: {
                            Label("Payment Methods", systemImage: "creditcard")
                        }

                        NavigationLink {
                            RecurringRulesView()
                        } label: {
                            Label("Recurring Expenses", systemImage: "arrow.triangle.2.circlepath")
                        }
                    }

                    Section {
                        LabeledContent("Version", value: appVersion)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return version
    }
}

#Preview {
    SettingsView()
        .environment(ThemeManager())
        .environment(CurrencyStore())
        .modelContainer(for: [Expense.self, Category.self, Budget.self, RecurringRule.self, PaymentMethod.self], inMemory: true)
}
