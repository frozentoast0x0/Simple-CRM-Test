//
//  LoginView.swift
//  Sales
//
//  Simple Sales Recorder - Login.
//

import SwiftUI
import Combine

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var showRegister = false
    var onSuccess: () -> Void

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 8) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.system(size: 56))
                            .foregroundStyle(AppTheme.profitGreen)
                        Text("Simple Sales Recorder")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                        Text("Track sales, customers & expenses")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .padding(.top, 48)

                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)

                        SecureField("Password", text: $password)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.password)

                        if let err = errorMessage {
                            Text(err)
                                .font(.caption)
                                .foregroundStyle(AppTheme.lossRed)
                        }

                        Button(action: login) {
                            Text("Log In")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(AppTheme.profitGreen)
                                .foregroundStyle(.black)
                                .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                        }
                        .padding(.top, 8)

                        Button("Create account") {
                            showRegister = true
                        }
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.accent)
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showRegister) {
            RegisterView(onSuccess: {
                showRegister = false
                onSuccess()
            })
        }
    }

    private func login() {
        errorMessage = nil
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Enter email and password"
            return
        }
        if let stored = KeychainService.shared.getCredentials() {
            if stored.email == email && stored.password == password {
                onSuccess()
                return
            }
        }
        errorMessage = "Invalid email or password. Create an account if you haven't."
    }
}
