//
//  AddExpenseView.swift
//  Sales
//
//  Add Expense: Title, Amount, Date, Category, Notes.
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amount: Double = 0
    @State private var date = Date()
    @State private var category = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                Form {
                    Section("Expense") {
                        TextField("Expense Title", text: $title)
                        TextField("Amount", value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                        TextField("Category", text: $category)
                        TextField("Notes", text: $notes, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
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
        let expense = Expense(
            title: title.isEmpty ? "Untitled" : title,
            amount: amount,
            date: date,
            category: category,
            notes: notes
        )
        modelContext.insert(expense)
        try? modelContext.save()
        dismiss()
    }
}

struct EditExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var expense: Expense

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                Form {
                    Section("Expense") {
                        TextField("Expense Title", text: $expense.title)
                        TextField("Amount", value: $expense.amount, format: .number)
                            .keyboardType(.decimalPad)
                        DatePicker("Date", selection: $expense.date, displayedComponents: .date)
                        TextField("Category", text: $expense.category)
                        TextField("Notes", text: $expense.notes, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Expense")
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
