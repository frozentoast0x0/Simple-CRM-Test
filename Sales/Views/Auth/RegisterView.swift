//
//  RegisterView.swift
//  Sales
//
//  Simple Sales Recorder - Register.
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?
    var onSuccess: () -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        TextField("Full Name", text: $name)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.name)

                        TextField("Email", text: $email)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)

                        SecureField("Password", text: $password)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.newPassword)

                        SecureField("Confirm Password", text: $confirmPassword)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.newPassword)

                        if let err = errorMessage {
                            Text(err)
                                .font(.caption)
                                .foregroundStyle(AppTheme.lossRed)
                        }

                        Button("Create Account") {
                            register()
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(AppTheme.profitGreen)
                        .foregroundStyle(.black)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                        .padding(.top, 8)
                    }
                    .padding(24)
                }
            }
            .navigationTitle("Create Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
    }

    private func register() {
        errorMessage = nil
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Fill all fields"
            return
        }
        guard password == confirmPassword else {
            errorMessage = "Passwords don't match"
            return
        }
        do {
            try KeychainService.shared.saveCredentials(email: email, password: password)
            onSuccess()
        } catch {
            errorMessage = "Could not save account. Try again."
        }
    }
}
