//
//  AuthClient.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Models

public struct AuthClient: Sendable {
    private let httpClient: HTTPClient

    public init(httpClient: HTTPClient) {
        self.httpClient = httpClient
    }

    public func login(email: String, password: String) async throws -> Token {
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
    }

    public func signUp(email: String, password: String, name: String) async throws -> Token {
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
    }

    public func fetchMe(token: Token) async throws -> User {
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
}

extension AuthClient {
    public static let live = AuthClient(httpClient: .fake)

    public static let mock = AuthClient(httpClient: .fake)
}
