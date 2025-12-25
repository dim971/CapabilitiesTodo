//
//  SettingsLogic.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 24/12/2025.
//


import Foundation
import SwiftUI
import Models
import Services

public struct SettingsLogic {
    @Binding public var root: RootState
    public let env: AppEnvironment
    public let router: Router

    public init(root: Binding<RootState>, env: AppEnvironment, router: Router) {
        self._root = root
        self.env = env
        self.router = router
    }

    public var logout: @MainActor () -> Void {
        { Task { await logoutImpl() } }
    }

    @MainActor
    private func logoutImpl() async {
        do {
            // Clear keychain
            try await env.keychain.delete()

            // Clear root state
            root.token = nil
            root.user = nil

            // Hide settings sheet
            router.hideSettings()

            // Navigate to login
            router.reset(to: .login)
        } catch {
            // If keychain delete fails, still logout from app state
            root.token = nil
            root.user = nil
            router.hideSettings()
            router.reset(to: .login)
        }
    }
}
