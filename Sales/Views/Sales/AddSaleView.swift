//
//  AddSaleView.swift
//  Sales
//
//  Add Sale: Date, Customer, Line Items (Product, Qty, Unit Sale/Cost, Profit), Totals.
//  Layout matches New Sale form with app theme.
//

import SwiftUI
import SwiftData
import Combine

struct SaleLineInput: Identifiable {
    var id = UUID()
    var product: Product?
    var quantity: Int
    var unitSalePrice: Double
    var unitCostPrice: Double
    var productName: String { product?.name ?? "Select product" }
    var lineProfit: Double { Double(quantity) * (unitSalePrice - unitCostPrice) }
    var lineTotalSale: Double { Double(quantity) * unitSalePrice }
    var lineTotalCost: Double { Double(quantity) * unitCostPrice }
}

// MARK: - Styled form elements (app theme)

private struct FormLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.primary)
    }
}

private struct FormFieldBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(white: 0.18))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
    }
}

private struct LineItemCard: View {
    @Binding var line: SaleLineInput
    let products: [Product]
    @ObservedObject var settings: AppSettings
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Product dropdown
            VStack(alignment: .leading, spacing: 6) {
                FormLabel(text: "Product")
                Menu {
                    Button("Select Product") { line.product = nil }
                    ForEach(products, id: \.persistentModelID) { p in
                        Button(p.name) {
                            line.product = p
                            line.unitSalePrice = p.salePrice
                            line.unitCostPrice = p.costPrice
                        }
                    }
                } label: {
                    HStack {
                        Text(line.product?.name ?? "Select Product")
                            .foregroundStyle(line.product == nil ? AppTheme.secondaryText : .primary)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .modifier(FormFieldBackground())
                }
            }

            // Qty + Unit Sale
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    FormLabel(text: "Qty")
                    TextField("1", value: $line.quantity, format: .number)
                        .keyboardType(.numberPad)
                        .textFieldStyle(PillTextFieldStyle())
                }
                .frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 6) {
                    FormLabel(text: "Unit Sale")
                    TextField("0.00", value: $line.unitSalePrice, format: .number)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(PillTextFieldStyle())
                }
                .frame(maxWidth: .infinity)
            }

            // Unit Cost + Profit (calculated, green)
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    FormLabel(text: "Unit Cost")
                    TextField("0.00", value: $line.unitCostPrice, format: .number)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(PillTextFieldStyle())
                }
                .frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 6) {
                    FormLabel(text: "Profit")
                    Text(settings.formattedMoney(line.lineProfit))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.profitGreen)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(AppTheme.profitGreen.opacity(0.2))
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                }
                .frame(maxWidth: .infinity)
            }

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.body)
                    .foregroundStyle(AppTheme.lossRed)
                    .frame(maxWidth: .infinity)
            }
            .padding(.top, 4)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.cardRadius)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }
}

struct AddSaleView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Product.name) private var products: [Product]
    @Query(sort: \Customer.name) private var customers: [Customer]
    @ObservedObject private var settings = AppSettings.shared

    @State private var date = Date()
    @State private var selectedCustomer: Customer?
    @State private var lineInputs: [SaleLineInput] = [SaleLineInput(product: nil, quantity: 1, unitSalePrice: 0, unitCostPrice: 0)]
    @State private var showAddCustomer = false
    @State private var showDatePicker = false

    private static var dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private var totalSaleSum: Double { lineInputs.reduce(0) { $0 + $1.lineTotalSale } }
    private var totalCostSum: Double { lineInputs.reduce(0) { $0 + $1.lineTotalCost } }
    private var profitSum: Double { totalSaleSum - totalCostSum }

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    Text("New Sale")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    // Date
                    VStack(alignment: .leading, spacing: 8) {
                        FormLabel(text: "Date")
                        Button {
                            showDatePicker = true
                        } label: {
                            HStack {
                                Text(Self.dateFormatter.string(from: date))
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "calendar")
                                    .font(.body)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            .modifier(FormFieldBackground())
                        }
                        .buttonStyle(.plain)
                    }

                    // Customer
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            FormLabel(text: "Customer")
                            Spacer()
                            Button("Add new customer") {
                                showAddCustomer = true
                            }
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.accent)
                        }
                        Menu {
                            Button("Select Customer") { selectedCustomer = nil }
                            ForEach(customers, id: \.persistentModelID) { c in
                                Button(c.name) { selectedCustomer = c }
                            }
                        } label: {
                            HStack {
                                Text(selectedCustomer?.name ?? "Select Customer")
                                    .foregroundStyle(selectedCustomer == nil ? AppTheme.secondaryText : .primary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            .modifier(FormFieldBackground())
                        }
                    }

                    // Line Items
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Line Items")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            Spacer()
                            Button("+ Add product") {
                                lineInputs.append(SaleLineInput(product: nil, quantity: 1, unitSalePrice: 0, unitCostPrice: 0))
                            }
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.accent)
                        }

                        ForEach(lineInputs.indices, id: \.self) { index in
                            LineItemCard(line: $lineInputs[index], products: products, settings: settings) {
                                if lineInputs.count > 1 {
                                    lineInputs.remove(at: index)
                                }
                            }
                        }
                    }

                    // Summary
                    VStack(alignment: .leading, spacing: 10) {
                        summaryRow("Total Sale (sum)", value: settings.formattedMoney(totalSaleSum), isProfit: false)
                        summaryRow("Total Cost (sum)", value: settings.formattedMoney(totalCostSum), isProfit: false)
                        summaryRow("Profit (sum)", value: settings.formattedMoney(profitSum), isProfit: true)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppTheme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))

                    // Action buttons
                    HStack(spacing: 16) {
                        Button("Cancel") {
                            dismiss()
                        }
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.cardBackgroundLight)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))

                        Button("Complete Sale") {
                            save()
                        }
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .padding()
            }
        }
        .sheet(isPresented: $showAddCustomer) {
            AddCustomerView {
                showAddCustomer = false
            }
        }
        .sheet(isPresented: $showDatePicker) {
            VStack(spacing: 20) {
                Text("Select Date")
                    .font(.headline)
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .datePickerStyle(.graphical)
                Button("Done") { showDatePicker = false }
                    .font(.headline)
                    .foregroundStyle(AppTheme.accent)
            }
            .padding()
            .presentationDetents([.medium])
            .presentationBackground(AppTheme.cardBackground)
        }
    }

    private func summaryRow(_ label: String, value: String, isProfit: Bool) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.primary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(isProfit ? .semibold : .regular))
                .foregroundStyle(isProfit ? AppTheme.profitGreen : .primary)
        }
    }

    private func save() {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day], from: date)
        let dateOnly = cal.date(from: comps) ?? date
        let sale = Sale(date: dateOnly, customer: selectedCustomer)
        modelContext.insert(sale)
        for line in lineInputs {
            guard line.quantity > 0, (line.unitSalePrice != 0 || line.unitCostPrice != 0) else { continue }
            let productName = line.product?.name ?? "Item"
            let item = SaleLineItem(
                quantity: line.quantity,
                unitSalePrice: line.unitSalePrice,
                unitCostPrice: line.unitCostPrice,
                productName: productName,
                product: line.product
            )
            item.sale = sale
            sale.lineItems.append(item)
            modelContext.insert(item)
            if let p = line.product {
                p.inventoryStock -= line.quantity
            }
        }
        try? modelContext.save()
        dismiss()
    }
}
