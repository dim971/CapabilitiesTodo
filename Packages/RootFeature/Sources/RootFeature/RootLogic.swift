//
//  RootLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

public struct RootLogic {
    @Binding public var state: RootState
    public let env: AppEnvironment
    public let router: Router

    public init(state: Binding<RootState>, env: AppEnvironment, router: Router) {
        self._state = state
        self.env = env
        self.router = router
    }

    public var start: @MainActor () -> Void {
        {
            Task {
                await startImpl()
            }
        }
    }

    @MainActor
    private func startImpl() async {
        do {
            // Try to load token from keychain
            guard let tokenValue = try await env.keychain.load() else {
                // No token stored, stay on login
                return
            }

            let token = Token(value: tokenValue)
            let user = try await env.auth.fetchMe(token: token)

            // Update state and navigate to home
            state.token = token
            state.user = user
            router.reset(to: .home)
        } catch {
            // If any error occurs, stay on login screen
            // Optionally clear invalid token
            try? await env.keychain.delete()
        }
    }
}
