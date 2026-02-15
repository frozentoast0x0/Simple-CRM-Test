//
//  Customer.swift
//  Sales
//
//  Created for Simple Sales Recorder.
//

import Foundation
import SwiftData

@Model
final class Customer {
    var name: String
    var email: String
    var address: String
    var city: String
    var state: String
    var country: String
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Sale.customer)
    var sales: [Sale]?

    init(name: String, email: String, address: String, city: String, state: String, country: String, createdAt: Date = Date()) {
        self.name = name
        self.email = email
        self.address = address
        self.city = city
        self.state = state
        self.country = country
        self.createdAt = createdAt
    }

    var displayAddress: String {
        [address, city, state, country].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
