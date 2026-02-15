//
//  DataExportImport.swift
//  Sales
//
//  Created for Simple Sales Recorder. CSV import/export.
//

import Foundation
import SwiftData
import UniformTypeIdentifiers

struct DataExportImport {

    static func exportToCSV(products: [Product], customers: [Customer], sales: [Sale], expenses: [Expense]) -> String {
        var csv = ""

        csv += "Products\n"
        csv += "Name,Inventory Stock,Sale Price,Cost Price\n"
        for p in products {
            csv += "\(escapeCSV(p.name)),\(p.inventoryStock),\(p.salePrice),\(p.costPrice)\n"
        }
        csv += "\n"

        csv += "Customers\n"
        csv += "Name,Email,Address,City,State,Country\n"
        for c in customers {
            csv += "\(escapeCSV(c.name)),\(escapeCSV(c.email)),\(escapeCSV(c.address)),\(escapeCSV(c.city)),\(escapeCSV(c.state)),\(escapeCSV(c.country))\n"
        }
        csv += "\n"

        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        csv += "Expenses\n"
        csv += "Title,Amount,Date,Category,Notes\n"
        for e in expenses {
            csv += "\(escapeCSV(e.title)),\(e.amount),\(dateFormatter.string(from: e.date)),\(escapeCSV(e.category)),\(escapeCSV(e.notes))\n"
        }
        csv += "\n"

        csv += "Sales\n"
        csv += "Date,Customer,Total Sale,Total Cost,Profit/Loss\n"
        for s in sales {
            let custName = s.customer?.name ?? ""
            csv += "\(dateFormatter.string(from: s.date)),\(escapeCSV(custName)),\(s.totalSaleSum),\(s.totalCostSum),\(s.profitLoss)\n"
        }
        csv += "\n"

        csv += "Sale Line Items\n"
        csv += "Sale Date,Product Name,Quantity,Unit Sale Price,Unit Cost Price,Line Profit\n"
        for s in sales {
            for item in s.lineItems {
                csv += "\(dateFormatter.string(from: s.date)),\(escapeCSV(item.productName)),\(item.quantity),\(item.unitSalePrice),\(item.unitCostPrice),\(item.lineProfit)\n"
            }
        }

        return csv
    }

    private static func escapeCSV(_ s: String) -> String {
        if s.contains(",") || s.contains("\"") || s.contains("\n") {
            return "\"\(s.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return s
    }

    static func importFromCSV(_ csv: String, modelContext: ModelContext) throws {
        let lines = csv.components(separatedBy: .newlines)
        var i = 0

        while i < lines.count {
            let line = lines[i]
            if line.isEmpty { i += 1; continue }

            if line == "Products" {
                i += 1
                if i < lines.count { _ = lines[i]; i += 1 } // header
                while i < lines.count && !lines[i].isEmpty {
                    let parts = parseCSVLine(lines[i])
                    if parts.count >= 4, let stock = Int(parts[1]), let sale = Double(parts[2]), let cost = Double(parts[3]) {
                        let p = Product(name: parts[0], inventoryStock: stock, salePrice: sale, costPrice: cost)
                        modelContext.insert(p)
                    }
                    i += 1
                }
                i += 1
                continue
            }

            if line == "Customers" {
                i += 1
                if i < lines.count { _ = lines[i]; i += 1 }
                while i < lines.count && !lines[i].isEmpty {
                    let parts = parseCSVLine(lines[i])
                    if parts.count >= 6 {
                        let c = Customer(name: parts[0], email: parts[1], address: parts[2], city: parts[3], state: parts[4], country: parts[5])
                        modelContext.insert(c)
                    }
                    i += 1
                }
                i += 1
                continue
            }

            if line == "Expenses" {
                i += 1
                if i < lines.count { _ = lines[i]; i += 1 }
                let dateFormatter = ISO8601DateFormatter()
                dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                while i < lines.count && !lines[i].isEmpty {
                    let parts = parseCSVLine(lines[i])
                    if parts.count >= 5, let amt = Double(parts[1]), let date = dateFormatter.date(from: parts[2]) ?? ISO8601DateFormatter().date(from: parts[2]) {
                        let e = Expense(title: parts[0], amount: amt, date: date, category: parts[3], notes: parts[4])
                        modelContext.insert(e)
                    }
                    i += 1
                }
                i += 1
                continue
            }

            i += 1
        }
        try modelContext.save()
    }

    private static func parseCSVLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false
        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if (char == "," && !inQuotes) {
                result.append(current.trimmingCharacters(in: .whitespaces))
                current = ""
            } else {
                current.append(char)
            }
        }
        result.append(current.trimmingCharacters(in: .whitespaces))
        return result
    }
}
