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

    public init(
        load: @escaping @Sendable () async throws -> [Todo],
        add: @escaping @Sendable (_ title: String) async throws -> Todo,
        toggleDone: @escaping @Sendable (_ id: UUID) async throws -> Todo,
        delete: @escaping @Sendable (_ id: UUID) async throws -> Void
    ) {
        self.load = load
        self.add = add
        self.toggleDone = toggleDone
        self.delete = delete
    }
}

extension TodoAPI {
    public static let live = TodoAPI(
        load: {
            try await Task.sleep(for: .milliseconds(250))
            return [
                .init(id: UUID(), title: "Acheter du café", isDone: false),
                .init(id: UUID(), title: "Finir le refacto", isDone: false),
                .init(id: UUID(), title: "Ranger vaisselle", isDone: false),
                .init(id: UUID(), title: "Nourrir le chat", isDone: false)
            ]
        },
        add: { title in
            try await Task.sleep(for: .milliseconds(200))
            return .init(id: UUID(), title: title, isDone: false)
        },
        toggleDone: { id in
            try await Task.sleep(for: .milliseconds(120))
            // Ici on renvoie juste un Todo "mis à jour" (en vrai, serveur/DB)
            return .init(id: id, title: "Updated (server)", isDone: true)
        },
        delete: { _ in
            try await Task.sleep(for: .milliseconds(120))
        }
    )

    public static let mock = TodoAPI(
        load: { [
            .init(id: UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE")!, title: "Mock: Apprendre Swift Concurrency", isDone: false),
            .init(id: UUID(uuidString: "11111111-2222-3333-4444-555555555555")!, title: "Mock: Ranger le bureau", isDone: true)
        ]},
        add: { title in .init(id: UUID(), title: "Mock: \(title)", isDone: false) },
        toggleDone: { id in .init(id: id, title: "Mock toggled", isDone: true) },
        delete: { _ in }
    )
}
