//
//  SignInLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

public struct SignInLogic {
    @Binding public var state: SignInState
    @Binding public var root: RootState
    public let env: AppEnvironment
    public let router: Router

    public init(state: Binding<SignInState>, root: Binding<RootState>, env: AppEnvironment, router: Router) {
        self._state = state
        self._root = root
        self.env = env
        self.router = router
    }

    public var signIn: @MainActor () -> Void {
        { Task { await signInImpl() } }
    }

    @MainActor
    private func signInImpl() async {
        state.isLoading = true
        state.error = nil
        defer { state.isLoading = false }

        do {
            let token = try await env.auth.login(email: state.email, password: state.password)
            root.token = token
            root.user = try await env.auth.fetchMe(token: token)

            // Save token to keychain
            try await env.keychain.save(token: token.value)

            router.reset(to: .home)
        } catch {
            state.error = "Connexion impossible. Utilisez 'password' comme mot de passe."
        }
    }
}
