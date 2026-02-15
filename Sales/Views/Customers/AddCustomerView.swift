//
//  AddCustomerView.swift
//  Sales
//
//  Add Customer: Name, Email, Address, City, State, Country.
//

import SwiftUI
import SwiftData

struct AddCustomerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var address = ""
    @State private var city = ""
    @State private var state = ""
    @State private var country = ""
    var onDismiss: () -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                Form {
                    Section("Contact") {
                        TextField("Name", text: $name)
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    Section("Address") {
                        TextField("Address", text: $address)
                        TextField("City", text: $city)
                        TextField("State", text: $state)
                        TextField("Country", text: $country)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add Customer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss(); onDismiss() }
                        .foregroundStyle(AppTheme.accent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.profitGreen)
                }
            }
        }
    }

    private func save() {
        let customer = Customer(
            name: name.isEmpty ? "Unnamed" : name,
            email: email,
            address: address,
            city: city,
            state: state,
            country: country
        )
        modelContext.insert(customer)
        try? modelContext.save()
        dismiss()
        onDismiss()
    }
}

struct EditCustomerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var customer: Customer

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                Form {
                    Section("Contact") {
                        TextField("Name", text: $customer.name)
                        TextField("Email", text: $customer.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    Section("Address") {
                        TextField("Address", text: $customer.address)
                        TextField("City", text: $customer.city)
                        TextField("State", text: $customer.state)
                        TextField("Country", text: $customer.country)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Customer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppTheme.accent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { try? modelContext.save(); dismiss() }
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.profitGreen)
                }
            }
        }
    }
}
