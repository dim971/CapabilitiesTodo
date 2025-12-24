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

struct TodoLogic {
    @Binding var state: TodoState

    let env: AppEnvironment
    let router: TodoRouter

    init(state: Binding<TodoState>, env: AppEnvironment, router: TodoRouter) {
        self._state = state
        self.env = env
        self.router = router
    }

    var canAdd: Bool {
        !state.newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !state.isLoading
    }

    var onAppear: Action {
        {
            Task { @MainActor in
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

    var addTodo: Action {
        {
            Task { @MainActor in
                state.isLoading = true
                state.errorMessage = nil
                defer { state.isLoading = false }

                let title = state.newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                do {
                    let todo = try await env.api.add(title: title)
                    state.todos.insert(todo, at: 0)
                    state.newTitle = ""
                } catch {
                    state.errorMessage = "Add failed: \(error.localizedDescription)"
                }
            }
        }
    }

    func toggle(id: UUID) -> Action {
        {
            Task { @MainActor in
                state.errorMessage = nil
                state.togglingId = id
                defer { state.togglingId = nil }

                do {
                    // UI optimiste
                    if let idx = state.todos.firstIndex(where: { $0.id == id }) {
                        state.todos[idx].isDone.toggle()
                    }

                    // sync serveur
                    let updated = try await env.api.toggleDone(id: id)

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

    func delete(id: UUID) -> Action {
        {
            Task { @MainActor in
                state.errorMessage = nil
                do {
                    // UI optimiste
                    state.todos.removeAll { $0.id == id }
                    try await env.api.delete(id: id)
                } catch {
                    state.errorMessage = "Delete failed: \(error.localizedDescription)"
                }
            }
        }
    }

    // Navigation methods
    @MainActor
    func openEditTodo(_ id: UUID) -> () -> Void {
        { router.push(.editTodo(id: id)) }
    }

    // Batch operations using compose
    var markAllAsDone: Action {
        {
            let uncompletedTodos = state.todos.filter { !$0.isDone }
            let toggleActions = uncompletedTodos.map { toggle(id: $0.id) }

            let batchAction = compose(toggleActions)
            let loggedAction = withLogging("markAllAsDone", batchAction)

            when(!uncompletedTodos.isEmpty, perform: loggedAction)()
        }
    }

    var clearCompleted: Action {
        {
            let completedTodos = state.todos.filter { $0.isDone }
            let deleteActions = completedTodos.map { delete(id: $0.id) }

            let batchAction = compose(deleteActions)
            let loggedAction = withLogging("clearCompleted", batchAction)

            when(!completedTodos.isEmpty, perform: loggedAction)()
        }
    }

    var hasUncompletedTodos: Bool {
        state.todos.contains { !$0.isDone }
    }

    var hasCompletedTodos: Bool {
        state.todos.contains { $0.isDone }
    }
}
