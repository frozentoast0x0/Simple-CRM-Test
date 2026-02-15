//
//  AppTheme.swift
//  Sales
//
//  Modern iOS dark mode finance app styling.
//

import SwiftUI
import Combine

enum AppTheme {
    static let cardBackground = Color(white: 0.15)
    static let cardBackgroundLight = Color(white: 0.2)
    static let background = Color(white: 0.08)
    static let profitGreen = Color(red: 0.2, green: 0.8, blue: 0.4)
    static let lossRed = Color(red: 0.95, green: 0.35, blue: 0.35)
    static let accent = Color.accentColor
    static let secondaryText = Color(white: 0.55)
    /// Light blue for analytics chart line (Shopify/Stripe style).
    static let chartLine = Color(red: 0.35, green: 0.65, blue: 0.95)
    static let cardRadius: CGFloat = 16
    static let pillRadius: CGFloat = 12
    static let shadowRadius: CGFloat = 8
    static let shadowY: CGFloat = 4
}

struct PillTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color(white: 0.18))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
            .shadow(color: .black.opacity(0.3), radius: AppTheme.shadowRadius, x: 0, y: AppTheme.shadowY)
    }
}

extension View {
    func appCard() -> some View {
        modifier(CardModifier())
    }
}
