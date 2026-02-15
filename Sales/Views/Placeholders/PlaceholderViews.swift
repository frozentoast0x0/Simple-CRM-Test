//
//  PlaceholderViews.swift
//  Sales
//
//  Developer, Contact, FAQ - info to be added later.
//

import SwiftUI
import MessageUI

struct DeveloperView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Hello! My name is Sagar Singh, and I'm the developer of this app. If you enjoy using it and would like to support my work, please consider making a donation. Your support helps me continue improving the app and adding new features. This app will be free forever thats a promise ♥️")
                    .font(.body)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                // PayPal
                VStack(alignment: .leading, spacing: 12) {
                    Text("PayPal")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Image("PaypalQRCode")
                        .resizable()
                        .interpolation(.none)
                        .scaledToFit()
                        .frame(width: 180, height: 180)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
                    Link(destination: URL(string: "https://paypal.me/frozentoast0x0")!) {
                        HStack(spacing: 8) {
                            Image(systemName: "dollarsign.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                            Text("Donate")
                                .font(.headline.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(red: 0.01, green: 0.45, blue: 0.75))
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                    }
                    .buttonStyle(.plain)
                    Link("paypal.me/frozentoast0x0", destination: URL(string: "https://paypal.me/frozentoast0x0")!)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))

                // Bitcoin
                VStack(alignment: .leading, spacing: 8) {
                    Text("Bitcoin")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text("bc1qwra8h8qqelak2up963hs2yph8jhr72fmwdtqjj")
                        .font(.subheadline.monospaced())
                        .foregroundStyle(AppTheme.secondaryText)
                        .textSelection(.enabled)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))

                // Contact
                VStack(alignment: .leading, spacing: 8) {
                    Text("Contact")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Link("frozentoast0x0@gmail.com", destination: URL(string: "mailto:frozentoast0x0@gmail.com")!)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.accent)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))

                // Other ways to support
                VStack(alignment: .leading, spacing: 12) {
                    Text("If you can't donate, you can still support the app by:")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                    VStack(alignment: .leading, spacing: 8) {
                        Label("leaving a review ⭐⭐⭐⭐⭐", systemImage: "star.fill")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        Label("sharing it with friends", systemImage: "person.2.fill")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        Label("reporting bugs / suggesting features", systemImage: "ladybug.fill")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))

                Spacer(minLength: 32)
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("Developer")
    }
}

// MARK: - Mail composer (UIKit)

private struct MailComposeView: UIViewControllerRepresentable {
    let to: String
    let subject: String
    let body: String
    var onDismiss: () -> Void = {}

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let vc = MFMailComposeViewController()
        vc.mailComposeDelegate = context.coordinator
        vc.setToRecipients([to])
        vc.setSubject(subject)
        vc.setMessageBody(body, isHTML: false)
        return vc
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onDismiss: onDismiss) }

    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        var onDismiss: () -> Void
        init(onDismiss: @escaping () -> Void) { self.onDismiss = onDismiss }
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            onDismiss()
        }
    }
}

struct ContactView: View {
    private static let contactEmail = "frozentoast0x0@gmail.com"

    @State private var name = ""
    @State private var email = ""
    @State private var subject = ""
    @State private var message = ""
    @State private var showMailComposer = false
    @State private var showMailUnavailableAlert = false

    private var mailBody: String {
        var lines: [String] = []
        if !name.isEmpty { lines.append("Name: \(name)") }
        if !email.isEmpty { lines.append("Email: \(email)") }
        lines.append("")
        lines.append(message)
        return lines.joined(separator: "\n")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("For Suggestions, Feature Requests and Business Inquiry")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Name")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        TextField("Your name", text: $name)
                            .textFieldStyle(PillTextFieldStyle())
                            .textContentType(.name)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        TextField("your@email.com", text: $email)
                            .textFieldStyle(PillTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Subject")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        TextField("Subject", text: $subject)
                            .textFieldStyle(PillTextFieldStyle())
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Message")
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                        TextEditor(text: $message)
                            .frame(minHeight: 120)
                            .padding(12)
                            .background(Color(white: 0.18))
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.pillRadius)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    }
                    Button {
                        if MFMailComposeViewController.canSendMail() {
                            showMailComposer = true
                        } else {
                            showMailUnavailableAlert = true
                        }
                    } label: {
                        Text("Send Email")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(AppTheme.accent)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.pillRadius))
                    }
                    .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardRadius))
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("Contact")
        .sheet(isPresented: $showMailComposer) {
            MailComposeView(
                to: Self.contactEmail,
                subject: subject.isEmpty ? "Sales App – Contact" : subject,
                body: mailBody,
                onDismiss: { showMailComposer = false }
            )
        }
        .alert("Mail Not Available", isPresented: $showMailUnavailableAlert) {
            Button("OK", role: .cancel) {}
            Button("Open Mail") {
                let url = URL(string: "mailto:\(Self.contactEmail)?subject=\(subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&body=\(mailBody.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")")!
                UIApplication.shared.open(url)
            }
        } message: {
            Text("No mail account is set up. You can open the Mail app with your message pre-filled.")
        }
    }
}

struct FAQView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.background.ignoresSafeArea()
                ContentUnavailableView {
                    Label("FAQ", systemImage: "questionmark.circle")
                } description: {
                    Text("Info to be added later.")
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .navigationTitle("FAQ")
        }
    }
}
