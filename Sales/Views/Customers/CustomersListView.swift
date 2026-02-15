//
//  CustomersListView.swift
//  Sales
//
//  Simple Sales Recorder - Customers list.
//

import SwiftUI
import SwiftData

struct CustomersListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Customer.name) private var customers: [Customer]
    @State private var showAddCustomer = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                if customers.isEmpty {
                    ContentUnavailableView {
                        Label("No Customers", systemImage: "person.2")
                    } description: {
                        Text("Tap Add Customer to add your first customer.")
                    }
                } else {
                    List {
                        ForEach(customers) { customer in
                            NavigationLink {
                                CustomerDetailView(customer: customer)
                            } label: {
                                CustomerRowView(customer: customer)
                            }
                            .listRowBackground(AppTheme.cardBackground)
                            .listRowSeparatorTint(AppTheme.secondaryText.opacity(0.3))
                        }
                        .onDelete(perform: deleteCustomers)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Customers")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddCustomer = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.profitGreen)
                    }
                }
            }
            .sheet(isPresented: $showAddCustomer) {
                AddCustomerView { showAddCustomer = false }
            }
        }
    }

    private func deleteCustomers(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(customers[index])
            }
        }
    }
}

struct CustomerRowView: View {
    let customer: Customer

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(customer.name)
                .font(.headline)
            if !customer.email.isEmpty {
                Text(customer.email)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            if !customer.displayAddress.isEmpty {
                Text(customer.displayAddress)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
    }
}

struct CustomerDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var customer: Customer
    @State private var showEdit = false

    var body: some View {
        List {
            Section("Contact") {
                Text(customer.name)
                Text(customer.email)
            }
            .listRowBackground(AppTheme.cardBackground)
            Section("Address") {
                Text(customer.address)
                Text(customer.city)
                Text(customer.state)
                Text(customer.country)
            }
            .listRowBackground(AppTheme.cardBackground)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle(customer.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEdit = true }
                    .foregroundStyle(AppTheme.accent)
            }
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    modelContext.delete(customer)
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditCustomerView(customer: customer)
        }
    }
}
