//
//  ThemePickerView.swift
//  Expense-Tracker
//

import SwiftUI

struct ThemePickerView: View {
    @Environment(ThemeManager.self) private var theme
    @Namespace private var glassNamespace

    private let columns = [GridItem(.adaptive(minimum: 76), spacing: 14)]

    var body: some View {
        GlassEffectContainer(spacing: 14) {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(AppTheme.allCases) { option in
                    swatch(option)
                }
            }
        }
    }

    private func swatch(_ option: AppTheme) -> some View {
        let isSelected = theme.theme == option
        return Button {
            withAnimation(.smooth) {
                theme.theme = option
            }
        } label: {
            VStack(spacing: 6) {
                Circle()
                    .fill(option.accentColor.gradient)
                    .frame(width: 40, height: 40)
                    .overlay {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                        }
                    }
                Text(option.displayName)
                    .font(.caption2)
                    .foregroundStyle(isSelected ? .primary : .secondary)
                    .lineLimit(1)
            }
            .padding(8)
            .glassEffect(
                isSelected ? .regular.tint(option.accentColor.opacity(0.25)).interactive() : .regular.interactive(),
                in: .rect(cornerRadius: 18)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ThemePickerView()
        .environment(ThemeManager())
        .padding()
}
