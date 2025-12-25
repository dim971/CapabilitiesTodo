//
//  SignUpView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import SwiftUI
import Models
import Services

struct SignUpView: View {
    @Binding var state: SignUpState
    let logic: SignUpLogic

    init(state: Binding<SignUpState>, logic: SignUpLogic) {
        self._state = state
        self.logic = logic
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Inscription")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 20)

            VStack(spacing: 16) {
                TextField("Nom", text: $state.name)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.name)
                    .autocapitalization(.words)

                TextField("Email", text: $state.email)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)

                SecureField("Mot de passe", text: $state.password)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.newPassword)
            }
            .padding(.horizontal)

            if state.isLoading {
                ProgressView()
                    .padding()
            }

            if let error = state.error {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.caption)
                    .padding(.horizontal)
            }

            Button(action: logic.signUp) {
                Text("S'inscrire")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canSignUp ? Color.blue : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .disabled(!canSignUp || state.isLoading)
            .padding(.horizontal)

            Spacer()
        }
        .padding(.top, 60)
        .navigationTitle("Inscription")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var canSignUp: Bool {
        !state.name.isEmpty && !state.email.isEmpty && !state.password.isEmpty
    }
}

#Preview {
    @Previewable @State var state = SignUpState()
    @Previewable @State var root = RootState()

    NavigationStack {
        SignUpView(
            state: $state,
            logic: SignUpLogic(
                state: $state,
                root: $root,
                env: .mock,
                authRouter: AuthRouter(),
                rootRouter: Router()
            )
        )
    }
}
