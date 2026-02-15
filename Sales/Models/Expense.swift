//
//  Expense.swift
//  Sales
//
//  Created for Simple Sales Recorder.
//

import Foundation
import SwiftData

@Model
final class Expense {
    var title: String
    var amount: Double
    var date: Date
    var category: String
    var notes: String
    var createdAt: Date

    init(title: String, amount: Double, date: Date, category: String, notes: String, createdAt: Date = Date()) {
        self.title = title
        self.amount = amount
        self.date = date
        self.category = category
        self.notes = notes
        self.createdAt = createdAt
    }
}
