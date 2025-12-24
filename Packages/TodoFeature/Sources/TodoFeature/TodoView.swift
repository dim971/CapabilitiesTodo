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
    @State private var state = TodoState()
    @Environment(\.appEnvironment) private var env
    @State private var showingAddTodo = false

    public init() {}

    private var logic: TodoLogic { .init(state: $state, env: env, router: env.router) }

    public var body: some View {
        @Bindable var environment = env
        NavigationStack(path: $environment.router.path) {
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
                            Image(systemName: todo.isDone ? "checkmark.circle.fill" : "circle")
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
            .navigationDestination(for: AppRoute.self) { route in
                destination(route)
            }
            .toolbar {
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
    private func destination(_ route: AppRoute) -> some View {
        switch route {
        case .addTodo:
            // Removed - now using sheet presentation
            EmptyView()
        case .editTodo(let id):
            // TODO: Implement edit view
            Text("Edit todo: \(id)")
        case .login:
            EmptyView()
        case .home:
            EmptyView()
        }
    }
}
