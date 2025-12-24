//
//  AuthClient.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Models

public struct AuthClient: Sendable {
    public var login: @Sendable (_ email: String, _ password: String) async throws -> Token
    public var fetchMe: @Sendable (_ token: Token) async throws -> User

    public init(
        login: @escaping @Sendable (_ email: String, _ password: String) async throws -> Token,
        fetchMe: @escaping @Sendable (_ token: Token) async throws -> User
    ) {
        self.login = login
        self.fetchMe = fetchMe
    }
}

extension AuthClient {
    public static let live = AuthClient(
        login: { email, password in
            try await Task.sleep(for: .milliseconds(500))
            // Simple mock validation
            guard password == "password" else {
                throw NSError(domain: "AuthError", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid credentials"])
            }
            return Token(value: "mock-token-\(UUID().uuidString)")
        },
        fetchMe: { token in
            try await Task.sleep(for: .milliseconds(200))
            return User(
                id: UUID(),
                email: "user@example.com",
                name: "Todo User"
            )
        }
    )

    public static let mock = AuthClient(
        login: { email, _ in
            Token(value: "mock-token-123")
        },
        fetchMe: { _ in
            User(
                id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
                email: "mock@example.com",
                name: "Mock User"
            )
        }
    )
}
