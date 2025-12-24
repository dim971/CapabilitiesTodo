//
//  RootView.swift
//  CapabilitiesTodo
//
//  Created by Dimitri MERAULT on 23/12/2025.
//


import SwiftUI
import Models
import Services
import AuthFeature
import TodoFeature

public struct RootView: View {
    @State private var rootState = RootState()
    @State private var authState = AuthState()
    @State private var env: AppEnvironment

    public init(env: AppEnvironment) {
        self.env = env
    }

    private var rootLogic: RootLogic {
        RootLogic(state: $rootState, env: env)
    }

    public var body: some View {
        rootScreen
            .task {
                rootLogic.start()
            }
    }

    @ViewBuilder
    private var rootScreen: some View {
        switch env.router.root {
        case .login:
            LoginView(
                state: $authState,
                root: $rootState,
                logic: AuthLogic(
                    state: $authState,
                    root: $rootState,
                    env: env
                )
            )
            .environment(\.appEnvironment, env)
        case .home:
            TodoView()
                .environment(\.appEnvironment, env)
        }
    }
}

#Preview {
    RootView(env: .mock)
}
