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
    public var signUp: @Sendable (_ email: String, _ password: String, _ name: String) async throws -> Token
    public var fetchMe: @Sendable (_ token: Token) async throws -> User

    private let httpClient: HTTPClient

    public init(
        httpClient: HTTPClient,
        login: @escaping @Sendable (_ email: String, _ password: String) async throws -> Token,
        signUp: @escaping @Sendable (_ email: String, _ password: String, _ name: String) async throws -> Token,
        fetchMe: @escaping @Sendable (_ token: Token) async throws -> User
    ) {
        self.httpClient = httpClient
        self.login = login
        self.signUp = signUp
        self.fetchMe = fetchMe
    }
}

extension AuthClient {
    public static func make(httpClient: HTTPClient) -> AuthClient {
        AuthClient(
            httpClient: httpClient,
            login: { email, password in
                let body = [
                    "email": email,
                    "password": password
                ]
                let response = try await httpClient.post(path: "auth/login", json: body)
                let tokenData = try response.decode([String: String].self)
                guard let tokenValue = tokenData["token"] else {
                    throw HTTPError.badRequest
                }
                return Token(value: tokenValue)
            },
            signUp: { email, password, name in
                let body = [
                    "email": email,
                    "password": password,
                    "name": name
                ]
                let response = try await httpClient.post(path: "auth/signup", json: body)
                let tokenData = try response.decode([String: String].self)
                guard let tokenValue = tokenData["token"] else {
                    throw HTTPError.badRequest
                }
                return Token(value: tokenValue)
            },
            fetchMe: { token in
                let headers = ["Authorization": "Bearer \(token.value)"]
                let response = try await httpClient.get(path: "auth/me", headers: headers)
                let userData = try response.decode([String: String].self)
                guard let idString = userData["id"],
                      let id = UUID(uuidString: idString),
                      let email = userData["email"],
                      let name = userData["name"] else {
                    throw HTTPError.badRequest
                }
                return User(id: id, email: email, name: name)
            }
        )
    }

    public static let live = make(httpClient: .fake)

    public static let mock = AuthClient(
        httpClient: .fake,
        login: { email, _ in
            Token(value: "mock-token-123")
        },
        signUp: { email, _, name in
            Token(value: "mock-token-456")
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
