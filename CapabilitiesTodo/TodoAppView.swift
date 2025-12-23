//
//  TodoAppView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI

struct TodoAppView: View {
    @State private var state = TodoState()
    
    private let api: TodoAPI

    init(api: TodoAPI) { self.api = api }

    private var logic: TodoLogic { .init(state: $state, api: api) }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {

                HStack {
                    TextField("Nouveau todo…", text: $state.newTitle)
                        .textFieldStyle(.roundedBorder)

                    Button("Ajouter", action: logic.addTodo)
                        .disabled(!logic.canAdd)
                }
                .padding(.horizontal)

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
            .onAppear(
                perform: withLogging(
                    "onAppear",
                    withLoading(logic.onAppear) { state.isLoading = $0 }
                )
            )
        }
    }
}
