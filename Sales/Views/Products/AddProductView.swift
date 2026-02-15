//
//  AddProductView.swift
//  Sales
//
//  Add Product: Name, Inventory Stock, Sale Price, Cost Price.
//

import SwiftUI
import SwiftData

// MARK: - Shared form styling for Add Product

private struct ProductFormLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(.primary)
    }
}

private struct ProductFormFieldBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(white: 0.18))
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
    }
}

struct AddProductView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var details = ""
    @State private var inventoryStock: Int = 0
    @State private var salePrice: Double = 0
    @State private var costPrice: Double = 0

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    Text("New Product")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    // Product name
                    VStack(alignment: .leading, spacing: 8) {
                        ProductFormLabel(text: "Product Name")
                        TextField("", text: $name)
                            .modifier(ProductFormFieldBackground())
                    }

                    // Description
                    VStack(alignment: .leading, spacing: 8) {
                        ProductFormLabel(text: "Description")
                        TextEditor(text: $details)
                            .frame(minHeight: 90, maxHeight: 140)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(Color(white: 0.18))
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.pillRadius)
                                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
                            )
                    }

                    // Prices
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 8) {
                            ProductFormLabel(text: "Cost Price ($)")
                            TextField("0", value: $costPrice, format: .number)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(PillTextFieldStyle())
                        }
                        .frame(maxWidth: .infinity)

                        VStack(alignment: .leading, spacing: 8) {
                            ProductFormLabel(text: "Sell Price ($)")
                            TextField("0", value: $salePrice, format: .number)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(PillTextFieldStyle())
                        }
                        .frame(maxWidth: .infinity)
                    }

                    // Initial stock
                    VStack(alignment: .leading, spacing: 8) {
                        ProductFormLabel(text: "Initial Stock")
                        TextField("0", value: $inventoryStock, format: .number)
                            .keyboardType(.numberPad)
                            .textFieldStyle(PillTextFieldStyle())
                    }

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

                        Button("Create Product") {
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
    }

    private func save() {
        let product = Product(
            name: name.isEmpty ? "Unnamed" : name,
            inventoryStock: max(0, inventoryStock),
            salePrice: salePrice,
            costPrice: costPrice,
            detail: details.isEmpty ? nil : details
        )
        modelContext.insert(product)
        try? modelContext.save()
        dismiss()
    }
}

struct EditProductView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var product: Product

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                Form {
                    Section("Product") {
                        TextField("Name", text: $product.name)
                        TextField("Inventory Stock", value: $product.inventoryStock, format: .number)
                            .keyboardType(.numberPad)
                        TextField("Sale Price", value: $product.salePrice, format: .number)
                            .keyboardType(.decimalPad)
                        TextField("Cost Price", value: $product.costPrice, format: .number)
                            .keyboardType(.decimalPad)
                        TextField("Description", text: Binding(
                            get: { product.detail ?? "" },
                            set: { product.detail = $0.isEmpty ? nil : $0 }
                        ), axis: .vertical)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppTheme.accent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { product.inventoryStock = max(0, product.inventoryStock); try? modelContext.save(); dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.profitGreen)
                }
            }
        }
    }
}
