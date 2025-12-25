//
//  TodoView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI
import Models
import Services

public struct TodoView: View {
    @Environment(\.appEnvironment) private var env
    @Environment(\.router) private var router
    @State private var state = TodoState()
    @State private var showingAddTodo = false
    @State private var todoRouter = TodoRouter()

    public init() {}

    private var logic: TodoLogic {
        .init(
            state: $state,
            env: env,
            router: todoRouter
        )
    }

    public var body: some View {
        NavigationStack(path: $todoRouter.path) {
            VStack(spacing: 12) {

                if state.isLoading {
                    ProgressView().padding(.horizontal)
                }

                if let msg = state.errorMessage {
                    Text(msg).foregroundStyle(.red).padding(.horizontal)
                }

                List {
                    ForEach(state.todos) { todo in
                        HStack {
                            if state.togglingId == todo.id {
                                ProgressView()
                                    .frame(width: 20, height: 20)
                            } else {
                                Image(systemName: todo.isDone ? "checkmark.circle.fill" : "circle")
                            }
                            Text(todo.title)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture(perform: logic.toggle(id: todo.id))
                        .swipeActions {
                            Button(role: .destructive, action: logic.delete(id: todo.id)) {
                                Label("Supprimer", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Todos")
            .navigationDestination(for: TodoRoute.self) { route in
                destination(route)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        router.showSettings()
                    } label: {
                        Image(systemName: "gear")
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: logic.markAllAsDone) {
                            Label("Tout marquer comme fait", systemImage: "checkmark.circle.fill")
                        }
                        .disabled(!logic.hasUncompletedTodos)

                        Button(role: .destructive, action: logic.clearCompleted) {
                            Label("Effacer les tâches terminées", systemImage: "trash")
                        }
                        .disabled(!logic.hasCompletedTodos)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .disabled(state.todos.isEmpty)
                }

                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddTodo = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTodo) {
                AddTodoView(state: $state)
            }
            .onAppear(
                perform: withLogging(
                    "onAppear",
                    withLoading(logic.onAppear) { state.isLoading = $0 }
                )
            )
        }
    }

    @ViewBuilder
    private func destination(_ route: TodoRoute) -> some View {
        switch route {
        case .editTodo(let id):
            // TODO: Implement edit view
            Text("Edit todo: \(id)")
        }
    }
}
