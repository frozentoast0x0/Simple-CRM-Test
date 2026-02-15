//
//  KeychainService.swift
//  Sales
//
//  Created for Simple Sales Recorder. Auth stored in Keychain.
//

import Foundation
import Security

enum KeychainError: Error {
    case duplicateItem
    case itemNotFound
    case unexpectedData
    case unhandledError(OSStatus)
}

final class KeychainService {
    static let shared = KeychainService()

    private let serviceName = "com.simplesalesrecorder.auth"
    private let accountEmailKey = "userEmail"
    private let accountPasswordKey = "userPassword"

    private init() {}

    func saveCredentials(email: String, password: String) throws {
        let emailData = email.data(using: .utf8)!
        let passwordData = password.data(using: .utf8)!

        try save(key: accountEmailKey, data: emailData)
        try save(key: accountPasswordKey, data: passwordData)
    }

    func getCredentials() -> (email: String, password: String)? {
        guard let emailData = get(key: accountEmailKey),
              let passwordData = get(key: accountPasswordKey),
              let email = String(data: emailData, encoding: .utf8),
              let password = String(data: passwordData, encoding: .utf8) else {
            return nil
        }
        return (email, password)
    }

    func isLoggedIn() -> Bool {
        getCredentials() != nil
    }

    func logout() {
        delete(key: accountEmailKey)
        delete(key: accountPasswordKey)
    }

    private func save(key: String, data: Data) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary) // Remove existing

        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw KeychainError.unhandledError(status)
        }
    }

    private func get(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }
        return data
    }

    private func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
