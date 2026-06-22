//
//  AppBackground.swift
//  Expense-Tracker
//

import SwiftUI

/// A subtle themed gradient backdrop that gives the Liquid Glass surfaces
/// something colorful to refract.
struct AppBackground: View {
    @Environment(ThemeManager.self) private var theme

    var body: some View {
        theme.theme.backgroundGradient
            .ignoresSafeArea()
            .overlay(alignment: .top) {
                theme.accentColor
                    .opacity(0.25)
                    .blur(radius: 120)
                    .frame(height: 280)
                    .frame(maxWidth: .infinity)
                    .ignoresSafeArea()
            }
    }
}
