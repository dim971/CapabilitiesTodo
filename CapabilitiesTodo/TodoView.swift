//
//  TodoView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI

struct TodoView: View {
    @State private var state = TodoState()
    @State private var showingAddTodo = false

    let env: AppEnvironment

    init(env: AppEnvironment) { self.env = env }

    private var logic: TodoLogic { .init(state: $state, env: env) }

    var body: some View {
        NavigationStack {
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
                AddTodoView(state: $state, env: env)
            }
            .onAppear(
                perform: withLogging(
                    "onAppear",
                    withLoading(logic.onAppear) { state.isLoading = $0 }
                )
            )
        }
    }
}
