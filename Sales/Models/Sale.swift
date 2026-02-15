//
//  Sale.swift
//  Sales
//
//  Created for Simple Sales Recorder.
//

import Foundation
import SwiftData

@Model
final class Sale {
    var date: Date
    var createdAt: Date

    var customer: Customer?

    @Relationship(deleteRule: .cascade, inverse: \SaleLineItem.sale)
    var lineItems: [SaleLineItem] = []

    init(date: Date = Date(), customer: Customer? = nil, createdAt: Date = Date()) {
        self.date = date
        self.customer = customer
        self.createdAt = createdAt
    }

    var totalSaleSum: Double {
        lineItems.reduce(0) { $0 + $1.lineTotalSale }
    }

    var totalCostSum: Double {
        lineItems.reduce(0) { $0 + $1.lineTotalCost }
    }

    var profitLoss: Double {
        totalSaleSum - totalCostSum
    }
}
