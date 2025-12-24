//
//  AuthLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

public struct AuthLogic {
    @Binding public var state: AuthState
    @Binding public var root: RootState
    public let env: AppEnvironment

    public init(state: Binding<AuthState>, root: Binding<RootState>, env: AppEnvironment) {
        self._state = state
        self._root = root
        self.env = env
    }

    public var login: @MainActor () -> Void {
        { Task { await loginImpl() } }
    }

    @MainActor
    private func loginImpl() async {
        state.isLoading = true
        state.error = nil
        defer { state.isLoading = false }

        do {
            let token = try await env.auth.login(state.email, state.password)
            root.token = token
            root.user = try await env.auth.fetchMe(token)

            // Save token to keychain
            try await env.keychain.save(token: token.value)

            env.router.reset(to: .home)
        } catch {
            state.error = "Connexion impossible. Utilisez 'password' comme mot de passe."
        }
    }
}
