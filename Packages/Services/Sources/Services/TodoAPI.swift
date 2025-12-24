//
//  TodoAPI.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import Models

public struct TodoAPI: Sendable {
    public var load: @Sendable () async throws -> [Todo]
    public var add: @Sendable (_ title: String) async throws -> Todo
    public var toggleDone: @Sendable (_ id: UUID) async throws -> Todo
    public var delete: @Sendable (_ id: UUID) async throws -> Void

    private let httpClient: HTTPClient

    public init(
        httpClient: HTTPClient,
        load: @escaping @Sendable () async throws -> [Todo],
        add: @escaping @Sendable (_ title: String) async throws -> Todo,
        toggleDone: @escaping @Sendable (_ id: UUID) async throws -> Todo,
        delete: @escaping @Sendable (_ id: UUID) async throws -> Void
    ) {
        self.httpClient = httpClient
        self.load = load
        self.add = add
        self.toggleDone = toggleDone
        self.delete = delete
    }
}

extension TodoAPI {
    public static func make(httpClient: HTTPClient) -> TodoAPI {
        TodoAPI(
            httpClient: httpClient,
            load: {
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
            },
            add: { title in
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
            },
            toggleDone: { id in
                let response = try await httpClient.put(path: "todos/\(id.uuidString)")
                let todoData = try response.decode([String: Any].self)

                guard let idString = todoData["id"] as? String,
                      let id = UUID(uuidString: idString),
                      let title = todoData["title"] as? String,
                      let isDone = todoData["isDone"] as? Bool else {
                    throw HTTPError.badRequest
                }
                return Todo(id: id, title: title, isDone: isDone)
            },
            delete: { id in
                _ = try await httpClient.delete(path: "todos/\(id.uuidString)")
            }
        )
    }

    public static let live = make(httpClient: .fake)

    public static let mock = TodoAPI(
        httpClient: .fake,
        load: { [
            .init(id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!, title: "Mock: Apprendre Swift Concurrency", isDone: false),
            .init(id: UUID(uuidString: "11111111-2222-3333-4444-555555555555")!, title: "Mock: Ranger le bureau", isDone: true)
        ]},
        add: { title in .init(id: UUID(), title: "Mock: \(title)", isDone: false) },
        toggleDone: { id in .init(id: id, title: "Mock toggled", isDone: true) },
        delete: { _ in }
    )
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
