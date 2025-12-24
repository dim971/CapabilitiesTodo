//
//  SignUpLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

struct SignUpLogic {
    @Binding var state: SignUpState
    @Binding var root: RootState
    let env: AppEnvironment
    let router: AuthRouter

    init(state: Binding<SignUpState>, root: Binding<RootState>, env: AppEnvironment, router: AuthRouter) {
        self._state = state
        self._root = root
        self.env = env
        self.router = router
    }

    var signUp: @MainActor () -> Void {
        { Task { await signUpImpl() } }
    }

    @MainActor
    private func signUpImpl() async {
        state.isLoading = true
        state.error = nil
        defer { state.isLoading = false }

        do {
            // Step 1: Sign up (create account)
            _ = try await env.auth.signUp(email: state.email, password: state.password, name: state.name)

            // Step 2: Login with the same credentials (reuses login logic)
            let token = try await env.auth.login(email: state.email, password: state.password)
            root.token = token
            root.user = try await env.auth.fetchMe(token: token)

            // Save token to keychain
            try await env.keychain.save(token: token.value)

            // Navigate back to root and switch to home
            router.popToRoot()
            env.router.reset(to: .home)
        } catch {
            state.error = error.localizedDescription
        }
    }
}
