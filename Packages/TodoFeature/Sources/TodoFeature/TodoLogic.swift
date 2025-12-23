//
//  TodoLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

public struct TodoLogic {
    @Binding var state: TodoState

    let env: AppEnvironment
    let router: Router

    public init(state: Binding<TodoState>, env: AppEnvironment, router: Router) {
        self._state = state
        self.env = env
        self.router = router
    }

    public var canAdd: Bool {
        !state.newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !state.isLoading
    }

    public var onAppear: Action {
        {
            Task {
                state.isLoading = true
                state.errorMessage = nil
                defer { state.isLoading = false }

                do {
                    state.todos = try await env.api.load()
                } catch {
                    state.errorMessage = "Load failed: \(error.localizedDescription)"
                }
            }
        }
    }

    public var addTodo: Action {
        {
            Task {
                state.isLoading = true
                state.errorMessage = nil
                defer { state.isLoading = false }

                let title = state.newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                do {
                    let todo = try await env.api.add(title)
                    state.todos.insert(todo, at: 0)
                    state.newTitle = ""
                } catch {
                    state.errorMessage = "Add failed: \(error.localizedDescription)"
                }
            }
        }
    }

    public func toggle(id: UUID) -> Action {
        {
            Task {
                state.errorMessage = nil
                do {
                    // UI optimiste
                    if let idx = state.todos.firstIndex(where: { $0.id == id }) {
                        state.todos[idx].isDone.toggle()
                    }

                    // sync serveur
                    let updated = try await env.api.toggleDone(id)

                    if let idx = state.todos.firstIndex(where: { $0.id == id }) {
                        // on garde le titre local (sinon "Updated (server)" casse la démo)
                        state.todos[idx].isDone = updated.isDone
                    }
                } catch {
                    state.errorMessage = "Toggle failed: \(error.localizedDescription)"
                }
            }
        }
    }

    public func delete(id: UUID) -> Action {
        {
            Task {
                state.errorMessage = nil
                do {
                    // UI optimiste
                    state.todos.removeAll { $0.id == id }
                    try await env.api.delete(id)
                } catch {
                    state.errorMessage = "Delete failed: \(error.localizedDescription)"
                }
            }
        }
    }

    // Navigation methods
    @MainActor
    public func openEditTodo(_ id: UUID) -> () -> Void {
        { router.push(.editTodo(id: id)) }
    }
}
