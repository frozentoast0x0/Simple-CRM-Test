//
//  SaleLineItem.swift
//  Sales
//
//  Created for Simple Sales Recorder.
//

import Foundation
import SwiftData

@Model
final class SaleLineItem {
    var quantity: Int
    var unitSalePrice: Double
    var unitCostPrice: Double
    var productName: String // snapshot for display even if product deleted

    var product: Product?
    var sale: Sale?

    init(quantity: Int, unitSalePrice: Double, unitCostPrice: Double, productName: String, product: Product? = nil) {
        self.quantity = quantity
        self.unitSalePrice = unitSalePrice
        self.unitCostPrice = unitCostPrice
        self.productName = productName
        self.product = product
    }

    var lineTotalSale: Double { Double(quantity) * unitSalePrice }
    var lineTotalCost: Double { Double(quantity) * unitCostPrice }
    var lineProfit: Double { lineTotalSale - lineTotalCost }
}
