//
//  AppSettings.swift
//  Sales
//
//  Created for Simple Sales Recorder. iCloud, language, currency.
//

import Foundation
import SwiftUI
import Combine

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Spanish"
        case .french: return "French"
        case .german: return "German"
        }
    }
}

enum AppCurrency: String, CaseIterable, Identifiable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case inr = "INR"
    case jpy = "JPY"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .inr: return "₹"
        case .jpy: return "¥"
        }
    }
}

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard
    private let iCloudSyncKey = "iCloudSyncEnabled"
    private let languageKey = "appLanguage"
    private let currencyKey = "appCurrency"

    @Published var iCloudSyncEnabled: Bool {
        didSet { defaults.set(iCloudSyncEnabled, forKey: iCloudSyncKey) }
    }

    @Published var language: AppLanguage {
        didSet { defaults.set(language.rawValue, forKey: languageKey) }
    }

    @Published var currency: AppCurrency {
        didSet { defaults.set(currency.rawValue, forKey: currencyKey) }
    }

    private init() {
        self.iCloudSyncEnabled = defaults.object(forKey: iCloudSyncKey) as? Bool ?? false
        let langRaw = defaults.string(forKey: languageKey) ?? AppLanguage.english.rawValue
        self.language = AppLanguage(rawValue: langRaw) ?? .english
        let currRaw = defaults.string(forKey: currencyKey) ?? AppCurrency.usd.rawValue
        self.currency = AppCurrency(rawValue: currRaw) ?? .usd
    }

    func formattedMoney(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency.rawValue
        formatter.currencySymbol = currency.symbol
        return formatter.string(from: NSNumber(value: value)) ?? "\(currency.symbol)\(String(format: "%.2f", value))"
    }
}
