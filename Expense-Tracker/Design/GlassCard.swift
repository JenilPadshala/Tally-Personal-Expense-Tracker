//
//  GlassCard.swift
//  Expense-Tracker
//

import SwiftUI

/// A reusable container that applies a Liquid Glass surface with a rounded shape.
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 24
    var tint: Color?
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .glassEffect(glass, in: .rect(cornerRadius: cornerRadius))
    }

    private var glass: Glass {
        if let tint {
            return .regular.tint(tint.opacity(0.18))
        }
        return .regular
    }
}

extension View {
    /// Applies a glass surface in a rounded rectangle shape.
    func glassRect(cornerRadius: CGFloat = 24, tint: Color? = nil) -> some View {
        let glass: Glass = tint.map { .regular.tint($0.opacity(0.18)) } ?? .regular
        return self.glassEffect(glass, in: .rect(cornerRadius: cornerRadius))
    }
}
