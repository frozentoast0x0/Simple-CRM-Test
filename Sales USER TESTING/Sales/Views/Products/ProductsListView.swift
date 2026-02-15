//
//  ProductsListView.swift
//  Sales
//
//  Simple Sales Recorder - Products list (prices and stock).
//

import SwiftUI
import SwiftData
import Combine

struct ProductsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Product.name) private var products: [Product]
    @ObservedObject private var settings = AppSettings.shared
    @State private var showAddProduct = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                if products.isEmpty {
                    ContentUnavailableView {
                        Label("No Products", systemImage: "cube.box")
                    } description: {
                        Text("Tap Add Product to add your first product.")
                    }
                } else {
                    List {
                        ForEach(products) { product in
                            NavigationLink {
                                ProductDetailView(product: product)
                            } label: {
                                ProductRowView(product: product, formattedMoney: settings.formattedMoney)
                            }
                            .listRowBackground(AppTheme.cardBackground)
                            .listRowSeparatorTint(AppTheme.secondaryText.opacity(0.3))
                        }
                        .onDelete(perform: deleteProducts)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Products")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddProduct = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.profitGreen)
                    }
                }
            }
            .sheet(isPresented: $showAddProduct) {
                AddProductView()
            }
        }
    }

    private func deleteProducts(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(products[index])
            }
        }
    }
}

struct ProductRowView: View {
    let product: Product
    let formattedMoney: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(product.name)
                .font(.headline)
            HStack {
                Text("Sale: \(formattedMoney(product.salePrice))")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                Text("Cost: \(formattedMoney(product.costPrice))")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                Spacer()
                Text("Stock: \(product.inventoryStock)")
                    .font(.subheadline.weight(.medium))
            }
        }
        .padding(.vertical, 4)
    }
}

struct ProductDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var product: Product
    @ObservedObject private var settings = AppSettings.shared
    @State private var showEdit = false

    var body: some View {
        List {
            Section("Product") {
                Text(product.name)
                Text("Stock: \(product.inventoryStock)")
                Text("Sale Price: \(settings.formattedMoney(product.salePrice))")
                Text("Cost Price: \(settings.formattedMoney(product.costPrice))")
                Text("Units Sold: \(product.totalUnitsSold)")
                if let d = product.detail, !d.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(d)
                }
            }
            .listRowBackground(AppTheme.cardBackground)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle(product.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEdit = true }
                    .foregroundStyle(AppTheme.accent)
            }
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    modelContext.delete(product)
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditProductView(product: product)
        }
    }
}
