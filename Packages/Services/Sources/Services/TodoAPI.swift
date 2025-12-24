//
//  TodoAPI.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Models

public struct TodoAPI: Sendable {
    private let httpClient: HTTPClient

    public init(httpClient: HTTPClient) {
        self.httpClient = httpClient
    }

    public func load() async throws -> [Todo] {
        let response = try await httpClient.get(path: "todos")
        let todosData = try response.decode([[String: Any]].self)

        return try todosData.map { todoDict in
            guard let idString = todoDict["id"] as? String,
                  let id = UUID(uuidString: idString),
                  let title = todoDict["title"] as? String,
                  let isDone = todoDict["isDone"] as? Bool else {
                throw HTTPError.badRequest
            }
            return Todo(id: id, title: title, isDone: isDone)
        }
    }

    public func add(title: String) async throws -> Todo {
        let body = ["title": title]
        let response = try await httpClient.post(path: "todos", json: body)
        let todoData = try response.decode([String: Any].self)

        guard let idString = todoData["id"] as? String,
              let id = UUID(uuidString: idString),
              let title = todoData["title"] as? String,
              let isDone = todoData["isDone"] as? Bool else {
            throw HTTPError.badRequest
        }
        return Todo(id: id, title: title, isDone: isDone)
    }

    public func toggleDone(id: UUID) async throws -> Todo {
        let response = try await httpClient.put(path: "todos/\(id.uuidString)")
        let todoData = try response.decode([String: Any].self)

        guard let idString = todoData["id"] as? String,
              let id = UUID(uuidString: idString),
              let title = todoData["title"] as? String,
              let isDone = todoData["isDone"] as? Bool else {
            throw HTTPError.badRequest
        }
        return Todo(id: id, title: title, isDone: isDone)
    }

    public func delete(id: UUID) async throws {
        _ = try await httpClient.delete(path: "todos/\(id.uuidString)")
    }
}

extension TodoAPI {
    public static let live = TodoAPI(httpClient: .fake)

    public static let mock = TodoAPI(httpClient: .fake)
}

// MARK: - JSON Decoding Helpers

extension HTTPResponse {
    fileprivate func decode(_ type: [[String: Any]].Type) throws -> [[String: Any]] {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            throw HTTPError.badRequest
        }
        return json
    }

    fileprivate func decode(_ type: [String: Any].Type) throws -> [String: Any] {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw HTTPError.badRequest
        }
        return json
    }
}
