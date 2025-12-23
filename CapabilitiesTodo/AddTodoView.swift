//
//  AddTodoView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI

struct AddTodoView: View {
    @Binding var state: TodoState

    let env: AppEnvironment
    let router: Router

    init(state: Binding<TodoState>, env: AppEnvironment, router: Router) {
        self._state = state
        self.env = env
        self.router = router
    }

    private var logic: TodoLogic { .init(state: $state, env: env, router: router) }

    var body: some View {
        VStack(spacing: 20) {
            TextField("Nouveau todo…", text: $state.newTitle)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            if state.isLoading {
                ProgressView()
            }

            if let msg = state.errorMessage {
                Text(msg)
                    .foregroundStyle(.red)
                    .padding(.horizontal)
            }

            Spacer()
        }
        .padding(.top, 20)
        .navigationTitle("Nouveau Todo")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Annuler") {
                    state.newTitle = ""
                    router.pop()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button("Ajouter") {
                    logic.addTodo()
                    router.pop()
                }
                .disabled(!logic.canAdd)
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddTodoView(state: .constant(TodoState()), env: .mock, router: Router())
    }
}
