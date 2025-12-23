//
//  AddTodoView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI

struct AddTodoView: View {
    @Binding var state: TodoState
    @Environment(\.dismiss) private var dismiss

    private let api: TodoAPI

    init(state: Binding<TodoState>, api: TodoAPI) {
        self._state = state
        self.api = api
    }

    private var logic: TodoLogic { .init(state: $state, api: api) }

    var body: some View {
        NavigationStack {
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
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Ajouter") {
                        logic.addTodo()
                        dismiss()
                    }
                    .disabled(!logic.canAdd)
                }
            }
        }
    }
}

#Preview {
    AddTodoView(state: .constant(TodoState()), api: .mock)
}
