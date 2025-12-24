//
//  SignInView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI
import Models
import Services

public struct SignInView: View {
    @Binding public var state: SignInState
    @State private var signUpState = SignUpState()
    @State private var authRouter = AuthRouter()
    @Binding public var root: RootState
    @Environment(\.appEnvironment) private var env
    public let logic: SignInLogic

    public init(state: Binding<SignInState>, root: Binding<RootState>, logic: SignInLogic) {
        self._state = state
        self._root = root
        self.logic = logic
    }

    private var signUpLogic: SignUpLogic {
        SignUpLogic(state: $signUpState, root: $root, env: env, router: authRouter)
    }

    public var body: some View {
        NavigationStack(path: $authRouter.path) {
            signInContent
                .navigationDestination(for: AuthRoute.self) { route in
                    destination(route)
                }
        }
    }

    @ViewBuilder
    private var signInContent: some View {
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

            Button(action: logic.signIn) {
                Text("Se connecter")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(state.email.isEmpty || state.password.isEmpty ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            .disabled(state.email.isEmpty || state.password.isEmpty || state.isLoading)
            .padding(.horizontal)

            Button(action: { authRouter.push(.signUp) }) {
                Text("Pas encore de compte ? S'inscrire")
                    .font(.footnote)
                    .foregroundColor(.blue)
            }
            .padding(.top, 10)

            Spacer()
        }
        .padding(.top, 60)
    }

    @ViewBuilder
    private func destination(_ route: AuthRoute) -> some View {
        switch route {
        case .signUp:
            SignUpView(state: $signUpState, logic: signUpLogic)
        }
    }
}

#Preview {
    @Previewable @State var state = SignInState()
    @Previewable @State var root = RootState()

    SignInView(
        state: $state,
        root: $root,
        logic: SignInLogic(
            state: $state,
            root: $root,
            env: .mock
        )
    )
    .environment(\.appEnvironment, .mock)
}
