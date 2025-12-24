//
//  LoginView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI
import Models
import Services

public struct LoginView: View {
    @Binding public var state: AuthState
    public let logic: AuthLogic

    public init(state: Binding<AuthState>, logic: AuthLogic) {
        self._state = state
        self.logic = logic
    }

    public var body: some View {
        VStack(spacing: 20) {
            Text("Connexion")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 20)

            VStack(spacing: 16) {
                TextField("Email", text: $state.email)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)

                SecureField("Mot de passe", text: $state.password)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.password)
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

            Button(action: logic.login) {
                Text("Se connecter")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(state.email.isEmpty || state.password.isEmpty ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .disabled(state.email.isEmpty || state.password.isEmpty || state.isLoading)
            .padding(.horizontal)

            Spacer()
        }
        .padding(.top, 60)
    }
}

#Preview {
    @Previewable @State var state = AuthState()
    @Previewable @State var root = RootState()

    LoginView(
        state: $state,
        logic: AuthLogic(
            state: $state,
            root: $root,
            env: .mock,
            router: Router()
        )
    )
}
