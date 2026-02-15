//
//  Product.swift
//  Sales
//
//  Created for Simple Sales Recorder.
//

import Foundation
import SwiftData

@Model
final class Product {
    var name: String
    var inventoryStock: Int
    var salePrice: Double
    var costPrice: Double
    var detail: String?
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \SaleLineItem.product)
    var saleLineItems: [SaleLineItem]?

    init(name: String, inventoryStock: Int, salePrice: Double, costPrice: Double, detail: String? = nil, createdAt: Date = Date()) {
        self.name = name
        self.inventoryStock = inventoryStock
        self.salePrice = salePrice
        self.costPrice = costPrice
        self.detail = detail
        self.createdAt = createdAt
    }

    var totalUnitsSold: Int {
        saleLineItems?.reduce(0) { $0 + $1.quantity } ?? 0
    }
}
