//
//  Expense_TrackerApp.swift
//  Expense-Tracker
//
//  Created by Jenil Padshala on 22/06/26.
//

import SwiftUI
import SwiftData

@main
struct Expense_TrackerApp: App {
    @State private var themeManager = ThemeManager()
    @State private var currencyStore = CurrencyStore()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Expense.self,
            Category.self,
            Budget.self,
            RecurringRule.self,
            PaymentMethod.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(themeManager)
                .environment(currencyStore)
                .tint(themeManager.accentColor)
        }
        .modelContainer(sharedModelContainer)
    }
}
