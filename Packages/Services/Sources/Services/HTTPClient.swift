//
//  HTTPClient.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import Foundation

// MARK: - HTTP Types

public enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

public struct HTTPRequest: Sendable {
    public let method: HTTPMethod
    public let path: String
    public let headers: [String: String]
    public let body: Data?

    public init(
        method: HTTPMethod,
        path: String,
        headers: [String: String] = [:],
        body: Data? = nil
    ) {
        self.method = method
        self.path = path
        self.headers = headers
        self.body = body
    }
}

public struct HTTPResponse: Sendable {
    public let statusCode: Int
    public let data: Data
    public let headers: [String: String]

    public init(statusCode: Int, data: Data, headers: [String: String] = [:]) {
        self.statusCode = statusCode
        self.data = data
        self.headers = headers
    }
}

// MARK: - HTTPClient

public struct HTTPClient: Sendable {
    public var execute: @Sendable (HTTPRequest) async throws -> HTTPResponse

    public init(execute: @escaping @Sendable (HTTPRequest) async throws -> HTTPResponse) {
        self.execute = execute
    }
}

// MARK: - Convenience Methods

extension HTTPClient {
    public func get(
        path: String,
        headers: [String: String] = [:]
    ) async throws -> HTTPResponse {
        let request = HTTPRequest(method: .get, path: path, headers: headers)
        return try await execute(request)
    }

    public func post(
        path: String,
        headers: [String: String] = [:],
        body: Data? = nil
    ) async throws -> HTTPResponse {
        let request = HTTPRequest(method: .post, path: path, headers: headers, body: body)
        return try await execute(request)
    }

    public func put(
        path: String,
        headers: [String: String] = [:],
        body: Data? = nil
    ) async throws -> HTTPResponse {
        let request = HTTPRequest(method: .put, path: path, headers: headers, body: body)
        return try await execute(request)
    }

    public func delete(
        path: String,
        headers: [String: String] = [:]
    ) async throws -> HTTPResponse {
        let request = HTTPRequest(method: .delete, path: path, headers: headers)
        return try await execute(request)
    }
}

// MARK: - JSON Convenience

extension HTTPClient {
    public func post<T: Encodable>(
        path: String,
        headers: [String: String] = [:],
        json: T
    ) async throws -> HTTPResponse {
        var requestHeaders = headers
        requestHeaders["Content-Type"] = "application/json"

        let encoder = JSONEncoder()
        let body = try encoder.encode(json)

        return try await post(path: path, headers: requestHeaders, body: body)
    }

    public func put<T: Encodable>(
        path: String,
        headers: [String: String] = [:],
        json: T
    ) async throws -> HTTPResponse {
        var requestHeaders = headers
        requestHeaders["Content-Type"] = "application/json"

        let encoder = JSONEncoder()
        let body = try encoder.encode(json)

        return try await put(path: path, headers: requestHeaders, body: body)
    }
}

extension HTTPResponse {
    public func decode<T: Decodable>(_ type: T.Type) throws -> T {
        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }
}

// MARK: - Mock Implementation

extension HTTPClient {
    /// A fake HTTP client that simulates network requests without URLSession
    public static let fake = HTTPClient { request in
        // Simulate network delay based on method
        let delay: Duration = switch request.method {
        case .get: .milliseconds(200)
        case .post: .milliseconds(300)
        case .put: .milliseconds(250)
        case .delete: .milliseconds(150)
        }

        try await Task.sleep(for: delay)

        // Route the request to appropriate handler
        return try await handleFakeRequest(request)
    }

    private static func handleFakeRequest(_ request: HTTPRequest) async throws -> HTTPResponse {
        // Parse path components
        let pathComponents = request.path.split(separator: "/").map(String.init)

        // Route based on path
        switch (request.method, pathComponents.first) {
        // Auth endpoints
        case (.get, "auth"), (.post, "auth"):
            return try handleAuthRequest(request, pathComponents: pathComponents)

        // Todo endpoints
        case (.get, "todos"):
            return handleGetTodos()
        case (.post, "todos"):
            return try handleAddTodo(request)
        case (.put, "todos"):
            return try handleToggleTodo(pathComponents: pathComponents)
        case (.delete, "todos"):
            return handleDeleteTodo()

        default:
            throw HTTPError.notFound
        }
    }

    // MARK: - Auth Handlers

    private static func handleAuthRequest(_ request: HTTPRequest, pathComponents: [String]) throws -> HTTPResponse {
        guard pathComponents.count >= 2 else {
            throw HTTPError.badRequest
        }

        let endpoint = pathComponents[1]

        switch endpoint {
        case "login":
            return try handleLogin(request)
        case "signup":
            return try handleSignUp(request)
        case "me":
            return handleFetchMe(request)
        default:
            throw HTTPError.notFound
        }
    }

    private static func handleLogin(_ request: HTTPRequest) throws -> HTTPResponse {
        guard let body = request.body else {
            throw HTTPError.badRequest
        }

        let loginData = try JSONDecoder().decode([String: String].self, from: body)
        guard let password = loginData["password"] else {
            throw HTTPError.badRequest
        }

        // Validate password
        guard password == "password" else {
            throw HTTPError.unauthorized
        }

        let token = ["token": "mock-token-\(UUID().uuidString)"]
        let responseData = try JSONEncoder().encode(token)

        return HTTPResponse(statusCode: 200, data: responseData)
    }

    private static func handleSignUp(_ request: HTTPRequest) throws -> HTTPResponse {
        guard let body = request.body else {
            throw HTTPError.badRequest
        }

        let signUpData = try JSONDecoder().decode([String: String].self, from: body)
        guard let email = signUpData["email"],
              let password = signUpData["password"],
              let name = signUpData["name"],
              !email.isEmpty, !password.isEmpty, !name.isEmpty else {
            throw HTTPError.badRequest
        }

        guard password.count >= 6 else {
            throw HTTPError.invalidPassword
        }

        let token = ["token": "mock-token-\(UUID().uuidString)"]
        let responseData = try JSONEncoder().encode(token)

        return HTTPResponse(statusCode: 200, data: responseData)
    }

    private static func handleFetchMe(_ request: HTTPRequest) -> HTTPResponse {
        let user = [
            "id": UUID().uuidString,
            "email": "user@example.com",
            "name": "Todo User"
        ]
        let responseData = try! JSONEncoder().encode(user)

        return HTTPResponse(statusCode: 200, data: responseData)
    }

    // MARK: - Todo Handlers

    private static func handleGetTodos() -> HTTPResponse {
        let todos = [
            ["id": UUID().uuidString, "title": "Acheter du café", "isDone": false],
            ["id": UUID().uuidString, "title": "Finir le refacto", "isDone": false],
            ["id": UUID().uuidString, "title": "Ranger vaisselle", "isDone": false],
            ["id": UUID().uuidString, "title": "Nourrir le chat", "isDone": false]
        ] as [[String: Any]]

        let responseData = try! JSONSerialization.data(withJSONObject: todos)

        return HTTPResponse(statusCode: 200, data: responseData)
    }

    private static func handleAddTodo(_ request: HTTPRequest) throws -> HTTPResponse {
        guard let body = request.body else {
            throw HTTPError.badRequest
        }

        let todoData = try JSONDecoder().decode([String: String].self, from: body)
        guard let title = todoData["title"], !title.isEmpty else {
            throw HTTPError.badRequest
        }

        let todo = [
            "id": UUID().uuidString,
            "title": title,
            "isDone": false
        ] as [String: Any]

        let responseData = try! JSONSerialization.data(withJSONObject: todo)

        return HTTPResponse(statusCode: 201, data: responseData)
    }

    private static func handleToggleTodo(pathComponents: [String]) throws -> HTTPResponse {
        guard pathComponents.count >= 2 else {
            throw HTTPError.badRequest
        }

        let id = pathComponents[1]

        let todo = [
            "id": id,
            "title": "Updated (server)",
            "isDone": true
        ] as [String: Any]

        let responseData = try! JSONSerialization.data(withJSONObject: todo)

        return HTTPResponse(statusCode: 200, data: responseData)
    }

    private static func handleDeleteTodo() -> HTTPResponse {
        return HTTPResponse(statusCode: 204, data: Data())
    }
}

// MARK: - Errors

public enum HTTPError: Error, LocalizedError {
    case badRequest
    case unauthorized
    case notFound
    case invalidPassword

    public var errorDescription: String? {
        switch self {
        case .badRequest:
            return "Bad request"
        case .unauthorized:
            return "Invalid credentials"
        case .notFound:
            return "Not found"
        case .invalidPassword:
            return "Password must be at least 6 characters"
        }
    }
}
