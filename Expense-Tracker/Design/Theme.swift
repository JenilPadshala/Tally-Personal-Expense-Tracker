//
//  Theme.swift
//  Expense-Tracker
//

import SwiftUI

/// A selectable accent palette for the app.
enum AppTheme: String, CaseIterable, Identifiable {
    case ocean
    case sunset
    case forest
    case grape
    case graphite
    case rose

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .ocean: "Ocean"
        case .sunset: "Sunset"
        case .forest: "Forest"
        case .grape: "Grape"
        case .graphite: "Graphite"
        case .rose: "Rose"
        }
    }

    var accentHex: String {
        switch self {
        case .ocean: "#0A84FF"
        case .sunset: "#FF6B35"
        case .forest: "#34C759"
        case .grape: "#AF52DE"
        case .graphite: "#8E8E93"
        case .rose: "#FF2D77"
        }
    }

    var accentColor: Color { Color(hex: accentHex) }

    /// A complementary background gradient used behind glass surfaces.
    var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [accentColor.opacity(0.28), accentColor.opacity(0.05)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// App-wide theme state, persisted across launches.
@Observable
final class ThemeManager {
    private static let storageKey = "selectedTheme"

    var theme: AppTheme {
        didSet {
            UserDefaults.standard.set(theme.rawValue, forKey: Self.storageKey)
        }
    }

    var accentColor: Color { theme.accentColor }

    init() {
        let stored = UserDefaults.standard.string(forKey: Self.storageKey)
        self.theme = stored.flatMap(AppTheme.init(rawValue:)) ?? .ocean
    }
}
