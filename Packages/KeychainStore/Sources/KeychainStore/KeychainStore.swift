//
//  KeychainStore.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import Foundation
import Security

public actor KeychainStore {
    private let service: String
    private let account: String

    public init(service: String = "com.capabilitiestodo.app", account: String = "userToken") {
        self.service = service
        self.account = account
    }

    // MARK: - Public Methods

    public func save(token: String) throws {
        let data = Data(token.utf8)

        // Check if item exists
        if try exists() {
            // Update existing item
            let query = makeQuery()
            let attributes: [String: Any] = [
                kSecValueData as String: data
            ]

            let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
            guard status == errSecSuccess else {
                throw KeychainError.unableToUpdate(status)
            }
        } else {
            // Add new item
            var query = makeQuery()
            query[kSecValueData as String] = data

            let status = SecItemAdd(query as CFDictionary, nil)
            guard status == errSecSuccess else {
                throw KeychainError.unableToSave(status)
            }
        }
    }

    public func load() throws -> String? {
        var query = makeQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else {
            throw KeychainError.unableToLoad(status)
        }

        guard let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            throw KeychainError.invalidData
        }

        return token
    }

    public func delete() throws {
        let query = makeQuery()
        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainError.unableToDelete(status)
        }
    }

    // MARK: - Private Methods

    private func exists() throws -> Bool {
        var query = makeQuery()
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        let status = SecItemCopyMatching(query as CFDictionary, nil)

        if status == errSecItemNotFound {
            return false
        }

        guard status == errSecSuccess else {
            throw KeychainError.unableToCheck(status)
        }

        return true
    }

    private func makeQuery() -> [String: Any] {
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}

// MARK: - KeychainError

public enum KeychainError: Error, LocalizedError {
    case unableToSave(OSStatus)
    case unableToUpdate(OSStatus)
    case unableToLoad(OSStatus)
    case unableToDelete(OSStatus)
    case unableToCheck(OSStatus)
    case invalidData

    public var errorDescription: String? {
        switch self {
        case .unableToSave(let status):
            return "Unable to save to keychain. Status: \(status)"
        case .unableToUpdate(let status):
            return "Unable to update keychain. Status: \(status)"
        case .unableToLoad(let status):
            return "Unable to load from keychain. Status: \(status)"
        case .unableToDelete(let status):
            return "Unable to delete from keychain. Status: \(status)"
        case .unableToCheck(let status):
            return "Unable to check keychain. Status: \(status)"
        case .invalidData:
            return "Invalid data in keychain"
        }
    }
}
