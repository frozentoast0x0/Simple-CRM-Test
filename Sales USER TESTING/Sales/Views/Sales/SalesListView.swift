//
//  SalesListView.swift
//  Sales
//
//  Simple Sales Recorder - Sales list.
//

import SwiftUI
import SwiftData
import Combine

struct SalesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Sale.date, order: .reverse) private var sales: [Sale]
    @ObservedObject private var settings = AppSettings.shared
    @State private var showAddSale = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                if sales.isEmpty {
                    ContentUnavailableView {
                        Label("No Sales", systemImage: "cart")
                    } description: {
                        Text("Tap Add Sale to record your first sale.")
                    }
                } else {
                    List {
                        ForEach(sales) { sale in
                            NavigationLink {
                                SaleDetailView(sale: sale)
                            } label: {
                                SaleRowView(sale: sale, formattedMoney: settings.formattedMoney)
                            }
                            .listRowBackground(AppTheme.cardBackground)
                            .listRowSeparatorTint(AppTheme.secondaryText.opacity(0.3))
                        }
                        .onDelete(perform: deleteSales)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Sales")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddSale = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.profitGreen)
                    }
                }
            }
            .sheet(isPresented: $showAddSale) {
                AddSaleView()
            }
        }
    }

    private func deleteSales(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(sales[index])
            }
        }
    }
}

struct SaleRowView: View {
    let sale: Sale
    let formattedMoney: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(sale.date, style: .date)
                .font(.headline)
            if let c = sale.customer {
                Text(c.name)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            HStack {
                Text(formattedMoney(sale.totalSaleSum))
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Text(formattedMoney(sale.profitLoss))
                    .font(.subheadline)
                    .foregroundStyle(sale.profitLoss >= 0 ? AppTheme.profitGreen : AppTheme.lossRed)
            }
        }
        .padding(.vertical, 4)
    }
}

struct SaleDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var sale: Sale
    @ObservedObject private var settings = AppSettings.shared
    @State private var showEdit = false

    var body: some View {
        List {
            Section("Date") {
                Text(sale.date, style: .date)
            }
            .listRowBackground(AppTheme.cardBackground)
            if let c = sale.customer {
                Section("Customer") {
                    Text(c.name)
                    if !c.email.isEmpty { Text(c.email) }
                }
                .listRowBackground(AppTheme.cardBackground)
            }
            Section("Items") {
                ForEach(sale.lineItems) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.productName)
                            Text("Qty: \(item.quantity)")
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                        Spacer()
                        Text(settings.formattedMoney(item.lineTotalSale))
                        Text(settings.formattedMoney(item.lineProfit))
                            .foregroundStyle(item.lineProfit >= 0 ? AppTheme.profitGreen : AppTheme.lossRed)
                    }
                    .listRowBackground(AppTheme.cardBackground)
                }
            }
            Section("Totals") {
                HStack {
                    Text("Total Sale")
                    Spacer()
                    Text(settings.formattedMoney(sale.totalSaleSum))
                }
                HStack {
                    Text("Total Cost")
                    Spacer()
                    Text(settings.formattedMoney(sale.totalCostSum))
                }
                HStack {
                    Text("Profit/Loss")
                    Spacer()
                    Text(settings.formattedMoney(sale.profitLoss))
                        .foregroundStyle(sale.profitLoss >= 0 ? AppTheme.profitGreen : AppTheme.lossRed)
                }
            }
            .listRowBackground(AppTheme.cardBackground)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle("Sale Details")
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    modelContext.delete(sale)
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
    }
}
