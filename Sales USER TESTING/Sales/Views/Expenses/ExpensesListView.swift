//
//  ExpensesListView.swift
//  Sales
//
//  Simple Sales Recorder - Expenses list.
//

import SwiftUI
import SwiftData
import Combine

struct ExpensesListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @ObservedObject private var settings = AppSettings.shared
    @State private var showAddExpense = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                if expenses.isEmpty {
                    ContentUnavailableView {
                        Label("No Expenses", systemImage: "arrow.down.circle")
                    } description: {
                        Text("Tap Add Expense to record your first expense.")
                    }
                } else {
                    List {
                        ForEach(expenses) { expense in
                            NavigationLink {
                                ExpenseDetailView(expense: expense)
                            } label: {
                                ExpenseRowView(expense: expense, formattedMoney: settings.formattedMoney)
                            }
                            .listRowBackground(AppTheme.cardBackground)
                            .listRowSeparatorTint(AppTheme.secondaryText.opacity(0.3))
                        }
                        .onDelete(perform: deleteExpenses)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Expenses")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddExpense = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(AppTheme.profitGreen)
                    }
                }
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView()
            }
        }
    }

    private func deleteExpenses(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(expenses[index])
            }
        }
    }
}

struct ExpenseRowView: View {
    let expense: Expense
    let formattedMoney: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(expense.title)
                .font(.headline)
            HStack {
                Text(expense.date, style: .date)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
                if !expense.category.isEmpty {
                    Text("· \(expense.category)")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Spacer()
                Text(formattedMoney(expense.amount))
                    .font(.subheadline.weight(.semibold))
            }
        }
        .padding(.vertical, 4)
    }
}

struct ExpenseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var expense: Expense
    @ObservedObject private var settings = AppSettings.shared
    @State private var showEdit = false

    var body: some View {
        List {
            Section("Details") {
                Text(expense.title)
                Text(settings.formattedMoney(expense.amount))
                Text(expense.date, style: .date)
                Text(expense.category)
                if !expense.notes.isEmpty {
                    Text(expense.notes)
                }
            }
            .listRowBackground(AppTheme.cardBackground)
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle(expense.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEdit = true }
                    .foregroundStyle(AppTheme.accent)
            }
            ToolbarItem(placement: .destructiveAction) {
                Button(role: .destructive) {
                    modelContext.delete(expense)
                    dismiss()
                } label: {
                    Image(systemName: "trash")
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditExpenseView(expense: expense)
        }
    }
}
